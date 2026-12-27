#!/usr/bin/env bash
# Affiche la version reelle de chaque outil utilise.
. "$(dirname "$0")/env.sh"
git --version; java -version 2>&1 | head -2; gh --version | head -1
echo "docker (client) $(docker version --format '{{.Client.Version}}' 2>/dev/null)"
echo "semgrep $(semgrep --version)"; echo "gitleaks $(gitleaks version)"
echo "trivy $(trivy --version | head -1)"; echo "syft $(syft version | grep '^Version' | tr -s ' ')"
echo "cosign $(cosign version 2>&1 | grep GitVersion | tr -s ' ')"
