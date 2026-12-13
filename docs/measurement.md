# Measurement method

Embedded reference for turning a proposed optimization into a verifiable gain.

## Estimated plan vs actually executed plan

- `EXPLAIN PLAN` / `DBMS_XPLAN.DISPLAY` give **estimates**.
- `DBMS_XPLAN.DISPLAY_CURSOR` with actual statistics gives **runtime measures**,
  only when they were collected and are accessible (correct `SQL_ID`/child).
  Avoid any implicit dependence on AWR/Diagnostics Pack.
- `EXPLAIN ANALYZE` (PostgreSQL) **executes** the query; a SELECT may also call
  functions with side effects. Use an authorized test environment.

## Oracle

- Cursor plan and statistics really collected; state the privileges required
  without requesting them automatically.
- Direct-path loads, NOLOGGING, TRUNCATE: never run during an audit; describe
  them as proposals with their restore/standby/trigger implications.

## Other engines

- Give examples only if versioned and verified; otherwise give a method without
  inventing commands. SQLite can illustrate a relational property, never validate
  PL/SQL or Oracle plans.

## Before/after protocol

Same data, same binds, same parameters; documented repetitions; cache and
concurrency noted; dispersion measures; results compared as multisets (row
multiplicity included), not just as sets.

## Metrics

Measure separately: CPU, latency, logical/physical reads, writes, network volume,
peak memory, storage, maintenance time. Compute a gain with units and the initial
reference. No bytes→kWh→CO₂ conversion without a documented instrumentation/model.
