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
**Source**: b10736 ch.24.

### RC-2 — The textual form does not set the join order
**Problem**: a subquery in the FROM does not impose the driving table on the optimizer.
**Rule**: study cardinalities, selectivity, statistics and the **plan actually chosen**; the textual form does not determine execution order.
**GAIN**: **unmeasured**; an identical plan before/after is an acceptable outcome.
**Source**: b10736; Oracle, query transformations.

### RC-3 — Sargability before predicate writing order
**Problem**: predicate evaluation order is not guaranteed by the writing order in WHERE.
**Rule**: optimize sargability and study the plan; do not use the order of `AND` to prevent a dangerous conversion.
**GAIN**: **unmeasured**.
**Source**: b10736 ch.22; Oracle, query transformations.

## 2. Physical row structure

### RC-4 — Avoid row chaining and row migration (Oracle)
**Problem**: row > block = chaining (N blocks for 1 row); an UPDATE that grows a row = migration.
**Rule**: PCTFREE adapted to real growth (see essential rule 10); `CLOB` rather than `LONG`. Changing PCTFREE does not instantly reclaim space and does not guarantee zero migration. Distinguish migration from chaining.
**GAIN**: **unmeasured**; measure chaining/migration before/after.
**Source**: DBA I 11-12; Oracle, physical attributes clause.

### RC-5 — Useful projection, no claim about column order
**Problem**: reading unused columns (including LOBs) weighs down transfer and decoding.
**Rule**: project only useful columns. Column order in the table does not guarantee avoiding block reads or LOB loading: distinguish projection, in-row/out-of-row storage and trailing-NULL effects. Split a table only with proven benefit, the join cost evaluated.
**GAIN**: network bytes and client decoding reduced. **Unmeasured** on physical reads.
**Source**: DBA I 9-11/11-12 (block contents).

## 3. Advanced PL/SQL

### RC-6 — `%TYPE` / `%ROWTYPE` to stay aligned with the schema
**Problem**: hard-coded types = implicit conversion if the column type changes.
**Rule**: `v_id emp.empno%TYPE; v_emp emp%ROWTYPE;`
**GAIN**: avoids type errors and implicit conversions. **Unmeasured**.
**Source**: PL/SQL Avancé ch.3.

### RC-7 — Filter server-side (parameterized cursors, set-based queries)
**Problem**: loading a whole table client-side = useless network transfer and memory.
**Rule**: `CURSOR c(p_dept NUMBER) IS SELECT ... FROM emp WHERE deptno = p_dept;` or better, a set-based statement when it preserves the business rules. Distinguish client/server calls from internal PL/SQL calls: a package alone does not cut round-trips, and a server-side PL/SQL cursor does not automatically transfer data to the client.
**GAIN**: only useful rows leave the server. **Estimated with assumptions**.
**Source**: PL/SQL Avancé ch.6.6.

## 4. Hierarchies and aggregates

### RC-8 — `CONNECT BY` for hierarchies (Oracle)
**Problem**: a recursive self-join may multiply reads.
**Rule**: `START WITH ... CONNECT BY PRIOR ...`; do not forbid joins in a hierarchical query. Document roots, cycles and version. No guaranteed scan count.
**GAIN**: **unmeasured**; depends on the plan.
**Source**: Oracle, Hierarchical Queries.

### RC-9 — Materialized views: check eligibility and costs (Oracle)
**Problem**: recomputing an aggregate over a huge volume on every query can be expensive.
**Rule**: check `REFRESH FAST` eligibility, logs, freshness and query rewrite. Account for refresh, storage and writes. No guaranteed "÷ number of reads" gain.
**GAIN**: computed at refresh instead of per query — **estimated with assumptions**, to be measured.
**Source**: b10736 ch.18.

## 5. Structural anti-patterns

| ❌ | ✅ |
|---|---|
| 500-column table | Normalize (Merise), keep business snapshots |
| `LONG` for long text | `CLOB` (locator + separate storage) |
| Systematic `SELECT *` in a frequent view | useful columns |
| Unadapted PCTFREE | PCTFREE per real growth (Oracle) |
| Cursor without WHERE | parameterized cursor or set-based processing |
