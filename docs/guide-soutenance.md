# Guide de soutenance

L'évaluation est individuelle : chacun doit savoir présenter toutes les parties et refaire chaque démonstration.

## Déroulé proposé (§14.4) : 10 minutes

| Diapositives | Qui | Contenu | Durée |
|---|---|---|---|
| 1 à 5 | Yahya | contexte, application, gates, pipeline | 3 min 10 |
| 6 à 9 | Oussama | menaces, injection SQL, secret, dépendance | 2 min 25 |
| 10 à 12 | Yahya | image Docker, bilan des scénarios, SBOM | 1 min 55 |
| 13 à 15 | Oussama | provenance, limites, conclusion | 1 min 45 |

Total lu : environ 9 min 15, soit 10 minutes avec les pauses. Les démonstrations viennent après : vidéo de 3 minutes, ou `scripts/demo.sh` en direct.

Support : `docs/soutenance/Soutenance_DevSecOps.pptx`. Les notes de chaque diapositive donnent le texte à dire, qui parle et le temps écoulé. Répéter les démonstrations avant le jour J et garder les journaux de `evidence/logs/` en secours si le réseau manque.

## Démonstrations

### Version guidée

```bash
scripts/demo.sh preparer   # la veille, Docker démarré : construit les JAR du laboratoire et vérifie les images
scripts/demo.sh            # le jour J : 7 étapes, Entrée pour passer à la suivante
scripts/demo.sh 2 7        # version courte, sans Docker : scan bloqué, puis provenance
```

| Étape | Ce que l'on montre | Résultat attendu | Durée mesurée |
|---|---|---|---|
| 1 | Application et validation | RESULTAT : OK | 45 s |
| 2 | Semgrep sur le code vulnérable | G3 BLOQUE, code 1 | 25 s |
| 3 | Injection SQL réelle | toutes les tâches renvoyées | 20 s |
| 4 | Code corrigé | G3 OK, injection sans effet | 50 s |
| 5 | Vrai `ci.yml` avec act (Docker) | G5 BLOQUE, code 1 | 80 s |
| 6 | SBOM (Docker) | 5 directes, 83 transitives | 30 s |
| 7 | Provenance | 1 accepté, 2 refusés | 15 s |

Le script travaille dans un clone jetable : le dépôt ne change pas de branche. Les étapes 2, 4 et 5 demandent Internet (règles Semgrep, installation de Trivy). L'étape 7 demande `livraison/secure-tasks-api.jar`, présent seulement sur le poste de construction.

### Commandes séparées

Préparation : `source scripts/env.sh`, puis `./mvnw package`.

```bash
# Scan, gate et correction
git switch --detach origin/lab/sast~1 && scripts/scan.sh sast; echo "code=$?"   # G3 BLOQUE, code=1
git switch --detach origin/lab/sast   && scripts/scan.sh sast; echo "code=$?"   # G3 OK, code=0
git switch main

# Secret toujours présent dans l'historique
git switch --detach origin/lab/secrets && scripts/scan.sh secrets               # G2 BLOQUE
git switch main

# SBOM (image à construire avant : docker build -t secure-tasks-api:hardened .)
scripts/scan.sh sbom

# Gate dans le vrai workflow, avec act (Docker démarré ; relancer sans ~1 : succès)
scripts/local-ci/run.sh demo origin/lab/docker~1 docker-config                  # G5 BLOQUE

# Provenance : JAR construit par le pipeline, conservé dans livraison/ (hors Git)
scripts/demo_provenance.sh      # original accepté, copie modifiée et mauvais commit refusés
```

## 30 questions probables

**Général**

1. **Qu'est-ce que DevSecOps ?** Intégrer des contrôles de sécurité automatiques dans tout le cycle de développement, au lieu d'un audit à la fin.
2. **Qu'est-ce que la chaîne d'approvisionnement logicielle ?** Tout ce qui sert à produire le logiciel : code, dépendances, outils, pipeline, images et artefacts.
3. **Que couvre OWASP A03:2025 ?** Les défaillances de cette chaîne, par exemple une dépendance ou un outil de build compromis.
4. **Pourquoi une application aussi simple ?** Le sujet évalue la sécurité du processus. L'application sert de support.
5. **Quelle est la limite principale de l'API ?** Elle n'a pas d'authentification. Elle ne doit pas être exposée publiquement.

**Menaces et pipeline**

