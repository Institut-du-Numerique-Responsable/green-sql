# Essential rules — Top 25 of SQL/DBMS eco-design

25 rules with maximum environmental impact, ranked by priority.
Format: **Problem → Rule → Example → GAIN → Source**.

---

## TIER 1 — Impact 🔥 (apply systematically)

### Rule 1 — Never `SELECT *`
**Problem**: reads every column, including unused BLOB/CLOB/JSON, increasing disk I/O and network transfer.
**Rule**: explicitly list only the columns the application uses.
**Example**:
```sql
-- ❌ SELECT * FROM orders;  -- also loads raw_payload, internal_notes...
-- ✅ SELECT id, status, total_amount, created_at FROM orders;
```
**GAIN**: disk I/O and bandwidth reduced 10× to 1000× depending on table width (a 1 MB BLOB column × 1000 rows = 1 GB transferred for nothing).
**Source**: fundamental principle, DBA I ch.9 (block contents).

### Rule 2 — Keep filters sargable (no function on indexed columns)
**Problem**: `WHERE UPPER(email) LIKE '%gmail%'` blocks any index → full table scan.
**Rule**: write conditions so an index can be used (equality/range directly on the column).
**Example**:
```sql
-- ❌ WHERE TO_CHAR(created_at,'YYYY') = '2026'   -- full scan
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN**: full scan (100% of table read) → index range scan (<1% of table). On 10M rows: ~10 GB of I/O → a few MB.
**Source**: practices-avancees #9 (sargability), b10736 ch.22.

### Rule 3 — `EXISTS (SELECT 1 ...)` instead of `IN` or correlated subquery
**Problem**: `IN` evaluates the whole subquery; a correlated subquery runs once PER outer row.
**Rule**: for existence tests, use `EXISTS` with `SELECT 1` (constant, not a column).
**GAIN**: N subquery executions → early stop at first match.
**Source**: Advanced SQL V1 4-19: *"it is faster to select a constant than a column"*.

### Rule 4 — Normalized schema (Merise), no redundancy
**Problem**: duplicated data = extra storage + multiple writes + inconsistency risk.
**Rule**: apply Merise normalization rules (primary key, no partial/transitive dependency).
**GAIN**: stored volume reduced accordingly; each update touches a single row.
**Source**: Merise ch.3.2 (normalization rules).

### Rule 5 — Index only what matters, drop unused indexes
**Problem**: every index slows INSERT/UPDATE/DELETE (maintenance = redo I/O) and uses disk.
**Rule**: index columns frequent in WHERE/JOIN/ORDER BY and foreign keys; audit and drop unused indexes.
**GAIN**: each index removed = faster writes + freed disk. An index on a never-filtered column = 100% cost, 0% benefit.
**Source**: DBA I ch.12-14 (guidelines), 12-30 (unused indexes).

---

## TIER 2 — Impact ⚡ (strong)

### Rule 6 — `WITH` clause to factorize
**Problem**: a costly block repeated twice is recomputed twice.
**Rule**: declare the block in a `WITH` so it is evaluated only once.
**GAIN**: 2 evaluations → 1. CPU and temp I/O divided by the number of occurrences.
**Source**: Advanced SQL V1 4-26.

### Rule 7 — `UNION ALL` instead of `UNION`
**Problem**: `UNION` sorts and deduplicates the whole result.
**Rule**: use `UNION ALL` when duplicates are impossible or acceptable.
**GAIN**: removes a full sort + hash dedup (CPU + temp I/O).
**Source**: SQL Avancé ch.4.2.

### Rule 8 — `GROUPING SETS` instead of `CUBE` when not all groupings are useful
**Problem**: `CUBE(a,b,c)` computes 2^3 = 8 groupings even if only 3 are useful.
**Rule**: use `GROUPING SETS ((a,b),(a),(b))` to compute only the needed levels, in a single pass.
**GAIN**: 1 table scan instead of 2^N computed aggregations. CUBE on 5 columns = 32 aggregates; targeted GROUPING SETS = 3.
**Source**: Advanced SQL V1 3-13: *"Only one pass over the base table is required."*

### Rule 9 — ASSM on every tablespace
**Problem**: manual free-list management wastes space and creates contention.
**Rule**: create tablespaces with `SEGMENT SPACE MANAGEMENT AUTO`.
**GAIN**: denser blocks (less wasted space) = fewer blocks read for the same data. Better concurrent INSERT performance.
**Source**: DBA I 9-16 to 9-18.

### Rule 10 — PCTFREE matched to the table profile
**Problem**: PCTFREE=10% default reserves space even on read-only tables (waste); too low = row migration (I/O).
**Rule**: PCTFREE=0 on read-only tables; raise (20-30%) if many UPDATEs grow rows.
**GAIN**: PCTFREE=0 on a 10 GB table ≈ 1 GB saved. PCTFREE matched = zero row migration = zero row-move I/O.
**Source**: DBA I 9-13/9-14.

### Rule 11 — `BULK COLLECT` + `FORALL` in PL/SQL
**Problem**: one FETCH or INSERT per row = 1 SQL↔PL/SQL context switch per row (CPU-heavy).
**Rule**: read in bulk (`BULK COLLECT INTO`) and write in bulk (`FORALL`).
**GAIN**: N context switches → 2. On 100k rows: 100 000 → 2.
**Source**: PL/SQL principle.

### Rule 12 — Batch COMMIT in PL/SQL
**Problem**: one COMMIT per row = redo/undo disk I/O per iteration. One giant transaction = huge undo.
**Rule**: COMMIT every N records (e.g. 1000), neither per-row nor never.
**GAIN**: 100 000 COMMITs → 100 = 1000× less redo/undo I/O.
**Source**: PL/SQL Avancé ch.3.5.

### Rule 13 — External tables for one-off file processing
**Problem**: loading a CSV into a table = double storage + expensive load phase.
**Rule**: use `ORGANIZATION EXTERNAL` to read the file directly without loading it.
**GAIN**: zero copy into the DB, zero load I/O for a one-off job.
**Source**: Advanced SQL V1 ch.6-18 to 6-23.

### Rule 14 — `TRUNCATE` instead of `DELETE FROM` to empty a table
**Problem**: `DELETE` removes row by row (redo/undo per row) and keeps the high-water mark (space not freed).
**Rule**: `TRUNCATE TABLE t;` to empty completely.
**GAIN**: minimal I/O (DDL), disk space freed immediately.
**Source**: DBA I ch.11-24.

### Rule 15 — Tight data types + `NOT NULL`
**Problem**: `VARCHAR2(4000)` for a name, `NUMBER(38)` for an age → longer rows = fewer rows per block.
**Rule**: use the smallest sufficient type. `DATE` (7 bytes) rather than a string for dates.
**GAIN**: rows 2× shorter = 2× more rows per disk block = 2× less I/O for the same data volume.
**Source**: regles-schema #4.

---

## TIER 3 — Impact ✅ (context-dependent)

### Rule 16 — Read-only tablespace for archives
**GAIN**: excluded from backups (less backup storage), zero redo/undo (no writes).
**Source**: DBA I 8-26.

### Rule 17 — Resource Manager to cap CPU per group
**GAIN**: prevents one batch from monopolizing the server; no need to oversize hardware.
**Source**: DBA I ch.14-28.

### Rule 18 — Shared Server for many short connections
**GAIN**: shared PGA pool instead of N dedicated processes.
**Source**: DBA II ch.5.

### Rule 19 — GTT (Global Temporary Tables) for intermediate results
**GAIN**: avoids re-scanning the big source table for each query on the intermediate result.
**Source**: DBA I ch.11-17.

### Rule 20 — Multitable INSERT for ETL
**GAIN**: source read once instead of N (vs N separate INSERT...SELECT).
**Source**: Advanced SQL V1 6-4.

### Rule 21 — `NOLOGGING` for massive operations on reconstructible data
**GAIN**: zero redo log = disk I/O saved on large volumes.
**Source**: DBA II ch.6/19.

### Rule 22 — Partition large tables
**GAIN**: partition pruning = only relevant partitions are read.
**Source**: b10736 ch.5: *"dramatically reduces the amount of data retrieved from disk"*.

### Rule 23 — No implicit type conversion
**Problem**: `WHERE id = '123'` (id NUMBER) → conversion on the column → index unusable.
**GAIN**: index usable = minimal I/O vs full scan.
**Source**: Intro SQL I/II.

### Rule 24 — Up-to-date statistics (`DBMS_STATS`)
**GAIN**: good execution plan from the start = no avoidable full scans.
**Source**: b10736 ch.13/17.

### Rule 25 — `EXTENT MANAGEMENT LOCAL` tablespaces
**GAIN**: bitmaps generate no undo (vs DICTIONARY) = less undo I/O.
**Source**: DBA I 8-12 to 8-14.

---

## Anti-patterns to ban

| ❌ | ✅ |
|---|---|
| `SELECT *` | only the columns you need |
| `WHERE UPPER(col) LIKE '%x%'` | sargable condition or functional index |
| Correlated subquery | join or EXISTS |
| COMMIT inside a loop | batch COMMIT |
| Row-by-row cursor + DML | BULK COLLECT + FORALL |
| Index on every column | targeted indexes + audit |
| `UNION` when `UNION ALL` suffices | `UNION ALL` |
| `CUBE` when 3/8 groupings useful | `GROUPING SETS` |
| `DELETE FROM t` to empty | `TRUNCATE TABLE t` |
| Unjustified denormalization | normalize |
