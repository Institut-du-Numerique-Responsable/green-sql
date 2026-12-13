# DBMS rules — Lean administration (Oracle)

Format: **Problem → Rule → Example → GAIN (with proof status) → Source** (DBA Fundamentals I/II).
These rules concern **Oracle** and specific versions/editions: do not transpose them to other DBMSs.

---

### Rule SGBD-1 — `EXTENT MANAGEMENT LOCAL` + ASSM when compatible (Oracle)
**Problem**: `DICTIONARY` generates undo on each extent allocation.
**Rule**: `LOCAL AUTOALLOCATE` + `SEGMENT SPACE MANAGEMENT AUTO` on compatible tablespaces — ASSM does not apply "everywhere"; under ASSM, `PCTUSED` does not play the same role.
**Example**:
```sql
-- ✅ CREATE TABLESPACE t DATAFILE 't.dbf' SIZE 1G EXTENT MANAGEMENT LOCAL AUTOALLOCATE SEGMENT SPACE MANAGEMENT AUTO;
-- ❌ EXTENT MANAGEMENT DICTIONARY  -- generates undo
```
**GAIN**: zero undo for space management (vs DICTIONARY). **Estimated with assumptions**.
**Source**: DBA I 8-12 to 8-14, 9-16.

### Rule SGBD-2 — Dedicated, right-sized temporary tablespace (Oracle)
**Problem**: without a dedicated temporary tablespace, sorts can saturate SYSTEM.
**Rule**: dedicated `DEFAULT TEMPORARY TABLESPACE`, sized to need.
**GAIN**: avoids contention on SYSTEM + wasted space. **Estimated with assumptions**.
**Source**: DBA I 8-18 to 8-22.

### Rule SGBD-3 — Right-sized UNDO (Oracle)
**Problem**: UNDO too small = ORA-01555 (snapshot too old). Too large = wasted disk.
**Rule**: size per transaction volume (Automatic Undo Management).
**GAIN**: avoids costly re-reads and waste. **Unmeasured**.
**Source**: DBA I ch.10.

### Rule SGBD-4 — Up-to-date statistics, reasoned collection (`DBMS_STATS`, Oracle)
**Problem**: stale statistics → the optimizer may pick bad plans.
**Rule**: collect regularly with `method_opt => 'FOR ALL COLUMNS SIZE AUTO'` and `cascade => TRUE` — but examine estimate vs reality, distribution and **collection cost**; avoid blind global collects. Fresh stats do not guarantee an index will be chosen, and a full scan is not necessarily bad.
**GAIN**: better plans when stats reflect reality. **Unmeasured** by default.
**Source**: b10736 ch.13/17.

### Rule SGBD-5 — Read plans: estimates vs actual cursor statistics (Oracle)
**Problem**: optimizing blindly can make things worse.
**Rule**: `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);` provides **estimates**. When actual cursor statistics have been collected and are accessible, read them with the correct `SQL_ID`/child (`DBMS_XPLAN.DISPLAY_CURSOR`) — do not promise `DISPLAY_CURSOR` gives measurements without collection. Avoid implicit dependence on AWR/Diagnostics Pack.
**GAIN**: spot costly operations (FULL, SORT TEMP, bad NESTED LOOPS). **Estimated** (plan) or **measured** (runtime stats) depending on collection.
**Source**: b10736 ch.18-65; Oracle, DBMS_XPLAN.

### Rule SGBD-6 — Partitioning justified by measurements (Oracle)
**Problem**: a big table does not automatically require partitioning.
**Rule**: partition by range (date) or hash **only with justification**: observed pruning, maintenance, version/edition constraints. Filter on the partitioning column to trigger pruning.
**GAIN**: partition pruning = only relevant partitions read. **Estimated with assumptions**; measure before/after.
**Source**: b10736 ch.5.

### Rule SGBD-7 — `NOLOGGING`: table property + direct-path load, authorized scenario (Oracle)
**Problem**: redo logging slows bulk loads.
**Rule**: `INSERT /*+ APPEND */ INTO t NOLOGGING` does **not** enable NOLOGGING at that position. Distinct operations: `ALTER TABLE staging NOLOGGING;` → direct-path load (`INSERT /*+ APPEND */`) → restore `LOGGING`. Eligible operations only, residual redo, FORCE LOGGING, index maintenance, direct-path constraints, restore/standby implications. Switching back to LOGGING does not recreate missing redo. Plan backup or rebuild. Never guarantee "zero redo".
**GAIN**: redo reduced on eligible operations. **Unmeasured**.
**Source**: DBA II ch.6/19; Oracle, logging_clause.

### Rule SGBD-8 — Archives: initial backup and verified restore strategy (Oracle)
**Problem**: rarely accessed data weighs down active tables and backups.
**Rule**: do not announce "read-only = excluded from backups". An archive requires an **initial backup** and a verified restore strategy. `ALTER TABLESPACE archive READ ONLY` neither moves nor purges data from an active table; later savings depend on the chosen strategy.
**GAIN**: **unmeasured**; depends on the backup policy.
**Source**: DBA I 8-26.

### Rule SGBD-9 — Limit application round-trips
**Problem**: N individual queries = N network round-trips + N parses.
**Rule**: prefer queries returning several rows, or server-side procedures called in batch.
**GAIN**: N round-trips → potentially 1. **Estimated with assumptions**.
**Source**: DBA II ch.5.
