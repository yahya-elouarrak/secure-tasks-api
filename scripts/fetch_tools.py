"""Telecharge les outils du projet depuis leurs sources officielles et controle leur SHA-256.

Usage : python -I scripts/fetch_tools.py <dossier-de-telechargement>
"""
import json,sys,os,re,hashlib,urllib.request
from concurrent.futures import ThreadPoolExecutor
out=sys.argv[1]
T={ # repo, tag, regex of the assets wanted
 'trivy':('aquasecurity/trivy','v0.77.0',r'(windows-64bit\.zip|checksums\.txt)(\.sigstore\.json)?$'),
 'cosign':('sigstore/cosign','v3.1.7',r'^(cosign-windows-amd64\.exe(.*\.sigstore\.json)?|cosign_checksums\.txt.*)$'),
 'syft':('anchore/syft','v1.58.0',r'(windows_amd64\.zip|checksums\.txt.*)$'),
 'gitleaks':('gitleaks/gitleaks','v8.30.1',r'(windows_x64\.zip|checksums\.txt)$'),
 'gh':('cli/cli','v2.108.0',r'(windows_amd64\.zip|checksums\.txt)$'),
}
def get(u,t=300):
    return urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'curl/8'}),timeout=t)
def dl(job):
    tool,name,url,dig=job
    d=os.path.join(out,tool); os.makedirs(d,exist_ok=True); p=os.path.join(d,name); h=hashlib.sha256()
    with get(url) as r, open(p,'wb') as f:
        while b:=r.read(1<<20): f.write(b); h.update(b)
    return tool,name,os.path.getsize(p),h.hexdigest(),dig
jobs=[]
for t,(repo,tag,rx) in T.items():
    r=json.load(get(f'https://api.github.com/repos/{repo}/releases/tags/{tag}',20))
    for a in r['assets']:
        if re.search(rx,a['name']): jobs.append((t,a['name'],a['browser_download_url'],a.get('digest')))
a=json.load(get('https://api.adoptium.net/v3/assets/latest/21/hotspot?architecture=x64&image_type=jdk&os=windows&vendor=eclipse',20))[0]
k=a['binary']['package']; print('temurin release:',a['release_name'])
jobs.append(('temurin',k['name'],k['link'],'sha256:'+k['checksum']))
if k.get('signature_link'): jobs.append(('temurin',k['name']+'.sig',k['signature_link'],None))
with ThreadPoolExecutor(6) as ex: res=list(ex.map(dl,jobs))
sums={}
for tool,name,*_ in res:
    if name.endswith('checksums.txt'):
        for l in open(os.path.join(out,tool,name)):
            q=l.split()
            if len(q)==2: sums[(tool,q[1].lstrip('*'))]=q[0]
bad=0
for tool,name,size,h,dig in res:
    pub=sums.get((tool,name)); s1='-' if not dig else ('OK' if dig=='sha256:'+h else 'MISMATCH'); s2='-' if not pub else ('OK' if pub==h else 'MISMATCH')
    bad|='MISMATCH' in (s1,s2)
    print(f'{tool:9}{name:52}{size:>11} api-digest={s1:9} checksums.txt={s2:9} {h}')
sys.exit(bad)
