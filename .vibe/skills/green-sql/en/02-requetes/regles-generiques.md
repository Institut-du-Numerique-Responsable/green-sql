# Generic rules — All relational engines

Format: **Problem → Rule → Example (❌→✅) → GAIN (with proof status) → Source**.
These rules apply to Oracle, PostgreSQL, MySQL/MariaDB, SQLite, SQL Server and Db2.
Examples follow standard SQL; check the target engine's dialect.

---

### GEN-1 — Remove N+1 queries (one query per row)
**Problem**: the application reads a list, then runs one query per item (application loop, ORM lazy loading). N items = N+1 network round-trips, N parses and N executions.
**Rule**: load related data in one set-based query (join, `IN` on the list of keys, ORM batch loading), or call a server-side procedure that processes the batch. Preserve multiplicity: a 1-N join duplicates parent rows. Bound the key list and the loaded volume.
**Example**:
```sql
-- ❌ SELECT id, customer_id FROM orders WHERE status = 'open';
--    then, for each order: SELECT name FROM customer WHERE id = ?;
-- ✅ SELECT o.id, c.name
--    FROM orders o JOIN customer c ON c.id = o.customer_id
--    WHERE o.status = 'open';
```
**GAIN**: N+1 round-trips → 1 or a few batches. **Estimated with assumptions**: depends on N, network latency and the join plan. Count the queries issued before/after (ORM log, DBMS statistics).
**Source**: principle; DBA II ch.5; ORM documentation (fetch join, batch fetching).

### GEN-2 — Keyset pagination rather than deep OFFSET
**Problem**: `OFFSET k` reads, sorts and discards the first k rows on every page. Cost grows with page depth.
**Rule**: resume after the last key read, with a stable and unique order (unique key last). For a composite key, compare all components with the same directions and NULL rules. Keep `OFFSET` for shallow pages or when the business requires direct access to page n. Consider an index on the sort key without creating it during an audit.
**Example**:
```sql
-- ❌ SELECT id, created_at FROM orders ORDER BY created_at, id
--    OFFSET 100000 ROWS FETCH FIRST 20 ROWS ONLY;
-- ✅ SELECT id, created_at FROM orders
--    WHERE (created_at, id) > (:last_created_at, :last_id)   -- row comparison: PostgreSQL, SQLite ≥ 3.15
--    ORDER BY created_at, id
--    FETCH FIRST 20 ROWS ONLY;
-- Oracle, Db2, SQL Server, MySQL: expanded form
-- (MySQL accepts the row comparison, but may use only part of the index:
--  compare key_len in EXPLAIN between the two forms)
-- (Oracle without FETCH FIRST: bound with ROWNUM over a sorted subquery)
--    WHERE created_at > :d OR (created_at = :d AND id > :i)
```
**GAIN**: rows read per page independent of depth, if an index serves the order. **Estimated with assumptions**; measure rows read and time on a deep page.
**Source**: PostgreSQL, LIMIT and OFFSET — https://www.postgresql.org/docs/current/queries-limit.html; MySQL, Row Constructor Expression Optimization — https://dev.mysql.com/doc/refman/8.4/en/row-constructor-optimization.html; see DB2-05 for Db2 for z/OS.

### GEN-3 — Define retention and purge unused data
**Problem**: data kept without limit takes storage, backups, indexes and maintenance (statistics, reorganizations), on every cycle.
**Rule**: set a retention period per data category with the business and legal teams. Archive or delete at expiry, in batches or by partition, with a verified backup. Never purge during an audit: propose the policy and the protocol.
**Example**:
```sql
-- ✅ Proposal, to validate then run outside the audit:
--    DELETE FROM audit_log WHERE logged_at < :validated_cutoff;  -- in batches
--    or drop an expired partition (Oracle, PostgreSQL, MySQL)
```
**GAIN**: less storage, backup volume and maintenance. **Unmeasured** by default; measure segment and backup sizes before/after. A deletion does not always return space to the file system.
**Source**: GDPR, art. 5(1)(e) (storage limitation) — https://eur-lex.europa.eu/eli/reg/2016/679/oj; CNIL, Les durées de conservation des données — https://www.cnil.fr/fr/les-durees-de-conservation-des-donnees; engine documentation (partitioning, purge).

