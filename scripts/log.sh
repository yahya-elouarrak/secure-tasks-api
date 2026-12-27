#!/usr/bin/env bash
# Execute une commande et conserve sa sortie brute comme preuve.
# Usage : scripts/log.sh <nom> <commande> [arguments...]
# Seul le chemin du dossier personnel est masque (remplace par ~).
set -u
root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
name="$1"; shift
out="$root/evidence/logs/$name.log"; mkdir -p "$(dirname "$out")"
tmp="$(mktemp)"
"$@" >"$tmp" 2>&1; rc=$?
h1="$HOME"; h2="$(cygpath -m "$HOME" 2>/dev/null || echo "$HOME")"; h3="${h2//\//\\\\}"
{
  echo "# commande : $*"
  echo "# date     : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "# commit   : $(git -C "$root" rev-parse --verify -q HEAD || echo 'aucun (avant le premier commit)')"
  echo "# retour   : $rc"
  echo "# ----------------------------------------"
  cat "$tmp"
} | sed -e "s#$h3#~#g" -e "s#$h2#~#g" -e "s#$h1#~#g" >"$out"
rm -f "$tmp"; cat "$out"; exit $rc
