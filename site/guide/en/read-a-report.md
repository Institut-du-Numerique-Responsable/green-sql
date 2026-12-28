---
lang: en
ref: read
order: 4
section: users
nav: "Read a report"
title: "Read a green-sql audit report"
description: "Understand the impact, the rule, the semantic check and the proof status of each finding, then choose what to fix."
---

A green-sql report ranks SQL problems by impact. Each finding gives the rule, the preconditions, a fix that preserves the result and the evidence status of the gain.

## A finding, line by line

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

| Field | What you do with it |
| ----- | ------------------- |
| Preconditions | Check them in your schema. If one is false, the fix may change the result |
| Rule | Look up its identifier in the [rules](engines-and-rules.md) for the detail and the source |
| Semantic check | The reason why rows, duplicates and `NULL` values stay the same |
| Gain | Look at its proof status before its figure |
| Trade-offs / risks | What the fix may cost: an index slows writes, for example |

## Impact

```
impact = frequency × volume × avoidable cost per execution
```

| Level | Examples |
| ----- | -------- |
| High | N+1, row-by-row loop, `COMMIT` per row, deep `OFFSET` on a frequent path |
| Medium | Redundant index on a write-heavy table, data kept without limit |
| Low | `PCTFREE`, tablespaces, oversized types, with no measured problem |

## Proof status

| Status | Meaning |
| ------ | ------- |
| Measured | Someone compared before and after, under the same conditions |
| Estimated with assumptions | A calculation, worth what the stated assumptions are worth |
| Unmeasured | A possible gain, with the measurement to make |

The agent has no access to your database by default. Expect estimated or unmeasured gains.

## Choose what to fix

1. Start with the "High" findings.
2. Check the frequency and volume the agent assumed.
3. Verify the preconditions in the schema.
4. Try the fix on a test database: same rows, then less work.
5. Keep the "Low" settings for a problem you have measured.

## When the report holds no finding

The agent must tell you when a query is already efficient. Read the end of the report: it lists what the agent did not verify.
