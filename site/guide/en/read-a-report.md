---
lang: en
ref: read
order: 4
section: users
nav: "Read a report"
title: "How to read an SQL audit report and pick what to fix"
description: "Can you trust the fix your AI agent suggests? Check the impact, the preconditions and the proof status of the gain before you change SQL in production."
---

A green-sql report lists the problems found in your SQL, from the most expensive to the most trivial. For each one, the agent explains what is wrong, suggests a fix and says why that fix should return the same rows. That last part deserves a close look before you touch any code.

## What a finding looks like

```
### [High] orders_api.py:42: N+1 query on customer
- Problem: one customer query per open order (~500 per call, ~20,000 calls/day).
- DBMS / preconditions: PostgreSQL 16; customer.id primary key; orders.customer_id NOT NULL.
- Rule: GEN-1, remove N+1 queries.
- Fix:
  SELECT o.id, c.name FROM orders o JOIN customer c ON c.id = o.customer_id WHERE o.status = 'open';
- Semantic check: join on a unique key and a NOT NULL FK, so same rows.
- Gain: ~10 M queries/day avoided, estimated with assumptions; measure with pg_stat_statements.
- Trade-offs / risks: no index added; check the join plan.
```

The **preconditions** matter most. In this example, the join loses no order because `customer.id` is unique and `customer_id` is never `NULL`. Look at your schema: if either condition is false, the fix can change the result. The **semantic check** follows the same reasoning and explains why rows, duplicates and `NULL` values stay the same.

The **rule** has an identifier, here `GEN-1`. You can use it to find the full text and its source from [Engines and rules](engines-and-rules.md).

The **trade-offs and risks** line tells you what the fix may cost elsewhere. An index that speeds up a read, for instance, slows down every write to the table.

## How the agent ranks problems

```
impact = frequency × volume × avoidable cost per execution
```

So the ranking has as much to do with how a query is used as with the query itself.

| Level | Examples |
| ----- | -------- |
| High | N+1, row-by-row loop, `COMMIT` per row, deep `OFFSET` on a frequent path |
| Medium | Redundant index on a write-heavy table, data kept without limit |
| Low | `PCTFREE`, tablespaces, oversized types, with no measured problem |

"Low" doesn't mean the agent raised a false alarm. It marks a setting that is only worth changing once a measurement shows a problem.

## How far to trust the stated gain

Every gain comes with a proof status, which you should look at before the figure:

- **Measured**: someone compared before and after under the same conditions.
- **Estimated with assumptions**: the agent did a calculation. It is only as good as the assumptions, which should be written next to it.
- **Unmeasured**: the gain is plausible, and the report says what to measure to confirm it.

Since the agent normally has no access to your database, expect to see mostly the last two.

## Where to start

Take the "High" findings and check the frequency and volume the agent used. If it assumed 20,000 calls a day and you have fifty, the problem moves down the list.

Then verify the preconditions in the schema and try the fix on a test database. Make sure the rows are the same before you look at whether the database works less; [Measure a gain](measure-a-gain.md) explains how.

## A report with no findings

A query may already be efficient, and the agent is told to say so instead of looking for something to criticise. Read the end of the report all the same, because it lists what the agent could not verify.
