# Index rules — lean data access

Format: **Problem → Rule → Example → GAIN → Source** (DBA Fundamentals I ch.12).

---

### Rule IDX-1 — Choose B-tree vs Bitmap by case
**Problem**: wrong index type = poor performance or contention.
**Rule**:
- **B-tree**: high cardinality, ranges (`BETWEEN`, `>`), `ORDER BY`, OLTP
- **Bitmap**: low cardinality (few distinct values), data warehouse, read-only
**GAIN**: B-tree on a high-cardinality column = O(log n) access. Bitmap in concurrent OLTP = locks and costly rebuilds.
**Source**: DBA I 12-5 to 12-9.

### Rule IDX-2 — Index only what is used
**Problem**: every index slows writes (maintenance = redo I/O) and uses disk.
**Rule**: index only columns frequent in `WHERE`/`JOIN`/`ORDER BY`, foreign keys, selective columns. NOT small tables, NOT low-selectivity columns (except bitmap in DW).
**Example**:
```sql
-- ✅ CREATE INDEX idx_emp_dept ON emp(deptno);  -- if WHERE deptno frequent
-- ❌ CREATE INDEX idx_emp_sex ON emp(sex);    -- 2 values = not selective in OLTP
```
**GAIN**: each useless index = 100% write cost, 0% read benefit.
**Source**: DBA I 12-14 (guidelines).

### Rule IDX-3 — Drop unused indexes
**Problem**: an index never used by the optimizer consumes storage and slows writes.
**Rule**: audit regularly (`V$OBJECT_USAGE`, usage stats) and `DROP INDEX` the unused ones.
**GAIN**: freed disk space + faster writes. Out of 1000 indexes with 200 unused: 20% of write I/O saved.
**Source**: DBA I 12-30.

### Rule IDX-4 — Rebuild / Coalesce fragmented indexes
**Problem**: after many DELETE/INSERT, the index is fragmented (partially empty blocks).
**Rule**: `ALTER INDEX ... REBUILD ONLINE` or `COALESCE` periodically.
**GAIN**: compact index = fewer blocks read per query. A 2× less fragmented index = 2× less I/O.
**Source**: DBA I 12-22 to 12-25.

### Rule IDX-5 — Index foreign keys
**Problem**: without an index on the FK, a delete on the parent locks the whole child table.
**Rule**: always index foreign keys.
**GAIN**: avoids full-table locks on big child tables = availability + less contention.
**Source**: DBA I ch.13, Advanced SQL V1 ch.6.

### Rule IDX-6 — Functional index for expression filters
**Problem**: `WHERE UPPER(last_name) = 'SMITH'` cannot use a regular index.
**Rule**: create a functional index `CREATE INDEX ... ON emp(UPPER(last_name))`.
**GAIN**: full scan → index range scan on the expression.
**Source**: Advanced SQL V1 6-24.

### Rule IDX-7 — Covering index
**Problem**: reading the table in addition to the index = 2 I/O per row (index + table).
**Rule**: include in the index all columns needed by the query (index-only scan).
**Example**:
```sql
-- ✅ CREATE INDEX idx_emp_dept_sal ON emp(deptno, sal);
--    SELECT deptno, SUM(sal) FROM emp GROUP BY deptno;  -- reads only the index
```
**GAIN**: index-only scan = zero table access = I/O divided by 2 (or more).
**Source**: Oracle principle, DBA I ch.12.
