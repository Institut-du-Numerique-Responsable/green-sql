---
lang: en
ref: rule
order: 11
section: contributors
nav: "Write a rule"
title: "Write an SQL rule for green-sql"
description: "The four conditions for a rule, its format, how to check the result and the commands to run before you open a PR."
---

A green-sql rule describes an SQL problem, its fix, its conditions, the evidence status of the gain and a source. It exists in French and in English, under the same identifier.

## 1. Check that the rule belongs here

A rule meets four conditions:

1. It reduces a measurable resource: CPU, reads, writes, memory, network or storage.
2. It keeps the result, or says under which condition.
3. It cites a verifiable source, with its URL.
4. It classifies its gain: measured, estimated with assumptions or unmeasured.

Look for a similar rule first. Each rule exists in one place only.

## 2. Choose the file

Take the folder of your engine in `skills/green-sql/` ([table of engines](engines-and-rules.md)). A rule goes to `02-requetes/` only if it applies to all engines.

Take a free number after the last one of the series. A missing number stands for a merged rule: do not reuse it.

## 3. Write the rule

Here is rule OPEN-2, as it exists:

````markdown
### OPEN-2 — Partial and covering indexes (PostgreSQL)
**Problem**: a plain index covers the whole table, including rows never filtered on.
**Rule**: create a **partial** index (`CREATE INDEX ... WHERE <frequent predicate>`) or a covering one (`INCLUDE (...)`, PostgreSQL ≥ 11) when the predicate is stable. Check that the query actually matches the partial predicate.
**Example**:
```sql
-- ✅ CREATE INDEX idx_orders_pending ON orders (created_at) WHERE status = 'pending';
--    serves: SELECT ... FROM orders WHERE status = 'pending' ORDER BY created_at;
```
**GAIN**: smaller index = less storage, writes and index reads. **Estimated with assumptions**.
**Source**: PostgreSQL, partial indexes and INCLUDE — https://www.postgresql.org/docs/current/indexes-partial.html
````

This English version lives in `skills/green-sql/en/`. Write the French version in `skills/green-sql/`, under the same identifier. If you do not write French, say so in the PR.

## 4. Check that the rewrite returns the same result

Try both queries on the target engine, with these cases:

- a column that contains `NULL`;
- duplicates;
- an empty table;
- a date at the edge of a period, such as December 31 at 23:59.

SQLite is enough to show an effect of `NULL` or of a duplicate. It validates neither an Oracle plan nor PL/SQL.

## 5. Update the rest

- Add the source to `docs/sources.md`, with its URL and the date you read it.
- If the rule has a high impact, add it to `01-essentiel/regles-essentielles.md`.
- For a new file, complete the routing table of `SKILL.md`, in both languages.
- Fix the numbers on the [Engines and rules](engines-and-rules.md) page, in both languages.

## 6. Copy and check

```bash
bash scripts/sync-mirrors.sh
bash scripts/validate-structure.sh
```

The first command replaces `.vibe/` and `plugins/green-sql/skills/` with your version. Do not edit these copies by hand. The second checks that each identifier exists in French and in English.

Then open your [pull request](contributing.md#open-the-pull-request).
