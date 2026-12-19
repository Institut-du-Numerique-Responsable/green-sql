# SQL rules — Lean queries

Format: **Problem → Rule → Example (❌→✅) → GAIN (with proof status) → Source**.

---

### Rule SQL-1 — Test existence with `EXISTS`, based on semantics and plan
**Problem**: the choice between `IN`, `EXISTS` and a correlated subquery depends on semantics (NULL) and on the plan the optimizer picks, not on a universal hierarchy. `NOT IN` and `NOT EXISTS` are not equivalent: if the subquery returns a NULL, `NOT IN` returns no rows.
**Rule**: for a pure existence test, `EXISTS (SELECT 1 ...)` is a good candidate, but compare plans; `IN` and `EXISTS` can become the same semi-join. Qualify columns and compare equivalent expressions on both sides of the filter. Before rewriting `NOT IN` as `NOT EXISTS`, prove that the subquery column and the compared column are both `NOT NULL`: with a NULL in the compared column, `NOT IN` drops the row while `NOT EXISTS` keeps it. If the subquery column can be NULL, the strict equivalent adds `AND NOT EXISTS (SELECT 1 FROM ... WHERE col IS NULL)`; dropping it is a functional fix to validate with the business.
**Example**:
```sql
-- Two equivalent forms (same key on both sides): compare their plans.
-- ✅ WHERE e.dept_id IN (SELECT d.id FROM dept d)
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)
-- ⚠ Comparing e.id to dept.id would be a key bug, not an optimization.
```
**GAIN**: **unmeasured**. `EXISTS` can stop at the first match; `SELECT 1` expresses intent, not a guaranteed gain.
**Source**: Advanced SQL V1 ch.4; Oracle, query transformations; Oracle 19c, IN Condition — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/IN-Condition.html; Oracle 19c, Joins — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/joins.html

### Rule SQL-2 — `WITH` (CTE) to factorize, no guarantee of single evaluation
**Problem**: a costly block may be recomputed at each occurrence if inlined.
**Rule**: declare the block in a `WITH` to factorize — but a CTE may be merged/inlined or materialized depending on the engine, its version and the plan. Check effective recomputations.
**Example**:
```sql
-- ✅ WITH agg AS (SELECT deptno, SUM(sal) s FROM emp GROUP BY deptno)
--    SELECT * FROM agg WHERE s > (SELECT AVG(s) FROM agg);
```
**GAIN**: **unmeasured**. May divide evaluations by the number of occurrences if materialized; no guaranteed gain otherwise.
**Source**: Advanced SQL V1 4-26; Oracle, query transformations; Oracle 19c, SELECT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/SELECT.html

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
**Source**: SQL Avancé ch.3; Oracle, query transformations; Oracle 19c, Scalar Subquery Expressions — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Scalar-Subquery-Expressions.html; Oracle 19c, Query Transformations — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/query-transformations.html

### Rule SQL-4 — `UNION ALL` when multiplicity is acceptable
**Problem**: `UNION` deduplicates the whole result (by sort or hash), even when duplicates are impossible.
**Rule**: use `UNION ALL` if duplicates are impossible or acceptable. `UNION`, `UNION ALL`, `INTERSECT` and `MINUS`/`EXCEPT` do not have the same semantics: change the operator only if the requested multiplicity allows it. `ORDER BY` appears once, at the end of the compound query.
**GAIN**: removal of a full deduplication. **Estimated with assumptions** depending on volume and the chosen algorithm.
**Source**: SQL Avancé ch.4.2, 4.5.1; Oracle 19c, The UNION [ALL], INTERSECT, MINUS Operators — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/The-UNION-ALL-INTERSECT-MINUS-Operators.html

