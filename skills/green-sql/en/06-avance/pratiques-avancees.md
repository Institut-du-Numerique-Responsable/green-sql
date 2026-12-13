# Advanced practices — Oracle 9i / Merise / Supinfo courses

Format: **Problem → Rule → Example → GAIN → Source**.

---

### PA-1 — `GROUPING SETS` rather than `CUBE` when not all groupings are useful
**Problem**: `CUBE(a,b,c)` computes 2^3=8 groupings; `UNION ALL` of 3 queries = 3 scans.
**Rule**: `GROUP BY GROUPING SETS ((a,b,c),(a,b),(a))` — one pass, only the useful levels.
**GAIN**: 1 scan instead of 2^N aggregates or N scans. CUBE on 5 columns = 32 computations; targeted GROUPING SETS = 3.
**Source**: Advanced SQL V1 3-13: *"Only one pass over the base table is required."*

### PA-2 — Composite columns `(b,c)` in ROLLUP/CUBE
**Problem**: classic ROLLUP computes useless intermediate aggregates on each sub-level.
**Rule**: `ROLLUP(a, (b,c), d)` treats (b,c) as a unit → skips levels between b and c.
**GAIN**: fewer aggregate rows produced = less compute and transfer.
**Source**: Advanced SQL V1 3-17.

### PA-3 — PCTFREE/PCTUSED/ASSM: smart block-space management
**Problem**: wasted reserved space (PCTFREE=10% on a read-only table) or row migration (PCTFREE too low).
**Rule**: PCTFREE=0 read-only; 20-30% if frequent UPDATEs; ASSM everywhere.
**GAIN**: PCTFREE=0 on 10 GB ≈ 1 GB saved. No row migration = zero row-move I/O.
**Source**: DBA I 9-13 to 9-18.

### PA-4 — `INITRANS`/`MAXTRANS` for per-block concurrency
**Problem**: INITRANS=1 by default → dynamic slot allocation if >1 concurrent transaction on the block.
**Rule**: raise INITRANS (e.g. 3-8) on high-write-concurrency tables.
**GAIN**: less dynamic reallocation = denser blocks = less I/O.
**Source**: DBA I 9-13.

### PA-5 — External tables
**Problem**: loading a flat file into a table = double storage + load I/O.
**Rule**: `ORGANIZATION EXTERNAL` to read the file directly.
**GAIN**: zero copy into the DB, zero load I/O for a one-off job.
**Source**: Advanced SQL V1 6-18 to 6-23.

### PA-6 — Database Resource Manager
**Problem**: one user/batch can monopolize all CPU.
**Rule**: create a resource plan with `CPU_P1` (e.g. 30%) per consumer group.
**GAIN**: capped CPU consumption = no need to oversize the server.
**Source**: DBA I 14-28 to 14-30.

### PA-7 — Oracle Shared Server
**Problem**: N connections = N dedicated processes = N × PGA in memory.
**Rule**: Shared Server mode (shared process pool) for many short connections.
**GAIN**: total memory = shared pool instead of N × PGA. On 1000 connections: ~90% of PGA saved.
**Source**: DBA II ch.5.

### PA-8 — GTT (Global Temporary Tables)
**Problem**: recomputing an intermediate result on every query = re-scan of the big source table.
**Rule**: `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` to store the intermediate result per session.
**GAIN**: 1 scan of the source → N reads of the (much smaller) GTT.
**Source**: DBA I 11-17.

### PA-9 — Sargability (anti-pattern table)
**Problem**: function/leading wildcard on an indexed column = unusable index = full scan.
**Rule**: see table in regles-complexes #9 (FR) / RC-3.
**GAIN**: full scan (100% of table) → index scan (<1% of table). On 10M rows: ~10 GB → MB of I/O.
**Source**: cross-cutting.

### PA-10 — No implicit type conversion
**Problem**: `WHERE id = '123'` (id NUMBER) → Oracle converts the column → index unusable.
**Rule**: always compare with the correct type (`id = 123`).
**GAIN**: index usable = minimal I/O.
**Source**: Intro SQL I/II.

### PA-11 — Read-only tablespace for archives
**Problem**: cold data in active tables = bigger backups + useless I/O.
**Rule**: `ALTER TABLESPACE archive READ ONLY;` + exclude from backups.
**GAIN**: zero redo, reduced backup storage, lighter active tables.
**Source**: DBA I 8-26.

### PA-12 — `TRUNCATE` rather than `DELETE`
**Problem**: `DELETE FROM t` = redo/undo per row + space not freed.
**Rule**: `TRUNCATE TABLE t;` (DDL, frees space immediately).
**GAIN**: minimal I/O + disk space freed = reusable without file extension.
**Source**: DBA I 11-24.
