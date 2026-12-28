---
lang: fr
ref: rule
order: 11
section: contributors
nav: "Écrire une règle"
title: "Écrire une règle SQL pour green-sql"
description: "Les quatre conditions d'une règle, son format, la vérification du résultat et les commandes à lancer avant d'ouvrir une PR."
---

Une règle green-sql décrit un problème SQL, sa correction, ses conditions, le statut de preuve du gain et une source. Elle existe en français et en anglais, sous le même identifiant.

## 1. Vérifier que la règle a sa place

Une règle remplit quatre conditions :

1. Elle réduit une ressource mesurable : CPU, lectures, écritures, mémoire, réseau ou stockage.
2. Elle préserve le résultat, ou dit à quelle condition.
3. Elle cite une source vérifiable, avec son URL.
4. Elle classe son gain : mesuré, estimé avec hypothèses ou non mesuré.

Cherchez d'abord une règle proche. Chaque règle n'existe qu'à un seul endroit.

## 2. Choisir le fichier

Prenez le dossier de votre moteur dans `skills/green-sql/` ([tableau des moteurs](moteurs-et-regles.md)). Une règle va dans `02-requetes/` seulement si elle vaut pour tous les moteurs.

Prenez un numéro libre après le dernier de la série. Un numéro manquant désigne une règle fusionnée : ne le réutilisez pas.

## 3. Écrire la règle

Voici la règle OPEN-2, telle qu'elle existe :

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

Écrivez la même règle dans `skills/green-sql/en/`, sous le même identifiant.

## 4. Vérifier que la réécriture rend le même résultat

Essayez les deux requêtes sur le moteur visé, avec ces cas :

- une colonne qui contient `NULL` ;
- des doublons ;
- une table vide ;
- une date en limite de période, comme le 31 décembre à 23 h 59.

SQLite suffit pour montrer un effet de `NULL` ou de doublon. Il ne valide ni un plan Oracle, ni du PL/SQL.

## 5. Mettre à jour le reste

- Ajoutez la source à `docs/sources.md`, avec son URL et la date de consultation.
- Si la règle a un impact fort, ajoutez-la à `01-essentiel/regles-essentielles.md`.
- Pour un nouveau fichier, complétez la table de routage de `SKILL.md`, dans les deux langues.
- Corrigez les nombres de la page [Moteurs et règles](moteurs-et-regles.md), dans les deux langues.

## 6. Recopier et contrôler

```bash
bash scripts/sync-mirrors.sh
bash scripts/validate-structure.sh
```

La première commande remplace `.vibe/` et `plugins/green-sql/skills/` par votre version. Ne modifiez pas ces copies à la main. La seconde vérifie que chaque identifiant existe en français et en anglais.

Ouvrez ensuite votre [pull request](contribuer.md#ouvrir-la-pull-request).
