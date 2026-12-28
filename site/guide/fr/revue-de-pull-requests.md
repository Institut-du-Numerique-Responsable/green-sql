---
lang: fr
ref: ci
order: 8
section: users
nav: "Revue de pull requests"
title: "Faire relire le SQL d'une pull request par un agent"
description: "Un workflow GitHub Actions d'exemple qui relit le SQL modifié avec green-sql et poste un commentaire : installation, coût, sécurité et limites."
---

Le dépôt fournit un workflow GitHub d'exemple. À chaque pull request qui touche du SQL, un agent lit le diff et poste un commentaire de cinq constats au plus.

**Ce workflow n'a pas encore tourné en CI.** Essayez-le sur une pull request de test avant de compter dessus, et [dites-nous](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues) ce que vous observez.

## Installer

1. Copiez [sql-review.yml](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/examples/github-action/sql-review.yml) dans `.github/workflows/` de votre dépôt.
2. Ajoutez le secret `ANTHROPIC_API_KEY` dans les réglages du dépôt.
3. Adaptez le filtre `paths` aux dossiers qui contiennent votre SQL.

## Coût

Chaque lancement appelle un modèle, que votre clé d'API vous facture. Resserrez d'abord le filtre `paths` : une revue lancée sur une pull request sans SQL dépense pour rien.

## Sécurité

Le texte d'une pull request peut chercher à tromper l'agent. Le workflow limite ce qu'il peut faire :

- L'agent lit les fichiers et le diff, puis écrit un fichier. Il ne peut ni publier ni pousser.
- Une étape séparée publie ce fichier en commentaire.
- Le job demande la lecture du code et l'écriture sur les pull requests, rien d'autre.
- Un SHA complet fixe la version de chaque action.

Gardez ces limites si vous adaptez le fichier.

## Limites

- L'agent ne se connecte à aucune base. Ses gains sont estimés ou non mesurés.
- Il ne connaît ni la fréquence ni les volumes. Écrivez-les dans la description de la pull request.
- L'action ignore par défaut les pull requests venues d'un fork.
- Le commentaire donne un avis. Une personne décide et vérifie sur une base de test.

La [documentation du workflow](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/ci-review.md) (en anglais) donne le détail.
