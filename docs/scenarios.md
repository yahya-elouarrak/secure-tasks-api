# Scénarios expérimentaux

Chaque défaut volontaire vit dans une branche `lab/*`, jamais fusionnée dans `main` ni déployée. Les résultats viennent d'exécutions des 27 et 28/12/2026, d'abord avec `scripts/scan.sh`, puis dans le pipeline.

> **Exécution dans le pipeline.** GitHub refuse de démarrer les jobs du compte (problème de facturation). Le vrai fichier `ci.yml` a donc été exécuté sur notre poste avec `act`, par `scripts/local-ci/run.sh`, qui fusionne la branche testée dans `main` comme le ferait une pull request. Aucune pull request de laboratoire n'a été ouverte sur GitHub.

| Scénario | Job du workflow | Avec le défaut | Après correction | Journaux |
|---|---|---|---|---|
| S01 Injection SQL | G3 SAST | bloqué : 4 résultats ERROR | réussi | `CI_S01_sast_avant.log`, `CI_S01_sast_apres.log` |
| S02 Secret dans le code | G2 Secrets | bloqué : 1 secret | réussi | `CI_S02_secrets_avant.log`, `CI_S02_secrets_apres.log` |
| S03 Dépendance vulnérable | G4 SCA | bloqué : 2 CVE CRITICAL | réussi | `CI_S03_sca_avant.log`, `CI_S03_sca_apres.log` |
| S04 Dockerfile faible | G5 Dockerfile | bloqué : 2 défauts HIGH | réussi | `CI_S04_docker_avant.log`, `CI_S04_docker_apres.log` |
| S05 Test en échec | G1 Tests | bloqué : 2 tests en échec | réussi | `CI_S05_tests_avant.log`, `CI_S05_tests_apres.log` |

Le job `G2` reste bloqué sur `lab/secrets` après le retrait du secret, à cause de l'historique (`CI_S02_secrets_historique.log`).

| Scénario | Gate | Branche | Commit du défaut | Commit de correction | Avant | Après |
|---|---|---|---|---|---|---|
| S01 Injection SQL | G3 | `lab/sast` | 7167fbd | 24f514b | bloqué | OK |
| S02 Secret dans le code | G2 | `lab/secrets`, puis `lab/secrets-corrige` | e9f8d86 | a3294b2 | bloqué | OK |
| S03 Dépendance vulnérable | G4 | `lab/sca` | dfc6b4c | 35d085e | bloqué | OK |
| S04 Dockerfile faible | G5 | `lab/docker` | 8d1e0d3, 1e5537d | ffde5b6 | bloqué | OK |
| S05 Test en échec | G1 | `lab/tests` | d7c92d1 | 0600445 | bloqué | OK |
| S06 Artefact modifié | G6 | aucune | sans objet | sans objet | refusé | original accepté |

## S01 : injection SQL (SAST)

1. **Risque.** Une requête SQL construite par concaténation laisse l'utilisateur modifier la requête.
2. **Outil et configuration.** Semgrep 1.190.0, règles officielles `p/java`, `p/owasp-top-ten`, `p/security-audit`, et nos règles `.semgrep/spring-security.yml`.
3. **Procédure.** Ajout de `LabSearchController` avec une concaténation et un corps sans `@Valid`, puis `scripts/scan.sh sast`. L'application a aussi été lancée sur 127.0.0.1 pour tester l'attaque.
4. **Résultat observé.** 4 résultats ERROR, dont 2 de nos règles personnalisées. G3 bloque (code 1).
5. **Impact.** Avec `title=' OR '1'='1`, l'API renvoie toutes les tâches, dont « Tache confidentielle ». Le même texte envoyé à `/api/tasks` renvoie une liste vide.
6. **Correction.** Paramètre lié `:title` avec `setParameter`, et `@Valid`.
7. **Nouveau test.** 0 résultat bloquant. L'injection renvoie une liste vide et le titre vide est refusé (HTTP 400).

L'attaque se rejoue avec `scripts/exploit.sh` sur l'application de la branche.

Preuves : `S01_sast_avant.log`, `S01_sast_exploitation_locale.log`, `S01_sast_apres.log`, `S01_sast_exploitation_apres.log`, `reports/sast/`.

## S02 : secret dans le code

1. **Risque.** Toute personne qui lit le dépôt peut utiliser le secret.
2. **Outil et configuration.** Gitleaks 8.30.1, règles par défaut et règle `lab-secret`, valeurs masquées par `--redact`.
3. **Procédure.** Valeur fictive aléatoire ajoutée dans `application.properties`, puis `scripts/scan.sh secrets`.
4. **Résultat observé.** 1 secret détecté à la ligne 20. G2 bloque.
5. **Impact.** Avec une vraie clé : accès au service associé jusqu'à la révocation.
6. **Correction.** La valeur est lue dans la variable `LAB_EXTERNAL_API_KEY`.
7. **Nouveau test.** Sur `lab/secrets`, après suppression dans le commit 5710dc0, **le secret est toujours détecté dans l'historique** (commit e9f8d86). La branche propre `lab/secrets-corrige`, créée depuis `main`, passe le gate.

