# Modélisation des menaces de la chaîne logicielle

Méthode : STRIDE, appliquée aux 8 composants demandés au §4 du sujet. L'analyse porte sur la chaîne de développement et de livraison, pas seulement sur l'API.

## 1. Processus de développement et de livraison

```mermaid
flowchart LR
  subgraph Z1[Zone 1 : poste de développement]
    D[Développeur]
  end
  subgraph Z2[Zone 2 : GitHub]
    R[Dépôt Git] --> PR[Pull request]
  end
  subgraph Z3[Zone 3 : runner éphémère]
    CI[Gates G1 à G5] --> B[JAR et image]
    B --> A[Attestation]
    A --> V[Gate G6]
  end
  subgraph Z4[Zone 4 : tiers]
    M[Maven Central]
    H[Docker Hub]
    O[Outils et actions]
    S[Sigstore]
  end
  D -->|git push| R
  PR --> CI
  M --> B
  H --> B
  O --> CI
  A <--> S
  V --> L[Livraison]
```

## 2. Actifs sensibles

| Actif | Besoin principal |
|---|---|
| Code source et historique Git | intégrité |
| Workflow, scripts et règles de sécurité | intégrité |
| Jeton `GITHUB_TOKEN` et identité OIDC | confidentialité |
| Secrets applicatifs (`DB_PASSWORD`) | confidentialité |
| Dépendances, images de base, outils | intégrité |
| JAR livré, SBOM et attestation | intégrité, authenticité |

## 3. Frontières de confiance

1. **Poste vers GitHub** : tout code poussé est non vérifié tant que les gates n'ont pas réussi.
2. **Pull request vers runner** : le code d'une PR est non fiable. Il s'exécute sans secret et avec un jeton en lecture seule.
3. **Tiers vers runner** : Maven Central, Docker Hub et les actions sont extérieurs à notre contrôle.
4. **Construction vers livraison** : le JAR n'est livré qu'après vérification de sa provenance.

## 4. Surfaces d'attaque

Comptes GitHub, pull requests, fichiers de workflow, actions tierces, dépendances Maven directes et transitives, images de base, binaires d'outils, artefacts de CI téléchargeables, points d'accès HTTP de l'API.

## 5. Matrice des menaces

Probabilité (P) et impact (I) vont de 1 à 3. Risque = P × I, avant contrôle : 6 à 9 élevé, 3 à 4 moyen, 1 à 2 faible.

