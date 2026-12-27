# SBOM

Format : CycloneDX JSON. Les fichiers sont dans `reports/sbom/after/` et la CI est configurée pour les archiver.

| SBOM | Outil | Contenu |
|---|---|---|
| `sbom-application.cdx.json` | plugin CycloneDX Maven | 88 composants Maven, avec graphe : 5 dépendances directes, 83 transitives |
| `sbom-image.cdx.json` | Syft 1.58.0 | 1377 entrées : 81 bibliothèques Maven, 73 paquets Alpine, 1221 fichiers, 1 système et 1 composant générique |

Dépendances directes : `spring-boot-starter-webmvc`, `spring-boot-starter-data-jpa`, `spring-boot-starter-validation`, `spring-boot-starter-actuator` et `h2`.

Les deux SBOM se complètent. Celui de Maven connaît le graphe, donc la différence entre dépendance directe et transitive. Celui de l'image décrit ce qui est réellement livré, système compris, mais notre script n'y trouve pas de graphe partant de la racine.

Trivy analyse aussi le SBOM de l'image (`trivy-sbom.json`). Cela permet de rechercher de nouvelles CVE plus tard, sans reconstruire l'image.

## Trois documents à ne pas confondre

| | SBOM | Rapport de vulnérabilités | Attestation de provenance |
|---|---|---|---|
| Question | Que contient le logiciel ? | Quelles failles sont connues aujourd'hui ? | Qui l'a construit, où et à partir de quel code ? |
| Durée de validité | stable pour une version donnée | change chaque jour avec les bases de CVE | stable pour une version donnée |
| Signature | non, par défaut | non | oui, par Sigstore |
| Ne dit pas | si un composant est vulnérable | d'où vient le logiciel | si le logiciel est sans faille |
