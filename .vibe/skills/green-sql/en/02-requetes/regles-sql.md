# SQL rules — Lean queries

Format: **Problem → Rule → Example (❌→✅) → GAIN (with proof status) → Source**.

---

### Rule SQL-1 — Test existence with `EXISTS`, per semantics and plan
**Problem**: the choice between `IN`, `EXISTS` and correlated subquery depends on semantics (NULL) and the optimizer's chosen plan, not a universal hierarchy.
**Rule**: for a pure existence test, `EXISTS (SELECT 1 ...)` is a good candidate, but compare plans; `IN` and `EXISTS` may become the same semi-join. Qualify columns and compare equivalent expressions on both sides of the filter.
**Example**:
```sql
-- ❌ WHERE e.id IN (SELECT id FROM dept)          -- different keys on both sides
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)
```
**GAIN**: **unmeasured**. `EXISTS` may stop at the first match; `SELECT 1` expresses intent, not a guaranteed gain.
**Source**: Oracle, query transformations.

### Rule SQL-2 — `WITH` (CTE) to factorize, no guarantee of single evaluation
**Problem**: a costly block may be recomputed at each occurrence if inlined.
**Rule**: declare the block in a `WITH` to factorize — but a CTE may be merged/inlined or materialized depending on the engine, its version and the plan. Check effective recomputations.
**Example**:
```sql
-- ✅ WITH agg AS (SELECT deptno, SUM(sal) s FROM emp GROUP BY deptno)
--    SELECT * FROM agg WHERE s > (SELECT AVG(s) FROM agg);
```
**GAIN**: **unmeasured**. May divide evaluations by the number of occurrences if materialized; no gain otherwise.
**Source**: Advanced SQL V1 4-26; Oracle, query transformations.

### Rule SQL-3 — Join instead of scalar subquery, preserving rows
**Problem**: a correlated scalar subquery may be evaluated once per outer row — but the optimizer may also decorrelate it.
**Rule**: replace with a join when semantics allow. A scalar subquery returns a value (and may raise an error if several rows match); an `INNER JOIN` **drops rows without a match**. With proven uniqueness of the target key, prefer `LEFT JOIN`. Without uniqueness, do not rewrite without proof.
**Example**:
```sql
-- ❌ SELECT e.last_name,
--        (SELECT d.name FROM dept d WHERE d.id = e.dept_id) AS department_name
--    FROM emp e;
-- ✅ Precondition: dept.id is unique.
--    SELECT e.last_name, d.name AS department_name
--    FROM emp e LEFT JOIN dept d ON d.id = e.dept_id;
```
**GAIN**: **unmeasured**. The actual plan decides; a rewrite may lose rows when the key is NULL or missing.
**Source**: SQL Avancé ch.3; Oracle, query transformations.

### Rule SQL-4 — `UNION ALL` when multiplicity is acceptable
**Problem**: `UNION` deduplicates the whole result (sort or hash).
**Rule**: use `UNION ALL` if duplicates are impossible or acceptable. `UNION`, `UNION ALL`, `INTERSECT` and `MINUS` do not share semantics.
**GAIN**: removes a full deduplication. **Estimated with assumptions**.
**Source**: SQL Avancé ch.4.2.

### Rule SQL-5 — Project useful columns (no absolute ban on `SELECT *`)
**Problem**: `SELECT *` reads all columns, including BLOB/CLOB/JSON, even unused ones.
**Rule**: select only the columns actually used — `SELECT *` may remain intentional (e.g. `EXISTS (SELECT * ...)`). Distinguish network bytes, client decoding and physical block reads.
**GAIN**: **unmeasured by default**. Projection reduces bytes transferred; blocks read may stay the same.
**Source**: fundamental principle.

### Rule SQL-6 — Filter early: `WHERE` before `HAVING`
**Problem**: `HAVING` filters after aggregation (on groups), `WHERE` filters before (on rows).
**Rule**: put row-level filters in `WHERE`, reserve `HAVING` for aggregate filters.
**GAIN**: fewer rows to aggregate = less CPU and temp memory. **Estimated with assumptions**.
**Source**: standard SQL principle.

### Rule SQL-7 — Window functions instead of self-joins, checking the cost
**Problem**: computing a per-department average via correlated subquery may cost N executions.
**Rule**: use `OVER (PARTITION BY ...)` for window calculations — but a window may sort and spill to temp. Check semantics (NULL department: a subquery `e2.deptno = e.deptno` does not find NULLs, while `PARTITION BY deptno` groups them — check `NOT NULL` or adapt).
**Example**:
```sql
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;
```
**GAIN**: potentially 1 pass instead of N. **Unmeasured**; the window sort has a cost.
**Source**: SQL Avancé ch.1.3.

### Rule SQL-8 — `MERGE` with precautions (uniqueness, concurrency, dialect)
**Problem**: separate UPDATE + INSERT = potentially two passes over the data.
**Rule**: `MERGE` may do both in one pass, but does not guarantee a single scan or a risk-free replacement. Check source uniqueness, concurrency, possible errors, triggers and dialect. Measure the plan.
**GAIN**: potentially 1 scan of the source instead of 2. **Unmeasured** by default.
**Source**: advanced SQL principle; Oracle, MERGE.

### Rule SQL-9 — Multitable INSERT instead of several INSERT...SELECT
**Problem**: N `INSERT...SELECT` on the same source = N potential reads of the source.
**Rule**: use `INSERT ALL ... SELECT` (single read of the source). Can be parallelized and direct-path.
**GAIN**: N source scans → potentially 1. **Estimated with assumptions**.
**Source**: Advanced SQL V1 6-4.

### Rule SQL-10 — Justified `ORDER BY`, preserving business order and stable pagination
**Problem**: a sort on a large table without a suitable index can spill to disk.
**Rule**: keep `ORDER BY` only when the order is required; create an index on the sort key if frequent. A `UNION` deduplication may use sort or hash — do not conclude that every `ORDER BY` is a mere cost to remove.
**GAIN**: removing an external SORT saves temp I/O. **Estimated with assumptions**.
**Source**: principle, confirmed by EXPLAIN PLAN (SORT ORDER BY operation).
