#!/usr/bin/env bash
# Controles de securite, identiques en local et en CI.
# Usage : OUT=<dossier> scripts/scan.sh secrets|sast|sca|config|image|sbom [image]
# Code de retour non nul = gate bloque.
set -u
cd "$(dirname "$0")/.." || exit 2
OUT="${OUT:-reports/local}"; IMG="${2:-secure-tasks-api:hardened}"; mkdir -p "$OUT"
PY="$(command -v python3 || command -v python)"; [ -n "${WINDIR:-}" ] && PY=python
TRIVY=(trivy --config trivy.yaml --quiet --cache-backend memory)
SEMGREP_IMAGE="semgrep/semgrep:1.190.0@sha256:7addb2e70ff1a67e571b3b5ace219c6148b3cb0ba533008a6e1cf5d6ef164402"
semgrep_cmd(){ if command -v semgrep >/dev/null; then semgrep "$@"; else docker run --rm -v "$PWD:/src" -w /src "$SEMGREP_IMAGE" semgrep "$@"; fi; }

case "${1:-}" in
secrets) # G2 : historique de la reference courante seulement, valeurs masquees
  gitleaks git . --config .gitleaks.toml --log-opts="HEAD" --redact --no-banner --no-color \
    --report-format json --report-path "$OUT/gitleaks.json"; rc=$?
  "$PY" -I -c 'import json,sys
for f in json.load(open(sys.argv[1],encoding="utf-8")): print(f["RuleID"],f["File"]+":"+str(f["StartLine"]),"commit",f["Commit"][:7],f["Secret"])' "$OUT/gitleaks.json"
  echo "G2 : $([ $rc = 0 ] && echo OK || echo BLOQUE)"; exit $rc ;;
sast) # G3 : regles officielles Java + regles du projet
  semgrep_cmd scan --metrics=off --disable-version-check --quiet --config p/java --config p/owasp-top-ten --config p/security-audit \
    --config p/github-actions --config p/dockerfile --config .semgrep \
    --json-output="$OUT/semgrep.json" --sarif-output="$OUT/semgrep.sarif" . >/dev/null || { echo "Semgrep n'a pas pu s'executer"; exit 2; }
  "$PY" -I scripts/gate_semgrep.py "$OUT/semgrep.json" ;;
sca) # G4 : pom.xml (directes et transitives) puis JAR reellement construit
  "${TRIVY[@]}" fs --scanners vuln --format json --output "$OUT/trivy-pom.json" pom.xml || exit 2
  "${TRIVY[@]}" rootfs --scanners vuln --format json --output "$OUT/trivy-jar.json" target/secure-tasks-api.jar || exit 2
  "$PY" -I scripts/gate_trivy.py "$OUT/trivy-pom.json" "$OUT/trivy-jar.json" ;;
config) # G5 : mauvaises configurations Docker HIGH ou CRITICAL
  "${TRIVY[@]}" config --format json --output "$OUT/trivy-config.json" . || exit 2
  "${TRIVY[@]}" config --severity HIGH,CRITICAL --exit-code 1 . ; rc=$?
  echo "G5 : $([ $rc = 0 ] && echo OK || echo BLOQUE)"; exit $rc ;;
image) # G4 : paquets systeme et bibliotheques Java de l'image
  "${TRIVY[@]}" image --scanners vuln,secret --format json --output "$OUT/trivy-image.json" "$IMG" || exit 2
  "$PY" -I scripts/gate_trivy.py "$OUT/trivy-image.json" ;;
sbom)
  syft scan "docker:$IMG" --quiet --output "cyclonedx-json=$OUT/sbom-image.cdx.json" || exit 2
  cp target/classes/META-INF/sbom/application.cdx.json "$OUT/sbom-application.cdx.json" || exit 2
  "${TRIVY[@]}" sbom --format json --output "$OUT/trivy-sbom.json" "$OUT/sbom-image.cdx.json" || exit 2
  "$PY" -I scripts/sbom_summary.py "$OUT/sbom-application.cdx.json" "$OUT/sbom-image.cdx.json" ;;
*) sed -n '2,4p' "$0"; exit 2 ;;
esac
