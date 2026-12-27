# secure-tasks-api

[![CI DevSecOps](https://github.com/yahya-elouarrak/secure-tasks-api/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yahya-elouarrak/secure-tasks-api/actions/workflows/ci.yml)

API REST de gestion de tâches, volontairement minimale, qui sert de support au projet de module n° 2 « DevSecOps et sécurisation de la chaîne d'approvisionnement logicielle » (ENSET Mohammedia).

Auteurs : Yahya EL OUARRAK et Oussama ESSADEKI.

## Prérequis

- JDK 21
- Docker, pour l'image et le scan SAST en CI
- Git Bash sous Windows, pour les scripts

Maven n'est pas à installer : `mvnw` télécharge la version 3.10.3 et contrôle son SHA-256.

## Lancer l'application

```bash
./mvnw verify                          # compile, exécute les 13 tests, construit le JAR
java -jar target/secure-tasks-api.jar  # http://localhost:8080
```

Avec Docker (utilisateur non root, système de fichiers en lecture seule) :

```bash
docker compose up --build
```

La base H2 est en mémoire : les données disparaissent à l'arrêt. `DB_URL`, `DB_USERNAME` et `DB_PASSWORD` permettent de la configurer.

## Utiliser l'API

| Méthode | Chemin | Effet |
|---|---|---|
| GET | `/api/tasks?title=&page=0&size=20` | liste, avec recherche facultative |
| GET | `/api/tasks/{id}` | détail |
| POST | `/api/tasks` | création |
| PUT | `/api/tasks/{id}` | modification |
| DELETE | `/api/tasks/{id}` | suppression |

```bash
curl -X POST http://localhost:8080/api/tasks -H 'Content-Type: application/json' \
  -d '{"title":"Rédiger le rapport","description":"17 sections","status":"TODO"}'
curl http://localhost:8080/api/tasks
curl -X PUT http://localhost:8080/api/tasks/1 -H 'Content-Type: application/json' \
  -d '{"title":"Rédiger le rapport","status":"DONE"}'
curl -X DELETE http://localhost:8080/api/tasks/1
```

`status` vaut `TODO`, `IN_PROGRESS` ou `DONE`. `scripts/smoke.sh http://localhost:8080` exécute tout le parcours.

L'API n'a pas d'authentification : elle sert de support au laboratoire et ne doit pas être exposée publiquement.

## Refaire les contrôles de sécurité

Installation des outils : voir [docs/versions.md](docs/versions.md). Ensuite :

```bash
source scripts/env.sh
scripts/scan.sh secrets                          # G2, Gitleaks
scripts/scan.sh sast                             # G3, Semgrep
scripts/scan.sh sca                              # G4, Trivy sur pom.xml et JAR (après ./mvnw package)
scripts/scan.sh config                           # G5, Trivy sur le Dockerfile
docker build -t secure-tasks-api:hardened .
scripts/scan.sh image                            # G4, Trivy sur l'image
scripts/scan.sh sbom                             # SBOM CycloneDX
```

Les rapports vont dans `reports/local/`. Un code de retour non nul signifie que le gate bloque. La CI exécute le même script.
