# Eco-design audit checklist — SQL / DBMS

41 checkpoints when reviewing code or a schema. Every unchecked box = wasted resources.

## SQL queries
- [ ] No `SELECT *` — only needed columns are read
- [ ] `EXISTS (SELECT 1 ...)` rather than `IN` for subqueries
- [ ] `WITH` used to factorize repeated costly blocks
- [ ] No correlated subquery when a join suffices
- [ ] `UNION ALL` rather than `UNION` if no dedup needed
- [ ] `WHERE` before `HAVING` (filter early)
- [ ] `ORDER BY` justified (otherwise removed — costly sort)
- [ ] Analytic functions rather than self-joins
- [ ] `MERGE` rather than separate UPDATE + INSERT
- [ ] Multitable INSERT rather than several INSERT...SELECT (ETL)

## Indexes
- [ ] Every index has a justification (frequently filtered/sorted column)
- [ ] No index on a small table or a low-selectivity column (except bitmap in DW)
- [ ] No redundant index overlapping an existing composite index
- [ ] Foreign keys indexed
- [ ] Unused indexes dropped (regular audit)
- [ ] Functional index for expression filters (UPPER, etc.)
- [ ] Covering index considered for frequent queries

## Schema (Merise)
- [ ] Normalized schema (no data redundancy)
- [ ] Tight data types (no useless VARCHAR2(4000))
- [ ] `NOT NULL` columns when always filled
- [ ] Short primary keys (smaller secondary indexes)
- [ ] Justified cardinalities (no useless join tables)
- [ ] Denormalization documented and justified (read-dominant)

## PL/SQL
- [ ] `BULK COLLECT` + `FORALL` rather than row-by-row cursor + DML
- [ ] Batch COMMIT (neither per-row nor one giant transaction)
- [ ] Exceptions handled without needlessly rolling back the transaction
- [ ] Packages used to cut client↔server round-trips
- [ ] No cursor + procedure-called-in-loop anti-pattern
- [ ] DDL outside long transactions (auto-commit)

## DBMS / Administration
- [ ] Tablespaces `EXTENT MANAGEMENT LOCAL` + `SEGMENT SPACE MANAGEMENT AUTO` (ASSM)
- [ ] Dedicated, right-sized temporary tablespace
- [ ] Right-sized UNDO (neither too small nor too large)
- [ ] Up-to-date statistics (`DBMS_STATS`) for the optimizer
- [ ] `EXPLAIN PLAN` checked before/after optimization
- [ ] Large tables partitioned (partition pruning)
- [ ] `NOLOGGING` for massive non-critical operations
- [ ] Cold data archived (read-only tablespace) or purged
- [ ] `TRUNCATE` rather than `DELETE` to empty a table
- [ ] PCTFREE matched to UPDATE profile (0-5% if read-only)
- [ ] Resource Manager configured to cap CPU per group
- [ ] Shared Server considered for many short connections

## Advanced practices
- [ ] `GROUPING SETS` rather than `CUBE` when not all groupings are useful
- [ ] Composite columns `(b,c)` in ROLLUP/CUBE to skip useless levels
- [ ] External tables to read files without loading them into the DB
- [ ] GTT (`GLOBAL TEMPORARY TABLE`) for reused intermediate results
- [ ] Sargable filters (no function/leading wildcard on indexed columns)
- [ ] No implicit type conversion in comparisons
- [ ] `EXISTS (SELECT 1 ...)` rather than `IN` / correlated subqueries

## Environmental impact to document
For each proposed fix, estimate:
- **Disk I/O avoided** (fewer blocks read/written)
- **CPU saved** (fewer context switches, fewer sorts)
- **Network** (fewer round-trips, less data transferred)
- **Storage** (dropped indexes, purged data, compact types)
