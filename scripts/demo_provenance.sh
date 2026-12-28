#!/usr/bin/env bash
# Demonstration du scenario S06 : original accepte, copie modifiee et mauvais commit refuses.
# Usage : scripts/demo_provenance.sh [jar]   (par defaut livraison/secure-tasks-api.jar, hors Git)
cd "$(dirname "$0")/.." || exit 2
J="${1:-livraison/secure-tasks-api.jar}"
C="$(cat reports/provenance/after/commit.txt)"; B=reports/provenance/after/provenance.bundle.json; K=reports/provenance/after/cosign.pub; T="$(mktemp -d)"
v(){ bash scripts/provenance_local.sh verify "$@"; echo "code $?"; }
echo "--- 1. JAR construit par le pipeline"; v "$J" $B $K "$C"
echo "--- 2. copie avec un octet modifie"; bash scripts/tamper.sh "$J" "$T/modifie.jar" | grep octet; v "$T/modifie.jar" $B $K "$C"
echo "--- 3. JAR original, mais autre commit attendu"; v "$J" $B $K "$(git rev-list --max-parents=0 "$C")" | sed -n '1p;/^Commit/p;/^G6/p;/^code/p'; rm -rf "$T"
