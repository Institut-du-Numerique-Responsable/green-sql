---
lang: fr
ref: architecture
order: 12
section: contributors
nav: "Architecture"
title: "Architecture de green-sql : skill, règles et copies"
description: "Organisation du dépôt, table de routage, copies pour Mistral Vibe et Claude, scripts et contrôles : le fonctionnement interne de green-sql."
---

green-sql est un skill en Markdown : un fichier `SKILL.md` oriente l'agent vers les règles de votre moteur SQL. Le dépôt en génère des copies pour Mistral Vibe et le plugin Claude.

## Le dépôt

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

Le skill contient du Markdown. Il n'embarque ni moteur SQL, ni analyseur, ni connexion à une base.

## Le parcours d'un audit

1. L'agent lit `SKILL.md`, le seul point d'entrée.
2. La table de routage lui indique les fichiers de votre moteur et de votre situation. Il laisse les autres.
3. Il relève le contexte : version, fréquence, volumes, résultat à préserver.
4. Il classe les problèmes par impact.
5. Il écrit un bloc par constat, avec l'identifiant de la règle et le statut de preuve.

C'est un modèle qui juge, pas un programme. Deux audits du même code peuvent différer. Le [contrat d'audit](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/audit-contract.md) (en anglais) fixe ce qui ne doit pas varier.

## Les scripts

| Commande | Effet |
| -------- | ----- |
| `sync-mirrors.sh` | Remplace les deux copies par la source |
| `package-skill.sh` | Construit `dist/green-sql.zip` pour l'application et l'API Claude |
| `validate-structure.sh` | Contrôle la structure, les copies, la parité des langues et ce guide |
| `publish-wiki.py` | Contrôle ce guide et le recopie dans le wiki GitHub |

## Ce que les contrôles ne prouvent pas

`validate-structure.sh` n'exécute ni SQL, ni agent. Il ne dit pas si une règle est juste, ni si un agent l'applique bien. Pour cela, [`docs/validation.md`](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md) (en anglais) propose 19 scénarios à lancer à la main et une matrice à remplir.

## Le site

GitHub Pages construit le dossier `site/` avec Jekyll. Les deux pages d'accueil sont en HTML et passent telles quelles. Les pages de ce guide sont en Markdown et suivent `site/_layouts/guide.html`. Jekyll génère aussi le sitemap.

## Des choix à connaître

- **Un seul `SKILL.md` actif.** Celui de `en/` n'a pas d'en-tête, pour qu'un agent ne trouve pas deux skills du même nom.
- **Des identifiants stables.** Un rapport cite `GEN-1`, et ce nom doit rester valable.
- **Une règle, un endroit.** L'index des règles essentielles renvoie aux règles sans les recopier.
- **Pas de gain promis.** Chaque gain porte son statut de preuve.
