# Passation au membre 2

## Lire dans cet ordre

1. `README.md`, puis lancer l'application.
2. `docs/rapport/` : rapport en 17 sections.
3. `docs/scenarios.md` et `evidence/INDEX.md`.
4. `docs/guide-soutenance.md` : démonstrations et 30 questions.

## Chiffres clés et sources

| Mesure | Avant | Après | Source |
|---|---|---|---|
| Résultats SAST bloquants | 4 | 0 | `S01_sast_avant.log`, `S01_sast_apres.log` |
| Secrets détectés | 1 | 0 (branche propre) | `S02_*.log` |
| CVE Java avec log4j-core 2.14.1 | 8 | 0 | `S03_sca_*.log` |
| CVE de l'image, Dockerfile faible puis durci | 348 | 0 | `reports/docker/before`, `after` |
| CVE de l'image de base, sans puis avec `apk upgrade` | 70 | 0 | `reports/docker/initial`, `after` |
| Taille de l'image | 1,16 Go | 411 Mo | `P7_tailles_images.log` |

## Reste à faire

- Débloquer la facturation du compte GitHub, puis relancer la CI.
- Ouvrir les PR de laboratoire, activer la protection de `main`, produire l'attestation.
- Compléter le rapport avec les runs, puis faire les captures de `docs/captures-a-faire.md`.
- S'entraîner : chacun doit réussir seul chaque démonstration.

## Limites et risques résiduels

Pas d'authentification sur l'API, commits non signés, une seule personne active sur le dépôt, `apk upgrade` moins reproductible, règles officielles Semgrep téléchargées à chaque scan et donc non figées, zéro CVE valable seulement à la date du scan.
