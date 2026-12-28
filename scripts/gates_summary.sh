#!/usr/bin/env bash
# Releve les verdicts des gates dans les journaux du pipeline (evidence/logs/CI_*.log).
cd "$(dirname "$0")/../evidence/logs" || exit 2
printf '%-27s %-24s %-9s %s\n' JOURNAL JOB PIPELINE VERDICT
for f in CI_S*.log; do
  printf '%-27s %-24s %-9s %s\n' "$(basename "$f" .log)" \
    "$(sed -nE 's/^\[CI DevSecOps\/([^]]*[^] ]) *\].*/\1/p' "$f" | head -1)" \
    "$(grep -q '^# retour   : 0' "$f" && echo reussi || echo bloque)" \
    "$(grep -aoE 'G[1-6] : (OK|BLOQUE).*|Tests run: 13, Failures: [0-9]+' "$f" | head -1)"
done
