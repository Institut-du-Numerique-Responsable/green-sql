---
lang: fr
ref: architecture
order: 12
section: contributors
nav: "Architecture"
title: "Comment green-sql est construit : skill, règles et copies"
description: "Comment un skill en Markdown guide un agent IA vers les bonnes règles SQL, comment le dépôt est organisé et ce que ses contrôles ne vérifient pas."
---

green-sql ne contient presque pas de code. C'est un ensemble de fichiers Markdown que l'agent lit pendant l'audit, avec un point d'entrée, `SKILL.md`, qui l'oriente vers les règles de votre moteur. Le dépôt n'embarque ni moteur SQL, ni analyseur, ni connexion à une base : le raisonnement revient au modèle.

## Comment se déroule un audit

L'agent commence par `SKILL.md`. Une table de routage lui indique quels fichiers ouvrir selon le moteur et la situation, ce qui lui évite de charger des règles Oracle pour une base PostgreSQL. Il relève ensuite le contexte : la version, la fréquence, les volumes et le résultat à préserver.

À partir de là, il classe les problèmes par impact et rédige un bloc pour chacun, avec l'identifiant de la règle et le statut de preuve du gain.

Comme c'est un modèle qui juge, deux audits du même code peuvent différer. Le [contrat d'audit](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/audit-contract.md), en anglais, fixe ce qui ne doit pas varier d'une fois à l'autre.

## Ce que contient le dépôt

| Dossier | Contenu |
| ------- | ------- |
| `skills/green-sql/` | La source : `SKILL.md` et les règles en français |
| `skills/green-sql/en/` | La traduction anglaise |
| `.vibe/skills/green-sql/` | Copie générée pour Mistral Vibe |
| `plugins/green-sql/` | Plugin Claude, avec une copie générée du skill |
| `site/` | Le site, dont ce guide |
| `docs/` | Contrat d'audit, mesure, validation, sources |
| `examples/github-action/` | Le workflow de revue |
| `scripts/` | Copie, archive, contrôles, wiki |

Les règles s'écrivent dans `skills/green-sql/`. Les copies pour Vibe et pour le plugin Claude sont générées à partir de là, avec ces scripts :

| Commande | Effet |
| -------- | ----- |
| `sync-mirrors.sh` | Remplace les deux copies par la source |
| `package-skill.sh` | Construit `dist/green-sql.zip` pour l'application et l'API Claude |
| `validate-structure.sh` | Contrôle la structure, les copies, la parité des langues et ce guide |
| `publish-wiki.py` | Contrôle ce guide et le recopie dans le wiki GitHub |

## Ce que les contrôles ne prouvent pas

`validate-structure.sh` regarde les fichiers. Il ne lance ni SQL ni agent, et ne peut donc pas dire si une règle est juste ou si un agent l'applique bien. Pour s'en assurer, [`docs/validation.md`](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md), en anglais, décrit 19 scénarios à jouer à la main et une matrice où consigner les résultats.

## Pourquoi ces choix

Il n'y a qu'un `SKILL.md` actif. Celui du dossier `en/` n'a volontairement pas d'en-tête, sans quoi un agent trouverait deux skills du même nom.

Les identifiants ne changent jamais, parce que des rapports les citent : `GEN-1` doit encore désigner la même règle dans deux ans. Pour la même raison de cohérence, une règle n'est écrite qu'à un endroit, et l'index des règles essentielles y renvoie sans la recopier.

Enfin, aucune règle ne promet de gain. Elle dit ce qu'on en sait, et ce qu'il faudrait mesurer.

## Le site

GitHub Pages construit le dossier `site/` avec Jekyll. Les deux pages d'accueil sont en HTML et publiées telles quelles. Celles de ce guide sont en Markdown, mises en page par `site/_layouts/guide.html`, et Jekyll produit aussi le sitemap.