### Rule SQL-5 — Project useful columns (no absolute ban on `SELECT *`)
**Problem**: reading every column, including unneeded BLOB/CLOB/JSON, increases network transfer and client decoding.
**Rule**: list the columns the application uses. `SELECT *` may stay intentional (e.g. `EXISTS (SELECT * ...)`): do not ban it on principle. Distinguish network bytes, client decoding and block reads. Column order in the table does not guarantee avoiding a block read or a LOB load: in-row/out-of-row storage and trailing NULLs decide. Split a table only on proof of benefit, join cost included.
**Example**:
```sql
-- ❌ SELECT * FROM orders;  -- also loads raw_payload, internal_notes...
-- ✅ SELECT id, status, total_amount, created_at FROM orders;
```
**GAIN**: **unmeasured by default**. Projection reduces the bytes sent if the application does not read the removed columns; the number of blocks read may stay the same. Measure network bytes and logical reads before/after.
**Source**: core principle; DBA I 9-11/11-12 (block contents); Oracle 19c, Tables and Table Clusters — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/tables-and-table-clusters.html

### Rule SQL-6 — Filter early: `WHERE` before `HAVING`
**Problem**: `HAVING` filters after aggregation (on groups), `WHERE` filters before (on rows).
**Rule**: put row-level filters in `WHERE`, reserve `HAVING` for aggregate filters.
**GAIN**: fewer rows to aggregate = less CPU and temp memory. **Estimated with assumptions**.
**Source**: standard SQL principle; Oracle 19c, SELECT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/SELECT.html

### Rule SQL-7 — Window functions instead of self-joins, checking the cost
**Problem**: computing a per-department average via correlated subquery may cost N executions.
**Rule**: use window functions (`RANK()`, `AVG()`, `LAG()`, `LEAD()` with `OVER (PARTITION BY ... ORDER BY ...)`) for ranks, averages and comparisons between rows — but a window may sort and spill to temp. Check semantics (NULL department: a subquery `e2.deptno = e.deptno` does not find NULLs, while `PARTITION BY deptno` groups them — check `NOT NULL` or adapt).
**Example**:
```sql
-- ❌ SELECT e.*, (SELECT AVG(sal) FROM emp e2 WHERE e2.deptno = e.deptno) FROM emp e;
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;
```
**GAIN**: potentially 1 pass instead of N. **Unmeasured**; the window sort has a cost.
**Source**: SQL Avancé ch.1.3; Oracle 19c, SQL for Analysis and Reporting — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/sql-analysis-reporting-data-warehouses.html

### Rule SQL-8 — `MERGE` with precautions (uniqueness, concurrency, dialect)
**Problem**: separate UPDATE + INSERT = potentially two passes over the data.
**Rule**: `MERGE` may do both in one pass, but does not guarantee a single scan or a risk-free replacement. Check source uniqueness, concurrency, possible errors, triggers and dialect. Measure the plan.
**GAIN**: potentially 1 scan of the source instead of 2. **Unmeasured** by default.
**Source**: advanced SQL principle; Oracle, MERGE; Oracle 19c, MERGE — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/MERGE.html

### Rule SQL-9 — Multitable INSERT rather than several INSERT...SELECT (Oracle)
**Problem**: N `INSERT...SELECT` on the same source = N potential reads of the source.
**Rule**: use `INSERT ALL ... SELECT` (Oracle syntax) to read the source once. The load can run in parallel and direct-path. On another engine, look for the equivalent (PostgreSQL data-modifying CTE) or measure the cost of repeated reads.
**GAIN**: N scans of the source → potentially 1. **Estimated with assumptions** depending on the plan.
**Source**: Advanced SQL V1 6-4; Oracle 19c, INSERT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/INSERT.html

### Rule SQL-10 — Justified `ORDER BY`, preserving business order and stable pagination
**Problem**: a sort on a large table without a suitable index can spill to disk.
**Rule**: keep `ORDER BY` only when the order is required; consider an index on the sort key if the sort is frequent, write cost included (see IDX-2). A `UNION` deduplication may use sort or hash — do not conclude that every `ORDER BY` is a mere cost to remove.
**GAIN**: removing an external SORT saves temp I/O. **Estimated with assumptions**.
**Source**: principle, confirmed by EXPLAIN PLAN (SORT ORDER BY operation); Oracle 19c, SELECT — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/SELECT.html
