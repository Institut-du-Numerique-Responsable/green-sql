# Measurement method

This page turns a proposed fix into a verifiable gain. Every command below runs
on an authorized test environment, never on production during an audit.

## Estimated plan or executed plan

| Engine | Estimate (does not run the statement) | Execution measures (runs the statement) |
|---|---|---|
| Oracle | `EXPLAIN PLAN` + `DBMS_XPLAN.DISPLAY` | `DBMS_XPLAN.DISPLAY_CURSOR` with the right `SQL_ID`/child, only if runtime statistics were collected |
| PostgreSQL | `EXPLAIN` | `EXPLAIN (ANALYZE, BUFFERS)` |
| MySQL 8 | `EXPLAIN FORMAT=JSON` | `EXPLAIN ANALYZE` (8.0.18 and later) |
| MariaDB | `EXPLAIN` | `ANALYZE <statement>` |
| Db2 for z/OS | `EXPLAIN` + `PLAN_TABLE` | accounting and monitoring data (CPU, GETPAGE, waits) |

A statement that runs can modify data or call side-effecting functions: wrap
DML in `BEGIN; … ROLLBACK;`. On Oracle, avoid any implicit dependence on
AWR/Diagnostics Pack and state the privileges required without requesting them.

## Measure the frequency first

Impact depends on how often the statement runs. Read the execution counts
before tuning anything:

- PostgreSQL: `pg_stat_statements` (calls, total time, shared blocks);
- MySQL: `performance_schema.events_statements_summary_by_digest`;
- Oracle: `V$SQL` (executions, buffer gets, CPU time);
- Db2 for z/OS: accounting records and the dynamic statement cache statistics;
- application code: ORM query log or query counter per request.

Without these figures, estimate the frequency from the code (loop, endpoint,
nightly batch) and label the gain "estimated with assumptions".

## Before/after protocol

Same data, same binds, same parameters; documented repetitions; cache state and
concurrency noted; dispersion reported. Compare results as multisets (row
multiplicity included), not just as sets.

Direct-path loads, NOLOGGING and TRUNCATE stay proposals during an audit, with
their restore, standby and trigger implications described.

## Metrics

Measure separately: CPU, latency, logical/physical reads, writes, network volume,
peak memory, storage, maintenance time. Give each gain with its unit and its
baseline. Do not convert bytes, milliseconds or MSU into kWh or CO₂ without a
documented instrumentation and model.

For other engines, give commands only if they are versioned and verified;
otherwise describe the method. SQLite can illustrate a relational property
(NULL and `NOT IN`, lost rows in an `INNER JOIN`), never validate PL/SQL or an
Oracle plan.

## Useful outcomes, recurring debt and total cost

Define the useful outcome before comparing: a confirmed order, an account
lookup, a statement produced, a completed batch. Record resource use per outcome
and the total over a representative period. A cheaper operation can still raise
total resource use when its execution count grows.

For technical debt, record the affected operation, execution frequency,
baseline, evidence of avoidable work, proposed change, transition effort, business
risk, owner and review date. Include reruns after incidents and any parallel
running during a migration. Older code is not inefficient by default: compare
before declaring a rewrite beneficial.

On Db2 for z/OS, distinguish GETPAGE from physical reads, CPU from elapsed time,
and general-purpose CPU from work moved to specialty processors. Use existing
monitoring where possible and state the instrumentation overhead. A reduction in
MSU or charges does not measure energy.

The [data eco-design guide](../skills/green-sql/en/references/why-data-eco-design.md)
explains the mechanisms and provides a debt assessment framework. Its numerical
examples are hypothetical, not validation results for this repository.
