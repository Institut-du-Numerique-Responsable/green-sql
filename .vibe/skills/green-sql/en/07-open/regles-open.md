# Open-source DBMS rules — PostgreSQL, MySQL/MariaDB, SQLite

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.
These rules concern **open-source** engines; do not transpose Oracle recommendations
(PL/SQL, ASSM, `DBMS_STATS`, `CONNECT BY`) to them, nor the reverse.

---

### OPEN-1 — Read the actually executed plan, not just estimates (PostgreSQL)
**Problem**: plain `EXPLAIN` gives estimates; optimizing on estimates can make things worse.
**Rule**: use `EXPLAIN (ANALYZE, BUFFERS)` in an **authorized test environment** — `ANALYZE` really executes the query (a SELECT may call functions with side effects; for DML, wrap it in `BEGIN; ... ROLLBACK;`). Compare loops, blocks read (shared hit/read) and actual time.
**GAIN**: **measured** if run on real data with a before/after protocol; otherwise unmeasured.
**Source**: PostgreSQL, EXPLAIN — https://www.postgresql.org/docs/current/sql-explain.html

### OPEN-2 — Partial and covering indexes (PostgreSQL)
**Problem**: a plain index covers the whole table, including rows never filtered on.
**Rule**: create a **partial** index (`CREATE INDEX ... WHERE <frequent predicate>`) or a covering one (`INCLUDE (...)`, PostgreSQL ≥ 11) when the predicate is stable. Check that the query actually matches the partial predicate.
**Example**:
```sql
-- ✅ CREATE INDEX idx_orders_pending ON orders (created_at) WHERE status = 'pending';
--    serves: SELECT ... FROM orders WHERE status = 'pending' ORDER BY created_at;
```
**GAIN**: smaller index = less storage, writes and index reads. **Estimated with assumptions**.
**Source**: PostgreSQL, partial indexes and INCLUDE — https://www.postgresql.org/docs/current/indexes-partial.html

### OPEN-3 — `EXPLAIN ANALYZE` and fresh statistics (MySQL/MariaDB)
**Problem**: stale statistics → bad plan choice (full scan instead of index).
**Rule**: `ANALYZE TABLE t;` after significant bulk loads; read the estimated plan with `EXPLAIN FORMAT=JSON` (MySQL 8) and the executed plan with `EXPLAIN ANALYZE` (MySQL ≥ 8.0.18) or `ANALYZE <statement>` (MariaDB), on an authorized test environment: both run the statement. Do not run blind global collects.
**GAIN**: better plan when stats reflect reality. **Unmeasured** by default.
**Source**: MySQL/MariaDB, ANALYZE TABLE — https://dev.mysql.com/doc/refman/8.0/en/analyze-table.html

### OPEN-6 — Set-based statements and CTEs (all open-source engines)
**Problem**: processing row by row in the application multiplies round-trips.
**Rule**: prefer `INSERT ... SELECT`, `UPDATE ... FROM` (PostgreSQL) or CTEs; in MySQL 8, CTEs may be materialized or merged depending on the plan — check with `EXPLAIN`. Do not assume a CTE is always evaluated once.
**GAIN**: potentially fewer round-trips and re-scans. **Unmeasured** by default.
**Source**: PostgreSQL, MySQL — official CTE and optimizer documentation.

### OPEN-7 — SQLite: relational properties only, never Oracle plans or PL/SQL
**Problem**: using SQLite to "validate" Oracle recommendations or PL/SQL is a methodological error.
**Rule**: SQLite can illustrate a **relational property** (rows lost by an INNER JOIN, NULL and NOT IN, UNION multiplicity). It never validates an Oracle plan or PL/SQL. Always state this explicitly.
**GAIN**: methodological rigor, not a quantified gain.
**Source**: validation principle (docs/measurement.md).

### OPEN-8 — Find the queries with the highest cumulative cost (PostgreSQL, MySQL)
**Problem**: without execution statistics, the audit targets the slowest single query, not the one that costs the most in total (frequency × cost).
**Rule**: read, without changing anything, the cumulative statistics per normalized query. PostgreSQL: `pg_stat_statements` (`calls`, `total_exec_time`, named `total_time` before version 13, `rows`, `shared_blks_read`). MySQL: `performance_schema.events_statements_summary_by_digest` (`COUNT_STAR`, `SUM_TIMER_WAIT`). Sort by total cost and note the period covered since the last reset. `pg_stat_statements` is an extension that must be preloaded: if it is missing, propose enabling it without installing it during an audit.
**GAIN**: execution frequency becomes **measured** instead of estimated, and the impact ranking (`SKILL.md`, section 3) rests on data.
**Source**: PostgreSQL, pg_stat_statements — https://www.postgresql.org/docs/current/pgstatstatements.html; MySQL, Statement Summary Tables — https://dev.mysql.com/doc/refman/8.4/en/performance-schema-statement-summary-tables.html

### OPEN-9 — Dead rows and cleanup (PostgreSQL)
**Problem**: every `UPDATE` or `DELETE` leaves a dead version of the row. Until VACUUM cleans it, it takes space in the table and its indexes, and scans read it.
**Rule**: on heavily modified tables, read `pg_stat_user_tables` (`n_dead_tup`, `n_live_tup`, `last_autovacuum`). Look for what delays cleanup: a long transaction, or autovacuum settings too loose for the table. Propose a per-table setting rather than a `VACUUM FULL`, which rewrites the table under an exclusive lock and never runs during an audit. A plain VACUUM makes the space reusable inside the table; it rarely returns it to the file system.
**GAIN**: fewer pages read and less storage on the tables concerned. **Unmeasured** by default; measure table size and dead rows before/after.
**Source**: PostgreSQL, Routine Vacuuming — https://www.postgresql.org/docs/current/routine-vacuuming.html; Cumulative Statistics System — https://www.postgresql.org/docs/current/monitoring-stats.html

### OPEN-10 — Short primary key under InnoDB (MySQL/MariaDB)
**Problem**: InnoDB stores the table in primary-key order (clustered index), and each secondary index record contains the primary key columns. A long primary key enlarges every secondary index.
**Rule**: keep the primary key short on tables that carry several secondary indexes (see SCH-5 for UUIDs). Changing a primary key rebuilds the table: propose the change and measure it on a copy, without running anything during an audit.
**GAIN**: smaller secondary indexes. **Estimated with assumptions**: key size × row count × number of secondary indexes.
**Source**: MySQL, Clustered and Secondary Indexes — https://dev.mysql.com/doc/refman/8.4/en/innodb-index-types.html

### OPEN-11 — SQLite: group writes in one transaction
**Problem**: outside an explicit transaction, each write statement is its own transaction, and SQLite waits for the data to reach the disk before ending it. N separate `INSERT`s cost N disk syncs.
**Rule**: wrap a series of writes in `BEGIN` … `COMMIT`, the boundary following the business contract (GEN-7). WAL mode (`PRAGMA journal_mode=WAL`) lets readers work during a write; the setting persists in the file: propose it, do not change it during an audit. Read the plan with `EXPLAIN QUERY PLAN`.
**GAIN**: N disk syncs → 1 per transaction. **Estimated with assumptions**; measure the duration of a batch before/after.
**Source**: SQLite, FAQ "INSERT is really slow" — https://www.sqlite.org/faq.html#q19; Write-Ahead Logging — https://www.sqlite.org/wal.html; EXPLAIN QUERY PLAN — https://www.sqlite.org/eqp.html
