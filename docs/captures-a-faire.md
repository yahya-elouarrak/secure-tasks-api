# Captures à faire

À enregistrer dans `evidence/screenshots/`. Masquer jetons, e-mails et informations personnelles. Base des URL : `https://github.com/yahya-elouarrak/secure-tasks-api`.

## Possibles maintenant

| Fichier | Commande | Doit être visible |
|---|---|---|
| `P1_tests.png` | `./mvnw verify` | 13 tests, BUILD SUCCESS |
| `P1_api.png` | `scripts/smoke.sh` avec l'API démarrée | codes HTTP et RESULTAT : OK |
| `S01_sast_avant.png`, `S01_sast_apres.png` | `scripts/scan.sh sast` sur chaque commit de `lab/sast` | G3 BLOQUE, puis OK |
| `S02_secrets_avant.png`, `S02_secrets_apres.png` | `scripts/scan.sh secrets` sur `lab/secrets`, puis `lab/secrets-corrige` | REDACTED et G2 BLOQUE, puis OK |
| `S03_sca_avant.png`, `S03_sca_apres.png` | `scripts/scan.sh sca` sur chaque commit de `lab/sca` | CVE-2021-44228, puis aucune CVE |
| `S04_image_avant.png`, `S04_image_apres.png` | `scripts/scan.sh image <image>` | nombre de CVE par gravité |
| `P8_sbom.png` | `scripts/scan.sh sbom` | 88 composants, directes et transitives |

## Après le déblocage du compte GitHub

| Fichier | URL | Doit être visible |
|---|---|---|
| `P3_pipeline_vert.png` | `/actions`, run de `main` | tous les jobs verts |
| `P3_permissions.png` | journal d'un job, « Set up job » | permissions du jeton |
| `P3_ruleset.png` | `/settings/rules` | PR et checks obligatoires |
| `S01_gate.png` à `S05_gate.png` | PR de chaque branche `lab/*` | gate rouge et fusion bloquée |
| `P9_attestation.png` | `/attestations` | attestation du JAR |
| `S06_provenance_ok.png`, `S06_provenance_refusee.png` | job G6, normal puis avec `simulate_tampering` | G6 OK, puis BLOQUE |
