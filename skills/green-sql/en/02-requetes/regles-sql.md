# SQL rules — lean queries

Format: **Problem → Rule → Example (❌→✅) → GAIN → Source**.

---

### Rule SQL-1 — `EXISTS (SELECT 1 ...)` rather than `IN`
**Problem**: `IN` evaluates the whole subquery; `EXISTS` stops at the first match.
**Rule**: for existence tests, use `EXISTS` with `SELECT 1` (a constant, not a column).
**Example**:
```sql
-- ❌ WHERE e.id IN (SELECT id FROM dept)        -- evaluates everything
-- ❌ WHERE EXISTS (SELECT d.id FROM dept ...)   -- reads an useless column
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)
```
**GAIN**: early stop = less I/O and CPU. N outer rows → ~1 probe per match instead of N full executions.
**Source**: Advanced SQL V1 4-19: *"it is faster to select a constant than a column... more efficient than using the IN operator."*

### Rule SQL-2 — `WITH` clause to factorize
**Problem**: a costly block repeated is recomputed at each occurrence.
**Rule**: declare the block in a `WITH` so it is evaluated only once.
**GAIN**: 2 evaluations → 1. CPU and temp I/O divided by the number of occurrences.
**Source**: Advanced SQL V1 4-26: *"Evaluates a clause only once... enhancing performance."*

### Rule SQL-3 — Join rather than correlated subquery
**Problem**: a correlated subquery runs once PER row of the outer table.
**Rule**: replace with a join when semantics allow.
**Example**:
```sql
-- ❌ SELECT last_name, (SELECT d.name FROM dept d WHERE d.id = e.dept_id) FROM emp e;
-- ✅ SELECT e.last_name, d.name FROM emp e JOIN dept d ON d.id = e.dept_id;
```
**GAIN**: N subquery executions → 1 join. On 100k employees: 100k probes → 1 pass.
**Source**: SQL Avancé ch.3 (row-by-row mechanism of correlated subqueries).

### Rule SQL-4 — `UNION ALL` rather than `UNION`
**Problem**: `UNION` sorts and deduplicates the entire result.
**Rule**: use `UNION ALL` when duplicates are impossible or acceptable.
**GAIN**: removes a full sort + hash dedup on the whole result (CPU + temp I/O).
**Source**: SQL Avancé ch.4.2.

### Rule SQL-5 — List columns, never `SELECT *`
**Problem**: `SELECT *` reads every column, including unused BLOB/CLOB/JSON.
**Rule**: select only the columns actually used.
**GAIN**: disk I/O, network bandwidth and client memory reduced proportionally. A 1 MB BLOB × 10k rows = 10 GB avoided.
**Source**: fundamental principle.

### Rule SQL-6 — Filter early: `WHERE` before `HAVING`
**Problem**: `HAVING` filters after aggregation (on groups), `WHERE` filters before (on rows).
**Rule**: put row-level filters in `WHERE`; keep `HAVING` for aggregate filters.
**GAIN**: fewer rows to aggregate = less CPU and temp memory.
**Source**: standard SQL principle.

### Rule SQL-7 — Analytic functions rather than self-joins
**Problem**: computing a rank/department average via correlated subquery = N executions.
**Rule**: use `OVER (PARTITION BY ...)` window calculations.
**Example**:
```sql
-- ❌ correlated AVG subquery per dept (N executions)
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;  -- 1 pass
```
**GAIN**: 1 table scan instead of N. Functions: `RANK()`, `ROW_NUMBER()`, `LAG()`, `LEAD()`, `SUM() OVER()`.
**Source**: SQL Avancé ch.1.3.

### Rule SQL-8 — `MERGE` rather than separate UPDATE + INSERT
**Problem**: two statements = two passes over the data.
**Rule**: use `MERGE` to do both in a single pass.
**GAIN**: 2 scans → 1 scan of the source.
**Source**: advanced SQL principle.

### Rule SQL-9 — Multitable INSERT rather than several INSERT...SELECT
**Problem**: N `INSERT...SELECT` on the same source = N reads of the source.
**Rule**: use `INSERT ALL ... SELECT` (single read of the source).
**GAIN**: N source scans → 1. Can be parallelized and direct-path.
**Source**: Advanced SQL V1 6-4: *"significant performance improvement over multiple INSERT...SELECT statements."*

### Rule SQL-10 — Justified `ORDER BY`, otherwise remove it
**Problem**: sorting a big table without a suitable index = external sort on disk (massive temp I/O).
**Rule**: keep `ORDER BY` only if the order is required; create an index on the sort key if frequent.
**GAIN**: removing an external SORT saves several GB of temp I/O on 1M rows.
**Source**: principle, confirmed by EXPLAIN PLAN (SORT ORDER BY operation).
