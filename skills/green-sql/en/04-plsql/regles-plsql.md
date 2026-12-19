# PL/SQL rules — Lean procedures

Format: **Problem → Rule → Example (❌→✅) → GAIN (with proof status) → Source**.

---

### Rule PLSQL-1 — Bounded `BULK COLLECT` + `FORALL`, memory under control
**Problem**: each individual FETCH/INSERT = one SQL↔PL/SQL switch per row.
**Rule**: read in batches (`FETCH ... BULK COLLECT ... LIMIT`) and write in batches (`FORALL`) — with a declared collection, **last partial batch** handled, clean stop on an empty collection, FORALL on a dense non-empty collection and cursor closed. Never load a whole table into memory (`SELECT * BULK COLLECT` without LIMIT can exhaust the PGA): prefer set-based SQL when it preserves business rules.
**Example**:
```sql
-- ❌ FOR r IN (SELECT * FROM emp) LOOP INSERT INTO arch VALUES r; END LOOP;
-- ✅ If no per-row processing: INSERT INTO arch SELECT * FROM emp;
-- ✅ If per-row PL/SQL processing is required:
--    DECLARE
--      CURSOR c IS SELECT * FROM emp;
--      TYPE t_tab IS TABLE OF emp%ROWTYPE;
--      t t_tab;
--    BEGIN
--      OPEN c;
--      LOOP
--        FETCH c BULK COLLECT INTO t LIMIT 1000;
--        EXIT WHEN t.COUNT = 0;
--        FORALL i IN 1..t.COUNT INSERT INTO arch VALUES t(i);
--        -- the last partial batch (t.COUNT < 1000) goes through here before exit
--      END LOOP;
--      CLOSE c;
--    END;
```
With `PLSQL_OPTIMIZE_LEVEL` ≥ 2 (check the parameter on the target database), the PL/SQL optimizer may already fetch a cursor `FOR` loop in batches (known behavior, absent from the 19c documentation: confirm it with a trace): the main gain then comes from `FORALL` on the write side.
**GAIN**: fewer SQL↔PL/SQL switches depending on batch count and statements. **Unmeasured**: an "N switches → 2" ratio is not a total CPU measure.
**Source**: Oracle, Bulk SQL and bulk binding; Oracle 19c, Bulk SQL and Bulk Binding — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/bulk-sql-and-bulk-binding.html

### Rule PLSQL-3 — Handle exceptions without hiding errors
**Problem**: an unhandled exception does not systematically roll back the **whole** transaction — it depends on propagation, the caller and transaction boundaries.
**Rule**: document propagation and boundaries; do not silently commit successes or mask errors. Use savepoints only if partial recovery is planned; keep the necessary error information.
**GAIN**: targeted recovery when planned. **Unmeasured**.
**Source**: PL/SQL Avancé ch.3.5; Oracle, PL/SQL error handling; Oracle 19c, Transaction Processing and Control — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/transaction-processing-and-control.html; Oracle 19c, Exception Propagation — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/exception-propagation.html

### Rule PLSQL-4 — Group calls to reduce client/server round-trips
**Problem**: each call of a standalone procedure from the client = one network round-trip.
**Rule**: group processing in a package called once. Distinguish **client/server** calls from **internal** PL/SQL calls: a package alone does not cut round-trips, and a standalone procedure is not reloaded on each call. It is the batched interface that can reduce calls.
**GAIN**: N network calls → potentially 1. **Estimated with assumptions**.
**Source**: PL/SQL Avancé ch.5-6; Oracle 19c, Advantages of PL/SQL — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/advantages-pl-sql.html; Oracle 19c, Reasons to Use Packages — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/reasons-use-packages.html

### Rule PLSQL-5 — Avoid the cursor + procedure-in-a-loop pattern
**Problem**: `FOR r IN (cursor) LOOP my_proc(r.id); END LOOP` = N procedure calls + N switches.
**Rule**: replace with a set-based operation (UPDATE/INSERT...SELECT) when it preserves the business rules.
**Example**:
```sql
-- ❌ cursor loop calling a procedure for each row
-- ✅ UPDATE emp SET sal = sal * 1.1 WHERE ...;  -- a single statement
```
**GAIN**: potentially 1 statement instead of N calls. **Unmeasured** by default.
**Source**: PL/SQL Avancé p.22 (PROCESS_EMPS anti-pattern); Oracle 19c, Minimizing CPU Overhead — https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/minimizing-cpu-overhead.html

### Rule PLSQL-6 — DDL outside long transactions
**Problem**: `CREATE`/`DROP`/`ALTER` implicitly commit and break the current transaction.
**Rule**: do not interleave DDL in a large DML transaction.
**GAIN**: avoids useless resource reservations and partial rollbacks. **Unmeasured**.
**Source**: PL/SQL Avancé: a DDL statement is auto-commit and cannot be undone by ROLLBACK; Oracle 19c, Types of SQL Statements — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Types-of-SQL-Statements.html
