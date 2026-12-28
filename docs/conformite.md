# Conformité au sujet

Situation au 28/12/2026. **Fait** : exécuté et prouvé. **Fait en local** : exécuté sur notre poste, avec la solution gratuite expliquée ci-dessous.

GitHub refuse de démarrer les jobs du compte pour un problème de facturation (`P3_github_refus.png`). Le projet devait rester gratuit : le vrai fichier `ci.yml` a été exécuté avec `act`, et la provenance a été signée avec Cosign, solution de remplacement prévue au §11.2.

| § | Exigence | Preuve | Statut |
|---|---|---|---|
| 3 | API REST, CRUD, base de données | `src/`, `P1_api_curl.log`, `P1_api.png` | Fait |
| 3 | Au moins 3 tests | 13 tests, `P1_mvn_verify.log`, `P1_tests.png` | Fait |
| 3 | Maven, Dockerfile, installation documentée, dépôt GitHub | `pom.xml`, `Dockerfile`, `README.md` | Fait |
| 4 | Processus, actifs, frontières, surfaces, matrice, priorités | `docs/threat-model.md` | Fait |
| 5.1 | Workflow sur PR et push, compilation, tests, JAR | `.github/workflows/ci.yml`, `CI_main_complet.log` | Fait en local |
| 5.1 | Examen des journaux du pipeline | rapport §3, `CI_*.log` | Fait en local |
| 5.2 | Permissions, actions vérifiées, risques des PR, documentation | `docs/hardening.md` | Fait |
| 5.2 | Protection de branche | `docs/hardening.md`, `P3_ruleset.png` | Fait, sans check obligatoire |
| 6 | Semgrep : campagne, tri, défaut, correction, nouveau scan | `reports/sast/`, S01 | Fait |
| 6 | Semgrep dans le pipeline | job G3, `CI_S01_*.log` | Fait en local |
| 7 | Gitleaks : analyse, secret fictif, correction, gestion des secrets | `reports/secrets/`, S02 | Fait |
| 7 | Gitleaks dans le pipeline | job G2, `CI_S02_*.log` | Fait en local |
| 8.1 | SCA : dépendances, CVE, mise à jour, nouveaux tests | `reports/sca/`, S03 | Fait |
| 8.2 | Matrice CVSS, KEV, EPSS, exposition, usage | `docs/risk-matrix.md` | Fait |
| 9 | SBOM CycloneDX, analyse, directes et transitives, vulnérabilités | `reports/sbom/`, `docs/sbom.md` | Fait |
| 9 | SBOM généré et archivé par le pipeline | job G4 Image, `CI_main_complet.log` | Fait en local |
| 10 | Scan de l'image, durcissement, comparaison | `reports/docker/`, S04 | Fait |
| 11 | Attestation GitHub, ou Cosign avec justification | `docs/provenance.md`, `reports/provenance/after/` | Fait avec Cosign |
| 11 | Copie modifiée refusée | `S06_provenance.log`, `S06_provenance.png` | Fait |
| 11 | Rôle de Sigstore, Cosign et SLSA | `docs/provenance.md` | Fait |
| 12 | Politique, critères, exceptions, faux positifs | `docs/security-policy.md` | Fait |
| 12 | Au moins 2 gates, blocage puis réussite | 5 gates dans le pipeline, G6 par script | Fait en local |
| 12.1 | Au moins 5 scénarios avec 7 rubriques | 6 dans `docs/scenarios.md` | Fait |
| 14.1 | Contenu du dépôt et scripts de reproduction | `scripts/` | Fait |
| 14.2 | Rapports SAST, secrets, SCA, Docker, SBOM, provenance, gates | `reports/`, `evidence/` | Fait |
| 14.3 | Rapport technique en 17 sections | `docs/rapport/` | Fait |
| 14.4 | Soutenance | `docs/soutenance/`, `docs/guide-soutenance.md` | Préparée |
| 15 | Secrets fictifs, isolation, moindre privilège | branches `lab/*`, `docs/hardening.md` | Fait |

**Ce qui n'a pas été fait :** aucune exécution réussie sur les machines de GitHub, aucune attestation signée par GitHub, aucune pull request de laboratoire ouverte sur GitHub.
