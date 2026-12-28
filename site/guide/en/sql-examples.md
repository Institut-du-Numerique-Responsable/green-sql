---
lang: en
ref: examples
order: 5
section: users
nav: "SQL examples"
title: "SQL before and after: N+1, pagination, dates, NOT IN"
description: "Six lean SQL rewrites, with the engine and the condition that keeps the same result: PostgreSQL, Oracle, SQL Server, Db2."
---

Each example gives the engine and the condition that keeps the result. Compare plans on your own data before you adopt a rewrite.

## One query per row

All engines, rule GEN-1. The application reads the orders, then the customer of each one.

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

**Same result if** `customer.id` is unique and each order has an existing customer. If `customer_id` can be `NULL`, write `LEFT JOIN`: a plain join would lose those orders.

## A deep page

PostgreSQL, rule GEN-2. With `OFFSET`, the server also computes the rows it discards.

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

**Same result if** `id` is unique, both columns are `NOT NULL` and nobody inserts or deletes a row between two pages. This form moves from one page to the next, with no direct access to page 5,000.

Oracle and SQL Server do not accept this row comparison. Replace the condition with:

```sql
WHERE created_at > :last_created_at
   OR (created_at = :last_created_at AND id > :last_id)
```

The syntax that limits the number of rows also depends on the engine.

## A function on the filtered column

Oracle, rule RC-3. `TO_CHAR` on the column prevents range access to an index on `created_at`.

```sql
-- Before
SELECT id FROM orders
WHERE TO_CHAR(created_at, 'YYYY') = '2026';

-- After
SELECT id FROM orders
WHERE created_at >= DATE '2026-01-01'
  AND created_at <  DATE '2027-01-01';
```

**Same result if** `created_at` is a `DATE` or a `TIMESTAMP`, without time zone. The excluded upper bound keeps the whole of December 31.

On Db2 for z/OS, rule DB2-03 gives the same range with `DATE('2026-01-01')`. The optimizer can sometimes rewrite `YEAR(column)`: look at the plan before you conclude.

## A NOT IN with NULL values

All engines, rule SQL-1. These two queries are not equivalent.

```sql
SELECT c.id FROM customer c
WHERE c.id NOT IN (SELECT o.customer_id FROM orders o);

SELECT c.id FROM customer c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
```

If a single order has a `NULL` `customer_id`, the first query returns no row. The second returns the customers without orders. The second often says what you meant, but the switch fixes a functional defect: have it approved.

**Same result if** `customer.id` and `orders.customer_id` are `NOT NULL`.

## A PL/SQL loop

Oracle, rules GEN-7 and PLSQL-1.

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

**Same final state if** `id` is unique and no other session changes these rows during the run. Atomicity changes: after an error, the loop keeps the rows already committed, while the single statement undoes them all. Check what the business expects, and the effect on your triggers.

## A parameter of the wrong type

SQL Server, rule MSSQL-3. The `code` column is `varchar(20)`.

```sql
-- Before: SQL Server converts the column to nvarchar
DECLARE @p nvarchar(20) = N'A42';
SELECT id FROM product WHERE code = @p;

-- After
DECLARE @p varchar(20) = 'A42';
SELECT id FROM product WHERE code = @p;
```

**Same result if** the value fits the length and the code page of the column. Look for `CONVERT_IMPLICIT` in the plan to spot this case.

## Go further

- [Engines and rules](engines-and-rules.md): all the rule families
- [Measure a gain](measure-a-gain.md): compare before and after
