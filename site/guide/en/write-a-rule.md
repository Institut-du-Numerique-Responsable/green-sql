---
lang: en
ref: rule
order: 11
section: contributors
nav: "Write a rule"
title: "Write an SQL optimization rule for green-sql"
description: "A good SQL rule saves a resource without changing the result, and cites its source. The format, the cases to test and the checks to run before a PR."
---

A green-sql rule explains an SQL problem, how to fix it and the conditions that keep the result the same. The agent will apply it to databases neither you nor we will ever see, which is why precision matters. Every rule exists in French and in English, under the same identifier.

## 1. Check that the rule belongs here

Ask yourself four questions before you write.

- Which resource does the rule save? It has to be something you can measure: CPU, reads, writes, memory, network or storage.
- Does the result stay the same? If that depends on a condition, the rule must state it.
- Which source confirms it? We ask for a page people can look up, with its URL.
- What do we know about the gain? It is measured, estimated with assumptions or unmeasured, and the rule must say which.

Look for an existing rule on a similar subject too. Extending it is better than writing a second one, because the project avoids saying the same thing in two places.

## 2. Choose the file

Rules are sorted by engine in `skills/green-sql/`, as the [table of engines](engines-and-rules.md) shows. Keep `02-requetes/` for what is true everywhere.

Give the rule the number after the last one in its series. If you see a gap in the numbering, leave it: that number belonged to a rule that was merged, and older reports may still cite it.

## 3. Write the rule

The easiest way is to start from an existing one. Here is OPEN-2, as it stands in the repository:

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

This English version lives in `skills/green-sql/en/`. The French one goes in `skills/green-sql/` under the same identifier. If you don't write French, say so in the pull request.

## 4. Check that the rewrite returns the same result

Run both queries on the target engine, paying attention to the cases where they are likely to differ:

- a column that contains `NULL`;
- duplicates;
- an empty table;
- a date at the edge of a period, such as December 31 at 23:59.

SQLite is handy for showing the effect of a `NULL` or a duplicate. It will tell you nothing about an Oracle plan or the behaviour of PL/SQL.

## 5. Update the rest

A new rule touches several files, and this is where things get forgotten:

- add the source to `docs/sources.md`, with its URL and the date you consulted it;
- if the impact is high, add the rule to `01-essentiel/regles-essentielles.md`;
- if you created a file, declare it in the routing table of `SKILL.md`, in both languages, or the agent won't read it;
- correct the numbers on the [Engines and rules](engines-and-rules.md) page, in French and in English.

## 6. Copy and check

```bash
bash scripts/sync-mirrors.sh
bash scripts/validate-structure.sh
```

The first script replaces the contents of `.vibe/` and `plugins/green-sql/skills/` with your version. Those folders are copies, so any change made directly in them would be lost. The second checks, among other things, that each identifier exists in both languages.

All that remains is to [open the pull request](contributing.md#open-the-pull-request).
