# Index des preuves

Chaque journal de `evidence/logs/` commence par la commande, la date UTC, le commit et le code de retour. Le nom de session et le nom du poste sont masqués. Section : numéro dans le rapport (§14.3 du sujet).

| Fichier | Section | Ce que la preuve démontre |
|---|---|---|
| `P0_verification_outils.log` | 5 | checksums et signatures des outils valides |
| `P0_versions.log` | 5 | versions réellement utilisées |
| `P1_mvn_verify.log` | 2 | compilation, 13 tests réussis, JAR construit |
| `P1_demarrage.log` | 2 | l'application démarre |
| `P1_api_curl.log` | 2 | CRUD, validation, 404 et injection sans effet |
| `S01_sast_avant.log`, `S01_sast_apres.log` | 6, 13, 15 | défaut SAST détecté puis corrigé |
| `S01_sast_exploitation_locale.log`, `S01_sast_exploitation_apres.log` | 6, 13 | l'injection fonctionne avant, plus après |
| `S02_secrets_avant.log`, `S02_secrets_apres.log` | 7, 13, 15 | secret détecté, branche propre acceptée |
| `S02_secrets_historique.log` | 7, 13 | le secret supprimé reste dans l'historique |
| `S03_sca_avant.log`, `S03_sca_apres.log` | 8, 13, 15 | 8 CVE avant, 0 après |
| `S03_arbre_dependances_avant.log`, `S03_arbre_dependances_apres.log` | 8 | version de log4j-core réellement résolue |
| `S03_tests_apres.log` | 8, 14 | pas de régression après la mise à jour |
| `S04_docker_config_avant.log`, `S04_docker_config_apres.log` | 9, 13, 15 | mauvaise configuration DS-0002 détectée sur la première version, puis corrigée |
| `S04_docker_image_avant.log`, `S04_docker_contenu_avant.log` | 9, 13 | CVE, root et fichiers embarqués dans l'image faible |
| `P7_api_conteneur_durci.log`, `P7_conteneur_utilisateur.log` | 9, 14 | l'image durcie fonctionne en non root |
| `P7_tailles_images.log` | 9, 15 | taille des deux images |
| `S05_tests_avant.log`, `S05_tests_apres.log` | 12, 13 | un test en échec bloque la construction |
| `S06_cosign_local.log` | 11, 13 | premier essai : original accepté, copie modifiée refusée |
| `S06_provenance.log` | 11, 13 | JAR du pipeline accepté, copie modifiée et mauvais commit refusés |
| `CI_main_complet.log` | 3, 12, 13 | pipeline complet réussi sur `main`, exécuté en local avec `act` |
| `P3_protection_main.log` | 3 | un push direct sur `main` est refusé par GitHub |
| `CI_S01_*.log` à `CI_S05_*.log` | 12, 13 | job du workflow bloqué avec le défaut, réussi après correction |

Rapports bruts : `reports/<domaine>/before` (défaut), `after` (corrigé) et `initial` (première campagne sur `main`).

## Captures d'écran

Les captures de terminal montrent une commande réellement exécutée, avec la date, le commit et le code de retour. Dossier : `evidence/screenshots/`.

| Fichier | Section | Contenu |
|---|---|---|
| `P1_tests.png`, `P1_api.png` | 2 | 13 tests réussis, appels à l'API |
| `P2_menaces.png` | 4 | matrice des menaces dans le dépôt GitHub |
| `P3_github_refus.png` | 3, 11 | message de GitHub qui refuse de démarrer les jobs |
| `P3_pipeline_vert.png` | 3 | lecture du journal du pipeline complet sur `main` |
| `P3_ruleset.png` | 3 | protection de `main` |
| `S01_sast_avant.png`, `S01_sast_apres.png` | 6 | Semgrep bloque, puis accepte |
| `S01_exploitation_avant.png`, `S01_exploitation_apres.png` | 6 | injection réussie, puis sans effet |
| `S02_secrets_avant.png`, `S02_secrets_historique.png`, `S02_secrets_apres.png` | 7 | secret détecté, encore dans l'historique, puis branche propre |
| `S03_sca_avant.png`, `S03_sca_apres.png` | 8 | CVE de log4j-core, puis aucune |
| `S04_docker_config_avant.png`, `S04_docker_config_apres.png` | 9 | Dockerfile faible bloqué, puis durci |
| `S04_image_avant.png`, `S04_image_apres.png` | 9 | CVE des deux images |
| `S05_tests_avant.png`, `S05_tests_apres.png` | 13 | 2 échecs, puis 13 réussites |
| `S06_provenance.png` | 11 | vérifications de provenance |
| `S0X_gates.png` | 13 | verdicts relevés dans les journaux `CI_S0*.log` |
| `P8_sbom.png` | 10 | contenu des SBOM |
