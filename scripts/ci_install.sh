#!/usr/bin/env bash
# Installe en CI (Linux x64) des binaires en version fixe, refuses si le SHA-256 differe.
# Les empreintes viennent des fichiers de checksums officiels verifies en phase 0.
# Usage : scripts/ci_install.sh trivy|syft|gitleaks|gh [...]
set -euo pipefail
dest="${RUNNER_TEMP:?}/tools"; mkdir -p "$dest"
for tool in "$@"; do
  case "$tool" in
    trivy)    url=https://github.com/aquasecurity/trivy/releases/download/v0.77.0/trivy_0.77.0_Linux-64bit.tar.gz
              sha=c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6 ;;
    syft)     url=https://github.com/anchore/syft/releases/download/v1.58.0/syft_1.58.0_linux_amd64.tar.gz
              sha=8bf6b1b9f1cd0b9eaca595f8f4b45f5d2815850a5b0f78d31fac0023772d24e8 ;;
    gitleaks) url=https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz
              sha=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb ;;
    gh)       url=https://github.com/cli/cli/releases/download/v2.108.0/gh_2.108.0_linux_amd64.tar.gz
              sha=09e70fd99387e52be0194131aafbac111d3404970ccc0a936f77654bba5f691e ;;
    *) echo "outil inconnu : $tool"; exit 2 ;;
  esac
  tmp="$(mktemp -d)"
  curl -fsSL --retry 3 -o "$tmp/a.tgz" "$url"
  echo "$sha  $tmp/a.tgz" | sha256sum -c -
  tar -xzf "$tmp/a.tgz" -C "$tmp"
  install -m 0755 "$(find "$tmp" -type f -name "$tool" | head -1)" "$dest/$tool"
done
echo "$dest" >> "$GITHUB_PATH"
