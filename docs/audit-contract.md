# Audit contract

This contract defines what a green-sql audit may and may not do. `SKILL.md`
applies it; this page gives the reasons and the details.

## Inputs

The agent collects: DBMS and version, schema and constraints, query, bind
values, execution frequency, volumes, environment, and the evidence actually
available (plans, statistics, access to a test database). It asks only for what
blocks the analysis and states every assumption it makes instead.

## Invariants to preserve

Returned rows, their multiplicity, NULLs, data types, time bounds and time zones,
required ordering, transaction atomicity, side effects. If the business need
changes, the agent presents that change separately and asks for validation.

## Read-only by default

- An audit reads and proposes. It authorizes no DML, no DDL, no logging change,
  no index drop, no REBIND and no costly statistics collection on production.
- The agent runs no TRUNCATE, DROP, NOLOGGING or mutating benchmark during an audit.
- An action the user has authorized applies only to the exact agreed perimeter.
- `EXPLAIN ANALYZE` (PostgreSQL, MySQL) and `ANALYZE` (MariaDB) run the
  statement: authorized test environment only, DML wrapped in `BEGIN; … ROLLBACK;`.
- Without database access, the agent provides a verification protocol and says
  so. It never claims to have run a plan or measured a gain.

## Impact prioritization

**Impact = execution frequency × volume touched × avoidable cost per execution.**

| Level | Criterion | Typical examples |
|---|---|---|
| High | repeated per-row or per-call work on a hot path; large useless reads on a hot path | N+1, row-by-row loop, COMMIT per row, non-sargable predicate on a large table, deep OFFSET, `SELECT *` returning LOBs |
| Medium | recurring cost on a less frequent job; storage growing without limit | redundant index on a write-heavy table, useless `UNION` on a large volume, no retention policy, external sort in batch |
| Low | one-off gain, physical or admin tuning without a measured problem | PCTFREE, ASSM, INITRANS, oversized types, tablespaces |

The agent handles High first. A Low tuning moves up only when a measurement
shows the problem. When the frequency is unknown, the agent estimates it from
the code (loop, endpoint, batch) or asks, and writes it down.

If the code shows no notable issue, the agent says so. It does not invent
findings to fill the checklist.

## Result format

One block per finding, sorted by impact:

```
[Impact] Location — Problem → Preconditions/DBMS → Rule (ID) → Fix →
Semantic check → Gain and proof status → Trade-offs/risks
```

The report ends with a summary table (finding, impact, rule, proof status), the
assumptions, the measurement protocol and what was not verified. `SKILL.md`,
section 4, shows a complete example.

## Gain classification

- **measured**: before/after data on the same data, binds, load, cache and
  concurrency, with repetitions and dispersion.
- **estimated with assumptions**: assumptions stated (execution frequency,
  expected selectivity, optimizer cost).
- **unmeasured**: "potential gain to be measured" plus the metrics needed. Never
  an invented factor.

The agent keeps metrics separate: latency, CPU, logical/physical reads, writes,
network volume, peak memory, storage, maintenance time. An optimizer cost
estimate does not measure execution. The agent never converts bytes,
milliseconds or MIPS into kWh/CO₂ without a documented model.

## Progressive reading

The agent loads only the rule files that match the audited code, following the
routing table in `SKILL.md`, section 1. It never transposes Oracle-specific rules
(PL/SQL, ASSM, tablespaces, `DBMS_STATS`, `CONNECT BY`) to PostgreSQL, MySQL,
SQL Server or Db2, nor the reverse. When a source is missing, the agent says so
and continues with stated assumptions.
