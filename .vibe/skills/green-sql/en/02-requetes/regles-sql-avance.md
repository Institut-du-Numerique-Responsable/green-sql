# Advanced SQL rules

Format: **Problem → Rule → Example (❌→✅) → GAIN (with proof status) → Source**.

---

### SA-1 — Window functions (`OVER`) instead of self-joins/correlated subqueries
**Problem**: computing rank/average per group via correlated subquery may cost one execution per outer row.
**Rule**: `RANK() OVER (PARTITION BY ... ORDER BY ...)`, `AVG() OVER (...)`, `LAG()`, `LEAD()`. A window may sort and spill to temp: check the cost. For a per-department average, a subquery `e2.deptno = e.deptno` does not match NULL departments while `PARTITION BY deptno` groups them: check `NOT NULL` or adapt the rewrite.
**Example**:
```sql
-- ❌ SELECT e.*, (SELECT AVG(sal) FROM emp e2 WHERE e2.deptno=e.deptno) FROM emp e;
-- ✅ SELECT e.*, AVG(sal) OVER (PARTITION BY deptno) FROM emp e;
```
**GAIN**: potentially 1 pass instead of N. **Unmeasured** by default.
**Source**: SQL Avancé ch.1.3.

### SA-2 — `ROLLUP` / `GROUPING SETS` / `GROUPING()` for multi-level aggregates
**Problem**: producing detail + subtotals with several UNION ALL queries = several scans.
**Rule**: `GROUP BY ROLLUP(deptno, job)` in a single query. `GROUPING(col)` distinguishes a subtotal NULL from a real NULL. CUBE on n columns produces 2^n **grouping sets**, not necessarily 2^n scans.
**GAIN**: potentially 1 scan instead of N. **Unmeasured**.
**Source**: SQL Avancé ch.1.2, Advanced SQL V1 3-6 to 3-22.

### SA-3 — Choose the set operator by semantics, not by reflex
**Problem**: `UNION`, `UNION ALL`, `INTERSECT` and `MINUS` do not have the same row-multiplicity semantics.
**Rule**: `UNION ALL` if duplicates are impossible or acceptable; change `UNION` only if the required multiplicity allows it. `ORDER BY` only at the end of the compound query.
**GAIN**: removes a deduplication when not required. **Estimated with assumptions**.
**Source**: SQL Avancé 4.2, 4.5.1.

### SA-4 — Subqueries: choose by semantics and plan, no universal hierarchy
**Problem**: `EXISTS`, `IN` and correlated subqueries are not interchangeable: `IN` and `EXISTS` may become the same semi-join; `EXISTS` may be correlated; `SELECT 1` expresses intent, not a guaranteed gain. `NOT IN` and `NOT EXISTS` are not equivalent when NULLs are possible.
**Rule**: existence → `EXISTS (SELECT 1 ...)`; factorize → `WITH`; avoid correlated → join when semantics allow. Always compare plans.
**GAIN**: **unmeasured**; depends on the plan actually chosen.
**Source**: Advanced SQL V1 ch.4; Oracle, query transformations.

### SA-5 — `WITH` (CTE) to factorize, no guarantee of single evaluation
**Problem**: a costly block may be recomputed at each occurrence if inlined.
**Rule**: `WITH name AS (...) SELECT ... FROM name ...` — the CTE may be merged or materialized depending on engine and plan.
**GAIN**: **unmeasured**; check effective recomputations.
**Source**: Advanced SQL V1 4-26.

### SA-6 — `CONNECT BY` for hierarchies (Oracle)
**Problem**: a recursive self-join may multiply reads.
**Rule**: `START WITH ... CONNECT BY PRIOR ...`. Do not forbid joins in a hierarchical query: document roots, cycles and version. A hierarchical query has no guaranteed scan count.
**GAIN**: **unmeasured**; depends on the plan.
**Source**: Oracle, Hierarchical Queries.

### SA-7 — Set-based UPDATE/DELETE, with the right dialect
**Problem**: a correlated subquery in an UPDATE may run per row.
**Rule**: `UPDATE ... FROM` (join) or `UPDATE (SELECT ...)` set-based — give a dialect/version for each example; do not present `UPDATE ... FROM` as generic Oracle syntax (not supported in Oracle 9i/19c). Check updatable-view constraints and `MERGE`.
**GAIN**: potentially 1 pass instead of N. **Unmeasured**.
**Source**: SQL Avancé ch.3.3/3.4.

### SA-8 — SQL that generates SQL via the data dictionary
**Problem**: manual maintenance = repeated queries, human errors.
**Rule**: query `USER_`/`ALL_`/`DBA_` views to generate commands (e.g. statistics collection on tables).
**GAIN**: 1 automated batch instead of N manual commands. **Estimated with assumptions**.
**Source**: SQL Avancé ch.5.

### SA-9 — Compound queries: think semantics before physical order
**Problem**: parenthesizing a selective subset does not force an execution order — parentheses first define the logical expression and may change the result.
**Rule**: do not infer a physical order from the textual form. Optimize sargability and study the plan; do not use the order of `AND` to prevent a dangerous conversion.
**GAIN**: **unmeasured**.
**Source**: SQL Avancé 4.5.1; Oracle, query transformations.