6. **Que signifie STRIDE ?** Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege.
7. **Qu'est-ce qu'une frontière de confiance ?** Un point où des données passent d'une zone à une autre moins ou plus fiable, comme une PR qui arrive sur le runner.
8. **Pourquoi épingler une action par SHA ?** Un tag peut être déplacé vers un autre code. Un SHA complet désigne un commit précis.
9. **Que s'est-il passé avec Trivy en mars 2026 ?** Des identifiants volés ont permis de publier une version malveillante et de déplacer 76 tags de `trivy-action`.
10. **Pourquoi utiliser Trivy malgré cela ?** La version choisie est postérieure, corrige trois failles publiées ensuite, et sa signature a été vérifiée.
11. **Pourquoi éviter `pull_request_target` ?** Il s'exécute dans le contexte de la branche cible, avec accès aux secrets. Exécuter du code de PR dans ce contexte est dangereux.
12. **Que fait `permissions: contents: read` ?** Il limite le jeton de CI à la lecture du dépôt. Un jeton volé ne peut pas modifier le code.
13. **À quoi sert `persist-credentials: false` ?** Le jeton n'est pas écrit dans `.git/config`, où une étape suivante pourrait le lire.

**Analyses**

14. **Différence entre SAST et SCA ?** SAST analyse notre code. SCA analyse les bibliothèques des autres.
15. **Comment fonctionne l'injection de S01 ?** L'apostrophe ferme le texte et `OR '1'='1` rend la condition toujours vraie. Toutes les lignes sont renvoyées.
16. **Pourquoi un paramètre lié corrige-t-il le problème ?** La valeur est transmise séparément de la requête. Elle n'est jamais interprétée comme du SQL.
17. **Un exemple de faux positif ?** `dynamic-urllib-use-detected` : les adresses viennent d'une liste fixe et le SHA-256 est contrôlé.
18. **Supprimer un secret du code suffit-il ?** Non. Il reste dans l'historique. Il faut le révoquer et le remplacer.
19. **Pourquoi scanner seulement la référence courante ?** Sinon, le secret fictif de `lab/secrets` ferait échouer `main`.
20. **Différence entre CVSS, EPSS et KEV ?** CVSS mesure la gravité, EPSS estime la probabilité d'exploitation, KEV liste les failles réellement exploitées.
21. **L'application était-elle exploitable par Log4Shell ?** Non : log4j-core était présent mais inutilisé. Nous avons corrigé car le risque est avéré et la correction ne coûte rien.
22. **Qu'est-ce qu'une dépendance transitive ?** Une dépendance d'une de nos dépendances. Nous en avons 83, contre 5 directes.

**Conteneur, SBOM et provenance**

23. **Pourquoi une construction multi-étapes ?** Le JDK, Maven et les sources restent dans la première étape. L'image finale ne contient que le JRE et le JAR.
24. **Pourquoi un utilisateur non root ?** Si l'application est compromise, l'attaquant a moins de droits dans le conteneur.
25. **Pourquoi un digest et pas seulement un tag ?** Un tag peut changer de contenu. Un digest identifie un contenu exact.
26. **Quel est l'inconvénient de `apk upgrade` ?** L'image dépend de la date de construction, donc elle est moins reproductible. En échange, elle reçoit les correctifs.
27. **Différence entre SBOM et attestation ?** Le SBOM dit ce que contient le logiciel. L'attestation dit qui l'a construit et à partir de quel code.
28. **Un hash suffit-il ?** Non. Il prouve qu'un fichier est identique à une référence, mais pas l'origine de cette référence. La signature lie le hash à une identité.
29. **Une attestation valide signifie-t-elle que le logiciel est sûr ?** Non. Un logiciel vulnérable peut avoir une provenance parfaite.
30. **Quel niveau SLSA ?** Build L1 : la provenance existe, mais nous l'avons déclarée et signée nous-mêmes. L2 demande une plateforme de construction hébergée qui signe la provenance.

**Questions sur l'exécution locale**

31. **Pourquoi le pipeline n'a-t-il pas tourné sur GitHub ?** GitHub refuse de démarrer les jobs du compte pour un problème de facturation. Le projet devait rester gratuit, donc nous avons lancé le même `ci.yml` avec `act`.
32. **Pourquoi Cosign et pas l'attestation GitHub ?** L'attestation a besoin de l'identité OIDC d'un job GitHub Actions. Le sujet accepte Cosign quand elle n'est pas accessible.
