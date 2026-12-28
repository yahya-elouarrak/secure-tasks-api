#!/usr/bin/env bash
# Execute une commande et conserve sa sortie brute comme preuve.
# Usage : scripts/log.sh <nom> <commande> [arguments...]
# Sont masques : le dossier personnel (~), le dossier temporaire, le nom de session et le nom du poste.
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
} | sed -E -e "s#$h3#~#g" -e "s#$h2#~#g" -e "s#$h1#~#g" \
        -e "s#${USERNAME:-$(id -un)}#utilisateur#gI" -e "s#$(hostname)#poste#gI" \
        -e "s#(/mnt)?~[/\\\\]+AppData[/\\\\]+Local[/\\\\]+Temp[^ )\"']*(scratchpad|/tmp[^/ ]*)#<dossier-temporaire>#gI" >"$out"
rm -f "$tmp"; cat "$out"; exit $rc
