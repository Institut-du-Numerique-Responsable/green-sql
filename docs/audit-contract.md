# Audit contract

Resource shipped with the skill. It defines what an audit may and may not do.

## Inputs

DBMS and version, schema/constraints, query, bind values, workload, environment,
and the evidence actually available (plans, statistics, access to a test database).

## Invariants to preserve

Returned rows, their multiplicity, NULLs, data types, time bounds and time zones,
required ordering, transaction atomicity, side effects. If the business need
changes, present it separately and ask for validation.

## Static analysis vs database diagnosis

- An audit is a **read and a proposal**. It authorizes no DML, no DDL, no logging
  change, no index drop, no costly statistics collection on a production system.
- Actions already authorized apply only to the exact agreed perimeter.
- Without database access, provide a verification protocol and state the limit.
  Never claim a plan was executed or a gain measured without having done it.

## Result format

```
Location → Problem → Preconditions/DBMS → Rule → Fix →
Semantic check → Gain and proof status → Trade-offs/risks
```

## Gain classification

- **measured**: before/after data on the same data, binds, load, cache and
  concurrency, with repetitions and dispersion.
- **estimated with assumptions**: assumptions explicitly stated (e.g. optimizer
  cost, expected selectivity).
- **unmeasured**: "potential gain to be measured" + the metrics needed. Never an
  invented factor.

Metrics are kept separate: latency, CPU, logical/physical reads, writes, network
volume, peak memory, storage, maintenance time. An optimizer's estimated cost is
not an execution measurement. Never convert bytes or milliseconds into kWh/CO₂
without a documented model and assumptions.

## Progressive reading

Load only the references relevant to the audited code. Oracle-specific sections
(PL/SQL, ASSM, tablespaces, `DBMS_STATS`, `CONNECT BY`) must not be transposed
mechanically to PostgreSQL/MySQL/SQL Server. When a source is missing, say so and
continue with stated assumptions.
