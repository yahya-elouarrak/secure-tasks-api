# Politique de sécurité du pipeline

## Règles de blocage

| Gate | Outil | Bloque si |
|---|---|---|
| G1 Tests | JUnit, Maven | un test échoue |
| G2 Secrets | Gitleaks | un secret est détecté dans l'historique de la référence |
| G3 SAST | Semgrep | un résultat de gravité ERROR, HIGH ou CRITICAL, ou une analyse incomplète |
| G4 SCA et image | Trivy, `scripts/gate_trivy.py` | une CVE CRITICAL a un correctif, ou une CVE HIGH ou CRITICAL figure dans `security/exploitable-cves.json` |
| G5 Configuration Docker | Trivy | une mauvaise configuration HIGH ou CRITICAL |
| G6 Provenance | GitHub CLI sur GitHub, Cosign en local | la signature, l'empreinte, le dépôt, le workflow, la référence ou le commit ne correspondent pas |

L'attestation et la livraison dépendent de G1 à G5 (`needs`). Aucun contrôle bloquant n'utilise `continue-on-error`. Les rapports sont publiés même en cas d'échec.

## Pourquoi ces seuils

- Bloquer toute CVE rendrait la livraison impossible sans réduire le risque réel : certaines n'ont pas de correctif ou concernent du code jamais appelé.
- Une CVE HIGH non bloquante reste affichée avec la mention « visible » et doit être analysée dans [risk-matrix.md](risk-matrix.md). Si elle est exploitable, on l'ajoute à `security/exploitable-cves.json` et le gate bloque.
- Un outil qui ne s'exécute pas fait échouer le gate : l'absence de résultat n'est pas une preuve de sécurité.

## Faux positifs et exceptions

1. Le résultat est analysé et la décision est écrite.
2. Une exception précise l'identifiant exact, la justification, le responsable et une date d'expiration de 90 jours au plus.
3. Pour Trivy, elle est inscrite dans `.trivyignore.yaml` avec `expired_at`. Après cette date, la CVE est de nouveau signalée.
4. Elle passe par une pull request, donc elle est tracée.

Exceptions en vigueur : **aucune**.

## Tri de la campagne SAST initiale

| Résultat | Gravité | Verdict | Décision |
|---|---|---|---|
| `dependabot-missing-cooldown` (`.github/dependabot.yml`) | MEDIUM | vrai positif | délai de 7 jours ajouté pour Docker |
| `dynamic-urllib-use-detected` (`scripts/fetch_tools.py`) | WARNING | faux positif | adresses HTTPS issues d'une liste fixe et des API officielles, SHA-256 contrôlé ; le résultat reste visible, sans exception |

## Gestion des secrets

| Besoin | Solution |
|---|---|
| Développement local | variables d'environnement ou fichier `.env` ignoré par Git |
| CI | GitHub Secrets, limités à un environnement protégé |
| Accès au cloud ou à Sigstore | OIDC : identité de courte durée, aucun secret stocké |
| Production | coffre (HashiCorp Vault ou service équivalent) avec rotation |

En cas de fuite d'un vrai secret : **révoquer d'abord**, créer une nouvelle valeur, consulter les journaux d'utilisation, puis nettoyer le code. Nettoyer l'historique ne suffit pas, car des clones, forks et caches peuvent garder la valeur.
