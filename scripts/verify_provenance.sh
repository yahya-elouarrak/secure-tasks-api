#!/usr/bin/env bash
# Gate G6 : verifie que le JAR a ete produit par notre workflow, dans notre depot, sur la reference attendue.
# Usage : scripts/verify_provenance.sh <jar> <proprietaire/depot> [reference]
set -uo pipefail
jar="$1"; repo="$2"; ref="${3:-refs/heads/main}"
echo "SHA-256 : $(sha256sum "$jar" | cut -d' ' -f1)"
if out="$(gh attestation verify "$jar" --repo "$repo" --signer-workflow "$repo/.github/workflows/ci.yml" \
      --source-ref "$ref" --deny-self-hosted-runners --format json \
      --jq '.[0].verificationResult.signature.certificate | "Depot     : \(.sourceRepositoryURI)\nCommit    : \(.sourceRepositoryDigest)\nReference : \(.sourceRepositoryRef)\nWorkflow  : \(.subjectAlternativeName)\nEmetteur  : \(.issuer)\nExecution : \(.runInvocationURI)"' 2>&1)"; then
  echo "$out"; echo "G6 : OK (provenance verifiee)"
else
  echo "$out"; echo "G6 : BLOQUE (provenance non verifiee, livraison refusee)"; exit 1
fi
