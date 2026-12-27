"""Resume un ou plusieurs SBOM CycloneDX : composants, dependances directes et transitives."""
import collections
import json
import pathlib
import sys

for path in sys.argv[1:]:
    bom = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    comps = bom.get("components", [])
    print(f"== {pathlib.Path(path).name} : {bom['bomFormat']} {bom['specVersion']}, {len(comps)} composants")
    kinds = collections.Counter((c.get("purl") or c["type"]).split("/")[0] for c in comps)
    print("   types :", dict(kinds))
    root = bom.get("metadata", {}).get("component", {}).get("bom-ref")
    graph = {d["ref"]: d.get("dependsOn", []) for d in bom.get("dependencies", [])}
    direct = set(graph.get(root, []))
    if direct:
        reach, todo = set(), list(direct)
        while todo:
            ref = todo.pop()
            if ref not in reach:
                reach.add(ref)
                todo += graph.get(ref, [])
        names = {c["bom-ref"]: f"{c['name']} {c.get('version', '')}" for c in comps}
        print(f"   directes : {len(direct)}, transitives : {len(reach - direct)}")
        for ref in sorted(direct):
            print("   - directe :", names.get(ref, ref))
    else:
        print("   pas de graphe exploitable depuis la racine : directes et transitives non distinguables ici")
