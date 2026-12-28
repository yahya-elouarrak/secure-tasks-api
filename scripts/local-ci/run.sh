#!/usr/bin/env bash
# Execute gratuitement le vrai workflow .github/workflows/ci.yml sur ce poste, avec act et Docker.
# Reproduit une pull request : la branche est fusionnee dans main, dans un clone jetable.
# Usage : scripts/local-ci/run.sh <nom du journal> <reference a tester> [nom de job]
# Avant : docker build -t secure-tasks-runner:local - < scripts/local-ci/Dockerfile.runner
set -uo pipefail
root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"; name="$1"; ref="$2"; job="${3:-}"
work="$(mktemp -d "${ACT_WORK:-${TMPDIR:-/tmp}}/run-XXXXXX")"; art="${ACT_ARTIFACTS:-$work/artifacts}"; mkdir -p "$art"
git clone -q -c core.autocrlf=false "$root" "$work/repo"; cd "$work/repo" || exit 2
git checkout -q -B main origin/publish 2>/dev/null || git checkout -q main
sha="$(git -C "$root" rev-parse "$ref")"; git fetch -q "$root" "$sha"
if ! git merge-base --is-ancestor "$sha" HEAD; then
  git -c user.name=local -c user.email=local@localhost merge -q --no-edit -m "Fusion de test" "$sha" || exit 2
fi
head="${ref#origin/}"; head="${head%%[~^@]*}"
# Seule difference avec la CI : le stockage d'artefacts d'act ne lit pas encore upload-artifact v7,
# la version officielle v4.6.2 est donc utilisee dans ce clone jetable (l'action ne participe a aucun gate).
sed -i -E 's|actions/upload-artifact@[0-9a-f]{40}.*|actions/upload-artifact@ea165f8d65b6e75b540449e92b4886f43607fa02 # v4.6.2|' .github/workflows/ci.yml
printf '{"pull_request":{"head":{"ref":"%s"},"base":{"ref":"main"}}}' "$head" > "$work/event.json"
echo "Reference testee : $ref ($(git rev-parse --short "$sha")), fusionnee dans main $(git rev-parse --short origin/publish 2>/dev/null || git rev-parse --short HEAD)"
"${ACT:-$HOME/.local/devsecops/act/act.exe}" pull_request -e "$work/event.json" -W .github/workflows/ci.yml ${job:+-j "$job"} \
  -P ubuntu-24.04=secure-tasks-runner:local --pull=false --rm --concurrent-jobs "${ACT_JOBS:-1}" --no-cache-server ${ACT_TRIVY_VOLUME:+--container-options "-v $ACT_TRIVY_VOLUME:/home/runner/.cache/trivy"} --artifact-server-path "$art" 2>&1 \
  | grep --line-buffered -vE '🐳|☁|level=info|git clone|^\s*$' | sed -uE 's/\x1b\[[0-9;]*m//g; s/[0-9]{1,3}(\.[0-9]{1,3}){3}:34567/<ip-locale>/g'
rc=${PIPESTATUS[0]}
echo "Code de retour du pipeline : $rc ($([ "$rc" = 0 ] && echo 'tous les gates ont reussi' || echo 'pipeline bloque'))"; exit "$rc"
