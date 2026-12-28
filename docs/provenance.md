# Intégrité et provenance

## Justification technique de la solution utilisée

Le sujet (§11.2) demande GitHub Artifact Attestations, ou une démonstration équivalente avec Cosign si la fonctionnalité n'est pas accessible.

Elle n'est pas accessible ici. GitHub refuse de démarrer tous les jobs du compte avec le message « The job was not started because your account is locked due to a billing issue ». Or l'attestation ne peut être créée que dans un job GitHub Actions, car elle a besoin de son identité OIDC. Le projet devait rester gratuit : nous avons donc exécuté le workflow sur notre poste avec `act`, puis signé la provenance avec Cosign.

| | GitHub Artifact Attestations | Solution exécutée |
|---|---|---|
| État | configurée dans `ci.yml`, jamais exécutée | exécutée et vérifiée |
| Identité du signataire | workflow GitHub, par OIDC | clé temporaire de l'équipe |
| Journal public | oui, Rekor | non |
| Dépôt, commit et workflow signés | certifiés par GitHub | déclarés par nous, puis signés |
| Copie modifiée refusée | oui | oui, démontré |

**Limite à connaître :** avec notre clé, l'origine est déclarée par la personne qui signe. Avec GitHub, elle est certifiée par la plateforme. Notre solution prouve donc l'intégrité et le lien avec un commit annoncé, mais avec une confiance plus faible.

## Démonstration

`scripts/provenance_local.sh` crée une déclaration SLSA v1 (dépôt, commit, workflow, constructeur), la signe avec Cosign, puis joue le rôle du gate G6. Le JAR est celui que le pipeline a construit. La clé privée a été supprimée après la signature ; la clé publique et l'attestation sont dans `reports/provenance/after/`.

| Vérification | SHA-256 du fichier | Résultat |
|---|---|---|
| JAR construit par le pipeline | `f809a55b66824a752df26766ed32c17d0ba885c32d88ed63dae989158378cb1c` | G6 OK, code 0 |
| Copie avec un octet modifié | `f3525c59bbd5b9bf4e3b9abd64b1b9ae76f294b9c4b1ffc84bfce62669dd5698` | G6 BLOQUE, code 1 |
| JAR original, mais autre commit attendu | `f809a55b66824a752df26766ed32c17d0ba885c32d88ed63dae989158378cb1c` | G6 BLOQUE, code 1 |

Commit signé : `4b69494d1a6602ce0bcc3b0c290fffc27569be2b`.

Preuves : `evidence/logs/S06_provenance.log`, `evidence/screenshots/S06_provenance.png`.

## Refaire la vérification

```bash
scripts/demo_provenance.sh <jar>      # les trois cas ci-dessus
scripts/provenance_local.sh verify <jar> reports/provenance/after/provenance.bundle.json \
  reports/provenance/after/cosign.pub <commit>
```

## Mécanisme GitHub, prêt à l'emploi

`ci.yml` contient aussi la version GitHub : `actions/attest`, puis `gh attestation verify` avec contrôle du dépôt, du workflow signataire, de la référence et du type de runner. Elle fonctionnera dès que le compte pourra lancer des jobs. Les runners standards sont gratuits pour un dépôt public.

## Rôle de chaque élément

- **Sigstore** : infrastructure de signature. Fulcio délivre des certificats courts liés à une identité, Rekor tient un journal public.
- **Cosign** : outil de Sigstore pour signer et vérifier fichiers et images. Il a aussi servi à vérifier Trivy et Syft.
- **SLSA** : référentiel de niveaux pour la chaîne de construction. Notre déclaration utilise son format `provenance/v1`.

## Niveau SLSA

| Niveau Build | Exigence résumée | Situation |
|---|---|---|
| L1 | la provenance existe | atteint |
| L2 | construction sur une plateforme hébergée, provenance signée par elle | non atteint : construction sur notre poste |
| L3 | construction isolée et clés hors de portée du build | non atteint |

Une attestation valide ne prouve pas l'absence de vulnérabilité. Elle fournit des éléments vérifiables sur l'origine.
