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
| `S04_docker_config_avant.log`, `S04_docker_config_apres.log` | 9, 13, 15 | DS-0002 détectée puis corrigée |
| `S04_docker_image_avant.log`, `S04_docker_contenu_avant.log` | 9, 13 | CVE, root et fichiers embarqués dans l'image faible |
| `P7_api_conteneur_durci.log`, `P7_conteneur_utilisateur.log` | 9, 14 | l'image durcie fonctionne en non root |
| `P7_tailles_images.log` | 9, 15 | taille des deux images |
| `S05_tests_avant.log`, `S05_tests_apres.log` | 12, 13 | un test en échec bloque la construction |
| `S06_cosign_local.log` | 11, 13 | original accepté, copie modifiée refusée |

Rapports bruts : `reports/<domaine>/before` (défaut), `after` (corrigé) et `initial` (première campagne sur `main`).

**Manquent encore**, car GitHub Actions n'a pu exécuter aucun job : journaux des runs, gates bloqués dans des PR, attestation GitHub et captures d'écran associées.
