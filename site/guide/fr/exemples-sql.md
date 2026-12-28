---
lang: fr
ref: examples
order: 5
section: users
nav: "Exemples SQL"
title: "Exemples SQL : N+1, pagination, dates et NOT IN"
description: "Six requêtes réécrites pour faire moins travailler la base, avec la condition à vérifier pour garder le même résultat sur PostgreSQL, Oracle ou SQL Server."
---

Voici six problèmes que green-sql rencontre souvent, avec une réécriture pour chacun. Une requête plus rapide ne sert à rien si elle renvoie autre chose : chaque exemple précise donc à quelle condition le résultat reste le même. Comparez aussi les plans sur vos propres données, car le gain dépend des volumes et des index.

## Une requête par ligne

C'est le fameux N+1, décrit par la règle GEN-1 et possible sur tous les moteurs. L'application lit les commandes ouvertes, puis retourne chercher le client de chacune. Les ORM le produisent facilement, sans que cela se voie dans le code.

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

**Même résultat si** `customer.id` est unique et si chaque commande a un client qui existe. Quand `customer_id` peut être `NULL`, écrivez plutôt `LEFT JOIN`, car une jointure simple ferait disparaître ces commandes.

## Une page profonde

Avec `OFFSET 100000`, PostgreSQL calcule cent mille lignes pour les jeter, et recommence à la page suivante. La règle GEN-2 propose de repartir de la dernière ligne affichée.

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

**Même résultat si** `id` est unique, si les deux colonnes sont `NOT NULL` et si personne n'insère ni ne supprime de ligne entre deux pages. Vous perdez en revanche l'accès direct à la page 5 000 : on avance d'une page à la fois. Si vos utilisateurs ont besoin d'y sauter, gardez `OFFSET`.

Oracle et SQL Server n'acceptent pas cette comparaison de deux colonnes à la fois. La condition s'y écrit ainsi :

```sql
WHERE created_at > :last_created_at
   OR (created_at = :last_created_at AND id > :last_id)
```

La façon de limiter le nombre de lignes varie elle aussi d'un moteur à l'autre.

## Une fonction sur la colonne filtrée

Ici, sur Oracle, `TO_CHAR` est appliqué à chaque valeur de `created_at`. Un index sur cette colonne ne peut plus servir à lire directement la bonne plage de dates. La règle RC-3 conseille de laisser la colonne intacte et de calculer les bornes.

```sql
-- Avant
SELECT id FROM orders
WHERE TO_CHAR(created_at, 'YYYY') = '2026';

-- Après
SELECT id FROM orders
WHERE created_at >= DATE '2026-01-01'
  AND created_at <  DATE '2027-01-01';
```

**Même résultat si** `created_at` est de type `DATE` ou `TIMESTAMP`, sans fuseau horaire. La borne haute est exclue, ce qui conserve toute la journée du 31 décembre.

Sur Db2 for z/OS, la règle DB2-03 aboutit à la même plage avec `DATE('2026-01-01')`. L'optimiseur sait parfois réécrire `YEAR(colonne)` tout seul, alors regardez le plan avant de changer quoi que ce soit.

## Un NOT IN avec des NULL

Ces deux requêtes ont l'air de dire la même chose. La règle SQL-1, valable sur tous les moteurs, rappelle que ce n'est pas toujours le cas.

```sql
SELECT c.id FROM customer c
WHERE c.id NOT IN (SELECT o.customer_id FROM orders o);

SELECT c.id FROM customer c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
```

Il suffit d'une commande dont le `customer_id` est `NULL` pour que la première ne renvoie plus aucune ligne. La seconde renvoie bien les clients sans commande, ce que l'on voulait en général. Passer de l'une à l'autre corrige alors un bug, et ce changement de comportement doit être validé par ceux qui utilisent le résultat.

**Même résultat si** `customer.id` et `orders.customer_id` sont `NOT NULL`.

## Une boucle PL/SQL

Cet exemple Oracle relève des règles GEN-7 et PLSQL-1. La boucle fait passer chaque ligne par PL/SQL et valide après chacune, alors qu'une seule instruction décrit le même travail.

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

**Même état final si** `id` est unique et si aucune autre session ne modifie ces lignes pendant le traitement. Le comportement en cas d'erreur, lui, change : la boucle conserve les lignes déjà validées, tandis que l'instruction unique annule tout. Vérifiez ce que le métier attend, ainsi que l'effet sur vos triggers.

## Un paramètre du mauvais type

Sur SQL Server, la colonne `code` est en `varchar(20)`, mais le pilote envoie souvent ses chaînes en `nvarchar`. Le moteur convertit alors la colonne, et la suite dépend de sa collation. Avec une collation SQL, dont le nom commence par `SQL_`, il ne peut plus chercher directement dans l'index et le parcourt en entier. Avec une collation Windows, la recherche reste possible, un peu moins efficace (règle MSSQL-3).

```sql
-- Avant : SQL Server convertit la colonne en nvarchar
DECLARE @p nvarchar(20) = N'A42';
SELECT id FROM product WHERE code = @p;

-- Après
DECLARE @p varchar(20) = 'A42';
SELECT id FROM product WHERE code = @p;
```

**Même résultat si** la valeur tient dans la longueur et la page de codes de la colonne. Pour savoir si vous êtes concerné, cherchez `CONVERT_IMPLICIT` dans le plan et regardez s'il s'agit d'un parcours d'index.

Les autres familles de règles sont présentées dans [Moteurs et règles](moteurs-et-regles.md), et [Mesurer un gain](mesurer-un-gain.md) explique comment comparer l'avant et l'après.
