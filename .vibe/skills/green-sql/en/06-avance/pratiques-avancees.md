# Advanced practices — Oracle 9i / Merise / Supinfo courses

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.

---

### PA-1 — Targeted `GROUPING SETS` rather than systematic `CUBE`
**Problem**: `CUBE(a,b,c)` computes 2^3=8 **grouping sets**; that is not necessarily 2^3 scans.
**Rule**: `GROUP BY GROUPING SETS ((a,b,c),(a,b),(a))` — one pass, only useful levels. Preserve business levels and use `GROUPING()` to tell a real NULL from a subtotal NULL.
**GAIN**: fewer aggregates computed. **Unmeasured** by default.
**Source**: Advanced SQL V1 3-13.

### PA-2 — Composite columns `(b,c)` in ROLLUP/CUBE
**Problem**: classic ROLLUP computes useless intermediate aggregates on each sub-level.
**Rule**: `ROLLUP(a, (b,c), d)` treats (b,c) as a unit.
**GAIN**: fewer aggregate rows produced. **Estimated with assumptions**.
**Source**: Advanced SQL V1 3-17.

### PA-3 — PCTFREE/PCTUSED/ASSM: adapt to reality (Oracle)
**Problem**: wasted reserved space or row migration depending on the profile.
**Rule**: PCTFREE adapted to real growth (see essential rule 10); ASSM on compatible tablespaces only. Under ASSM, `PCTUSED` does not play the same role.
**GAIN**: **unmeasured**; measure migrations/chaining before/after.
**Source**: DBA I 9-13 to 9-18.

### PA-4 — `INITRANS` per real concurrency (Oracle)
**Problem**: INITRANS reserves space for concurrency in the block and may reduce room for data; it does not automatically densify blocks.
**Rule**: raise INITRANS on highly concurrent write tables, documenting ITL expectations. `MAXTRANS` is a legacy setting ignored in the modern versions concerned.
**GAIN**: less dynamic ITL reallocation. **Unmeasured** by default.
**Source**: DBA I 9-13; Oracle, physical attributes clause.

### PA-5 — External tables: real reads, not a free copy (Oracle)
**Problem**: reading a flat file without loading it into a table.
**Rule**: `ORGANIZATION EXTERNAL` avoids the persistent copy but generates **real reads** on the file at each access.
**GAIN**: zero copy in the database; external read cost to measure. **Unmeasured**.
**Source**: Advanced SQL V1 6-18 to 6-23.

### PA-6 — Database Resource Manager: document the target version's mechanism (Oracle)
**Problem**: one user/batch can monopolize the CPU.
**Rule**: create a resource plan with `CPU_P1` per consumer group — an allocated CPU share is not automatically a hard cap: describe the sharing/limiting mechanism of the target version.
**GAIN**: better CPU distribution. **Unmeasured**.
**Source**: DBA I 14-28 to 14-30.

### PA-7 — Shared Server: distinguish PGA/UGA/SGA (Oracle)
**Problem**: N connections = N dedicated processes = N × PGA in memory.
**Rule**: Shared Server mode for many short connections — distinguish PGA, UGA and SGA; remove any universal percentage (e.g. "90% PGA saved"). Also compare with application pooling and load constraints.
**GAIN**: process memory replaced by a shared pool. **Estimated with assumptions**.
**Source**: DBA II ch.5.

### PA-8 — GTT: population cost and cleanup (Oracle)
**Problem**: recomputing an intermediate result on every query.
**Rule**: `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` — account for population cost, temp/undo, duration (session or transaction) and cleanup with pooling. Reusing a result is not free.
**GAIN**: potentially fewer re-scans of the source. **Unmeasured**.
**Source**: DBA I 11-17.

### PA-9 — Sargability (anti-patterns)
**Problem**: function/leading wildcard on an indexed column = unusable B-tree index = full scan.
**Rule**: write sargable predicates; for `LIKE '%paid%'` do not rewrite to an equality without business agreement. See regles-complexes.md.
**GAIN**: full scan → possible index range scan. **Estimated with assumptions**.
**Source**: cross-cutting.

### PA-10 — NUMBER vs string comparisons: inspect the plan (Oracle)
**Problem**: an implicit conversion may prevent index use — but Oracle does not systematically convert the numeric column.
**Rule**: use correctly typed binds, inspect the plan predicates, explicitly handle text-column-to-NUMBER conversions and data errors.
**GAIN**: potentially usable index. **Unmeasured** by default.
**Source**: Intro SQL I/II; Oracle, Data Types.

### PA-11 — Archives: initial backup required (Oracle)
**Problem**: cold data in active tables.
**Rule**: `ALTER TABLESPACE archive READ ONLY` does not dispense with an initial backup and a verified restore strategy; do not announce "backup excluded" as an automatic effect. READ ONLY neither moves nor purges data from an active table.
**GAIN**: **unmeasured**; depends on the backup policy.
**Source**: DBA I 8-26.

### PA-12 — `TRUNCATE`: DDL with transactional effects, authorization required (Oracle)
**Problem**: `DELETE FROM t` = redo/undo per row. But `TRUNCATE` is a DDL: not the same triggers/constraints as DELETE, no simple ROLLBACK.
**Rule**: do not automatically replace DELETE with TRUNCATE. Check FKs, privileges, rollback need, scope and **authorization**. Distinguish reusable space in the tablespace from file size returned to the OS. Do not generalize to PostgreSQL.
**GAIN**: minimal I/O on the deleted volume. **Unmeasured**; do not guarantee "space freed immediately" at file level.
**Source**: DBA I 11-24; Oracle, TRUNCATE TABLE.
