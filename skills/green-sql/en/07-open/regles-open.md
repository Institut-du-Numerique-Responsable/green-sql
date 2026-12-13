# Open-source DBMS rules — PostgreSQL, MySQL/MariaDB, SQLite

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.
These rules concern **open-source** engines; do not transpose Oracle recommendations
(PL/SQL, ASSM, `DBMS_STATS`, `CONNECT BY`) to them, nor the reverse.

---

### OPEN-1 — Read the actually executed plan, not just estimates (PostgreSQL)
**Problem**: plain `EXPLAIN` gives estimates; optimizing on estimates can make things worse.
**Rule**: use `EXPLAIN (ANALYZE, BUFFERS)` in an **authorized test environment** — `ANALYZE` really executes the query (a SELECT may call functions with side effects). Compare loops, blocks read (shared hit/read) and actual time.
**GAIN**: **measured** if run on real data with a before/after protocol; otherwise unmeasured.
**Source**: PostgreSQL, EXPLAIN — https://www.postgresql.org/docs/current/sql-explain.html

### OPEN-2 — Partial and covering indexes (PostgreSQL)
**Problem**: a plain index covers the whole table, including rows never filtered on.
**Rule**: create a **partial** index (`CREATE INDEX ... WHERE <frequent predicate>`) or a covering one (`INCLUDE (...)`) when the predicate is stable. Check that the query actually matches the partial predicate.
**Example**:
```sql
-- ✅ CREATE INDEX idx_orders_2026 ON orders (created_at) WHERE created_at >= DATE '2026-01-01';
```
**GAIN**: smaller index = less storage, writes and index reads. **Estimated with assumptions**.
**Source**: PostgreSQL, partial indexes and INCLUDE — https://www.postgresql.org/docs/current/indexes-partial.html

### OPEN-3 — `EXPLAIN ANALYZE` and fresh statistics (MySQL/MariaDB)
**Problem**: stale statistics → bad plan choice (full scan instead of index).
**Rule**: `ANALYZE TABLE t;` after significant bulk loads; read the plan with `EXPLAIN FORMAT=JSON` (MySQL 8) or classic `EXPLAIN`. Do not run blind global collects.
**GAIN**: better plan when stats reflect reality. **Unmeasured** by default.
**Source**: MySQL/MariaDB, ANALYZE TABLE — https://dev.mysql.com/doc/refman/8.0/en/analyze-table.html

### OPEN-4 — Types and storage: stay factual (all open-source engines)
**Problem**: claiming a type "saves N bytes" without considering the engine is wrong.
**Rule**: size types to the business domain (e.g. `VARCHAR(50)` rather than `TEXT` when 50 is enough), but measure the real effect: depending on the engine, storage may be variable-length, compressed, or off-row (PostgreSQL TOAST).
**GAIN**: **unmeasured** by default — no declared reduction is an automatic physical saving.
**Source**: each engine's official documentation (PostgreSQL TOAST, MySQL storage engines).

### OPEN-5 — Transactions: boundary per business contract (all engines)
**Problem**: one COMMIT per row = log I/O each iteration; one giant transaction = huge log/undo.
**Rule**: choose the commit boundary from the business need (atomicity, recovery, idempotence), never from a fixed number. In PostgreSQL, long transactions also delay vacuum cleanup.
**GAIN**: **unmeasured**; depends on the transactional contract and the engine.
**Source**: PostgreSQL, VACUUM and transaction management — https://www.postgresql.org/docs/current/sql-vacuum.html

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