### GEN-4 — Reuse connections through a pool
**Problem**: opening one connection per query costs authentication, server-side process or thread creation and session memory.
**Rule**: use a connection pool sized on real concurrency, not on an arbitrary maximum. An oversized pool degrades the server (contention, memory). Reset session state when a connection returns to the pool (temporary tables, variables, open transactions).
**GAIN**: connections created → reused. **Estimated with assumptions**; measure connections opened per second and server memory.
**Source**: principle; pool documentation (HikariCP, PgBouncer) and DBMS documentation (connections, session memory).

### GEN-5 — Cache stable results, with an invalidation rule
**Problem**: re-reading on every call data that rarely changes (reference data, settings) repeats the same work.
**Rule**: cache stable results on the application side, with a time-to-live or explicit invalidation. Do not cache data whose freshness is required (balance, stock). The cache also uses memory and network: measure its hit rate.
**GAIN**: repeated queries avoided. **Unmeasured** by default; measure hit rate and avoided queries.
**Source**: principle.

### GEN-6 — Write in batches rather than row by row
**Problem**: one `INSERT` per row from the application = one round-trip and one execution per row.
**Rule**: use set-based `INSERT ... SELECT` when the data is already in the database. Otherwise group writes: multi-row `INSERT`, driver batch (JDBC `addBatch`), `COPY` (PostgreSQL), `LOAD DATA` (MySQL). Bound batch size; the commit boundary follows the business contract (GEN-7).
**Example**:
```sql
-- ❌ INSERT INTO t (a, b) VALUES (1, 'x');  -- repeated N times
-- ✅ INSERT INTO t (a, b) VALUES (1, 'x'), (2, 'y'), (3, 'z');  -- PostgreSQL, MySQL, SQLite, Db2, SQL Server
```
**GAIN**: N round-trips → N / batch size. **Estimated with assumptions**.
**Source**: MySQL, Optimizing INSERT Statements — https://dev.mysql.com/doc/refman/8.0/en/insert-optimization.html; PostgreSQL, Populating a Database — https://www.postgresql.org/docs/current/populate.html

### GEN-7 — Transaction boundary from the business contract
**Problem**: one COMMIT per row = one synchronous log write (redo, WAL, log) at each iteration. A giant transaction = large log and undo, long locks and costly recovery; a plain ROLLBACK does not undo it for free.
**Rule**: choose the commit boundary from the **business contract** (atomicity, restart, idempotence, acceptance of a partial commit), not from a fixed number. Never impose "COMMIT every N records" as a universal rule. A single final COMMIT may be correct. In PostgreSQL, a long transaction also delays VACUUM cleanup. On Db2 z/OS, see MF-5 for `WITH HOLD` cursors. On Oracle, fetching from a cursor across COMMITs on the table it reads exposes the job to ORA-01555.
**Example**:
```sql
-- ❌ FOR r IN (SELECT ...) LOOP UPDATE ...; COMMIT; END LOOP;  -- one commit per row
-- ✅ UPDATE ... WHERE ...; COMMIT;  -- one business unit of work, then one commit
```
**GAIN**: fewer commits can reduce log synchronization waits; it does not divide the DML log volume by the same factor. **Unmeasured**; depends on the transactional contract and the engine.
**Source**: PL/SQL Avancé ch.3.5; Oracle, PL/SQL error handling; PostgreSQL, VACUUM — https://www.postgresql.org/docs/current/sql-vacuum.html

### GEN-8 — Avoid implicit type conversions
**Problem**: comparing a column with a value of another type can prevent index use. The engine picks the operand it converts: Oracle and MySQL convert the text column when it is compared with a number, and the index on that column no longer serves. PostgreSQL, since version 8.3, rejects the `text = integer` comparison instead of converting.
**Rule**: use bind parameters of the column's type, including from an ORM or a driver. Inspect the plan's predicates to spot a conversion applied to the column. Handle the necessary conversions and data errors explicitly. The fix can change the result: the numeric comparison also matches `'04471902'` or `' 4471902'`, the string comparison does not; check the data before fixing. A non-numeric value in the column makes the conversion fail (ORA-01722 on Oracle).
**Example**:
```sql
-- ❌ WHERE phone_txt = 0612345678     -- text column converted: index ignored (Oracle, MySQL)
-- ✅ WHERE phone_txt = '0612345678'
```
**GAIN**: usable index = potentially reduced I/O. **Unmeasured** by default.
**Source**: Oracle, Data Types; MySQL, Type Conversion in Expression Evaluation — https://dev.mysql.com/doc/refman/8.4/en/type-conversion.html; PostgreSQL, 8.3 release notes — https://www.postgresql.org/docs/release/8.3.0/
