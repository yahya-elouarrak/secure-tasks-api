#!/usr/bin/env bash
# Laboratoire : copie un fichier en modifiant un seul octet. Usage : scripts/tamper.sh <source> <copie>
set -euo pipefail
PY="$(command -v python3 || command -v python)"; [ -n "${WINDIR:-}" ] && PY=python
"$PY" -I -c '
import hashlib,sys
d=bytearray(open(sys.argv[1],"rb").read()); print("avant :",hashlib.sha256(d).hexdigest())
i=len(d)//2; old=d[i]; d[i]^=1; open(sys.argv[2],"wb").write(d)
print("apres :",hashlib.sha256(d).hexdigest()); print(f"octet {i} : {old:#04x} -> {d[i]:#04x}")' "$1" "$2"
