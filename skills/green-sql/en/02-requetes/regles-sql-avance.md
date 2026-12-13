# Advanced SQL rules

Format: **Problem → Rule → Example (❌→✅) → GAIN → Source**.

---

### Rule SA-1 — Analytic functions (`OVER`) rather than self-joins/correlated subqueries
**Problem**: computing rank/group average via correlated subquery = N executions.
**Rule**: `RANK() OVER (PARTITION BY ... ORDER BY ...)`, `AVG() OVER (...)`, `LAG()`, `LEAD()`.
**Example**:
```sql
-- ❌ SELECT e.*, (SELECT AVG(sal) FROM emp e2 WHERE e2.deptno=e.deptno) FROM emp e;  -- N executions
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;  -- 1 pass
```
**GAIN**: 1 scan instead of N. On 100k rows: 100k probes → 1 pass.
**Source**: SQL Avancé ch.1.3.

### Rule SA-2 — `ROLLUP` / `GROUPING SETS` / `GROUPING()` for multi-level aggregates
**Problem**: producing detail + subtotals with several UNION ALL queries = several scans.
**Rule**: `GROUP BY ROLLUP(deptno, job)` in a single query. `GROUPING(col)` distinguishes NULL from subtotal.
**GAIN**: N scans → 1. CUBE on n columns = 2ⁿ groupings; targeted GROUPING SETS = only the useful ones.
**Source**: SQL Avancé ch.1.2, Advanced SQL V1 3-6 to 3-22.

### Rule SA-3 — `UNION ALL` rather than `UNION`, `INTERSECT`, `MINUS`
**Problem**: `UNION` sorts + dedups. `MINUS`/`INTERSECT` advantageously replace correlated subqueries.
**Rule**: `UNION ALL` if no duplicates; `ORDER BY` only at the very end of the compound query.
**GAIN**: removes sort/dedup = CPU + temp I/O saved.
**Source**: SQL Avancé 4.2, 4.5.1.

### Rule SA-4 — Subqueries: `EXISTS (SELECT 1)` > `IN` > correlated
**Problem**: wrong subquery type = multiple executions.
**Rule**: existence → `EXISTS (SELECT 1 ...)`; factorize → `WITH`; avoid correlated → join.
**GAIN**: stop at first match vs full evaluation.
**Source**: Advanced SQL V1 ch.4.

### Rule SA-5 — `WITH` clause = factorize to compute once
**Problem**: costly block repeated = recomputed at each occurrence.
**Rule**: `WITH name AS (...) SELECT ... FROM name ...`
**GAIN**: N evaluations → 1 (materialized in temp).
**Source**: Advanced SQL V1 4-26.

### Rule SA-6 — `CONNECT BY` for hierarchies
**Problem**: recursive self-join = N reads of the table.
**Rule**: `START WITH ... CONNECT BY PRIOR ...` (no join in the SELECT).
**GAIN**: 1 scan vs N.
**Source**: SQL Avancé ch.2: *"The SELECT must not contain a join."*

### Rule SA-7 — UPDATE/DELETE with join rather than correlated
**Problem**: correlated subquery in UPDATE = executed per row.
**Rule**: `UPDATE ... FROM` (join) or set-based `UPDATE (SELECT ...)`.
**GAIN**: N executions → 1 pass.
**Source**: SQL Avancé ch.3.3/3.4.

### Rule SA-8 — SQL generating SQL via the data dictionary
**Problem**: manual maintenance = repeated queries, human errors.
**Rule**: query `USER_`/`ALL_`/`DBA_` views to generate commands (e.g. GATHER_STATS for all tables).
**GAIN**: 1 automated batch instead of N manual commands.
**Source**: SQL Avancé ch.5.

### Rule SA-9 — Operation order: strongest filter first in compound queries
**Problem**: least filtering operator first = useless volume in later steps.
**Rule**: parenthesize to run the most selective subquery first.
**GAIN**: fewer rows to sort/dedup/transfer afterwards.
**Source**: SQL Avancé 4.5.1.
