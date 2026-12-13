# Advanced PL/SQL rules

Format: **Problem → Rule → Example (❌→✅) → GAIN (with proof status) → Source**.

---

### PL-A1 — Explicit cursors: close and business limits (no arbitrary limit)
**Problem**: a loop with no end control, or unprocessed rows.
**Rule**: `EXIT WHEN c%NOTFOUND`; always `CLOSE`. Do **not** use `EXIT WHEN c%ROWCOUNT > 1000` as a generic mechanism: it abandons rows if the contract requires processing everything. Distinguish **business limit** from **batch size**.
**GAIN**: complete processing guaranteed when the contract requires it. **Unmeasured**.
**Source**: PL/SQL Avancé ch.6.6.

### PL-A2 — Collections in packages, loaded in batches
**Problem**: re-querying the same data several times.
**Rule**: load in batches into a collection (`BULK COLLECT ... LIMIT`), iterate in memory. Do not load 10M rows at once: bound memory.
**GAIN**: N SQL queries → potentially 1 (or a few batches). **Estimated with assumptions**.
**Source**: PL/SQL Avancé ch.6.6.3.

### PL-A3 — `BULK COLLECT` + `FORALL`
**Problem**: one SQL↔PL/SQL switch per row.
**Rule**: batch reads + batch writes, last partial batch handled, stop on empty collection.
**GAIN**: fewer round-trips depending on batch count. **Unmeasured**: "N switches → 2" is not a total CPU measure.
**Source**: Oracle, Bulk SQL and bulk binding.

### PL-A4 — `SAVEPOINT` + `ROLLBACK TO` only if partial recovery is planned
**Problem**: rolling back a whole transaction after a partial error may lose validated work.
**Rule**: `SAVEPOINT sp; ... ROLLBACK TO sp;` only if partial recovery is planned by the contract; otherwise document the transaction boundary. Keep error information.
**GAIN**: targeted recovery when planned. **Unmeasured**.
**Source**: PL/SQL Avancé ch.3.5.

### PL-A5 — `PRAGMA AUTONOMOUS_TRANSACTION` reserved for an explicit need
**Problem**: an autonomous transaction is not a default optimization.
**Rule**: reserve it for the explicit need to persist an audit independently of the calling transaction; flag extra commits, data visibility and deadlock risk with the calling transaction.
**GAIN**: independent logging when justified. **Unmeasured**.
**Source**: PL/SQL Avancé ch.9.2.

### PL-A6 — Statement vs Row trigger per contract
**Problem**: a row trigger on a massive UPDATE runs per row.
**Rule**: a statement trigger replaces a row trigger only if the contract does not depend on each row. Do not announce a "CPU ÷ row count" gain.
**GAIN**: 1 execution vs N when the contract allows. **Unmeasured** by default.
**Source**: PL/SQL Avancé 8.2.3.

### PL-A7 — Dynamic SQL: bind values, validate object names
**Problem**: string concatenation = injection risk and re-parsing.
**Rule**: `EXECUTE IMMEDIATE '...' USING bind_var;` — binds apply to **values**; object names are not binds: validate and quote them per the dialect. `DBMS_SQL` remains useful when the structure is known only at runtime; code line count does not prove a parsing cost.
**GAIN**: anti-injection + cursor reuse when binds are used. **Unmeasured**.
**Source**: PL/SQL Avancé ch.7.3.

### PL-A8 — Packages: overloading, forward declarations, persistent state
**Problem**: standalone procedures called in a loop from the client multiply round-trips.
**Rule**: group in a package. A package alone does not cut client/server round-trips; it is the batched call that matters.
**GAIN**: persistent state, shared code loading. **Estimated with assumptions**.
**Source**: PL/SQL Avancé ch.5-6.

### PL-A9 — Batch logging only if audit detail stays complete
**Problem**: one log INSERT per exception in a loop = massive redo I/O.
**Rule**: accumulate errors in memory and log in batches — only if the required audit details, memory and failure behavior stay correct.
**GAIN**: potentially 1 log INSERT instead of N. **Estimated with assumptions**.
**Source**: PL/SQL Avancé ch.3.5.

### PL-A10 — Anti-patterns to ban

| ❌ | ✅ |
|---|---|
| Row-by-row cursor + DML | bounded `BULK COLLECT` + `FORALL` |
| Imposed COMMIT every N rows | commit boundary per business contract |
| Load everything into a collection without limit | batched cursor, bounded memory |
| Row trigger on massive UPDATE without checking the contract | statement trigger if the contract is row-independent |
| Concatenated EXECUTE IMMEDIATE | `USING` bind for values, validated object names |
| Log per exception | batch log if audit detail stays complete |
| Standalone procedure called in a loop from the client | package called in batch |
