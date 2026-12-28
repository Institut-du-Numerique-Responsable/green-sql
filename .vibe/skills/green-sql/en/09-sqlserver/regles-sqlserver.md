# SQL Server rules

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.
These rules concern **SQL Server** and Azure SQL. Several depend on the version or on
the database compatibility level: check it before concluding. Do not transpose Oracle,
PostgreSQL or Db2 advice here. Generic rules (GEN) and portable SQL rules apply too.

---

### MSSQL-1 — Read the actual plan and the reads, not only the estimate
**Problem**: an estimated plan does not tell how many pages the query read.
**Rule**: on an **authorized test** environment, turn on `SET STATISTICS IO ON` and `SET STATISTICS TIME ON`, then read the actual plan: logical and physical reads per table, CPU time, estimated versus actual rows. These commands run the query; for DML, wrap it in `BEGIN TRAN` … `ROLLBACK`.
**GAIN**: **measured** if the query runs on representative data with a before/after protocol; otherwise unmeasured.
**Source**: Microsoft, SET STATISTICS IO — https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-io-transact-sql

### MSSQL-2 — Find the queries with the highest cumulative cost with Query Store
**Problem**: without execution history, the audit targets the slowest single query, not the one that costs the most in total.
**Rule**: read, without changing anything, the Query Store views (`sys.query_store_runtime_stats`, `sys.query_store_query_text`): execution count, duration, CPU and reads per query. Sort by total cost and note the period covered. If Query Store is off, propose enabling it without doing so during an audit.
**GAIN**: execution frequency becomes **measured** instead of estimated, and the impact ranking (`SKILL.md`, section 3) rests on data.
**Source**: Microsoft, Monitor performance by using the Query Store — https://learn.microsoft.com/en-us/sql/relational-databases/performance/monitoring-performance-by-using-the-query-store

### MSSQL-3 — Implicit conversions: match the parameter type to the column
**Problem**: when two types differ, SQL Server converts the one with the lower precedence. `nvarchar` ranks above `varchar`: an `nvarchar` parameter compared with a `varchar` column makes the column convert. The effect depends on the column's collation: with a SQL collation (`SQL_...`), the index no longer serves a direct access; with a Windows collation, an index seek remains possible, slightly less efficient. The case is frequent when the driver sends its strings as Unicode, as the JDBC driver does by default.
**Rule**: declare the parameter with the exact type of the column. Look for `CONVERT_IMPLICIT` in the plan's predicates, then check whether the operator is an index scan or an index seek. See GEN-8 for the effects on the result.
**Example**:
```sql
-- ❌ column code varchar(20); parameter sent as nvarchar
--    WHERE code = @p            -- CONVERT_IMPLICIT on the column
-- ✅ declare @p varchar(20) on the caller side
```
**GAIN**: index scan → index seek with a SQL collation; small gain with a Windows collation. **Estimated with assumptions**; compare logical reads before/after.
**Source**: Microsoft, Data type precedence — https://learn.microsoft.com/en-us/sql/t-sql/data-types/data-type-precedence-transact-sql; JDBC, `sendStringParametersAsUnicode` — https://learn.microsoft.com/en-us/sql/connect/jdbc/setting-the-connection-properties; effect of the collation, answers on Microsoft Q&A — https://learn.microsoft.com/en-us/answers/questions/640059/nvarchar-convert-to-varchar-cause-index-scan

### MSSQL-4 — Parameterize dynamic SQL with `sp_executesql`
**Problem**: a SQL text built with its values changes on every call; each variant compiles separately.
**Rule**: pass the values as parameters to `sp_executesql`: the text stays constant and the optimizer can reuse the plan. A reused plan was compiled for the first values received: if the distribution is very uneven, study the case before adding `OPTION (RECOMPILE)`, which pays a compilation on every execution. Object names cannot be parameterized: validate them.
**GAIN**: potentially fewer compilations. **Unmeasured** by default.
**Source**: Microsoft, sp_executesql — https://learn.microsoft.com/en-us/sql/relational-databases/system-stored-procedures/sp-executesql-transact-sql; Query processing architecture guide — https://learn.microsoft.com/en-us/sql/relational-databases/query-processing-architecture-guide

