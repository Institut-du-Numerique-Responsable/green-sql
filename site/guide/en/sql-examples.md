---
lang: en
ref: examples
order: 5
section: users
nav: "SQL examples"
title: "SQL before and after: N+1, pagination, dates, NOT IN"
description: "Six queries rewritten to give the database less work, each with the condition that keeps the result identical on PostgreSQL, Oracle or SQL Server."
---

Here are six problems green-sql often comes across, each with a rewrite. A faster query is no use if it returns something else, so every example states the condition under which the result stays the same. Compare the plans on your own data as well: the gain depends on your volumes and indexes.

## One query per row

This is the well-known N+1, covered by rule GEN-1 and possible on every engine. The application reads the open orders, then goes back for the customer of each one. ORMs make it easy to do without noticing.

```sql
-- Before: 1 query, then 1 per order
SELECT id, customer_id FROM orders WHERE status = 'open';
SELECT name FROM customer WHERE id = ?;

-- After: 1 query
SELECT o.id, c.name
FROM orders o
JOIN customer c ON c.id = o.customer_id
WHERE o.status = 'open';
```

**Same result if** `customer.id` is unique and every order has a customer that exists. If `customer_id` can be `NULL`, use `LEFT JOIN` instead, since a plain join would drop those orders.

## A deep page

With `OFFSET 100000`, PostgreSQL works out a hundred thousand rows only to throw them away, then does it again for the next page. Rule GEN-2 suggests picking up from the last row shown.

```sql
-- Before
SELECT id, created_at FROM orders
ORDER BY created_at, id
LIMIT 20 OFFSET 100000;

-- After: resume after the last row shown
SELECT id, created_at FROM orders
WHERE (created_at, id) > (:last_created_at, :last_id)
ORDER BY created_at, id
LIMIT 20;
```

**Same result if** `id` is unique, both columns are `NOT NULL` and nobody inserts or deletes a row between two pages. You do lose direct access to page 5,000, because this approach moves one page at a time. If your users need to jump there, keep `OFFSET`.

Oracle and SQL Server don't accept this comparison of two columns at once. There, the condition becomes:

```sql
WHERE created_at > :last_created_at
   OR (created_at = :last_created_at AND id > :last_id)
```

The syntax for limiting the number of rows also varies between engines.

## A function on the filtered column

On Oracle, this query applies `TO_CHAR` to each `created_at` value, so an index on that column can no longer be used to go straight to the right range of dates. Rule RC-3 advises leaving the column alone and working out the bounds.

```sql
-- Before
SELECT id FROM orders
WHERE TO_CHAR(created_at, 'YYYY') = '2026';

-- After
SELECT id FROM orders
WHERE created_at >= DATE '2026-01-01'
  AND created_at <  DATE '2027-01-01';
```

**Same result if** `created_at` is a `DATE` or a `TIMESTAMP` without time zone. The upper bound is excluded, which keeps the whole of December 31.

On Db2 for z/OS, rule DB2-03 arrives at the same range with `DATE('2026-01-01')`. The optimizer can sometimes rewrite `YEAR(column)` on its own, so check the plan before changing anything.

## A NOT IN with NULL values

These two queries look as if they say the same thing. Rule SQL-1, which applies to every engine, is a reminder that they may not.

```sql
SELECT c.id FROM customer c
WHERE c.id NOT IN (SELECT o.customer_id FROM orders o);

SELECT c.id FROM customer c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
```

One order with a `NULL` `customer_id` is enough for the first query to return no rows at all. The second returns the customers without orders, which is usually what was wanted. Switching from one to the other then fixes a bug, and whoever relies on the result should approve the change in behaviour.

**Same result if** `customer.id` and `orders.customer_id` are `NOT NULL`.

## A PL/SQL loop

This Oracle example falls under rules GEN-7 and PLSQL-1. The loop passes each row through PL/SQL and commits after every one, although a single statement describes the same work.

```sql
-- Before: one update and one COMMIT per row
BEGIN
  FOR r IN (SELECT id FROM orders
            WHERE status = 'open' AND created_at < DATE '2026-01-01') LOOP
    UPDATE orders SET status = 'late' WHERE id = r.id;
    COMMIT;
  END LOOP;
END;
/

-- After
UPDATE orders SET status = 'late'
WHERE status = 'open' AND created_at < DATE '2026-01-01';
COMMIT;
```

**Same final state if** `id` is unique and no other session changes these rows during the run. What happens on an error does change: the loop keeps the rows it has already committed, while the single statement undoes everything. Check what the business expects, and what this does to your triggers.

## A parameter of the wrong type

On SQL Server, the `code` column is `varchar(20)`, but drivers often send strings as `nvarchar`. The engine then converts the column, and what happens next depends on its collation. With a SQL collation, whose name starts with `SQL_`, it can no longer seek in the index and scans all of it. With a Windows collation it can still seek, a little less efficiently (rule MSSQL-3).

```sql
-- Before: SQL Server converts the column to nvarchar
DECLARE @p nvarchar(20) = N'A42';
SELECT id FROM product WHERE code = @p;

-- After
DECLARE @p varchar(20) = 'A42';
SELECT id FROM product WHERE code = @p;
```

**Same result if** the value fits the length and code page of the column. To find out whether this affects you, look for `CONVERT_IMPLICIT` in the plan and check whether it shows an index scan.

[Engines and rules](engines-and-rules.md) presents the other families of rules, and [Measure a gain](measure-a-gain.md) explains how to compare before and after.
