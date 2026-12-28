---
lang: fr
ref: ci
order: 8
section: users
nav: "Revue de pull requests"
title: "Faire relire le SQL d'une pull request par un agent IA"
description: "Un exemple de workflow GitHub Actions qui commente le SQL modifié dans vos pull requests avec green-sql : mise en place, coût, sécurité et limites."
---

Le dépôt green-sql contient un exemple de workflow GitHub Actions. Quand une pull request touche à du SQL, un agent lit les lignes modifiées et laisse un commentaire de cinq constats au maximum. L'idée est de repérer une requête coûteuse avant qu'elle n'arrive en production, au moment où elle est encore facile à changer.

**Ce workflow n'a pas encore tourné en conditions réelles.** Essayez-le sur une pull request sans enjeu avant de compter dessus, et [racontez-nous](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues) ce que vous observez.

## Le mettre en place

1. Copiez [sql-review.yml](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/examples/github-action/sql-review.yml) dans le dossier `.github/workflows/` de votre dépôt.
2. Ajoutez votre clé d'API dans les secrets du dépôt, sous le nom `ANTHROPIC_API_KEY`.
3. Adaptez le filtre `paths` aux dossiers qui contiennent votre SQL.

Soignez ce filtre : chaque lancement appelle un modèle, facturé sur votre clé. Une revue déclenchée par une pull request sans SQL coûte de l'argent pour rien.

## Ce que l'agent a le droit de faire

N'importe qui peut écrire dans une pull request un texte destiné à tromper l'agent. Le workflow part de ce principe et limite les dégâts possibles. L'agent peut lire les fichiers et le diff, puis écrire sa revue dans un fichier ; il n'a pas le moyen de publier ni de pousser du code. Une étape séparée se charge de poster le commentaire.

Le job lui-même ne demande que deux droits, lire le code et écrire sur les pull requests. Les actions utilisées sont fixées par leur SHA complet, pour qu'une nouvelle version ne puisse pas s'y glisser sans que vous l'ayez choisie. Si vous adaptez le fichier, conservez ces protections.

## Ce qu'il ne verra pas

L'agent ne se connecte à aucune base, donc les gains qu'il annonce sont estimés ou non mesurés. Il ignore aussi combien de fois une requête s'exécute et sur quels volumes. Indiquez-le dans la description de la pull request pour qu'il classe mieux les problèmes.

Par défaut, l'action laisse de côté les pull requests qui viennent d'un fork. Et son commentaire reste un avis : quelqu'un de l'équipe doit décider, après un essai sur une base de test.

La [documentation du workflow](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/ci-review.md), en anglais, détaille ces choix.
