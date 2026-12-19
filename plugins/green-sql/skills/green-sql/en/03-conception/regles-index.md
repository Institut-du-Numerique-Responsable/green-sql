# Index rules — Lean data access

Format: **Problem → Rule → Example → GAIN (with proof status) → Source** (DBA Fundamentals I ch.12).

---

### Rule IDX-1 — Choose B-tree vs Bitmap per case (bitmap: Oracle)
**Problem**: the wrong index type = poor performance or contention.
**Rule**:
- **B-tree**: high cardinality, ranges (`BETWEEN`, `>`), `ORDER BY`, OLTP
- **Bitmap**: low cardinality, data warehouse, read-only. A persistent index specific to Oracle: PostgreSQL and MySQL have none
**GAIN**: B-tree on a high-cardinality column = O(log n) access. Bitmap in concurrent OLTP = locking and costly rebuilds. **Estimated with assumptions** depending on load.
**Source**: DBA I 12-5 to 12-9; Oracle 19c, Indexes and Index-Organized Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/indexes-and-index-organized-tables.html

### Rule IDX-2 — Index by predicate selectivity, not by principle
**Problem**: each index slows writes (maintenance = redo) and takes disk — but a rare value, a composite index, a constraint or a covering query can justify an index even on a small table or a low-cardinality column.
**Rule**: index columns frequent in `WHERE`/`JOIN`/`ORDER BY` and required constraints. Distinguish **column cardinality** from **predicate selectivity**. Do not ban all indexes on small tables or 2-value columns: a rare-value predicate can justify them.
**Example**:
```sql
-- ✅ CREATE INDEX idx_emp_dept ON emp(deptno);  -- if WHERE deptno is frequent AND selective
```
**GAIN**: each useless index = write cost with no benefit. **Unmeasured** by default.
**Source**: DBA I 12-14 (guidelines); Oracle 19c, Managing Indexes — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-indexes.html

### Rule IDX-3 — Drop an index only on proof
**Problem**: a never-used index consumes storage and slows writes — but observed non-use does not prove uselessness.
**Rule**: audit usage with the engine's view (Oracle: `DBA_OBJECT_USAGE` if `MONITORING USAGE` tracking is already on, `V$OBJECT_USAGE` before 12c; PostgreSQL: `pg_stat_user_indexes.idx_scan`; MySQL: `sys.schema_unused_indexes`), checking the **observation window**, rare jobs, PK/UNIQUE constraints, FK dependencies and concurrency. Propose a drop with proof, validation and rollback; **never run a DROP INDEX during an audit**.
**GAIN**: freed disk + faster writes, once proven. **Unmeasured**: measure index size and write cost before/after.
**Source**: DBA I 12-30; Oracle, DBA_OBJECT_USAGE — https://docs.oracle.com/en/database/oracle/oracle-database/19/refrn/DBA_OBJECT_USAGE.html; PostgreSQL, Cumulative Statistics System — https://www.postgresql.org/docs/current/monitoring-stats.html; MySQL, schema_unused_indexes — https://dev.mysql.com/doc/refman/8.4/en/sys-schema-unused-indexes.html

### Rule IDX-4 — Rebuild/Coalesce only when the problem is measured (Oracle)
**Problem**: after many DELETE/INSERT, an index may be fragmented (partially empty blocks).
**Rule**: do not prescribe periodic REBUILD/COALESCE by default. Measure the problem, recoverable space and operation costs/constraints (including ONLINE support per version). A fill factor alone does not justify a rebuild.
**GAIN**: **unmeasured**; decide on measurements.
**Source**: DBA I 12-22 to 12-25; Oracle 19c, Managing Indexes — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-indexes.html

### Rule IDX-5 — Evaluate foreign-key indexing per engine
**Problem**: without an index on the FK, some parent-table operations can lock the child table broadly.
**Rule**: do not prescribe "always index FKs". Evaluate per engine, parent/child DML volume, contention, and an already-present composite index (a covered FK must not trigger a duplicate). Explain Oracle specifics without claiming identical locking in every engine. For Oracle, the documentation recommends indexing FKs, except when the parent key is never updated or deleted.
**GAIN**: improved availability when justified. **Unmeasured** by default.
**Source**: DBA I ch.13, Advanced SQL V1 ch.6; Oracle 19c, Data Integrity — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-integrity.html

### Rule IDX-6 — Function-based index for equality on an expression
**Problem**: `WHERE UPPER(last_name) = 'SMITH'` cannot use a plain B-tree index.
**Rule**: create a function-based index `CREATE INDEX ... ON emp(UPPER(last_name))` — this helps an **equality** on `UPPER(col)`, but does not automatically turn `LIKE '%text%'` into a selective B-tree lookup. Preserve case, accents and search semantics.
**GAIN**: full scan → possible index range scan on the expression. **Estimated with assumptions**.
**Source**: Advanced SQL V1 6-24; Oracle 19c, CREATE INDEX — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/CREATE-INDEX.html

### Rule IDX-7 — Covering index, counting the write cost
**Problem**: reading the table on top of the index = index + table access per row.
**Rule**: include in the index the columns the query needs (index-only scan) — a covering access is not systematically "2 I/O → 1". Include write and storage cost. In an Oracle B-tree `(deptno, sal)`, rows where **all** keys are NULL are absent from the index: do not guarantee an index-only scan without a plan and suitable constraints.
**Example**:
```sql
-- ✅ CREATE INDEX idx_emp_dept_sal ON emp(deptno, sal);
--    SELECT deptno, SUM(sal) FROM emp GROUP BY deptno;  -- may read only the index
```
**GAIN**: potentially zero table access. **Unmeasured** without a plan.
**Source**: Oracle principle, DBA I ch.12; Oracle 19c, Indexes and Index-Organized Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/indexes-and-index-organized-tables.html
