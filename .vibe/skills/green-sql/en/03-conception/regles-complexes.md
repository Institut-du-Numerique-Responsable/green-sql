# Complex rules — joins, physical structure, advanced PL/SQL

Format: **Problem → Rule → Example → GAIN → Source**.

---

## 1. Join strategy

### Rule RC-1 — Choose nested loop / hash join / sort merge by volume
**Problem**: the wrong strategy = excessive I/O or CPU.
**Rule**:
- **Nested loop**: small outer table + index on the inner → minimal I/O
- **Hash join**: two big tables without index → one pass each
- **Sort merge**: already sorted data, avoid external sort
**GAIN**: well-indexed nested loop on 10 outer rows = ~10 blocks read. Badly chosen hash join with skew = CPU imbalance.
**Source**: b10736 ch.24 (join methods, 24-66 to 24-77).

### Rule RC-2 — Driving table = the most selective after filters
**Problem**: the table read first determines how many times the following ones are scanned.
**Rule**: put as driving (outer) the table that returns the fewest rows after WHERE.
**Example**:
```sql
-- ✅ if the filter on ol returns only 50 rows out of 10M:
FROM (SELECT * FROM order_line WHERE product_id = 42) ol JOIN orders o ON ...
```
**GAIN**: 1M accesses to the 2nd table → 50. I/O divided by 20 000.
**Source**: b10736 (driving table, join order).

### Rule RC-3 — WHERE order: decreasing selectivity
**Problem**: filtering late = processing useless rows in later steps.
**Rule**: indexed/equality conditions first, ranges next, non-sargable last.
**GAIN**: fewer intermediate rows = less CPU in subsequent joins/sorts/aggregates.
**Source**: b10736 ch.22 (optimizer, predicate evaluation).

## 2. Physical row structure

### Rule RC-4 — Avoid row chaining and row migration
**Problem**: row > block = chaining (N blocks for 1 row); UPDATE that grows a row = migration (I/O + fragmentation).
**Rule**: PCTFREE matched (0 read-only, 20-30% if UPDATEs); LOB rather than LONG; wide columns last.
**GAIN**: no chaining = 1 block per row. No migration = zero row-move I/O.
**Source**: DBA I 11-12: *"LONGs are primarily stored as chained row pieces."*

### Rule RC-5 — Column order: frequent first, LOB last/separated
**Problem**: rarely used columns at the head of the row = read unnecessarily.
**Rule**: frequently filtered/sorted columns first in CREATE TABLE; LOB in a separate table.
**GAIN**: more efficient blocks; LOB not loaded when not needed.
**Source**: DBA I 9-11/11-12 (block contents).

## 3. Advanced PL/SQL

### Rule RC-6 — `%TYPE` / `%ROWTYPE` to avoid implicit conversions
**Problem**: hard-coded types = implicit conversion if the column type changes = index unusable.
**Rule**: `v_id emp.empno%TYPE; v_emp emp%ROWTYPE;`
**GAIN**: preserves index usage, avoids type errors.
**Source**: PL/SQL Avancé ch.3.

### Rule RC-7 — Parameterized cursors: filter server-side
**Problem**: a cursor without WHERE loads the whole table client-side.
**Rule**: `CURSOR c(p_dept NUMBER) IS SELECT * FROM emp WHERE deptno = p_dept;`
**GAIN**: only useful rows leave the server (less network, memory, CPU).
**Source**: PL/SQL Avancé ch.6.6.

## 4. Hierarchies and aggregates

### Rule RC-8 — `CONNECT BY` rather than recursive self-joins
**Problem**: recursive self-join = N reads of the table (N = depth).
**Rule**: `START WITH ... CONNECT BY PRIOR ...` (no join in the SELECT).
**GAIN**: 1 scan instead of N.
**Source**: SQL Avancé ch.2.

### Rule RC-9 — Materialized views for frequent aggregates on large volumes
**Problem**: recomputing an aggregate on 100M rows for every query.
**Rule**: MV with `REFRESH FAST` + `ENABLE QUERY REWRITE` + PCT.
**GAIN**: computed 1× (refresh) instead of N× (queries). I/O and CPU ÷ ~N.
**Source**: b10736 ch.18.

## 5. Structural anti-patterns

| ❌ | ✅ | GAIN |
|---|---|---|
| 500-column table | Normalize (Merise) | less row chaining |
| `LONG` for long text | `CLOB` (locator + separate storage) | random access, no chaining |
| `SELECT *` in a frequent view | useful columns | LOB not loaded |
| PCTFREE=10% on read-only table | PCTFREE=0 | ~10% disk saved |
| Cursor without WHERE | parameterized cursor | less network transfer |
