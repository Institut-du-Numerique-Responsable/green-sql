---
lang: en
ref: measure
order: 7
section: users
nav: "Measure a gain"
title: "How to measure what an SQL optimization really saves"
description: "Find the queries that cost the most, read their plans and compare before and after on PostgreSQL, MySQL, Oracle, SQL Server or Db2 for z/OS."
---

To check a gain stated by green-sql, run the old and the new query on a test database and count the work each one does. The cost shown by the optimizer isn't enough. It is a forecast based on statistics that may be out of date, and the more complex the query, the further off it can be.

## 1. Find the queries that matter

The slowest query isn't necessarily the most expensive. A two-millisecond query called a million times keeps the database busy for more than half an hour, and that is the one to look at first. The commands below therefore rank queries by cumulative cost. They read statistics that have already been collected and change nothing.

PostgreSQL 13 or later, with the `pg_stat_statements` extension:

```sql
SELECT calls, total_exec_time, rows, shared_blks_read, query
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 20;
```

MySQL 8:

```sql
SELECT COUNT_STAR, SUM_TIMER_WAIT, DIGEST_TEXT
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 20;
```

Oracle 12c or later:

```sql
SELECT sql_id, executions, buffer_gets, cpu_time
FROM v$sql
ORDER BY buffer_gets DESC
FETCH FIRST 20 ROWS ONLY;
```

On SQL Server, this information is in the Query Store; on Db2 for z/OS, it is in the accounting data. Always note the period covered, since these counters sometimes start again from zero.

## 2. Read the plan

Each engine offers two ways to see a plan. One asks the optimizer what it intends to do, the other runs the query and reports what happened.

| Engine | Estimate, without running | Measure, by running |
| ------ | ------------------------- | ------------------- |
| PostgreSQL | `EXPLAIN` | `EXPLAIN (ANALYZE, BUFFERS)` |
| MySQL | `EXPLAIN FORMAT=JSON` | `EXPLAIN ANALYZE`, from 8.0.18 |
| MariaDB | `EXPLAIN` | `ANALYZE` followed by the query |
| Oracle | `EXPLAIN PLAN` and `DBMS_XPLAN.DISPLAY` | `DBMS_XPLAN.DISPLAY_CURSOR`, if runtime statistics are on |
| SQL Server | Estimated plan | Actual plan, with `SET STATISTICS IO ON` |
| Db2 for z/OS | `EXPLAIN` and `PLAN_TABLE` | Accounting: CPU, GETPAGE, waits |

Be careful with the third column: these commands **really do run the query**. Keep them for a test database. For an `INSERT`, `UPDATE` or `DELETE`, open a transaction and finish with `ROLLBACK`.

## 3. Compare before and after

1. Use the same data and the same parameters for both queries.
2. Check that they return the same rows, duplicates included.
3. Repeat the measurement several times and note how much the results vary.
4. Note the state of the cache and the load on the server too, as either can explain a difference on its own.
5. Multiply by the number of executions to get the total effect.

## 4. Choose what to measure

| You want to reduce | Look at |
| ------------------ | ------- |
| Data reads | Logical and physical reads, GETPAGE on Db2 |
| Computation | CPU time |
| Traffic | Bytes sent to the client, number of queries |
| Storage | Size of tables, indexes and backups |

Be wary of response time on its own. A parallel query can answer faster while using more CPU.

## What about carbon?

green-sql doesn't convert milliseconds, bytes or MSU into kWh or CO₂. That would take a documented model and measuring instruments, which the skill doesn't have. You will be more credible if you report the resources used per service rendered, one order placed for example, and their total over a period.

The [full method](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/measurement.md) also covers technical debt and the mainframe.
