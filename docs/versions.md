# Versions des outils

Versions relevées aux sources officielles le 27/12/2026. Preuves : `evidence/logs/P0_verification_outils.log` et `evidence/logs/P0_versions.log`.

| Outil | Version | Source | Vérification effectuée |
|---|---|---|---|
| Git | 2.53.0.windows.3 | déjà installé sur le poste | aucune (outil préexistant) |
| JDK Temurin (LTS) | 21.0.13.1+2 | API Adoptium | SHA-256 (contrôlé par `scripts/fetch_tools.py`) et signature GPG d’Adoptium |
| Docker Desktop (client) | 29.1.3 | déjà installé sur le poste | aucune (outil préexistant) |
| GitHub CLI | 2.108.0 | github.com/cli/cli | SHA-256 |
| Cosign | 3.1.7 | github.com/sigstore/cosign | SHA-256, puis signature Sigstore |
| Trivy | 0.77.0 | github.com/aquasecurity/trivy | SHA-256 et signature Sigstore (workflow et tag exacts) |
| Syft | 1.58.0 | github.com/anchore/syft | signature Sigstore du fichier de checksums, puis SHA-256 |
| Gitleaks | 8.30.1 | github.com/gitleaks/gitleaks | SHA-256 |
| act | 0.2.99 | github.com/nektos/act | SHA-256 |
| Semgrep | 1.190.0 | pypi.org/project/semgrep | téléchargement par pip depuis PyPI, sans vérification de signature |

## Limites de ces vérifications

- Un checksum publié à côté du binaire détecte un fichier corrompu ou altéré après publication. Il ne protège pas si le compte de l'éditeur est compromis, car l'attaquant peut remplacer les deux.
- Cosign a servi à vérifier sa propre signature. Ce contrôle est circulaire : la confiance initiale repose sur le SHA-256 publié par GitHub.
- La clé GPG d'Adoptium est identifiée par son empreinte `3B04D753C9050D9A5D343F39843C48A565F8F04B`. GPG signale qu'elle n'est pas certifiée par notre propre réseau de confiance, ce qui est normal ici.

## Choix de la version de Trivy

L'avis GHSA-69fq-xp46-6x23 (CVE-2026-33634, critique) décrit la compromission de Trivy en mars 2026 : binaire v0.69.4, images Docker Hub 0.69.5 et 0.69.6, 76 des 77 tags de `trivy-action` et les 7 tags de `setup-trivy`.

L'avis indique v0.69.2 et v0.69.3 comme versions saines. Nous ne les utilisons pas, car des failles ont été corrigées depuis :

| Avis | Gravité | Corrigé en |
|---|---|---|
| CVE-2026-54448 | moyenne | 0.71.0 |
| CVE-2026-55092 | élevée | 0.71.1 |
| CVE-2026-63328 | moyenne | 0.72.0 |

La version 0.77.0 est publiée sous forme de release immuable. Son certificat de signature désigne le workflow `reusable-release.yaml` du dépôt officiel, au tag `v0.77.0`.

Une signature valide prouve l'origine, pas l'innocuité. En mars 2026, la version malveillante est elle-même passée par la chaîne de publication officielle. La signature est donc complétée par la lecture des avis de sécurité et par l'épinglage de la version.

## Installation

```bash
python -I scripts/fetch_tools.py <dossier-de-telechargement>
scripts/verify_tools.sh <dossier-de-telechargement>
source scripts/env.sh
```

Les binaires sont attendus dans `~/.local/devsecops` (modifiable avec la variable `DEVSECOPS_TOOLS`).
