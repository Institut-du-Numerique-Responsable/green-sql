---
lang: en
ref: measure
order: 7
section: users
nav: "Measure a gain"
title: "Measure the gain of an SQL optimization"
description: "Estimated and executed plans, most expensive queries and a before/after protocol on PostgreSQL, MySQL, Oracle, SQL Server and Db2 for z/OS."
---

A cost given by the optimizer is an estimate. To know a gain, run the query and count the work.

## 1. Find the queries that matter

Look for the cumulated cost, not for the query that is slowest once. These commands read statistics without changing them.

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

On SQL Server, read the Query Store. On Db2 for z/OS, start from accounting data. Note the period covered: these counters sometimes restart from zero.

## 2. Read the plan

| Engine | Estimate, without running | Measure, by running |
| ------ | ------------------------- | ------------------- |
| PostgreSQL | `EXPLAIN` | `EXPLAIN (ANALYZE, BUFFERS)` |
| MySQL | `EXPLAIN FORMAT=JSON` | `EXPLAIN ANALYZE`, from 8.0.18 |
| MariaDB | `EXPLAIN` | `ANALYZE` followed by the query |
| Oracle | `EXPLAIN PLAN` and `DBMS_XPLAN.DISPLAY` | `DBMS_XPLAN.DISPLAY_CURSOR`, if runtime statistics are on |
| SQL Server | Estimated plan | Actual plan, with `SET STATISTICS IO ON` |
| Db2 for z/OS | `EXPLAIN` and `PLAN_TABLE` | Accounting: CPU, GETPAGE, waits |

The commands in the third column **run the query**. Use them on a test database. For an `INSERT`, `UPDATE` or `DELETE`, open a transaction and cancel it with `ROLLBACK`.

## 3. Compare before and after

1. Keep the same data and the same parameters.
2. Check that both queries return the same rows, duplicates included.
3. Repeat the measurement and note the spread.
4. Note the state of the cache and the load of the server.
5. Multiply by the execution frequency to get the total effect.

## 4. Choose the metric

| You want to reduce | Look at |
| ------------------ | ------- |
| Data reads | Logical and physical reads, GETPAGE on Db2 |
| Computation | CPU time |
| Traffic | Bytes sent to the client, number of queries |
| Storage | Size of tables, indexes and backups |

Response time alone misleads: a parallel query can answer faster and use more CPU.

## What about carbon?

green-sql does not convert milliseconds, bytes or MSU into kWh or CO₂. That takes a documented model and instrumentation. Give the resources per service rendered and their total.

The [full method](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/measurement.md) also covers technical debt and the mainframe.
