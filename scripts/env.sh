#!/usr/bin/env bash
# Met les outils verifies du projet en tete du PATH : source scripts/env.sh
T="${DEVSECOPS_TOOLS:-$HOME/.local/devsecops}"
JAVA_HOME="$(ls -d "$T"/temurin/jdk-21* | head -1)"; export JAVA_HOME
export PATH="$JAVA_HOME/bin:$T/gh/bin:$T/cosign:$T/trivy:$T/syft:$T/gitleaks:$T/semgrep-venv/Scripts:$PATH"
export PYTHONUTF8=1
