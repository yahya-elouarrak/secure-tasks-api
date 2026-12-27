# Matrice de priorisation des CVE

Sources : rapports Trivy du 27/12/2026, catalogue CISA KEV version 2026.12.23, EPSS (FIRST) du 27/12/2026. Le CVSS indiqué est le score v3 ou v4 le plus élevé présent dans le rapport Trivy.

## Trois questions différentes

- **Présent** : le composant vulnérable est dans le livrable.
- **Exposé** : une donnée contrôlée par un attaquant peut l'atteindre.
- **Exploitable** : les conditions propres à la faille sont réunies.

## Dépendance de laboratoire (branche `lab/sca`)

| CVE | Composant | CVSS | KEV | EPSS | Utilisation réelle | Exposition | Conditions d'exploitation | Corrigé en | Impact | Décision | Priorité |
|---|---|---|---|---|---|---|---|---|---|---|---|
| CVE-2021-44228 | log4j-core 2.14.1 | 10 | oui, 10/12/2021 | 99,999 % | aucune : l'application journalise avec Logback | présent, non exposé | log4j-core doit journaliser une donnée de l'attaquant, avec accès réseau sortant | 2.15.0 | exécution de code à distance | corriger | P1 |
| CVE-2021-45046 | log4j-core 2.14.1 | 9.1 | oui, 01/05/2023 | 99,978 % | aucune | présent, non exposé | motif de journalisation utilisant le contexte de thread | 2.16.0 | exécution de code, déni de service | corriger | P1 |
| CVE-2021-45105 | log4j-core 2.14.1 | 8.6 | non | 99,999 % | aucune | présent, non exposé | même contexte, recherche récursive | 2.17.0 | déni de service | corriger | P2 |

Cinq CVE MEDIUM touchent aussi log4j-core 2.14.1 : CVE-2021-44832, CVE-2025-68161, CVE-2026-34477, CVE-2026-34479 et CVE-2026-34480. Leur EPSS n'a pas été relevé. La même mise à jour les corrige toutes.

**Interprétation.** L'application n'est pas directement exploitable par Log4Shell, car log4j-core n'y sert à rien. La correction reste prioritaire : l'exploitation est avérée, le coût est nul, et un simple changement de configuration pourrait activer le composant.

**Correction.** La version fixe 2.14.1 est retirée, et Spring Boot impose 2.26.1. Résultat : 8 CVE avant, 0 après, 13 tests sur 13 réussis. En production, il faudrait supprimer cette dépendance inutile.

## Image de base Alpine (avant `apk upgrade`)

70 résultats, dont 20 HIGH. Ces 20 lignes correspondent à 10 CVE distinctes, car une même CVE touche plusieurs paquets.

| CVE | Composant | CVSS | KEV | EPSS | Utilisation par l'API | Décision | Priorité |
|---|---|---|---|---|---|---|---|
| CVE-2026-119586 | sqlite-libs | 8.5 | non | 1,58 % | aucune, base H2 | mettre à jour | P3 |
| CVE-2026-119374 | sqlite-libs | 8.5 | non | 0,34 % | aucune | mettre à jour | P3 |
| CVE-2026-119373 | sqlite-libs | 8.5 | non | 0,32 % | aucune | mettre à jour | P3 |
| CVE-2026-119379 | sqlite-libs | 8.5 | non | 0,27 % | aucune | mettre à jour | P3 |
| CVE-2026-109908 | libfontenc | 7.8 | non | 0,19 % | aucune, pas de polices | mettre à jour | P3 |
| CVE-2026-140044 | busybox | 7.5 | non | 0,73 % | serveur HTTP de busybox non lancé | mettre à jour | P3 |
| CVE-2026-124709 | openssl | 7.5 | non | 0,52 % | Java utilise sa propre pile TLS | mettre à jour | P3 |
| CVE-2026-107494 | openssl | 7.5 | non | 0,50 % | idem, QUIC non utilisé | mettre à jour | P3 |
| CVE-2026-124747 | busybox | 7.5 | non | 0,36 % | `wget` sert au healthcheck, en HTTP local et pas en FTP | mettre à jour | P3 |
| CVE-2026-38754 | busybox | 7.5 | non | 0,24 % | aucun script fourni par un utilisateur | mettre à jour | P3 |

Toutes sont présentes, mais aucune n'est exposée par l'API. Elles sont corrigées par `apk upgrade` : 0 résultat après reconstruction.

## Ce que montre la comparaison

Le CVSS seul rapprocherait sqlite (8.5) de CVE-2021-45105 (8.6). KEV et EPSS les séparent nettement : moins de 2 % de probabilité d'exploitation d'un côté, plus de 99 % de l'autre.
