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
**Source**: b10736 5-18; Oracle 19c, Partition Pruning — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/partition-pruning.html

### OR-2 — Hints: conditional, never systematic (Oracle)
**Problem**: the optimizer can be wrong (missing stats, skew) — but a hint does not fit every case.
**Rule**: `/*+ APPEND */`, `/*+ PARALLEL(t,n) */`, `/*+ FIRST_ROWS(n) */`, `/*+ LEADING(...) */`, `/*+ USE_NL/USE_HASH */` are **conditional**. `FIRST_ROWS(n)` asks the optimizer to return the first n rows fast (paginated screens), where `ALL_ROWS`, the default, optimizes total time; n is not a limit on the result: write pagination and stable ordering explicitly. `PARALLEL` may reduce latency while increasing total resources. Prefer fresh statistics.
**GAIN**: depends on hint and context. **Unmeasured** by default.
**Source**: b10736 ch.18/24, 24-88; Oracle 19c, Comments — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Comments.html; Oracle 19c, Influencing the Optimizer — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/influencing-the-optimizer.html

### OR-4 — Materialized views: check eligibility and costs (Oracle)
**Problem**: recomputing a costly aggregate on every query.
**Rule**: MV with `ENABLE QUERY REWRITE`, `ENABLE VALIDATE` constraints, `REFRESH FAST` + PCT — check FAST refresh eligibility, logs, freshness and query rewrite. Account for refresh, storage and writes.
**GAIN**: aggregate computed at refresh instead of per query. **Unmeasured**; no guaranteed "÷ number of reads" gain.
**Source**: b10736 ch.18; Oracle 19c, Basic Materialized Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/basic-materialized-views.html; Oracle 19c, Refreshing Materialized Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/refreshing-materialized-views.html

### OR-7 — Bind variables: reduce duplicated SQL texts (Oracle)
**Problem**: `WHERE empno = 100` then `= 200` = different SQL texts = repeated parses.
**Rule**: `WHERE empno = :v_id` with consistent types encourages cursor sharing — but does not guarantee a single hard parse or a single plan (value distribution, histograms). Mention consistent types, cursor sharing and value distributions.
**GAIN**: potentially fewer hard parses. **Unmeasured** by default.
**Source**: DBA I ch.5; Oracle 19c, Improving Real-World Performance Through Cursor Sharing — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/improving-rwp-cursor-sharing.html

### OR-9 — Partitioned indexes: local vs global per access pattern (Oracle)
**Problem**: a global index may be scanned entirely even if one table partition suffices.
**Rule**: choose local/global per access, uniqueness and maintenance operations, with documented trade-offs. A global index does not mean a full scan.
**GAIN**: possible pruning on the index too when local. **Estimated with assumptions**.
**Source**: b10736 ch.5; Oracle 19c, Index Partitioning — https://docs.oracle.com/en/database/oracle/oracle-database/19/vldbg/index-partitioning.html

### OR-10 — Dynamic sampling: choose per workload (Oracle)
**Problem**: a table without statistics leaves the optimizer with no cardinality estimate.
**Rule**: for a one-off query on a table without statistics, dynamic sampling, called "dynamic statistics" since 12c (`OPTIMIZER_DYNAMIC_SAMPLING` parameter, `DYNAMIC_SAMPLING` hint) gives an estimate without a full collect. For a table queried regularly, gather statistics (SGBD-4): sampling is paid on every parse of the query. Compare estimate quality and collection cost. Propose the setting; no `ALTER SESSION` during an audit.
**GAIN**: quick estimate without a full collect, when justified. **Unmeasured**.
**Source**: b10736 24-88; Oracle 19c, Optimizer Statistics Concepts — https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/optimizer-statistics-concepts.html; Oracle 19c, OPTIMIZER_DYNAMIC_SAMPLING — https://docs.oracle.com/en/database/oracle/oracle-database/19/refrn/OPTIMIZER_DYNAMIC_SAMPLING.html

