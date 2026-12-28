# Durcissement du pipeline

Fichier de référence : [.github/workflows/ci.yml](../.github/workflows/ci.yml).

| Mesure | Risque couvert | Preuve |
|---|---|---|
| `permissions: contents: read` pour tout le workflow | jeton volé utilisé pour écrire | en-tête de `ci.yml` |
| Droits supplémentaires limités à un job : `id-token` et `attestations: write` (attest), `attestations: read` (delivery), `contents: write` (release, sur tag seulement) | droits excessifs | blocs `permissions` des jobs |
| Actions officielles GitHub seulement, épinglées par SHA complet | tag déplacé vers du code malveillant | lignes `uses:` |
| Outils installés en version fixe avec SHA-256 | binaire remplacé | `scripts/ci_install.sh` |
| Image Semgrep et images de base épinglées par digest | image remplacée | `scripts/scan.sh`, `Dockerfile` |
| `persist-credentials: false` | jeton lisible dans `.git/config` | étapes `checkout` |
| `pull_request` et jamais `pull_request_target` | code de PR exécuté avec des droits élevés | bloc `on:` |
| Aucune donnée de PR dans un bloc `run:` | injection de commande par un titre ou un nom de branche | `github.head_ref` n'est utilisé que dans un `if:` |
| Aucun secret de dépôt utilisé | fuite vers une PR de fork | absence de `secrets.` dans le workflow |
| `timeout-minutes` et `concurrency` | job bloqué, consommation excessive | chaque job |
| Runners hébergés et éphémères | contamination entre exécutions | `runs-on` |
| JAR des branches `lab/*` jamais publié | téléchargement d'une version vulnérable | étape « Publier le JAR » |
| Pas de cache partagé entre exécutions | empoisonnement de cache | absence de `actions/cache` |
| `mvnw` avec `distributionSha256Sum` | Maven remplacé | `.mvn/wrapper/maven-wrapper.properties` |

## Vérification des actions

Le SHA de chaque action a été lu avec `git ls-remote` sur son dépôt officiel, à partir du tag de la dernière version stable au 27/12/2026. Le commentaire en fin de ligne indique cette version, et Dependabot met à jour les deux.

## Événements et niveau de confiance

| Événement | Confiance | Droits |
|---|---|---|
| `pull_request` | faible | lecture seule, ni attestation ni livraison |
| `push` sur `main` | élevée : code passé par les gates | attestation et livraison |
| `push` d'un tag `v*` | élevée | attestation, livraison et release |
| `workflow_dispatch` | réservé aux personnes ayant un droit d'écriture | comme la référence choisie |

## Dependabot

Un délai de 7 jours laisse le temps de repérer une version compromise. Dès le premier passage, Dependabot a proposé de passer l'image de Java 21 à Java 24. Nous avons refusé : Java 24 n'est plus maintenu depuis septembre 2025, alors que Java 21 est une version LTS. Les changements de version majeure de cette image sont donc ignorés. Une mise à jour automatique doit toujours être relue.

## Limite de l'approbation obligatoire

GitHub interdit d'approuver sa propre PR. Avec un seul compte actif sur le dépôt, exiger une approbation bloquerait toute fusion. Dans une équipe réelle, il faudrait au moins une approbation par une autre personne et la revue des CODEOWNERS.

## Protection de `main`

Règle GitHub « Protection de main », active depuis le 28/12/2026 :

| Protection | État |
|---|---|
| Pull request obligatoire avant fusion | active, sans approbation requise |
| Conversations résolues avant fusion | active |
| Force push | interdit |
| Suppression de la branche | interdite |
| Réussite des gates G1 à G5 obligatoire | **non activée** |

La dernière protection est la plus importante, mais aucun job ne démarre sur GitHub : l'exiger rendrait toute fusion impossible. Elle devra être ajoutée dès que le compte pourra lancer des jobs. En attendant, les gates sont vérifiés en local avant la fusion avec `scripts/local-ci/run.sh`.

Preuves : `P3_ruleset.png`, et `P3_protection_main.log`, où un push direct sur `main` est refusé.
