---
lang: fr
ref: faq
order: 9
section: users
nav: "Questions fréquentes"
title: "green-sql : vos questions sur la base, les gains, la licence"
description: "L'agent peut-il modifier ma base ? Mes requêtes sont-elles envoyées quelque part ? Le gain est-il garanti ? Les réponses aux questions sur green-sql."
---

Vous vous demandez ce que green-sql peut faire à votre base, où partent vos requêtes ou ce que vaut un gain annoncé ? Voici les réponses aux questions qui reviennent le plus souvent. Si la vôtre n'y est pas, la dernière section indique où la poser.

## L'agent va-t-il modifier ma base ?

Non, le skill lui demande de lire et de proposer, sans rien écrire, et il ne contient lui-même aucune connexion à une base. Mais si votre agent a déjà un accès de son côté, cette consigne ne l'empêche pas techniquement d'agir. Donnez-lui un compte en lecture seule.

## Mes requêtes sont-elles envoyées quelque part ?

green-sql ne collecte rien et ne fait aucun appel réseau, mais votre agent envoie ce que vous lui montrez au fournisseur de son modèle. Ce sont donc les conditions de ce fournisseur qui s'appliquent. Retirez les données personnelles avant de coller une requête ou un plan. La [page confidentialité](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/PRIVACY.md) le précise.

## Pourquoi l'agent n'utilise-t-il pas le skill ?

Le plus souvent, il n'a pas fait le lien avec votre demande : appelez-le par son nom, `/green-sql` dans Claude Code et Vibe, `$green-sql` dans Codex. Si cela ne change rien, regardez où se trouve `SKILL.md`. Il doit être directement dans le dossier `green-sql` ; une copie mal placée le range parfois dans `green-sql/green-sql`.

## Avec quels agents green-sql a-t-il été essayé ?

Pour l'instant, seulement avec Claude Code : les mainteneurs ont mené deux essais complets avec un agent qui lisait les fichiers du skill. Aucun essai n'est encore consigné pour Mistral Vibe, Codex et l'application Claude. La [matrice d'essais](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md), en anglais, donne le détail, et votre retour nous aiderait à la compléter.

## Le gain annoncé est-il garanti ?

Non, sauf s'il porte la mention « mesuré », et encore, seulement dans les conditions de cette mesure. Un gain estimé dépend des hypothèses de l'agent. [Mesurer un gain](mesurer-un-gain.md) explique comment le vérifier chez vous.

## Que faire si la correction change mon résultat ?

N'appliquez pas la correction et cherchez la précondition fausse, souvent une colonne qui accepte `NULL` alors que l'agent la croyait obligatoire. Donnez-lui votre schéma et demandez-lui de reprendre sa vérification. Si c'est la règle qui se trompe, [signalez-la](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose).

## Faut-il créer les index proposés ?

Pas avant de les avoir testés : un index accélère certaines lectures, mais il prend de la place et ralentit les écritures. La prudence vaut aussi dans l'autre sens. Un index qui semble inutilisé sert peut-être une fois par an, à la clôture des comptes ; lisez la règle IDX-3 avant d'en supprimer un.

## Que faire si mon moteur n'est pas dans la liste ?

Vous pouvez tout de même demander un audit, avec les seules règles générales. Vérifiez alors la syntaxe et le comportement dans la documentation de votre moteur. Si vous le connaissez bien, [proposez des règles](ecrire-une-regle.md).

## Puis-je utiliser green-sql en entreprise ?

Oui, la licence CeCILL v2.1 est une licence libre qui autorise l'usage commercial. Elle demande de citer l'auteur. Si vous comptez distribuer une version modifiée, lisez d'abord la [licence](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/LICENSE).

## Où poser une autre question ?

Pour une question ou un retour d'essai, ouvrez une [discussion](https://github.com/Institut-du-Numerique-Responsable/green-sql/discussions). Si une règle est fausse ou s'il en manque une, ouvrez plutôt une [issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose). Une faille de sécurité ne doit pas être décrite en public : la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md) indique comment nous prévenir.
