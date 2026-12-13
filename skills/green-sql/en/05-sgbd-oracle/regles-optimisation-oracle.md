# Oracle-specific optimizations

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.

---

### OR-1 — Partition pruning: half-open interval on the partitioning column
**Problem**: `WHERE EXTRACT(YEAR FROM date) = 2026` prevents pruning (function on the column).
**Rule**: use a **half-open interval** on the column: `>= start` and `< next year start`. `BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'` **excludes** the end of Dec 31 after midnight.
**Example**:
```sql
-- ❌ WHERE EXTRACT(YEAR FROM created_at) = 2026
-- ❌ WHERE created_at BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'  -- misses Dec 31 after 00:00
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN**: only relevant partitions read. **Estimated with assumptions**; measure before/after.
**Source**: b10736 5-18.

### OR-2 — Hints: conditional, never systematic (Oracle)
**Problem**: the optimizer can be wrong (missing stats, skew) — but a hint does not fit every case.
**Rule**: `/*+ APPEND */`, `/*+ PARALLEL(t,n) */`, `/*+ FIRST_ROWS(n) */`, `/*+ LEADING(...) */`, `/*+ USE_NL/USE_HASH */` are **conditional**. `FIRST_ROWS(n)` does not limit the result to n rows: write pagination and stable ordering explicitly. `PARALLEL` may reduce latency while increasing total resources. Prefer fresh statistics.
**GAIN**: depends on hint and context. **Unmeasured** by default.
**Source**: b10736 ch.18/24.

### OR-3 — Direct-path INSERT: NOLOGGING as a table property, not a magic clause (Oracle)
**Problem**: a conventional INSERT searches a free block and generates redo.
**Rule**: for an authorized bulk load: set `ALTER TABLE t NOLOGGING;` **first**, then `INSERT /*+ APPEND */ INTO t SELECT ...;` (the COMMIT belongs to the load contract), then restore the agreed logging policy. Do not write `INSERT /*+ APPEND */ INTO t NOLOGGING SELECT ...` (wrong position). See SGBD-7 for precautions (restore, standby, indexes).
**GAIN**: redo reduced on eligible operations. **Unmeasured**.
**Source**: DBA II 19-4/19-5; Oracle, logging_clause.

### OR-4 — Materialized views: check eligibility and costs (Oracle)
**Problem**: recomputing a costly aggregate on every query.
**Rule**: MV with `ENABLE QUERY REWRITE`, `ENABLE VALIDATE` constraints, `REFRESH FAST` + PCT — check FAST refresh eligibility, logs, freshness and query rewrite. Account for refresh, storage and writes.
**GAIN**: aggregate computed at refresh instead of per query. **Unmeasured**; no guaranteed "÷ number of reads" gain.
**Source**: b10736 ch.18.

### OR-5 — Statistics + histograms: reasoned collection (`DBMS_STATS`, Oracle)
**Problem**: without stats, the optimizer guesses cardinality.
**Rule**: `GATHER_TABLE_STATS(..., method_opt => 'FOR ALL COLUMNS SIZE AUTO', cascade => TRUE)` — examine estimate vs reality, distribution and collection cost. A full scan is not necessarily bad; fresh stats do not guarantee an index.
**GAIN**: better plans when stats are relevant. **Unmeasured**.
**Source**: b10736 ch.13/17.

### OR-6 — Read plans: estimates (EXPLAIN PLAN) vs actual execution (Oracle)
**Problem**: optimizing blindly can make things worse.
**Rule**: `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);` gives **estimates**. For collected actual cursor statistics: `DBMS_XPLAN.DISPLAY_CURSOR` with the correct `SQL_ID`/child — without collection, no measurement is available. Avoid implicit dependence on AWR/Diagnostics Pack.
**GAIN**: target the right fix. **Estimated** (EXPLAIN PLAN) or **measured** (runtime stats) depending on collection.
**Source**: b10736 18-65; Oracle, DBMS_XPLAN.

### OR-7 — Bind variables: reduce duplicated SQL texts (Oracle)
**Problem**: `WHERE empno = 100` then `= 200` = different SQL texts = repeated parses.
**Rule**: `WHERE empno = :v_id` with consistent types encourages cursor sharing — but does not guarantee a single hard parse or a single plan (value distribution, histograms). Mention consistent types, cursor sharing and value distributions.
**GAIN**: potentially fewer hard parses. **Unmeasured** by default.
**Source**: DBA I ch.5.

### OR-8 — `FIRST_ROWS(n)` for interactive screens (Oracle)
**Problem**: `ALL_ROWS` (default) optimizes total time, not first response.
**Rule**: `SELECT /*+ FIRST_ROWS(20) */ ...` for paginated screens — **n** is an optimization target for the first rows, not a result limit; write pagination and stable ordering explicitly.
**GAIN**: fast return of the first rows. **Unmeasured** by default.
**Source**: b10736 24-88.

### OR-9 — Partitioned indexes: local vs global per access pattern (Oracle)
**Problem**: a global index may be scanned entirely even if one table partition suffices.
**Rule**: choose local/global per access, uniqueness and maintenance operations, with documented trade-offs. A global index does not mean a full scan.
**GAIN**: possible pruning on the index too when local. **Estimated with assumptions**.
**Source**: b10736 ch.5.

### OR-10 — Dynamic sampling: choose per workload (Oracle)
**Problem**: unanalyzed table, one-off query.
**Rule**: do not claim sampling is "always greener" than full stats. Choose per workload, estimate quality and collection cost. No automatic `ALTER SESSION`.
**GAIN**: quick estimate without a full collect, when justified. **Unmeasured**.
**Source**: b10736 24-88.

### OR-11 — `NOLOGGING` on a staging table, authorized scenario (Oracle)
**Problem**: redo slows staging batches.
**Rule**: `ALTER TABLE staging NOLOGGING;` before the batch, direct-path load, then set `LOGGING` back. The COMMIT belongs to the load contract. Switching back to LOGGING does not recreate missing redo: plan backup or rebuild per the recovery policy.
**GAIN**: redo reduced during the authorized window. **Unmeasured**.
**Source**: DBA II ch.19.
