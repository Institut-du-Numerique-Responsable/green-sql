# PL/SQL rules — lean procedures

Format: **Problem → Rule → Example (❌→✅) → GAIN → Source**.

---

### Rule PLSQL-1 — `BULK COLLECT` + `FORALL` rather than row-by-row loop
**Problem**: each individual FETCH/INSERT = 1 SQL↔PL/SQL context switch (CPU-heavy).
**Rule**: read in bulk (`BULK COLLECT INTO`) and write in bulk (`FORALL`).
**Example**:
```sql
-- ❌ FOR r IN (SELECT * FROM emp) LOOP INSERT INTO arch VALUES r; END LOOP;  -- N switches
-- ✅ SELECT * BULK COLLECT INTO t FROM emp;
--    FORALL i IN t.FIRST..t.LAST INSERT INTO arch VALUES t(i);  -- 2 switches
```
**GAIN**: N context switches → 2. On 100k rows: 100 000 → 2 (switching CPU ÷ 50 000).
**Source**: PL/SQL Avancé principle.

### Rule PLSQL-2 — Batch COMMIT, neither per row nor never
**Problem**: COMMIT per row = redo/undo disk I/O × N. One giant transaction = huge undo + long locks.
**Rule**: COMMIT every N records (e.g. 1000).
**Example**:
```sql
-- ❌ COMMIT inside the loop      → 100k redo I/O
-- ❌ a single COMMIT at the end → undo for 100k rows
-- ✅ COMMIT every 1000           → 100 redo I/O
```
**GAIN**: 100 000 COMMITs → 100 = 1000× less redo/undo disk I/O.
**Source**: PL/SQL Avancé ch.3.5: *"A transaction groups all DML statements since the last COMMIT."*

### Rule PLSQL-3 — Handle exceptions without needless rollback
**Problem**: an unhandled exception rolls back the whole current transaction.
**Rule**: nested block with `EXCEPTION` to commit only what succeeded.
**GAIN**: avoids redoing already-processed rows = CPU and I/O saved.
**Source**: PL/SQL Avancé ch.3.5.

### Rule PLSQL-4 — Packages to reduce network round-trips
**Problem**: each autonomous procedure call = 1 client↔server round-trip (network + parsing).
**Rule**: group treatments in a package called once.
**GAIN**: N calls → 1 round-trip. On 1000 calls: 1000 round-trips → 1 (network latency ÷ 1000).
**Source**: PL/SQL Avancé ch.5-6.

### Rule PLSQL-5 — Avoid cursor + procedure-called-in-loop pattern
**Problem**: `FOR r IN (cursor) LOOP my_proc(r.id); END LOOP` = N procedure calls + N context switches.
**Rule**: replace with a set-based operation (UPDATE/INSERT...SELECT).
**Example**:
```sql
-- ❌ cursor loop calling RAISE_SALARY(empno) for each row (PL/SQL Avancé p.22)
-- ✅ UPDATE emp SET sal = sal * 1.1;  -- a single statement
```
**GAIN**: N PL/SQL calls + N switches → 1 SQL statement. CPU divided by N.
**Source**: PL/SQL Avancé p.22 (anti-pattern PROCESS_EMPS).

### Rule PLSQL-6 — DDL outside long transactions
**Problem**: `CREATE`/`DROP`/`ALTER` are auto-commit → they break the current transaction.
**Rule**: do not interleave DDL inside a big DML transaction.
**GAIN**: avoids useless resource reservations and partial rollbacks.
**Source**: PL/SQL Avancé: *"DROP FUNCTION is a DDL statement, auto-committed, cannot be undone by ROLLBACK."*
