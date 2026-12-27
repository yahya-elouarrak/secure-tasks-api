# Intégrité et provenance

> **État au 27/12/2026 : configuré, pas encore exécuté.** GitHub Actions refuse de démarrer les jobs (« your account is locked due to a billing issue »). Aucune attestation GitHub n'existe pour l'instant. Seule la démonstration locale avec Cosign a été exécutée.

## Mécanisme configuré

1. G1 construit le JAR, puis `attest` attend la réussite de G1 à G5.
2. `actions/attest` signe la provenance avec un certificat Sigstore de courte durée, obtenu grâce à l'identité OIDC du workflow. Aucune clé privée n'est stockée.
3. G6 vérifie le JAR avec `gh attestation verify` en imposant le dépôt, le workflow signataire, la référence Git et un runner hébergé par GitHub.
4. Si la vérification échoue, le paquet `livraison` n'est pas publié.

L'attestation n'est créée que sur `main` ou un tag `v*`, jamais sur une pull request.

```bash
scripts/verify_provenance.sh secure-tasks-api.jar yahya-elouarrak/secure-tasks-api
```

## Démonstration locale avec Cosign (exécutée)

Le JAR construit localement a été signé avec une clé temporaire, supprimée ensuite. Preuve : `evidence/logs/S06_cosign_local.log`.

| Fichier | SHA-256 | Vérification |
|---|---|---|
| original | `1a4648470260413bc8eec9d6476d32151f647600a3d348012877d8edbb3164f4` | `Verified OK`, code 0 |
| copie, 1 octet modifié | `9d4015c7d502bceac14f87898128ce2c8636ddfa83a6fbe21d4b5035e7648168` | `invalid signature`, code 1 |

Limite : cette signature par clé prouve l'intégrité. Elle ne prouve ni le dépôt, ni le commit, ni le workflow, et n'est pas inscrite dans un journal public. Elle ne remplace donc pas l'attestation.

## Rôle de chaque élément

- **Sigstore** : infrastructure de signature. Fulcio délivre des certificats courts liés à une identité, Rekor tient un journal public.
- **Cosign** : outil de Sigstore pour signer et vérifier fichiers et images. Il a servi à vérifier Trivy et Syft en phase 0.
- **SLSA** : référentiel de niveaux pour la chaîne de construction.

## Niveau SLSA visé

| Niveau Build | Exigence résumée | Situation |
|---|---|---|
| L1 | la provenance existe | atteint quand la CI aura produit l'attestation |
| L2 | provenance signée par une plateforme hébergée | visé avec GitHub et Sigstore |
| L3 | construction isolée et signature hors de portée du build | non revendiqué : le build n'est pas dans un workflow réutilisable isolé |

Une attestation valide ne prouve pas l'absence de vulnérabilité. Elle prouve l'origine de l'artefact.
