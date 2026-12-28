---
lang: fr
ref: faq
order: 9
section: users
nav: "Questions fréquentes"
title: "Questions fréquentes sur green-sql"
description: "Accès à la base, confidentialité, moteurs, agents testés, licence CeCILL : les réponses aux questions courantes sur green-sql."
---

Cette page répond aux questions courantes sur green-sql : accès à votre base, confidentialité, agents essayés, gains annoncés, index proposés et usage en entreprise.

## L'agent va-t-il modifier ma base ?

Le skill lui demande de lire et de proposer, sans exécuter d'écriture. Il ne contient aucune connexion à une base. Si votre agent a déjà un accès, donnez-lui un compte en lecture seule : une consigne ne remplace pas un droit.

## Mes requêtes partent-elles quelque part ?

green-sql ne collecte rien et n'appelle aucun réseau. Votre agent, lui, envoie ce que vous lui montrez au fournisseur du modèle. Lisez ses conditions et retirez les données personnelles. Voir la [page confidentialité](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/PRIVACY.md).

## Pourquoi l'agent n'utilise-t-il pas le skill ?

Appelez-le par son nom : `/green-sql` dans Claude Code et Vibe, `$green-sql` dans Codex. Vérifiez aussi que le fichier `SKILL.md` se trouve dans le dossier `green-sql`, et non dans un sous-dossier `green-sql/green-sql`.

## Avec quels agents l'a-t-on essayé ?

Les mainteneurs ont fait deux essais complets, avec un agent Claude Code qui lisait les fichiers du skill. Mistral Vibe, Codex et l'application Claude n'ont pas encore d'essai consigné. La [matrice d'essais](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md) (en anglais) donne le détail. Votre retour compte.

## Le gain annoncé est-il garanti ?

Non. Lisez son statut : mesuré, estimé ou non mesuré. La page [Mesurer un gain](mesurer-un-gain.md) montre comment vérifier.

## Que faire si la correction change mon résultat ?

Une précondition est sans doute fausse, par exemple une colonne qui accepte `NULL`. Donnez votre schéma à l'agent et demandez une nouvelle vérification. Si la règle elle-même se trompe, [signalez-la](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose).

## Faut-il créer les index proposés ?

Testez d'abord. Un index accélère certaines lectures, prend de la place et ralentit les écritures. Avant d'en supprimer un, lisez la règle IDX-3 : un index sans lecture observée peut servir une fois par an.

## Que faire si mon moteur n'est pas dans la liste ?

L'agent peut appliquer les règles générales. Vérifiez la syntaxe et le comportement dans la documentation de votre moteur. Vous pouvez aussi [proposer des règles](ecrire-une-regle.md).

## Puis-je l'utiliser en entreprise ?

Oui. La licence CeCILL v2.1 est une licence libre. Elle autorise l'usage commercial et demande de citer l'auteur. Si vous distribuez une version modifiée, lisez la [licence](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/LICENSE).

## Où poser une autre question ?

- Question ou retour d'essai : [ouvrir une discussion](https://github.com/Institut-du-Numerique-Responsable/green-sql/discussions)
- Règle fausse ou absente : [ouvrir une issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose)
- Faille de sécurité : suivez la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md), sans issue publique
