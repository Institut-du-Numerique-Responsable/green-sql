# Advanced practices (Oracle)

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.

---

### PA-2 — Composite columns `(b,c)` in ROLLUP/CUBE
**Problem**: classic ROLLUP computes useless intermediate aggregates on each sub-level.
**Rule**: `ROLLUP(a, (b,c), d)` treats (b,c) as a unit.
**GAIN**: fewer aggregate rows produced. **Estimated with assumptions**.
**Source**: Advanced SQL V1 3-17; Oracle 19c, SQL for Aggregation in Data Warehouses — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/sql-aggregation-data-warehouses.html

### PA-4 — `INITRANS` per real concurrency (Oracle)
**Problem**: INITRANS reserves space for concurrency in the block and may reduce room for data; it does not automatically densify blocks.
**Rule**: raise INITRANS on highly concurrent write tables, documenting ITL waits. `MAXTRANS` is a legacy setting ignored in the modern versions concerned.
**GAIN**: less dynamic ITL reallocation. **Unmeasured** by default.
**Source**: DBA I 9-13; Oracle, physical attributes clause; Oracle 19c, physical_attributes_clause — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/physical_attributes_clause.html

### PA-5 — External tables: real reads, no free copy (Oracle)
**Problem**: loading a CSV into a table for a one-off read = double storage + a load phase.
**Rule**: `ORGANIZATION EXTERNAL` avoids the persistent copy but generates **real reads** on the file at each access: it is not free. Load into a table if the file is read often.
**GAIN**: no copy in the database for one-off processing; cost in external reads to measure. **Unmeasured** by default.
**Source**: Advanced SQL V1 6-18 to 6-23; Oracle 19c, External Tables Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/sutil/oracle-external-tables-concepts.html; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### PA-6 — Database Resource Manager: describe the target version's mechanism (Oracle)
**Problem**: one user or batch can monopolize the CPU.
**Rule**: create a resource plan with a CPU sharing directive per consumer group (parameter `MGMT_P1`; `CPU_P1`, its former name, is deprecated in 19c). For a strict cap, the `UTILIZATION_LIMIT` directive exists. An allocated CPU share is not automatically a strict cap: describe the sharing or limiting mechanism of the target version.
**GAIN**: better-distributed CPU consumption; prevents one batch from monopolizing the server. **Unmeasured**.
**Source**: DBA I 14-28 to 14-30; Oracle 19c, Managing Resources with Oracle Database Resource Manager — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-resources-with-oracle-database-resource-manager.html; Oracle 19c, DBMS_RESOURCE_MANAGER — https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_RESOURCE_MANAGER.html

### PA-7 — Shared Server: distinguish PGA/UGA/SGA (Oracle)
**Problem**: N connections in dedicated server mode = N processes = N × PGA in memory.
**Rule**: consider Shared Server for many short connections, distinguishing PGA, UGA and SGA. Measure memory per session before quoting a gain. Compare with application pooling (GEN-4) and load constraints.
**GAIN**: process memory replaced by a shared pool. **Estimated with assumptions** depending on load.
**Source**: DBA II ch.5; Oracle 19c, Managing Processes — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-processes.html; Oracle 19c, Memory Architecture — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/memory-architecture.html

### PA-8 — GTT: population and cleanup cost (Oracle)
**Problem**: recomputing an intermediate result at each query rereads the source.
**Rule**: `CREATE GLOBAL TEMPORARY TABLE ... ON COMMIT PRESERVE ROWS` (or `DELETE ROWS`) to reuse an intermediate result. Account for population cost, temp/undo, duration (session or transaction) and cleanup with pooling. Reusing a result is not free.
**GAIN**: potentially fewer rescans of the source, minus the GTT cost. **Unmeasured**.
**Source**: DBA I 11-17; Oracle 19c, Tables and Table Clusters — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/tables-and-table-clusters.html; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### PA-12 — `TRUNCATE`: DDL with transactional effects, authorization required (Oracle)
**Problem**: `DELETE FROM t` deletes row by row (redo/undo per row). But `TRUNCATE` on an ordinary table is a **DDL** operation: different transactional effects, no simple rollback, not the same triggers and constraints as a DELETE.
**Rule**: do not automatically replace DELETE with TRUNCATE. Check FKs, privileges, rollback need, deletion scope and **explicit authorization** before any execution. Distinguish space reusable within the tablespace from file size returned to the system. Do not generalize to PostgreSQL.
**GAIN**: minimal I/O on the deleted volume. **Unmeasured**; never guarantee "disk space freed immediately" at file level.
**Source**: DBA I 11-24; Oracle, TRUNCATE TABLE; Oracle 19c, TRUNCATE TABLE — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/TRUNCATE-TABLE.html

