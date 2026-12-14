# Advanced practices (Oracle)

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.

---

### PA-2 — Composite columns `(b,c)` in ROLLUP/CUBE
**Problem**: classic ROLLUP computes useless intermediate aggregates on each sub-level.
**Rule**: `ROLLUP(a, (b,c), d)` treats (b,c) as a unit.
**GAIN**: fewer aggregate rows produced. **Estimated with assumptions**.
**Source**: Advanced SQL V1 3-17.

### PA-4 — `INITRANS` per real concurrency (Oracle)
**Problem**: INITRANS reserves space for concurrency in the block and may reduce room for data; it does not automatically densify blocks.
**Rule**: raise INITRANS on highly concurrent write tables, documenting ITL expectations. `MAXTRANS` is a legacy setting ignored in the modern versions concerned.
**GAIN**: less dynamic ITL reallocation. **Unmeasured** by default.
**Source**: DBA I 9-13; Oracle, physical attributes clause.

### PA-5 — External tables: real reads, no free copy (Oracle)
**Problem**: loading a CSV into a table for a one-off read = double storage + a load phase.
**Rule**: `ORGANIZATION EXTERNAL` avoids the persistent copy but generates **real reads** on the file at each access: it is not free. Load into a table if the file is read often.
**GAIN**: no copy in the database for one-off processing; cost in external reads to measure. **Unmeasured** by default.
**Source**: Advanced SQL V1 6-18 to 6-23.

### PA-6 — Database Resource Manager: describe the target version's mechanism (Oracle)
**Problem**: one user or batch can monopolize the CPU.
**Rule**: create a resource plan with a CPU sharing directive per consumer group (parameter `MGMT_P1`, or `CPU_P1` depending on the version). An allocated CPU share is not automatically a strict cap: describe the sharing or limiting mechanism of the target version.
**GAIN**: better-distributed CPU consumption; prevents one batch from monopolizing the server. **Unmeasured**.
**Source**: DBA I 14-28 to 14-30.

### PA-7 — Shared Server: distinguish PGA/UGA/SGA (Oracle)
**Problem**: N connections in dedicated server mode = N processes = N × PGA in memory.
**Rule**: consider Shared Server for many short connections, distinguishing PGA, UGA and SGA. Do not claim a universal percentage (e.g. "90% memory saved"). Compare with application pooling (GEN-4) and load constraints.
**GAIN**: process memory replaced by a shared pool. **Estimated with assumptions** depending on load.
**Source**: DBA II ch.5.

### PA-8 — GTT: population and cleanup cost (Oracle)
**Problem**: recomputing an intermediate result at each query rereads the source.
**Rule**: `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` (or `DELETE ROWS`) to reuse an intermediate result. Account for population cost, temp/undo, duration (session or transaction) and cleanup with pooling. Reusing a result is not free.
**GAIN**: potentially fewer rescans of the source, minus the GTT cost. **Unmeasured**.
**Source**: DBA I 11-17.

### PA-10 — Avoid implicit type conversions
**Problem**: comparing a column with a value of another type (`NUMBER` with a string, string with a number) can prevent index use. The engine does not always convert the same operand: Oracle generally converts the string to NUMBER, so a text column compared with a number loses its index.
**Rule**: use binds of the right type, inspect the plan's predicates, handle conversions of text columns to NUMBER and data errors explicitly.
**Example**:
```sql
-- ❌ WHERE phone_txt = 0612345678     -- text column converted: index ignored
-- ✅ WHERE phone_txt = '0612345678'
```
**GAIN**: usable index = potentially reduced I/O. **Unmeasured** by default.
**Source**: Intro SQL I/II; Oracle, Data Types.

### PA-12 — `TRUNCATE`: DDL with transactional effects, authorization required (Oracle)
**Problem**: `DELETE FROM t` deletes row by row (redo/undo per row). But `TRUNCATE` on an ordinary table is a **DDL** operation: different transactional effects, no simple rollback, not the same triggers and constraints as a DELETE.
**Rule**: do not automatically replace DELETE with TRUNCATE. Check FKs, privileges, rollback need, deletion scope and **explicit authorization** before any execution. Distinguish space reusable within the tablespace from file size returned to the system. Do not generalize to PostgreSQL.
**GAIN**: minimal I/O on the deleted volume. **Unmeasured**; never guarantee "disk space freed immediately" at file level.
**Source**: DBA I 11-24; Oracle, TRUNCATE TABLE.

