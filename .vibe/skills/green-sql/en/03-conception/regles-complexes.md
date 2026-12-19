# Complex rules — Joins, physical structure, advanced PL/SQL

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.

---

## 1. Join strategy

### RC-1 — Choose nested loop / hash join / sort merge on real volumes
**Problem**: the wrong strategy = excessive I/O or CPU.
**Rule**:
- **Nested loop**: small outer table + index on the inner
- **Hash join**: two large volumes without a suitable index
- **Sort merge**: already sorted data
**GAIN**: choices depend on post-filter volumes, distribution, memory, access paths and statistics — do not infer "10 outer rows = 10 blocks read". **Unmeasured** without a plan.
**Source**: b10736 ch.24 (join methods, 24-66 to 24-77); Oracle 19c, Joins — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/joins.html

### RC-2 — The textual form does not set the join order
**Problem**: a subquery in the FROM does not impose the driving table on the optimizer.
**Rule**: study cardinalities, selectivity, statistics and the **plan actually chosen**; the textual form does not determine execution order.
**Example**:
```sql
-- The filter on ol reduces rows, but the plan decides the actual order:
FROM (SELECT * FROM order_line WHERE product_id = 42) ol JOIN orders o ON ...
```
**GAIN**: **unmeasured**; an identical plan before/after is an acceptable outcome.
**Source**: b10736 (driving table, join order); Oracle, query transformations; Oracle 19c, Query Optimizer Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/query-optimizer-concepts.html

### RC-3 — Make filters sargable, without relying on written order
**Problem**: a function applied to the column (`TO_CHAR(created_at,'YYYY') = '2026'`) or a leading wildcard (`LIKE '%gmail%'`) prevents range access on a B-tree index: likely full scan. The written order of predicates and parentheses do not set evaluation order: they define the logical expression and can change the result.
**Rule**: write conditions so an index can serve them (equality or range directly on the column). For date ranges, use a half-open interval. On a column with a time zone, the bounds follow the session time zone: write the zone in the literal if the business targets a specific one. A leading wildcard does not become sargable with a function-based index: it needs a trigram index for an arbitrary substring (`pg_trgm` on PostgreSQL), a full-text index (Oracle Text, MySQL FULLTEXT) if the business searches whole words, or a need revised with the business; do not rewrite it as an equality without business approval. Do not rely on `AND` order to prevent a dangerous conversion. Study the plan.
**Example**:
```sql
-- ❌ WHERE TO_CHAR(created_at,'YYYY') = '2026'   -- full scan
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN**: full scan → possible index range scan, which reads only a fraction of the table if the predicate is selective. **Estimated with assumptions**: depends on selectivity and on the index the optimizer picks. Do not claim guaranteed index use.
**Source**: b10736 ch.22; SQL Avancé 4.5.1; Oracle, query transformations; Oracle 19c, Optimizer Access Paths — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/optimizer-access-paths.html

## 2. Physical row structure

### RC-4 — PCTFREE adapted to real growth: avoid row migration and row chaining (Oracle)
**Problem**: a PCTFREE too low on a table whose UPDATEs grow rows causes migrations; a PCTFREE too high wastes storage. A row larger than a block is chained over N blocks.
**Rule**: adapt PCTFREE to the real growth profile; `CLOB` rather than `LONG`. Changing PCTFREE does not reclaim space instantly and does not guarantee zero migration. Distinguish row migration from row chaining. Under ASSM, `PCTUSED` does not play the same role (SGBD-1).
**GAIN**: **unmeasured**. An adapted PCTFREE reduces observed migrations; measure migrations and chaining before/after.
**Source**: DBA I 9-13/9-14, 11-12; Oracle, physical attributes clause; Oracle 19c, Logical Storage Structures — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/logical-storage-structures.html; Oracle 19c, physical_attributes_clause — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/physical_attributes_clause.html

## 3. Advanced PL/SQL (Oracle)

### RC-6 — `%TYPE` / `%ROWTYPE` to stay aligned with the schema (Oracle)
**Problem**: hard-coded types = implicit conversion if the column type changes.
**Rule**: `v_id emp.empno%TYPE; v_emp emp%ROWTYPE;`
**GAIN**: avoids type errors and implicit conversions. **Unmeasured**.
**Source**: PL/SQL Avancé ch.3; Oracle 19c, %TYPE Attribute — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/TYPE-attribute.html; Oracle 19c, %ROWTYPE Attribute — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/ROWTYPE-attribute.html

### RC-7 — Filter server-side (parameterized cursors, set-based queries) (Oracle)
**Problem**: loading a whole table client-side = useless network transfer and memory.
**Rule**: `CURSOR c(p_dept NUMBER) IS SELECT ... FROM emp WHERE deptno = p_dept;` or better, a set-based statement when it preserves the business rules. Distinguish client/server calls from internal PL/SQL calls: a package alone does not cut round-trips, and a server-side PL/SQL cursor does not automatically transfer data to the client.
**GAIN**: only useful rows leave the server. **Estimated with assumptions**.
**Source**: PL/SQL Avancé ch.6.6; Oracle 19c, Cursors Overview — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/cursors-overview.html; Oracle 19c, Advantages of PL/SQL — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/advantages-pl-sql.html

## 4. Structural anti-patterns

| ❌ | ✅ |
|---|---|
| 500-column table | Normalize (Merise), keep business snapshots |
| `LONG` for long text | `CLOB` (locator + separate storage) |
| Systematic `SELECT *` in a frequent view | useful columns |
| Unadapted PCTFREE | PCTFREE per real growth (Oracle) |
| Cursor without WHERE | parameterized cursor or set-based processing |
