# Eco-design SQL / DBMS audit checklist

Check while reviewing code or a schema. Each unchecked point does not automatically
mean excessive consumption: justify or fix, and classify each gain
(measured / estimated / unmeasured).

## SQL queries
- [ ] No query per displayed or processed row (N+1, ORM): set-based query or batch
- [ ] Keyset pagination rather than deep OFFSET, stable ordering
- [ ] Leading-wildcard search (`LIKE '%x%'`) handled by a full-text/trigram index or reviewed with the business
- [ ] Useful columns projected (`SELECT *` only if intentional)
- [ ] Existence tested with `EXISTS (SELECT 1 ...)`, plan compared with `IN`
- [ ] `WITH` (CTE) to factorize — without assuming a guaranteed single evaluation
- [ ] No scalar subquery replaced by INNER JOIN without checking unmatched rows (prefer LEFT JOIN with proven uniqueness)
- [ ] `UNION ALL` rather than `UNION` if multiplicity allows
- [ ] `WHERE` before `HAVING` (filter early)
- [ ] `ORDER BY` justified business-wise (order and pagination stable)
- [ ] Window functions rather than correlated subqueries, window cost checked
- [ ] `MERGE` with uniqueness/concurrency/dialect verified
- [ ] Multitable INSERT rather than several INSERT...SELECT (ETL)
- [ ] Sargable filters (half-open interval on dates: `>= start AND < next start`)

## Indexes
- [ ] Each index has a verifiable justification (predicate selectivity, constraint, covering query)
- [ ] No automatic DROP/REBUILD from a mere absence in statistics
- [ ] No duplicate index with an existing composite index (covered FK)
- [ ] Function-based index for equalities on expressions (not for `LIKE '%...%'`)
- [ ] Covering index considered, write/storage cost included

## Schema (Merise)
- [ ] Retention/purge policy defined (legal duration, archiving, verified deletion)
- [ ] Accidental redundancy removed; business snapshots preserved
- [ ] Right-sized data types (VARCHAR2/NUMBER are variable-length: no automatic physical saving)
- [ ] `NOT NULL` when the data is mandatory business-wise
- [ ] Compact primary keys (effect depends on table organization: heap/IOT)
- [ ] Denormalization justified by load, not by a universal threshold

## PL/SQL
- [ ] Bounded `BULK COLLECT` (`LIMIT`) + `FORALL`, last partial batch handled, stop on empty collection
- [ ] Commit boundary defined by the business contract (no imposed COMMIT every N rows)
- [ ] Exceptions: propagation and transaction boundaries documented, errors not masked
- [ ] Client/server calls batched when relevant
- [ ] No cursor + procedure-in-a-loop anti-pattern (prefer set-based)
- [ ] DDL outside long transactions

## DBMS / Administration (Oracle, versions specified)
- [ ] Tablespaces in `EXTENT MANAGEMENT LOCAL` + ASSM when compatible
- [ ] Dedicated, right-sized temporary tablespace
- [ ] Right-sized UNDO
- [ ] Up-to-date statistics, reasoned collection (`DBMS_STATS`)
- [ ] Estimated plan (EXPLAIN PLAN) distinguished from actually executed plan (runtime stats)
- [ ] Partitioning justified by measurements (observed pruning)
- [ ] `NOLOGGING`: table property + direct-path, authorized scenario, recovery planned
- [ ] Archives: initial backup and restore strategy verified
- [ ] `TRUNCATE` used only after FK/privilege/authorization checks
- [ ] PCTFREE adjusted to real growth (Oracle)
- [ ] Resource Manager: target version mechanism documented
- [ ] Shared Server considered for many short connections (PGA/UGA/SGA distinguished)

## Open-source DBMS (PostgreSQL, MySQL/MariaDB, SQLite)
- [ ] Actually executed plan read (`EXPLAIN ANALYZE` PostgreSQL, `EXPLAIN FORMAT=JSON` MySQL 8) in an authorized test environment
- [ ] Partial/covering indexes considered when the predicate is stable (PostgreSQL)
- [ ] `ANALYZE TABLE` after significant bulk loads (MySQL/MariaDB)
- [ ] Commit boundary per business contract (no fixed count)
- [ ] SQLite used only to illustrate a relational property, never to validate an Oracle plan or PL/SQL
- [ ] Queries with the highest cumulative cost identified (`pg_stat_statements`, `events_statements_summary_by_digest`)
- [ ] PostgreSQL: dead rows and autovacuum monitored, no long transaction blocks cleanup
- [ ] MySQL/InnoDB: short primary key, weight carried by each secondary index checked
- [ ] SQLite: series of writes grouped in one transaction

## SQL Server
- [ ] Actual plan and reads read (`SET STATISTICS IO, TIME`) on an authorized test environment
- [ ] Queries with the highest cumulative cost identified (Query Store)
- [ ] Parameters of the exact column type (no `CONVERT_IMPLICIT` on the column)
- [ ] Dynamic SQL parameterized with `sp_executesql`
- [ ] `SET NOCOUNT ON` in procedures that do not need the row count
- [ ] Missing and unused indexes treated as leads, checked against the real workload
- [ ] No `NOLOCK` added to speed up a query
- [ ] Scalar functions and table variables checked against the compatibility level
- [ ] No scheduled index rebuild without measurement

## Mainframe (Db2 for z/OS, COBOL/CICS/IMS)
- [ ] Targeted `RUNSTATS` (HISTOGRAM if skewed distribution), reasoned collection
- [ ] Plan read via EXPLAIN / PLAN_TABLE; estimated plan distinguished from real measurements
- [ ] Host variables (binds) with consistent types to share the plan
- [ ] Keyset pagination preferred over deep OFFSET; stable ordering documented
- [ ] `FETCH FIRST n` (limit) vs `OPTIMIZE FOR n` (objective) distinguished
- [ ] Isolation level chosen per required consistency (never `WITH UR` by default)
- [ ] Compatibility verified via APPLCOMPAT / function level, not the version number alone
- [ ] `WITH HOLD` cursor chosen per contract; locking impact documented
- [ ] COBOL: bounded rowsets, last partial rowset handled via SQLERRD(3)/SQLCA, NULL indicators tested
- [ ] CICS/IMS: transaction manager syncpoint (not systematic `EXEC SQL COMMIT`)
- [ ] Idempotent batch restart (consistent checkpoint, batch not marked done before durability)
- [ ] Cost also measured in CPU time and GETPAGE (not just response time; GETPAGE ≠ disk read; MSU for billing)

## Advanced practices
- [ ] Targeted `GROUPING SETS` rather than `CUBE` when not all grouping sets are useful
- [ ] Composite columns `(b,c)` in ROLLUP/CUBE to skip useless levels
- [ ] External tables to read files (real reads accounted for)
- [ ] GTT for intermediate results (population and cleanup costs included)
- [ ] No implicit type conversion (typed binds, plan predicates inspected)
- [ ] `NOT IN` vs `NOT EXISTS`: not equivalent when NULLs are possible

## Gain evidence
For each proposed fix, classify the gain:
- **measured** (before/after data, documented protocol)
- **estimated with assumptions** (assumptions stated)
- **unmeasured** (measurement protocol proposed, no invented figure)

Distinguish: latency, CPU, logical/physical reads, writes, network volume,
peak memory, storage, maintenance time. Do not convert bytes/ms into kWh/CO₂
without a documented model.