Leçon : supprimer un secret du dernier commit ne suffit pas. Il faut le révoquer et le remplacer.

Preuves : `S02_secrets_avant.log`, `S02_secrets_historique.log`, `S02_secrets_apres.log`, `reports/secrets/`.

## S03 : dépendance vulnérable

1. **Risque.** Une bibliothèque connue comme vulnérable entre dans le livrable.
2. **Outil et configuration.** Trivy 0.77.0 sur `pom.xml` et sur le JAR construit, décision par `scripts/gate_trivy.py`.
3. **Procédure.** Ajout de `log4j-core` 2.14.1, puis `scripts/scan.sh sca`.
4. **Résultat observé.** 8 CVE : 2 CRITICAL, 1 HIGH, 5 MEDIUM. G4 bloque à cause de CVE-2021-44228 et CVE-2021-45046.
5. **Impact.** Exécution de code à distance si le composant journalise une donnée de l'attaquant. Ici, il est présent mais non utilisé : voir [risk-matrix.md](risk-matrix.md).
6. **Correction.** Version gérée par Spring Boot (2.26.1).
7. **Nouveau test.** 0 CVE et 13 tests sur 13 réussis.

Preuves : `S03_*.log`, `reports/sca/`.

## S04 : Dockerfile faible

1. **Risque.** Un conteneur root et trop fourni aide un attaquant qui a déjà un premier accès.
2. **Outil et configuration.** Trivy 0.77.0, `config` pour le Dockerfile et `image` pour le contenu.
3. **Procédure.** `Dockerfile.initial` : JDK complet, tag non figé, contexte entier copié, aucun `USER`.
4. **Résultat observé.** Deux règles HIGH : DS-0002 (absence d'utilisateur non root) et DS-0029 (`apt-get` sans `--no-install-recommends`). G5 bloque. Aucune CVE CRITICAL, donc G4 seul n'aurait pas bloqué.
5. **Impact.** Processus en `uid=0`, dossiers `.git`, `reports` et `evidence` embarqués, compilateur et `apt-get` disponibles.
6. **Correction.** Retour au Dockerfile durci.
7. **Nouveau test.** G5 OK et API fonctionnelle.

| Mesure | Image initiale | Image durcie |
|---|---|---|
| Taille (`docker images`) | 1,16 Go | 411 Mo |
| Utilisateur | root (0) | app (10001) |
| CVE CRITICAL | 0 | 0 |
| CVE HIGH | 22 | 0 |
| CVE MEDIUM | 314 | 0 |
| CVE LOW | 12 | 0 |
| Mauvaises configurations HIGH ou CRITICAL | 2 (DS-0002, DS-0029) | 0 |

Observation : sans `unzip` dans l'image, le wrapper Maven télécharge un `.tar.gz` au lieu du `.zip` attendu. Le contrôle SHA-256 a alors refusé la construction. Nous avons installé `unzip` au lieu de retirer le contrôle.

**Défaut réel trouvé par le gate.** Lors de la première exécution dans le pipeline, G5 a aussi bloqué la branche corrigée : le Dockerfile de notre runner local (`scripts/local-ci/Dockerfile.runner`) s'exécutait en root. Nous l'avons corrigé avec un compte non root (commits 01a7a16 et 4b69494) au lieu d'ajouter une exception, puis relancé le contrôle.

Preuves : `S04_*.log`, `P7_*.log`, `reports/docker/`.

## S05 : test en échec

1. **Risque.** Une régression fonctionnelle est livrée.
2. **Outil et configuration.** JUnit, avec `./mvnw verify`.
3. **Procédure.** Le POST renvoie 200 au lieu de 201.
4. **Résultat observé.** 2 tests en échec sur 13, `BUILD FAILURE`.
5. **Impact.** Un client qui attend le code 201 et l'en-tête `Location` ne fonctionne plus.
6. **Correction.** Retour à la réponse 201.
7. **Nouveau test.** 13 tests sur 13 réussis.

Preuves : `S05_tests_avant.log`, `S05_tests_apres.log`.

## S06 : artefact modifié

1. **Risque.** Le JAR est remplacé entre la construction et l'installation.
2. **Outil et configuration.** Cosign 3.1.7 avec `scripts/provenance_local.sh`, déclaration SLSA v1 signée par une clé temporaire. L'attestation GitHub est configurée mais n'est pas accessible.
3. **Procédure.** Signature du JAR construit par le pipeline, copie, modification d'un octet avec `scripts/tamper.sh`, puis vérification des deux fichiers et d'un commit inattendu.
4. **Résultat observé.** Original : G6 OK, code 0. Copie modifiée : empreinte différente de celle qui est signée, code 1. Bon fichier mais mauvais commit attendu : refusé, code 1.
5. **Impact.** Sans vérification, l'utilisateur exécuterait le code de l'attaquant.
6. **Mesure préventive.** Gate G6 : livraison refusée si la provenance n'est pas vérifiée.
7. **Nouveau test.** Le fichier original reste accepté.

Preuves : `S06_provenance.log`, `S06_cosign_local.log`, `reports/provenance/after/`. Détails : [provenance.md](provenance.md).
