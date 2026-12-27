"""Gate G3 : bloque si Semgrep signale un resultat de gravite ERROR ou une erreur d'analyse.

Usage : python -I scripts/gate_semgrep.py <rapport.json>
"""
import collections
import json
import pathlib
import sys

report = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
results = report["results"]
fatal = [e for e in report.get("errors", []) if e.get("level") == "error"]
print("Fichiers analyses :", len(report["paths"]["scanned"]))
print("Resultats par gravite :", dict(collections.Counter(r["extra"]["severity"] for r in results)) or "aucun")
for r in results:
    print(f"{r['extra']['severity']:8} {r['path']}:{r['start']['line']} {r['check_id']}")
for e in fatal:
    print("ERREUR D'ANALYSE", e.get("message", "")[:300])
if not report["paths"]["scanned"]:
    fatal.append("aucun fichier analyse")
    print("ERREUR : aucun fichier analyse")
blocking = [r for r in results if r["extra"]["severity"] in ("ERROR", "HIGH", "CRITICAL")]
print(f"G3 : {'BLOQUE' if blocking or fatal else 'OK'} ({len(blocking)} resultat(s) bloquant(s))")
sys.exit(1 if blocking or fatal else 0)
