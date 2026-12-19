# DBMS rules — Lean administration (Oracle)

Format: **Problem → Rule → Example → GAIN (with proof status) → Source** (DBA Fundamentals I/II).
These rules concern **Oracle** and specific versions/editions: do not transpose them to other DBMSs.

---

### Rule SGBD-1 — Tablespaces in `EXTENT MANAGEMENT LOCAL` + ASSM when compatible (Oracle)
**Problem**: a `DICTIONARY` tablespace can trigger recursive operations on the data dictionary at each extent allocation; manual segment space management (free lists) creates contention under concurrent INSERTs.
**Rule**: check the real state first (`SELECT tablespace_name, extent_management, segment_space_management FROM dba_tablespaces`). Databases created with recent default settings are already LOCAL: the rule only concerns tablespaces still in `DICTIONARY` or `MANUAL`. Create those tablespaces with `LOCAL AUTOALLOCATE` + `SEGMENT SPACE MANAGEMENT AUTO`. ASSM concerns compatible objects and tablespaces: do not prescribe it "everywhere" or transpose it to other engines. Under ASSM, `PCTUSED` does not play the same role.
**Example**:
```sql
-- ✅ CREATE TABLESPACE app DATAFILE 'app.dbf' SIZE 1G
--      EXTENT MANAGEMENT LOCAL AUTOALLOCATE
--      SEGMENT SPACE MANAGEMENT AUTO;
-- ❌ EXTENT MANAGEMENT DICTIONARY  -- recursive operations on the data dictionary
```
**GAIN**: no recursive dictionary operations for space management (vs DICTIONARY); better INSERT concurrency under ASSM. **Estimated with assumptions**: depends on concurrent load.
**Source**: DBA I 8-12 to 8-14, 9-16 to 9-18; Oracle 19c, Logical Storage Structures — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/logical-storage-structures.html; Oracle 19c, Managing Tablespaces — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tablespaces.html

### Rule SGBD-2 — Dedicated, right-sized temporary tablespace (Oracle)
**Problem**: on an old database whose SYSTEM is dictionary-managed, sorts without a dedicated temporary tablespace can saturate SYSTEM. When SYSTEM is locally managed, Oracle requires a default temporary tablespace: the question becomes its sizing.
**Rule**: dedicated `DEFAULT TEMPORARY TABLESPACE`, sized to need. Check what exists first (`SELECT property_value FROM database_properties WHERE property_name = 'DEFAULT_TEMP_TABLESPACE'`): if the database already has one, examine mainly its sizing and sort spills.
**GAIN**: avoids contention on SYSTEM + wasted space. **Estimated with assumptions**.
**Source**: DBA I 8-18 to 8-22; Oracle 19c, Logical Storage Structures — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/logical-storage-structures.html; Oracle 19c, Managing Tablespaces — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tablespaces.html

### Rule SGBD-3 — Right-sized UNDO (Oracle)
**Problem**: UNDO too small = ORA-01555 (snapshot too old). Too large = wasted disk.
**Rule**: size per transaction volume (Automatic Undo Management).
**GAIN**: avoids costly re-runs and waste. **Unmeasured**.
**Source**: DBA I ch.10; Oracle 19c, Managing Undo — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-undo.html

### Rule SGBD-4 — Up-to-date statistics, reasoned collection (`DBMS_STATS`, Oracle)
**Problem**: without statistics, or with stale ones, the optimizer guesses cardinality and may choose bad plans.
**Rule**: collect with `method_opt => 'FOR ALL COLUMNS SIZE AUTO'` (histograms according to distribution) and `cascade => TRUE`, but examine estimate vs reality, distribution and **collection cost**; avoid blind global collections. Up-to-date stats do not guarantee an index will be chosen, and a full scan is not necessarily bad.
**GAIN**: better plans when stats reflect reality. **Unmeasured** by default.
**Source**: b10736 ch.13/17; Oracle 19c, Gathering Optimizer Statistics — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/gathering-optimizer-statistics.html; Oracle 19c, DBMS_STATS — https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_STATS.html

### Rule SGBD-5 — Read plans: estimates vs actual cursor statistics (Oracle)
**Problem**: optimizing blindly can make things worse.
**Rule**: `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);` provides **estimates**. When actual cursor statistics have been collected and are accessible, read them with the correct `SQL_ID`/child (`DBMS_XPLAN.DISPLAY_CURSOR`) — do not promise `DISPLAY_CURSOR` gives measurements without collection. Avoid implicit dependence on AWR/Diagnostics Pack.
**GAIN**: spot costly operations (FULL, SORT TEMP, bad NESTED LOOPS). **Estimated** (plan) or **measured** (runtime stats) depending on collection.
**Source**: b10736 ch.18-65; Oracle, DBMS_XPLAN; Oracle 19c, DBMS_XPLAN — https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_XPLAN.html; Oracle 19c, Explaining and Displaying Execution Plans — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/generating-and-displaying-execution-plans.html

### Rule SGBD-6 — Partitioning justified by measurements (Oracle)
**Problem**: a big table does not automatically require partitioning.
**Rule**: partition by range (date) or hash **only with justification**: observed pruning, maintenance, version/edition constraints. Filter on the partitioning column to trigger pruning.
**GAIN**: partition pruning = only relevant partitions read. **Estimated with assumptions**; measure before/after.
**Source**: b10736 ch.5; Oracle 19c, Partitioning Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/partition-concepts.html; Oracle 19c, Partition Pruning — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/partition-pruning.html

### Rule SGBD-7 — `NOLOGGING`: table property + direct-path load, authorized scenario (Oracle)
**Problem**: a classic INSERT looks for free blocks and generates redo; redo slows massive staging loads.
**Rule**: for an **authorized** massive load, three distinct operations: set the table property (`ALTER TABLE staging NOLOGGING;`), load in direct-path (`INSERT /*+ APPEND */ INTO staging SELECT ...;`), then restore the agreed logging policy (`LOGGING`). The COMMIT belongs to the load contract. `INSERT /*+ APPEND */ INTO t NOLOGGING SELECT ...` does **not** enable NOLOGGING: in that position the word is read as a table alias. Only eligible operations skip redo; residual redo remains (indexes, dictionary), and `FORCE LOGGING` overrides it. Check direct-path constraints and the implications for restore and standby. Switching back to LOGGING does not recreate the missing redo: plan a backup or a rebuild per the recovery policy. Never guarantee "zero redo"; data being non-critical is not enough as a condition.
**GAIN**: reduced redo on eligible operations. **Unmeasured**.
**Source**: DBA II ch.6/19, 19-4/19-5; Oracle, logging_clause; Oracle 19c, logging_clause — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/logging_clause.html; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### Rule SGBD-8 — Archives: initial backup and verified restore strategy (Oracle)
**Problem**: rarely accessed data weighs down active tables and backups.
**Rule**: an archive requires an **initial backup**, taken after the switch to read-only, and a verified restore strategy. Without them, keep the tablespace in regular backups. `ALTER TABLESPACE archive READ ONLY` neither moves nor purges data from an active table; backup savings depend on the chosen strategy.
**GAIN**: **unmeasured**; depends on the backup policy.
**Source**: DBA I 8-26; Oracle 19c, Managing Tablespaces — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tablespaces.html

