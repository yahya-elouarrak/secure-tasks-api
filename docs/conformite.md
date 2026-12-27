# Conformité au sujet

Situation au 27/12/2026. **Fait** : exécuté et prouvé. **Partiel** : prêt ou exécuté en local, mais sans exécution dans GitHub Actions. **Non fait** : reste à produire.

Cause unique des éléments partiels de la CI : GitHub refuse de démarrer les jobs tant que le compte est bloqué pour un problème de facturation.

| § | Exigence | Preuve | Statut |
|---|---|---|---|
| 3 | API REST, CRUD, base de données | `src/`, `P1_api_curl.log` | Fait |
| 3 | Au moins 3 tests | 13 tests, `P1_mvn_verify.log` | Fait |
| 3 | Maven, Dockerfile, installation documentée, dépôt GitHub | `pom.xml`, `Dockerfile`, `README.md` | Fait |
| 4 | Processus, actifs, frontières, surfaces, matrice, priorités | `docs/threat-model.md` | Fait |
| 5.1 | Workflow sur PR et push, compilation, tests, JAR | `.github/workflows/ci.yml` | Partiel |
| 5.1 | Examen des journaux du pipeline | seul le refus de démarrage a été observé | Non fait |
| 5.2 | Permissions, actions vérifiées, risques des PR, documentation | `docs/hardening.md` | Fait |
| 5.2 | Protection de branche | règle définie, à activer après un premier run réussi | Non fait |
| 6 | Semgrep : campagne, tri, défaut, correction, nouveau scan | `reports/sast/`, S01 | Fait |
| 6 | Semgrep dans GitHub Actions | job G3 | Partiel |
| 7 | Gitleaks : analyse, secret fictif, correction, gestion des secrets | `reports/secrets/`, S02 | Fait |
| 7 | Gitleaks dans le pipeline | job G2 | Partiel |
| 8.1 | SCA : dépendances, CVE, mise à jour, nouveaux tests | `reports/sca/`, S03 | Fait |
| 8.2 | Matrice CVSS, KEV, EPSS, exposition, usage | `docs/risk-matrix.md` | Fait |
| 9 | SBOM CycloneDX, analyse, directes et transitives, vulnérabilités | `reports/sbom/`, `docs/sbom.md` | Fait |
| 9 | SBOM généré et archivé par la CI | job G4 Image | Partiel |
| 10 | Scan de l'image, durcissement, comparaison | `reports/docker/`, S04 | Fait |
| 11 | Attestation GitHub et vérification avec GitHub CLI | jobs `attest` et G6 | Non fait |
| 11 | Copie modifiée refusée | S06, avec Cosign en local | Partiel |
| 11 | Rôle de Sigstore, Cosign et SLSA | `docs/provenance.md` | Fait |
| 12 | Politique, critères, exceptions, faux positifs | `docs/security-policy.md` | Fait |
| 12 | Au moins 2 gates, blocage puis réussite | G1 à G5 en local par code de retour | Partiel |
| 12.1 | Au moins 5 scénarios avec 7 rubriques | 6 dans `docs/scenarios.md` | Fait |
| 14.1 | Contenu du dépôt et scripts de reproduction | `scripts/` | Fait |
| 14.2 | Rapports SAST, secrets, SCA, Docker, SBOM | `reports/` | Fait |
| 14.2 | Provenance et résultats des gates | preuves locales seulement | Partiel |
| 14.3 | Rapport technique en 17 sections | `docs/rapport/` | Partiel : à compléter avec les runs |
| 14.4 | Soutenance | `docs/guide-soutenance.md` | Préparée |
| 15 | Secrets fictifs, isolation, moindre privilège | branches `lab/*`, `docs/hardening.md` | Fait |