### MSSQL-5 — `SET NOCOUNT ON` in procedures and loops
**Problem**: after each statement, SQL Server sends the client the number of rows affected. In a procedure with a loop, these messages pile up on the network.
**Rule**: put `SET NOCOUNT ON` at the top of procedures that do not need this count. Check that the caller does not read it.
**GAIN**: less network traffic on procedures with many statements. **Estimated with assumptions**.
**Source**: Microsoft, SET NOCOUNT — https://learn.microsoft.com/en-us/sql/t-sql/statements/set-nocount-transact-sql

### MSSQL-6 — Filtered indexes and included columns
**Problem**: a plain nonclustered index covers every row, and the query goes back to the table for the columns missing from the index.
**Rule**: a filtered index (`CREATE INDEX ... WHERE <predicate>`) indexes only the queried subset; it is smaller and cheaper to maintain. `INCLUDE (...)` adds nonkey columns to cover the query. Propose the index with its write and storage cost; do not create it during an audit.
**GAIN**: smaller index, fewer reads and less maintenance. **Estimated with assumptions**.
**Source**: Microsoft, Create filtered indexes — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-filtered-indexes; Create indexes with included columns — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-indexes-with-included-columns

### MSSQL-7 — Missing and unused indexes: leads, not orders
**Problem**: creating every suggested index, or dropping every index without reads, degrades writes or breaks a rare job.
**Rule**: missing index suggestions rest on the estimate of a single query and are not tested: group them, then check against the real workload. For usage, read `sys.dm_db_index_usage_stats` and note the engine start time: its counters restart from zero at every startup. Apply IDX-3 before any drop.
**GAIN**: writes and storage avoided on indexes without benefit. **Unmeasured** by default.
**Source**: Microsoft, Tune nonclustered indexes with missing index suggestions — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/tune-nonclustered-missing-index-suggestions; sys.dm_db_index_usage_stats — https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-db-index-usage-stats-transact-sql

### MSSQL-8 — Never add `NOLOCK` by default
**Problem**: `WITH (NOLOCK)` allows dirty reads: the query can return data that was never committed.
**Rule**: do not add `NOLOCK` to speed up a query. Choose the isolation level from the consistency the business requires, with the DBA. Treat the cause of the wait: long transaction, missing index, scan too wide.
**GAIN**: consistency matching the business contract. **Unmeasured**.
**Source**: Microsoft, Table hints — https://learn.microsoft.com/en-us/sql/t-sql/queries/hints-transact-sql-table

### MSSQL-9 — T-SQL scalar functions called per row
**Problem**: when it is not inlined into the plan, a scalar function runs once per row, with a context switch on each call.
**Rule**: from SQL Server 2019 and compatibility level 150, the engine can inline some scalar functions into the plan: check that the function is eligible. Otherwise, replace it with an inline expression or an inline table-valued function, with an identical result.
**GAIN**: N function calls → one set-based operation. **Estimated with assumptions**.
**Source**: Microsoft, Scalar UDF inlining — https://learn.microsoft.com/en-us/sql/relational-databases/user-defined-functions/scalar-udf-inlining

### MSSQL-10 — Table variables: cardinality estimate depends on the version
**Problem**: before SQL Server 2019, the plan compiles assuming a single row in a table variable. With thousands of rows, joins are badly chosen.
**Rule**: at compatibility level 150 or higher, deferred compilation uses the actual row count. Below it, prefer a temporary table for a large set reused in a join, and compare the plans.
**GAIN**: better plan when the estimate reflects the volume. **Unmeasured** by default.
**Source**: Microsoft, Intelligent query processing — https://learn.microsoft.com/en-us/sql/relational-databases/performance/intelligent-query-processing-details

### MSSQL-11 — Rebuild an index only on measurement
**Problem**: a scheduled rebuild of every index consumes CPU, I/O and log, with no guaranteed gain.
**Rule**: measure the effect of a reorganize or rebuild on the workload, for example with Query Store before and after. If it improves timings, first try a statistics update, which can give a similar gain at a lower cost. No maintenance operation during an audit.
**GAIN**: maintenance avoided when it brings nothing. **Unmeasured**; decide on measurements.
**Source**: Microsoft, Optimize index maintenance — https://learn.microsoft.com/en-us/sql/relational-databases/indexes/reorganize-and-rebuild-indexes
