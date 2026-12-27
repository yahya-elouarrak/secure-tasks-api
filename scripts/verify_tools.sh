#!/usr/bin/env bash
# Verifie checksums et signatures des outils telecharges par fetch_tools.py.
# Usage : scripts/verify_tools.sh <dossier-de-telechargement>
export MSYS2_ARG_CONV_EXCL='*'   # evite que Git Bash modifie les expressions regulieres
D="$(cygpath -m "$1" 2>/dev/null || echo "$1")"; C="$D/cosign/cosign-windows-amd64.exe"
GH=https://token.actions.githubusercontent.com; rc=0
run(){ echo "== $1"; shift; "$@" 2>&1; local r=$?; echo "code=$r"; [ $r = 0 ] || rc=1; }
sums(){ (cd "$D/$1" && grep -F "$3" "$2" | grep -vE 'sigstore|sbom|\.pem|\.sig|-kms' | sha256sum -c -); }
run "cosign : checksum"   sums cosign cosign_checksums.txt cosign-windows-amd64.exe
run "cosign : signature"  "$C" verify-blob --bundle "$C.sigstore.json" --certificate-identity keyless@projectsigstore.iam.gserviceaccount.com --certificate-oidc-issuer https://accounts.google.com "$C"
T="$D/trivy/trivy_0.77.0_windows-64bit.zip"
run "trivy : checksum"    sums trivy trivy_0.77.0_checksums.txt trivy_0.77.0_windows-64bit.zip
run "trivy : signature"   "$C" verify-blob --bundle "$T.sigstore.json" --certificate-identity 'https://github.com/aquasecurity/trivy/.github/workflows/reusable-release.yaml@refs/tags/v0.77.0' --certificate-oidc-issuer $GH "$T"
Y="$D/syft/syft_1.58.0_checksums.txt"
run "syft : signature du fichier de checksums" "$C" verify-blob --bundle "$Y.sigstore.json" --certificate-identity 'https://github.com/anchore/syft/.github/workflows/release.yaml@refs/heads/main' --certificate-oidc-issuer $GH "$Y"
run "syft : checksum"     sums syft syft_1.58.0_checksums.txt syft_1.58.0_windows_amd64.zip
run "gitleaks : checksum" sums gitleaks gitleaks_8.30.1_checksums.txt gitleaks_8.30.1_windows_x64.zip
run "gh : checksum"       sums gh gh_2.108.0_checksums.txt gh_2.108.0_windows_amd64.zip
J="$(cygpath -u "$D/temurin" 2>/dev/null || echo "$D/temurin")"
gpgcheck(){ GNUPGHOME="$(mktemp -d)"; export GNUPGHOME
  curl -sL --max-time 25 'https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x3B04D753C9050D9A5D343F39843C48A565F8F04B' | gpg --batch --quiet --import
  gpg --batch --verify "$J"/*.zip.sig "$J"/*.zip; }
run "temurin : signature GPG" gpgcheck
echo "RESULTAT : $([ $rc = 0 ] && echo 'toutes les verifications ont reussi' || echo 'ECHEC')"; exit $rc
