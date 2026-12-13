# Oracle-specific optimizations

Format: **Problem → Rule → Example → GAIN → Source**.

---

### Rule OR-1 — Partition pruning: filter on the partitioning column WITHOUT a function
**Problem**: `WHERE EXTRACT(YEAR FROM date) = 2026` = full scan of all partitions.
**Rule**: `WHERE date BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'` → pruning.
**GAIN**: only 2026 partitions are read instead of all. Over 10 years of data: 90% of I/O saved.
**Source**: b10736 5-18: *"Partition pruning dramatically reduces the amount of data retrieved from disk."*

### Rule OR-2 — Hints: last resort to force a lean plan
**Problem**: the optimizer sometimes errs (missing stats, skew).
**Rule**: `/*+ APPEND */`, `/*+ PARALLEL(t,n) */`, `/*+ FIRST_ROWS(n) */`, `/*+ LEADING(...) */`, `/*+ USE_NL/USE_HASH */` — but prefer up-to-date stats.
**GAIN**: depends on the hint. FIRST_ROWS(20) on a web screen = fast response, fewer resources held open.
**Source**: b10736 ch.18/24.

### Rule OR-3 — Direct-path INSERT: `APPEND` + `NOLOGGING`
**Problem**: a regular INSERT searches a free block (free list) + generates redo.
**Rule**: `INSERT /*+ APPEND */ INTO t NOLOGGING SELECT ...;` for massive loads of reconstructible data.
**GAIN**: no free-list scan + zero redo = massively reduced disk I/O on 10M rows (several GB of redo avoided).
**Source**: DBA II 19-4/19-5: *"All data loaded using direct-load insert is loaded above the high-water mark."*

### Rule OR-4 — Query Rewrite / Materialized views
**Problem**: recomputing a costly aggregate on every query.
**Rule**: MV with `ENABLE QUERY REWRITE`, `ENABLE VALIDATE` constraints, `REFRESH FAST` + PCT.
**GAIN**: aggregate computed 1× at refresh instead of N× per query. 100 queries/day on 100M rows → I/O ÷ 100.
**Source**: b10736 ch.18.

### Rule OR-5 — Statistics + histograms (`DBMS_STATS`)
**Problem**: without stats, the optimizer guesses cardinality → bad plan (full scan).
**Rule**: `GATHER_TABLE_STATS(..., method_opt => 'FOR ALL COLUMNS SIZE AUTO', cascade => TRUE)` regularly.
**GAIN**: right plan from the start. *"tables are not analyzed"* = full scans (b10736 24-77).
**Source**: b10736 ch.13/17.

### Rule OR-6 — `EXPLAIN PLAN` systematically before/after
**Problem**: optimizing blind can make it worse.
**Rule**: `EXPLAIN PLAN FOR ...; SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);`
**GAIN**: spot FULL/SORT TEMP/bad NESTED LOOPS. FULL→RANGE SCAN on 1M rows = tens of GB of I/O saved.
**Source**: b10736 18-65.

### Rule OR-7 — Bind variables rather than literals
**Problem**: `WHERE empno = 100` then `= 200` = 2 hard parses (shared pool CPU).
**Rule**: `WHERE empno = :v_id` → 1 parsed cursor, reused (soft parse).
**GAIN**: N hard parses → 1. At 10k queries/min: parsing CPU ÷ 10 000.
**Source**: DBA I ch.5: *"the text, schema, and bind variables must be exactly the same"* to share the cursor.

### Rule OR-8 — `FIRST_ROWS(n)` for interactive screens
**Problem**: `ALL_ROWS` (default) optimizes total time, not first response.
**Rule**: `SELECT /*+ FIRST_ROWS(20) */ ...` for paginated screens.
**GAIN**: plan that returns the first 20 rows fast (nested loop + index) vs full computation. Fewer resources held open.
**Source**: b10736 24-88: *"optimize the query to return n rows in the shortest amount of time."*

### Rule OR-9 — LOCAL partitioned indexes
**Problem**: a global index = scan of the whole index even if 1 table partition suffices.
**Rule**: `CREATE INDEX ... LOCAL;` (local partitioned index).
**GAIN**: pruning also on the index = less index I/O. *"eliminates index partitions even when table partitions cannot be eliminated"* (b10736 5-19).
**Source**: b10736 ch.5.

### Rule OR-10 — Dynamic sampling, point-in-time
**Problem**: unanalyzed table, one-off query.
**Rule**: `ALTER SESSION SET OPTIMIZER_DYNAMIC_SAMPLING = 4;` (less eco than full stats).
**GAIN**: quick estimate without full analyze. Prefer `DBMS_STATS` long-term.
**Source**: b10736 24-88.

### Rule OR-11 — `NOLOGGING` at table level for staging
**Problem**: redo log slows staging batches.
**Rule**: `ALTER TABLE staging NOLOGGING;` before the batch, set back to `LOGGING` after.
**GAIN**: zero redo during the batch = saved disk I/O. *"set NOLOGGING before the load and reset to LOGGING once completed"* (DBA II 19-5).
**Source**: DBA II ch.19.
