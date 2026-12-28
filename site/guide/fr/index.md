---
lang: fr
ref: home
order: 1
section: users
nav: "Accueil"
title: "Auditer son SQL avec un agent IA : le guide de green-sql"
description: "Apprenez à faire relire vos requêtes et vos schémas par un agent IA avec green-sql, à vérifier ses corrections et à mesurer ce qu'elles économisent."
---

green-sql est un skill, c'est-à-dire un ensemble d'instructions que vous donnez à un agent IA comme Claude, Mistral Vibe ou Codex. L'agent s'en sert pour relire vos requêtes, votre PL/SQL, vos schémas ou le SQL de vos programmes COBOL, et pour repérer le travail que la base fait inutilement.

Une base de données exécute ce qu'on lui demande, même quand la demande est maladroite. Une page qui lance une requête par ligne affichée fonctionne très bien en développement, avec trente lignes ; en production, elle peut occuper le serveur toute la journée. L'agent cherche ce genre de situation, commence par ce qui pèse le plus et propose une réécriture qui renvoie le même résultat. Il s'en tient à des propositions : c'est vous qui décidez de les appliquer.

## Trouver la bonne page

Pour essayer, il suffit d'[installer le skill](bien-demarrer.md) et de lui confier un fichier. La qualité de la réponse dépend beaucoup de ce que vous dites de votre contexte, et [Demander un audit](demander-un-audit.md) donne des demandes que vous pouvez adapter.

Une fois le rapport sous les yeux, [Lire un rapport](lire-un-rapport.md) vous aide à juger ce qui mérite d'être corrigé. Avant de mettre une correction en production, voyez [comment mesurer un gain](mesurer-un-gain.md) sur votre propre base.

Si vous voulez d'abord vous faire une idée, les [exemples SQL](exemples-sql.md) montrent six requêtes avant et après correction, et [Moteurs et règles](moteurs-et-regles.md) indique ce qui est couvert pour Oracle, PostgreSQL, SQL Server et les autres. Les équipes qui travaillent sur GitHub peuvent aussi essayer la [revue automatique des pull requests](revue-de-pull-requests.md). Pour le reste, regardez les [questions fréquentes](questions-frequentes.md).

## Améliorer le projet

Les règles ont besoin d'être confrontées à de vraies bases. Si l'une d'elles s'est trompée chez vous, ou si elle a fait ses preuves, [dites-le-nous](contribuer.md). Vous pouvez aussi [écrire une règle](ecrire-une-regle.md), et la page [Architecture](architecture.md) présente l'organisation du dépôt.

## Les documents de référence

Le [README](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/README.md) présente le projet en détail. Deux documents en anglais complètent ce guide : le [contrat d'audit](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/audit-contract.md), qui fixe ce qu'un audit a le droit de faire, et la [liste des sources](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/sources.md), avec leur date de consultation. Les [versions publiées](https://github.com/Institut-du-Numerique-Responsable/green-sql/releases) sont sur GitHub.
