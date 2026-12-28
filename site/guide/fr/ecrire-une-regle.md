---
lang: fr
ref: rule
order: 11
section: contributors
nav: "Écrire une règle"
title: "Écrire une règle d'optimisation SQL pour green-sql"
description: "Une bonne règle SQL économise une ressource sans changer le résultat, et cite sa source. Le format, les cas à tester et les contrôles avant la PR."
---

Une règle green-sql explique un problème SQL, la façon de le corriger et les conditions à respecter pour garder le même résultat. L'agent l'appliquera à des bases que ni vous ni nous ne verrons, ce qui oblige à être précis. Chaque règle existe en français et en anglais, sous le même identifiant.

## 1. Vérifier que la règle a sa place

Posez-vous quatre questions avant d'écrire.

- Quelle ressource la règle économise-t-elle ? Il faut pouvoir la mesurer, qu'il s'agisse de CPU, de lectures, d'écritures, de mémoire, de réseau ou de stockage.
- Le résultat reste-t-il le même ? Si cela dépend d'une condition, la règle doit la donner.
- Quelle source le confirme ? Nous demandons une page que l'on peut consulter, avec son URL.
- Que sait-on du gain ? Il est mesuré, estimé avec des hypothèses ou non mesuré, et la règle doit le dire.

Cherchez aussi si une règle proche existe déjà. Mieux vaut la compléter que d'en écrire une seconde, car le projet s'interdit de dire la même chose à deux endroits.

## 2. Choisir le fichier

Les règles sont rangées par moteur dans `skills/green-sql/`, comme le montre le [tableau des moteurs](moteurs-et-regles.md). Réservez `02-requetes/` à ce qui est vrai partout.

Donnez à la règle le numéro qui suit le dernier de la série. Si vous voyez un trou dans la numérotation, laissez-le : ce numéro appartenait à une règle fusionnée, et d'anciens rapports peuvent encore le citer.

## 3. Écrire la règle

Le plus simple est de partir d'une règle existante. Voici OPEN-2, telle qu'elle figure dans le dépôt :

````markdown
### OPEN-2 — Index partiels et couvrants (PostgreSQL)
**Problème** : un index classique couvre toute la table, y compris les lignes jamais filtrées.
**Règle** : créer un index **partiel** (`CREATE INDEX ... WHERE <prédicat fréquent>`) ou couvrant (`INCLUDE (...)`, PostgreSQL ≥ 11) quand le prédicat est stable. Vérifier que la requête correspond bien au prédicat partiel.
**Exemple** :
```sql
-- ✅ CREATE INDEX idx_orders_pending ON orders (created_at) WHERE status = 'pending';
--    sert : SELECT ... FROM orders WHERE status = 'pending' ORDER BY created_at;
```
**GAIN** : index plus petit = moins de stockage, écritures et lectures d'index. **Estimé avec hypothèses**.
**Source** : PostgreSQL, index partiels et INCLUDE — https://www.postgresql.org/docs/current/indexes-partial.html
````

Écrivez ensuite la version anglaise dans `skills/green-sql/en/`, avec le même identifiant.

## 4. Vérifier que la réécriture rend le même résultat

Exécutez les deux requêtes sur le moteur visé, en insistant sur les cas où elles risquent de diverger :

- une colonne qui contient `NULL` ;
- des doublons ;
- une table vide ;
- une date en limite de période, comme le 31 décembre à 23 h 59.

SQLite est pratique pour montrer l'effet d'un `NULL` ou d'un doublon. Il ne vous dira rien d'un plan Oracle ni du comportement de PL/SQL.

## 5. Mettre à jour le reste

Une nouvelle règle touche plusieurs fichiers, et c'est là qu'on en oublie :

- ajoutez la source à `docs/sources.md`, avec son URL et la date à laquelle vous l'avez consultée ;
- si l'impact est fort, ajoutez la règle à `01-essentiel/regles-essentielles.md` ;
- si vous avez créé un fichier, déclarez-le dans la table de routage de `SKILL.md`, dans les deux langues, sinon l'agent ne le lira pas ;
- corrigez les nombres de la page [Moteurs et règles](moteurs-et-regles.md), en français et en anglais.

## 6. Recopier et contrôler

```bash
bash scripts/sync-mirrors.sh
bash scripts/validate-structure.sh
```

Le premier script remplace le contenu de `.vibe/` et de `plugins/green-sql/skills/` par votre version. Ces dossiers sont des copies : une modification faite directement dedans serait perdue. Le second vérifie notamment que chaque identifiant existe dans les deux langues.

Il ne vous reste qu'à [ouvrir la pull request](contribuer.md#ouvrir-la-pull-request).
