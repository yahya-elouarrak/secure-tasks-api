"""Gate G4 : decide du blocage a partir d'un ou plusieurs rapports JSON de Trivy.

Bloque si : CRITICAL avec correctif disponible, ou HIGH/CRITICAL confirmee exploitable
(security/exploitable-cves.json). Les autres CVE restent affichees sans bloquer.
Usage : python -I scripts/gate_trivy.py <rapport.json> [...]
"""
import collections
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
confirmed = set(json.loads((ROOT / "security/exploitable-cves.json").read_text(encoding="utf-8"))["cves"])
seen, blocked = {}, []
for path in sys.argv[1:]:
    report = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    if "SchemaVersion" not in report:
        sys.exit(f"Rapport Trivy invalide : {path}")
    for result in report.get("Results") or []:
        for v in result.get("Vulnerabilities") or []:
            seen[(v["VulnerabilityID"], v["PkgName"], v["InstalledVersion"])] = v
if len(sys.argv) < 2:
    sys.exit("Aucun rapport fourni")

counts = collections.Counter(v["Severity"] for v in seen.values())
print("CVE par gravite :", dict(counts) or "aucune")
for (cve, pkg, version), v in sorted(seen.items(), key=lambda i: (i[1]["Severity"], i[0])):
    sev, fix = v["Severity"], v.get("FixedVersion", "")
    reason = ""
    if sev == "CRITICAL" and fix:
        reason = "CRITICAL avec correctif"
    elif sev in ("HIGH", "CRITICAL") and cve in confirmed:
        reason = "exploitabilite confirmee"
    if reason:
        blocked.append(cve)
    if reason or sev in ("HIGH", "CRITICAL"):
        print(f"{'BLOQUE ' if reason else 'visible'} {sev:8} {cve:20} {pkg} {version} -> {fix or 'aucun correctif'} {reason}")
print(f"G4 : {'BLOQUE' if blocked else 'OK'} ({len(blocked)} resultat(s) bloquant(s))")
sys.exit(1 if blocked else 0)