| ID | Composant | Menace | STRIDE | P | I | Risque | Contrôle | Testé par | Risque résiduel |
|---|---|---|---|---|---|---|---|---|---|
| T1 | Dépôt Git | Modification non autorisée du code | Tampering | 2 | 3 | 6 | PR obligatoire, checks requis, pas de force push | ruleset | Compte du propriétaire compromis |
| T2 | Dépôt Git | Auteur d'un commit contesté ou usurpé | Repudiation, Spoofing | 2 | 2 | 4 | Historique GitHub des PR et des runs | revue | Commits non signés |
| T3 | Code source | Injection SQL | Tampering, Information disclosure | 2 | 3 | 6 | Requêtes dérivées, gate G3 | S01 | Défaut inconnu des règles Semgrep |
| T4 | Code source | Entrée non validée ou erreur trop bavarde | Information disclosure | 2 | 2 | 4 | Bean Validation, ProblemDetail, règle dédiée | S01, tests | Logique métier non couverte |
| T5 | Dépendances | Bibliothèque vulnérable | Elevation of privilege | 3 | 3 | 9 | Gate G4, Dependabot | S03 | CVE pas encore publiée |
| T6 | Dépendances | Version malveillante publiée par un éditeur compromis | Tampering | 2 | 3 | 6 | Versions fixes, délai Dependabot de 7 jours, SBOM | analyse | Compromission découverte après 7 jours |
| T7 | Pipeline CI/CD | Action tierce détournée (cas Trivy, §6) | Tampering, Information disclosure | 2 | 3 | 6 | Actions officielles GitHub seulement, SHA complet | revue du workflow | SHA d'origine déjà malveillant |
| T8 | Pipeline CI/CD | PR malveillante qui modifie le workflow | Elevation of privilege | 2 | 3 | 6 | Pas de `pull_request_target`, jeton en lecture seule | revue du workflow | Relecture humaine nécessaire |
| T9 | Secrets et identifiants | Secret écrit dans le code ou l'historique | Information disclosure | 3 | 3 | 9 | Gate G2 sur l'historique | S02 | Format de secret inconnu des règles |
| T10 | Secrets et identifiants | Vol du jeton de CI | Spoofing | 2 | 3 | 6 | `contents: read`, `persist-credentials: false`, OIDC de courte durée | revue du workflow | Jeton utilisable pendant le job |
| T11 | Environnement de construction | Outil de build remplacé | Tampering | 2 | 3 | 6 | SHA-256 de Maven et des outils, runner éphémère | S04 | Runner GitHub supposé fiable |
| T12 | Environnement de construction | Job bloqué ou consommation excessive | Denial of service | 2 | 1 | 2 | `timeout-minutes`, `concurrency` | configuration | Indisponibilité de GitHub ou du compte |
| T13 | Image Docker | Paquets système vulnérables | Elevation of privilege | 3 | 2 | 6 | JRE Alpine, `apk upgrade`, gate G4 | S04 | Nouvelles CVE après construction |
| T14 | Image Docker | Exécution en root, fichiers sensibles embarqués | Elevation of privilege, Information disclosure | 2 | 3 | 6 | UID 10001, `.dockerignore` par liste blanche, gate G5 | S04 | Faille du noyau de l'hôte |
| T15 | Artefact final | Substitution ou modification du JAR | Tampering, Spoofing | 2 | 3 | 6 | Attestation et gate G6 | S06 | Utilisateur qui ne vérifie pas |
| T16 | Artefact final | Origine impossible à prouver | Repudiation | 2 | 2 | 4 | Attestation liée au commit et au workflow | S06 | Dépendance à Sigstore et GitHub |

## 6. Cas réel : compromission de Trivy (mars 2026)

L'avis GHSA-69fq-xp46-6x23 (CVE-2026-33634, critique) illustre T6, T7 et T10 :

- le 19 mars 2026, des identifiants volés ont servi à publier Trivy v0.69.4, à déplacer 76 des 77 tags de `trivy-action` et à remplacer les 7 tags de `setup-trivy` par du code voleur de secrets ;
- le 22 mars, des images Docker Hub 0.69.5 et 0.69.6 malveillantes ont été publiées ;
- la cause indiquée est une rotation incomplète des identifiants après un premier incident.

Conséquences dans ce projet : aucune action `aquasecurity/*`, un binaire en version fixe contrôlé par SHA-256, des actions épinglées par SHA et un jeton de CI sans droit d'écriture. Un tag déplacé n'aurait eu aucun effet sur notre pipeline.

## 7. Lien avec OWASP A03:2025, Software Supply Chain Failures

| Attente de A03:2025 | Réponse du projet |
|---|---|
| Connaître ses composants, y compris transitifs | SBOM CycloneDX (88 composants applicatifs) |
| Surveiller les vulnérabilités | Trivy dans la CI, Dependabot |
| Utiliser des sources fiables et vérifiées | checksums, signatures, digests, SHA |
| Durcir la CI/CD | moindre privilège, gates, protection de `main` |
| Garantir l'intégrité des artefacts | attestation et gate G6 |

## 8. Contrôles prioritaires

1. Détection des secrets (T9) et des dépendances vulnérables (T5) : risque 9.
2. Protection de `main` et du pipeline (T1, T7, T8, T10).
3. Vérification de provenance avant livraison (T15).
4. Durcissement de l'image (T13, T14).
5. Analyse statique (T3, T4).
