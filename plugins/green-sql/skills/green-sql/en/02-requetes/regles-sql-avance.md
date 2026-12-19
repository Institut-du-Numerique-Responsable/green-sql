# Advanced SQL rules

Format: **Problem → Rule → Example (❌→✅) → GAIN (with proof status) → Source**.

---

### SA-2 — Multi-level aggregates: targeted `ROLLUP` / `GROUPING SETS` rather than `CUBE` or `UNION ALL`
**Problem**: producing detail and subtotals with several `UNION ALL` queries rereads the source for each query. `CUBE(a,b,c)` computes 2^3 = 8 grouping sets, even if only some are used.
**Rule**: compute the levels in one query: `GROUP BY ROLLUP(deptno, job)` for a hierarchy, `GROUPING SETS ((a,b),(a),(b))` to compute only the levels the business asks for. CUBE on n columns produces 2^n **grouping sets**, not necessarily 2^n scans. `GROUPING(col)` distinguishes a subtotal NULL from a real NULL.
**GAIN**: potentially 1 scan instead of N, and fewer aggregates computed. **Unmeasured** by default.
**Source**: SQL Avancé ch.1.2; Advanced SQL V1 3-6 to 3-22; Oracle 19c, SQL for Aggregation in Data Warehouses — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/sql-aggregation-data-warehouses.html

### SA-6 — `CONNECT BY` for hierarchies (Oracle)
**Problem**: a recursive self-join may multiply reads.
**Rule**: `START WITH ... CONNECT BY PRIOR ...`. Do not forbid joins in a hierarchical query: document roots, cycles and version. A hierarchical query has no guaranteed scan count.
**GAIN**: **unmeasured**; depends on the plan.
**Source**: Oracle, Hierarchical Queries; Oracle 19c, Hierarchical Queries — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Hierarchical-Queries.html

### SA-7 — Set-based UPDATE/DELETE, in the right dialect
**Problem**: a correlated subquery in an UPDATE may run once per row.
**Rule**: write the update as one set-based statement, in the target engine's dialect. Direct joins in `UPDATE`/`DELETE` (`UPDATE ... FROM`, `UPDATE ... JOIN`) vary by engine and, for Oracle, by version: check them on the target. Oracle forms valid on any version: `MERGE INTO ... USING`, or `UPDATE (SELECT ...)` on a key-preserved updatable view. Check that the join source is unique: a non-unique source makes the update non-deterministic or makes it fail.
**Example**:
```sql
-- ❌ UPDATE emp e SET sal = (SELECT s.new_sal FROM sal_upd s WHERE s.empno = e.empno)
--    WHERE e.empno IN (SELECT empno FROM sal_upd);  -- two accesses to sal_upd per row
-- ✅ Oracle: MERGE INTO emp e USING sal_upd s ON (s.empno = e.empno)
--            WHEN MATCHED THEN UPDATE SET e.sal = s.new_sal;
-- ✅ PostgreSQL: UPDATE emp e SET sal = s.new_sal FROM sal_upd s WHERE s.empno = e.empno;
```
**GAIN**: potentially 1 pass instead of N. **Unmeasured**.
**Source**: SQL Avancé ch.3.3/3.4; Oracle, MERGE and UPDATE; Oracle 19c, MERGE — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/MERGE.html; Oracle 19c, Managing Views, Sequences, and Synonyms — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-views-sequences-and-synonyms.html

### SA-8 — SQL that generates SQL via the data dictionary (Oracle)
**Problem**: manual maintenance = repeated queries, human errors.
**Rule**: query `USER_`/`ALL_`/`DBA_` views to generate commands (e.g. statistics collection on tables).
**GAIN**: 1 automated batch instead of N manual commands. **Estimated with assumptions**.
**Source**: SQL Avancé ch.5; Oracle 19c, Data Dictionary and Dynamic Performance Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-dictionary-and-dynamic-performance-views.html

