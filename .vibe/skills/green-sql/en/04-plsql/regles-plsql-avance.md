# Advanced PL/SQL rules

Format: **Problem → Rule → Example (❌→✅) → GAIN → Source** (PL/SQL Avancé Supinfo).

---

### Rule PL-A1 — Explicit cursors: `EXIT WHEN` + `%ROWCOUNT` + `CLOSE`
**Problem**: infinite loop or loop over the whole table without control.
**Rule**: `EXIT WHEN c%ROWCOUNT > 1000` or `EXIT WHEN c%NOTFOUND`; always `CLOSE`.
**GAIN**: early exit = fewer rows processed = less CPU/memory.
**Source**: PL/SQL Avancé ch.6.6.

### Rule PL-A2 — `TABLE OF %ROWTYPE` collections in a package
**Problem**: re-querying the same data several times.
**Rule**: load once into a collection (`BULK COLLECT`), iterate N times in memory.
**GAIN**: N SQL queries → 1. ⚠️ do not load 10M rows into memory.
**Source**: PL/SQL Avancé ch.6.6.3.

### Rule PL-A3 — `BULK COLLECT` + `FORALL`
**Problem**: 1 SQL↔PL/SQL context switch per row.
**Rule**: bulk read + bulk write.
**GAIN**: N switches → 2. On 100k rows: 100 000 → 2.
**Source**: PL/SQL principle.

### Rule PL-A4 — `SAVEPOINT` + `ROLLBACK TO`
**Problem**: undo everything and redo after a partial error.
**Rule**: `SAVEPOINT sp; ... ROLLBACK TO sp;` to cancel only the failing part.
**GAIN**: avoids reprocessing done rows = CPU/undo saved.
**Source**: PL/SQL Avancé ch.3.5.

### Rule PL-A5 — `PRAGMA AUTONOMOUS_TRANSACTION` for audit/log
**Problem**: logging inside the main transaction slows it down (locks, undo).
**Rule**: autonomous transaction for logging (e.g. LOGON/LOGOFF triggers).
**GAIN**: log committed independently = shorter main transaction = fewer locks/undo.
**Source**: PL/SQL Avancé ch.9.2: *"an independent transaction that can be committed without affecting other transactions."*

### Rule PL-A6 — Trigger Statement vs Row
**Problem**: Row trigger on an UPDATE of 1M rows = 1M executions of the body.
**Rule**: Statement if the action does not depend on rows; Row otherwise. `UPDATE OF col` to target.
**GAIN**: 1 execution (Statement) vs N (Row). On 1M rows: CPU ÷ 1 000 000.
**Source**: PL/SQL Avancé 8.2.3: *"A Statement trigger runs only once even if no row is affected."*

### Rule PL-A7 — `EXECUTE IMMEDIATE` rather than `DBMS_SQL`
**Problem**: DBMS_SQL is verbose = more code to parse/maintain.
**Rule**: `EXECUTE IMMEDIATE '...' USING bind_var;` (bind mandatory, anti-injection).
**GAIN**: native = less parsing. Bind = one parsed cursor, reused.
**Source**: PL/SQL Avancé ch.7.3.

### Rule PL-A8 — Packages: overloading, forward declaration, persistent state
**Problem**: autonomous procedures called in a loop = code reloaded each call.
**Rule**: group in a package (loaded once in memory, persistent state between calls).
**GAIN**: N loads → 1. Persistent state = no recomputation.
**Source**: PL/SQL Avancé ch.5-6.

### Rule PL-A9 — Exceptions: accumulate and log in batch
**Problem**: 1 log INSERT per exception in a 1M-iteration loop = 1M redo I/O.
**Rule**: count errors in memory, 1 single log INSERT at the end.
**GAIN**: 1M log INSERTs → 1 = redo I/O ÷ 1 000 000.
**Source**: PL/SQL Avancé ch.3.5.

### Rule PL-A10 — Anti-patterns to ban
| ❌ | ✅ | GAIN |
|---|---|---|
| Cursor+DML in loop (N switches) | BULK+FORALL (2 switches) | CPU ÷ N |
| COMMIT in loop (N redo) | batch COMMIT | I/O ÷ N |
| Load everything into a collection | cursor in batches | stable PGA memory |
| Row trigger on mass update | Statement trigger | CPU ÷ row count |
| EXECUTE IMMEDIATE with concatenation | USING bind | anti-injection + soft parse |
| Log per exception | batch log | I/O ÷ N |
| Autonomous procedure in a loop | package | code load ÷ N |
