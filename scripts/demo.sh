#!/usr/bin/env bash
# Demonstration guidee de la soutenance, etape par etape (Entree pour continuer).
# Usage : scripts/demo.sh preparer     la veille : construit les deux JAR du laboratoire S01
#         scripts/demo.sh              toutes les etapes
#         scripts/demo.sh 2 7          seulement ces etapes
# DEMO_AUTO=<secondes> remplace la touche Entree par une attente (video).
# Tout se passe dans un clone jetable : le depot reste sur sa branche. Etapes 5 et 6 : Docker demarre.
root="$(cd "$(dirname "$0")/.." && pwd)"; cd "$root" || exit 2
. scripts/env.sh
W="$(mktemp -d)"; L=livraison/demo; API=; B=http://127.0.0.1:8080
stop(){ [ -n "$API" ] && kill "$API" 2>/dev/null && wait "$API" 2>/dev/null; API=; }
trap 'stop; cd /; rm -rf "$W"' EXIT; trap 'exit 130' INT
pause(){ if [ -n "${DEMO_AUTO:-}" ]; then sleep "$DEMO_AUTO"; else printf '\n\033[90m[Entree pour continuer]\033[0m'; read -r _; fi; }
titre(){ clear; printf '\033[1;36m=== Etape %s ===\033[0m\n' "$1"; shift; printf '%s\n' "$@"; echo; }
run(){ printf '\033[32m$\033[0m %s\n' "$*"; "$@"; local rc=$?; printf '\033[90mcode de retour : %s\033[0m\n' "$rc"; return $rc; }
clone(){ [ -d "$W/lab" ] || { git clone -q --no-checkout "$root" "$W/lab" && git -C "$W/lab" fetch -q "$root" '+refs/remotes/origin/*:refs/remotes/origin/*'; } || exit 2
  git -C "$W/lab" checkout -q --detach "$1" || exit 2; printf '\033[90mversion testee : %s (%s)\033[0m\n' "$1" "$(git -C "$W/lab" log -1 --format='%h %s')"; }
api(){ # <jar>
  [ -f "$1" ] || { echo "JAR absent : $1 (lancer d'abord : scripts/demo.sh preparer)"; return 1; }
  if curl -s -o /dev/null "$B"; then echo "Le port 8080 est deja utilise : fermer l'autre application."; return 1; fi
  java -jar "$1" --server.address=127.0.0.1 >"$W/api.log" 2>&1 & API=$!
  for _ in $(seq 60); do curl -sf "$B/actuator/health" >/dev/null && return 0; sleep 1; done; echo "L'API n'a pas demarre"; tail -5 "$W/api.log"; stop; return 1; }

docker_ok(){ docker image inspect "$1" >/dev/null 2>&1 || { echo "Docker est arrete ou l'image $1 est absente : etape impossible, montrer la video ou les captures."; return 1; }; }

preparer(){
  mkdir -p "$L"
  for v in 'origin/lab/sast~1 vulnerable' 'origin/lab/sast corrige'; do set -- $v
    clone "$1"; (cd "$W/lab" && sh mvnw -q -B -ntp clean package -DskipTests) || { echo "Construction impossible"; exit 1; }
    cp "$W/lab/target/secure-tasks-api.jar" "$L/$2.jar"; echo "pret : $L/$2.jar"; done
  [ -f target/secure-tasks-api.jar ] || sh mvnw -q -B -ntp package
  [ -f livraison/secure-tasks-api.jar ] || echo "ATTENTION : livraison/secure-tasks-api.jar absent, l'etape 7 est impossible sur ce poste"
  docker image inspect secure-tasks-runner:local secure-tasks-api:hardened >/dev/null 2>&1 && echo "Docker : images presentes" || echo "ATTENTION : Docker arrete ou images absentes (etapes 5 et 6)"
}
etape1(){ titre "1/7 : l'application" "API de gestion de taches : creer, lire, modifier, supprimer, avec validation des entrees."
  api target/secure-tasks-api.jar && run bash scripts/smoke.sh; stop; }
etape2(){ titre "2/7 : le scan detecte la vulnerabilite" "Semgrep analyse une branche qui contient une injection SQL volontaire. Attendu : G3 BLOQUE."
  clone origin/lab/sast~1; (cd "$W/lab" && grep -n -A1 createNativeQuery src/main/java/ma/enset/securetasks/LabSearchController.java; echo; run bash scripts/scan.sh sast); }
etape3(){ titre "3/7 : l'attaque fonctionne vraiment" "La meme version est demarree, puis attaquee en local. Attendu : l'injection renvoie toutes les taches."
  api "$L/vulnerable.jar" && run bash scripts/exploit.sh; stop; }
etape4(){ titre "4/7 : la correction" "Parametre lie et @Valid. Attendu : G3 OK, injection sans effet, corps invalide refuse (400)."
  clone origin/lab/sast; (cd "$W/lab" && git diff -U0 HEAD~1 HEAD -- '*.java' | grep -E '^[+-] +(return|\"SELECT|\.set|public)'; echo; run bash scripts/scan.sh sast)
  echo; api "$L/corrige.jar" && run bash scripts/exploit.sh; stop; }
etape5(){ titre "5/7 : le pipeline s'arrete" "Le vrai fichier ci.yml est execute par act sur un Dockerfile faible. Attendu : G5 BLOQUE, environ 1 min."
  docker_ok secure-tasks-runner:local || return
  docker volume inspect trivy-cache-securetasks >/dev/null 2>&1 && export ACT_TRIVY_VOLUME=trivy-cache-securetasks
  run bash scripts/local-ci/run.sh demo origin/lab/docker~1 docker-config; }
etape6(){ titre "6/7 : le SBOM" "Inventaire des composants de l'application et de l'image, dependances directes et transitives."
  docker_ok secure-tasks-api:hardened || return
  # SBOM de l'application : genere par Maven et livre dans le JAR. Sans Trivy, qui telechargerait sa base.
  A=META-INF/sbom/application.cdx.json; I=image.cdx.json; mkdir -p "$W/sbom"
  (cd "$W/sbom" && jar xf "$(cygpath -m "$root" 2>/dev/null || echo "$root")/target/secure-tasks-api.jar" "$A" && mv "$A" application.cdx.json
   run syft scan docker:secure-tasks-api:hardened --quiet --output "cyclonedx-json=$I"; echo
   cp "$root/scripts/sbom_summary.py" .; run python -I sbom_summary.py application.cdx.json "$I"); }
etape7(){ titre "7/7 : la provenance" "Attendu : JAR original accepte, copie modifiee refusee, mauvais commit refuse."
  run bash scripts/demo_provenance.sh; }

[ "${1:-}" = preparer ] && { preparer; exit; }
for n in "${@:-1 2 3 4 5 6 7}"; do for e in $n; do case "$e" in [1-7]) "etape$e"; pause ;; *) sed -n '2,7p' "$root/scripts/demo.sh"; exit 2 ;; esac; done; done
[ $# = 0 ] && printf '\nFin de la demonstration.\n'; exit 0
