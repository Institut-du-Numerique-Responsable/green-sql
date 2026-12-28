---
lang: fr
ref: examples
order: 5
section: users
nav: "Exemples SQL"
title: "Exemples SQL avant et après : N+1, pagination, dates, NOT IN"
description: "Six réécritures SQL sobres, avec le moteur concerné et la condition qui garantit le même résultat : PostgreSQL, Oracle, SQL Server, Db2."
---

Chaque exemple donne le moteur concerné et la condition qui préserve le résultat. Comparez les plans sur vos données avant d'adopter une réécriture.

## Une requête par ligne

Tous moteurs, règle GEN-1. L'application lit les commandes, puis le client de chacune.

```sql
-- Avant : 1 requête, puis 1 par commande
SELECT id, customer_id FROM orders WHERE status = 'open';
SELECT name FROM customer WHERE id = ?;

-- Après : 1 requête
SELECT o.id, c.name
FROM orders o
JOIN customer c ON c.id = o.customer_id
WHERE o.status = 'open';
```

**Même résultat si** `customer.id` est unique et si chaque commande a un client existant. Si `customer_id` peut être `NULL`, écrivez `LEFT JOIN` : une jointure simple perdrait ces commandes.

## Une page profonde

PostgreSQL, règle GEN-2. Avec `OFFSET`, le serveur calcule aussi les lignes qu'il écarte.

```sql
-- Avant
SELECT id, created_at FROM orders
ORDER BY created_at, id
LIMIT 20 OFFSET 100000;

-- Après : reprendre après la dernière ligne affichée
SELECT id, created_at FROM orders
WHERE (created_at, id) > (:last_created_at, :last_id)
ORDER BY created_at, id
LIMIT 20;
```

**Même résultat si** `id` est unique, si les deux colonnes sont `NOT NULL` et si personne n'insère ni ne supprime de ligne entre deux pages. Cette écriture passe d'une page à la suivante, sans accès direct à la page 5 000.

Oracle et SQL Server n'acceptent pas cette comparaison de lignes. Remplacez la condition par :

```sql
WHERE created_at > :last_created_at
   OR (created_at = :last_created_at AND id > :last_id)
```

La syntaxe qui limite le nombre de lignes change aussi selon le moteur.

## Une fonction sur la colonne filtrée

Oracle, règle RC-3. `TO_CHAR` sur la colonne empêche l'accès par plage à un index sur `created_at`.

```sql
-- Avant
SELECT id FROM orders
WHERE TO_CHAR(created_at, 'YYYY') = '2026';

-- Après
SELECT id FROM orders
WHERE created_at >= DATE '2026-01-01'
  AND created_at <  DATE '2027-01-01';
```

**Même résultat si** `created_at` est de type `DATE` ou `TIMESTAMP`, sans fuseau horaire. La borne haute exclue garde toute la journée du 31 décembre.

Sur Db2 for z/OS, la règle DB2-03 donne la même plage avec `DATE('2026-01-01')`. L'optimiseur sait parfois réécrire `YEAR(colonne)` : regardez le plan avant de conclure.

## Un NOT IN avec des NULL

Tous moteurs, règle SQL-1. Ces deux requêtes ne sont pas équivalentes.

```sql
SELECT c.id FROM customer c
WHERE c.id NOT IN (SELECT o.customer_id FROM orders o);

SELECT c.id FROM customer c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
```

Si une seule commande a un `customer_id` à `NULL`, la première ne renvoie aucune ligne. La seconde renvoie les clients sans commande. Souvent, la seconde dit ce que vous vouliez, mais la remplacer corrige un défaut fonctionnel : faites-le valider.

**Même résultat si** `customer.id` et `orders.customer_id` sont `NOT NULL`.

## Une boucle PL/SQL

Oracle, règles GEN-7 et PLSQL-1.

```sql
-- Avant : une mise à jour et un COMMIT par ligne
BEGIN
  FOR r IN (SELECT id FROM orders
            WHERE status = 'open' AND created_at < DATE '2026-01-01') LOOP
    UPDATE orders SET status = 'late' WHERE id = r.id;
    COMMIT;
  END LOOP;
END;
/

-- Après
UPDATE orders SET status = 'late'
WHERE status = 'open' AND created_at < DATE '2026-01-01';
COMMIT;
```

**Même état final si** `id` est unique et si aucune autre session ne modifie ces lignes pendant le traitement. L'atomicité change : la boucle garde les lignes déjà validées après une erreur, l'instruction unique annule tout. Vérifiez ce que le métier attend, et l'effet sur vos triggers.

## Un paramètre du mauvais type

SQL Server, règle MSSQL-3. La colonne `code` est en `varchar(20)`.

```sql
-- Avant : SQL Server convertit la colonne en nvarchar
DECLARE @p nvarchar(20) = N'A42';
SELECT id FROM product WHERE code = @p;

-- Après
DECLARE @p varchar(20) = 'A42';
SELECT id FROM product WHERE code = @p;
```

**Même résultat si** la valeur tient dans la longueur et la page de codes de la colonne. Cherchez `CONVERT_IMPLICIT` dans le plan pour repérer ce cas.

## Aller plus loin

- [Moteurs et règles](moteurs-et-regles.md) : toutes les familles de règles
- [Mesurer un gain](mesurer-un-gain.md) : comparer avant et après
