#!/usr/bin/env bash
# Solution de remplacement gratuite aux GitHub Artifact Attestations (sujet, §11.2, encadre « Important »).
# Produit puis verifie une provenance SLSA v1 signee avec Cosign, sans journal public ni service payant.
# Usage : provenance_local.sh attest <jar> <bundle> <cle privee> <commit>
#         provenance_local.sh verify <jar> <bundle> <cle publique> <commit attendu>
set -uo pipefail
REPO="https://github.com/yahya-elouarrak/secure-tasks-api"; WF=".github/workflows/ci.yml"
BUILDER="https://github.com/nektos/act (execution locale)"
PY="$(command -v python3 || command -v python)"; [ -n "${WINDIR:-}" ] && PY=python
mode="$1"; jar="$2"; bundle="$3"; key="$4"; commit="$5"
case "$mode" in
attest)
  pred="$(mktemp)"; pw="$(cygpath -m "$pred" 2>/dev/null || echo "$pred")"
  cat > "$pred" <<J
{"buildDefinition":{"buildType":"https://actions.github.io/buildtypes/workflow/v1",
 "externalParameters":{"workflow":{"repository":"$REPO","path":"$WF","ref":"refs/heads/main"}},
 "resolvedDependencies":[{"uri":"git+$REPO@refs/heads/main","digest":{"gitCommit":"$commit"}}]},
 "runDetails":{"builder":{"id":"$BUILDER"},"metadata":{"finishedOn":"$(date -u +%Y-%m-%dT%H:%M:%SZ)"}}}
J
  cosign attest-blob --yes --key "$key" --type slsaprovenance1 --predicate "$pw" \
    --use-signing-config=false --tlog-upload=false --bundle "$bundle" "$jar" >/dev/null 2>"$pred.err"; rc=$?
  [ $rc = 0 ] && echo "Attestation signee pour $(sha256sum "$jar" | cut -d' ' -f1)" || cat "$pred.err"
  rm -f "$pred" "$pred.err"; exit $rc ;;
verify)
  echo "SHA-256 du fichier : $(sha256sum "$jar" | cut -d' ' -f1)"
  if ! out="$(cosign verify-blob-attestation --key "$key" --type slsaprovenance1 --insecure-ignore-tlog=true \
        --bundle "$bundle" "$jar" 2>&1)"; then
    echo "$out" | grep -i '^error' | head -1; echo "G6 : BLOQUE (signature ou empreinte invalide, livraison refusee)"; exit 1
  fi
  # La signature est valide : on controle maintenant le contenu signe.
  "$PY" -I - "$bundle" "$REPO" "$WF" "$commit" <<'P'
import base64, json, sys
bundle, repo, wf, commit = sys.argv[1:]
st = json.loads(base64.b64decode(json.load(open(bundle, encoding="utf-8"))["dsseEnvelope"]["payload"]))
b = st["predicate"]["buildDefinition"]; w = b["externalParameters"]["workflow"]
got = b["resolvedDependencies"][0]["digest"]["gitCommit"]
print("Sujet    :", st["subject"][0]["digest"]["sha256"]); print("Depot    :", w["repository"]); print("Commit   :", got)
print("Workflow :", w["path"], w["ref"]); print("Builder  :", st["predicate"]["runDetails"]["builder"]["id"])
ok = (w["repository"], w["path"], w["ref"], got) == (repo, wf, "refs/heads/main", commit)
print("G6 : OK (provenance verifiee)" if ok else "G6 : BLOQUE (origine inattendue, livraison refusee)"); sys.exit(0 if ok else 1)
P
  ;;
*) sed -n '2,6p' "$0"; exit 2 ;;
esac
