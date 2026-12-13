# DBMS rules — lean administration

Format: **Problem → Rule → Example → GAIN → Source** (DBA Fundamentals I/II).

---

### Rule SGBD-1 — `EXTENT MANAGEMENT LOCAL` + ASSM tablespaces
**Problem**: `DICTIONARY` generates undo on every extent allocation.
**Rule**: always `LOCAL AUTOALLOCATE` + `SEGMENT SPACE MANAGEMENT AUTO`.
**Example**:
```sql
-- ✅ CREATE TABLESPACE t DATAFILE 't.dbf' SIZE 1G EXTENT MANAGEMENT LOCAL AUTOALLOCATE SEGMENT SPACE MANAGEMENT AUTO;
-- ❌ EXTENT MANAGEMENT DICTIONARY  -- generates undo
```
**GAIN**: zero undo for space management = less I/O. Denser blocks = fewer reads.
**Source**: DBA I 8-12 to 8-14, 9-16: *"Changes to the extent bitmaps do not generate undo information."*

### Rule SGBD-2 — Dedicated, right-sized temporary tablespace
**Problem**: without a dedicated temp tablespace, sorts saturate SYSTEM.
**Rule**: dedicated `DEFAULT TEMPORARY TABLESPACE`, right-sized.
**GAIN**: avoids contention on SYSTEM + wasted space.
**Source**: DBA I 8-18 to 8-22.

### Rule SGBD-3 — Right-sized UNDO
**Problem**: UNDO too small = ORA-01555 (snapshot too old). Too big = wasted disk.
**Rule**: size by transaction volume (Automatic Undo Management).
**GAIN**: avoids costly recalculations (ORA-01555) and waste.
**Source**: DBA I ch.10 (Sizing an UNDO Tablespace).

### Rule SGBD-4 — Up-to-date statistics (`DBMS_STATS`)
**Problem**: stale statistics → optimizer picks bad plans (full scans).
**Rule**: `EXEC DBMS_STATS.GATHER_SCHEMA_STATS(...)` regularly, with `method_opt => 'FOR ALL COLUMNS SIZE AUTO'` and `cascade => TRUE`.
**GAIN**: good plan from the start = no avoidable full scan. *"tables are not analyzed"* = bad plans (b10736 24-77).
**Source**: b10736 ch.13/17.

### Rule SGBD-5 — `EXPLAIN PLAN` before/after any optimization
**Problem**: optimizing blind can make things worse.
**Rule**: always measure the execution plan before and after.
**GAIN**: spot costly operations (FULL, SORT TEMP, bad NESTED LOOPS). FULL → RANGE SCAN on 1M rows = tens of GB of I/O saved.
**Source**: b10736 ch.18-65.

### Rule SGBD-6 — Partition large tables
**Problem**: a query on 100M rows reads everything even if 1% suffices.
**Rule**: partition by range (date) or hash; filter on the partitioning column to trigger pruning.
**GAIN**: partition pruning = only relevant partitions are read. *"dramatically reduces the amount of data retrieved from disk"* (b10736 5-18).
**Source**: b10736 ch.5.

### Rule SGBD-7 — `NOLOGGING` for massive non-critical operations
**Problem**: the redo log slows down massive loads.
**Rule**: `INSERT /*+ APPEND */ ... NOLOGGING` or `CREATE TABLE ... NOLOGGING` for reconstructible data (staging, indexes).
**GAIN**: zero redo = disk I/O saved on large volumes (several GB of redo avoided on 10M rows).
**Source**: DBA II ch.6/19.

### Rule SGBD-8 — Archive/purge cold data into a read-only tablespace
**Problem**: rarely accessed data pollutes active tables and backups.
**Rule**: `ALTER TABLESPACE archive READ ONLY;` for cold data.
**GAIN**: zero redo, excluded from regular backups (less backup storage), less read I/O on active tables.
**Source**: DBA I 8-26.

### Rule SGBD-9 — Limit application round-trips
**Problem**: N individual queries = N network round-trips + N parsings.
**Rule**: prefer queries returning several rows, or stored procedures server-side.
**GAIN**: N round-trips → 1. Network latency and parsing CPU divided by N.
**Source**: DBA II ch.5 (Shared Server).
