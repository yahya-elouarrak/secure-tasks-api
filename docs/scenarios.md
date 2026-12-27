# Scénarios expérimentaux

Chaque défaut volontaire vit dans une branche `lab/*`, jamais fusionnée dans `main` ni déployée. Les résultats ci-dessous viennent d'exécutions **locales** du 27/12/2026, avec `scripts/scan.sh`, le script que la CI utilise aussi.

> **Exécution dans GitHub Actions : en attente.** Le compte GitHub est bloqué pour un problème de facturation et aucun job ne démarre. Les pull requests de laboratoire et les URL des runs seront ajoutées après le déblocage.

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
4. **Résultat observé.** DS-0002 (HIGH, absence d'utilisateur non root) : G5 bloque. Aucune CVE CRITICAL, donc G4 seul n'aurait pas bloqué.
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
| Mauvaise configuration HIGH ou CRITICAL | 1 | 0 |

Observation : sans `unzip` dans l'image, le wrapper Maven télécharge un `.tar.gz` au lieu du `.zip` attendu. Le contrôle SHA-256 a alors refusé la construction. Nous avons installé `unzip` au lieu de retirer le contrôle.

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
2. **Outil et configuration.** Cosign 3.1.7, signature locale par clé temporaire. L'attestation GitHub est configurée mais pas encore exécutée.
3. **Procédure.** Signature du JAR, copie, modification d'un octet avec `scripts/tamper.sh`, puis vérification des deux fichiers.
4. **Résultat observé.** Original : `Verified OK`. Copie : `invalid signature`, code 1. Les deux SHA-256 diffèrent.
5. **Impact.** Sans vérification, l'utilisateur exécuterait le code de l'attaquant.
6. **Mesure préventive.** Gate G6 : livraison refusée si la provenance n'est pas vérifiée.
7. **Nouveau test.** Le fichier original reste accepté.

Preuve : `S06_cosign_local.log`. Détails : [provenance.md](provenance.md).
