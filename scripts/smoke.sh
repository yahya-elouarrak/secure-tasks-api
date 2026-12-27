#!/usr/bin/env bash
# Verifie une API deja demarree avec de vrais appels curl. Usage : scripts/smoke.sh [url]
B="${1:-http://127.0.0.1:8080}"; rc=0
for _ in $(seq 60); do curl -sf "$B/actuator/health" >/dev/null && break; sleep 1; done
t(){ # <code attendu> <description> <arguments curl...>
  want=$1; echo "--- $2"; shift 2; out=$(curl -s -w '\n%{http_code}' "$@"); code=${out##*$'\n'}
  echo "${out%$'\n'*}"; echo "HTTP $code (attendu $want)"; [ "$code" = "$want" ] || { echo ECHEC; rc=1; }; }
J='Content-Type: application/json'
t 200 "etat de sante" "$B/actuator/health"
t 201 "POST creation" -X POST "$B/api/tasks" -H "$J" -d '{"title":"Rediger le rapport","description":"17 sections","status":"TODO"}'
t 200 "GET liste" "$B/api/tasks"
t 200 "GET detail" "$B/api/tasks/1"
t 200 "PUT modification" -X PUT "$B/api/tasks/1" -H "$J" -d '{"title":"Rediger le rapport","description":"termine","status":"DONE"}'
t 400 "POST titre vide" -X POST "$B/api/tasks" -H "$J" -d '{"title":"","status":"TODO"}'
t 200 "GET recherche avec injection SQL (resultat attendu : liste vide)" -G "$B/api/tasks" --data-urlencode "title=' OR '1'='1"
t 204 "DELETE suppression" -X DELETE "$B/api/tasks/1"
t 404 "GET apres suppression" "$B/api/tasks/1"
echo "RESULTAT : $([ $rc = 0 ] && echo OK || echo ECHEC)"; exit $rc
