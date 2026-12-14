# Db2 for z/OS rules — SQL and packages (complement to regles-mainframe-db2.md)

Format: **ID — Title. Platform/version → Preconditions → Problem → Rule → Example/counter-example → GAIN (proof status) → Metric → Test → Source**.
These rules concern **Db2 for z/OS** (versions/function levels specified): do not attribute them
to Db2 LUW or Db2 for i, and never transpose Oracle advice (`DBMS_STATS`,
`BULK COLLECT`/`FORALL`, ASSM). No REBIND, BIND or utility during a simple audit.

---

### DB2-01 — Verify actual SQL compatibility
**Platform**: Db2 for z/OS, function level and package APPLCOMPAT; dynamic SQL: CURRENT APPLICATION COMPATIBILITY.
**Rule**: do not infer syntax availability from the version number alone. Test the syntax on the target; never raise APPLCOMPAT automatically just to make a query pass.
**GAIN**: avoids compatibility regressions. **Unmeasured** (safety rule).
**Test**: same proposal checked against an old package and a compatible level; explicit diagnostic if a function is missing.
**Source**: IBM, APPLCOMPAT levels — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=zos-applcompat-levels

### DB2-02 — Optimize predicates from the Db2 plan
**Rule**: distinguish matching index, index screening, page range screening, stage 1 and stage 2. Stage 1 does not automatically mean index access; "indexable" does not mean "index chosen". Examine types, expressions and CCSID conversions. Do not infer a gain from the textual order of WHERE conditions.
**GAIN to observe**: GETPAGE, rows examined, CPU, then physical I/O separately. **Unmeasured** by default.
**Test**: EXPLAIN and relevant tables (including DSN_FILTER_TABLE when available); check transformations of the target version.
**Source**: IBM, predicate processing — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=efficiently-summary-predicate-processing

### DB2-03 — Use time bounds adapted to the column type
**Rule**: for a period, use a range on the column with inclusive start and exclusive end, preserving exactly the business need.
**Example** (DATE column):
```sql
WHERE DATE_OPE >= DATE('2026-01-01')
  AND DATE_OPE <  DATE('2027-01-01')
```
Do not claim `YEAR(column)` is always non-indexable: optimizer rewrites and expression indexes may change that. Adapt explicitly for TIMESTAMP and time zones.
**GAIN**: potential pruning/index on the range. **Estimated with assumptions**; measure the plan before/after.
**Test**: period bounds, NULL, time precision.
**Source**: LCC course (date/time functions); IBM SQL Reference.

### DB2-04 — Limit the result with `FETCH FIRST`, distinct from the access goal
**Problem**: reading every row to display 20 on the client wastes CPU, memory and network, which are costly on a mainframe.
**Rule**: `FETCH FIRST n ROWS ONLY` **limits the result**; `OPTIMIZE FOR n ROWS` does **not** limit it: these are two different things, as is a cursor's `FETCH` statement. Use a deterministic `ORDER BY` (unique key last) if the choice of the first rows matters. To browse pages, prefer resuming after the last key (DB2-05). Do not hide a uniqueness defect (SQLCODE -811) behind an arbitrary limit. Few rows returned does not mean few pages scanned. Do not declare LIMIT always incompatible with z/OS: IBM documents alternative syntaxes, to check on the target.
**GAIN**: transferred volume and server-side sort reduced, expected behavior met. **Estimated with assumptions**.
**Test**: results with/without ties; rows read by the application; plan.
**Source**: IBM, fetching a limited number of rows — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=selection-fetching-limited-number-rows

### DB2-05 — Prefer keyset pagination when the traversal allows it
**Rule**: compare deep OFFSET with resuming after the last key (keyset pagination): a deep `OFFSET` reads and discards every skipped row. `OFFSET` requires Db2 12 (function level 500 or higher) and the matching APPLCOMPAT (DB2-01). For a composite key, resume on every component of the order with the same directions and NULL rules. Plan a suitable index **without creating it automatically**. No guarantee of constant time or of stability under concurrent changes: define the policy if the key changes between two pages.
**GAIN**: avoids large deep OFFSETs. **Estimated with assumptions**.
**Test**: deep pages, ties, concurrent inserts/deletes, no skipped rows on frozen data.
**Source**: LCC course (FETCH) — https://www.lacommunauteducobol.com/apprendre/sql/clause-sql-fetch; GEN-2.

### DB2-06 — Design indexes for real access patterns
**Rule**: examine equality columns, ranges, ordering, joins, covering and write load. Do not impose "most discriminating column first". Distinguish cluster index, DPSI and NPI; compare read and maintenance. A CLUSTER change does not reorganize existing data for free (REORG needed). Check INCLUDE/UNIQUE/partitioning restrictions per version.
**GAIN**: access adapted to the real workload. **Unmeasured**; no mechanical index creation.
**Test**: benefit on a representative workload, INSERT/UPDATE/DELETE cost, space, plan.
**Source**: IBM, clustering indexes — https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=gia-clustering-indexes ; REORG TABLESPACE — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=utilities-reorg-tablespace

### DB2-07 — Justify CTEs and temporary tables by their reuse duration
**Rule**: a CTE expresses a result **within one statement** (a single physical evaluation is not guaranteed — check the plan); a temporary table (DGTT/CGTT) serves several statements but costs to populate and re-read. Do not transpose Oracle GTTs. Account for restrictions, index availability and work storage.
**GAIN**: choice adapted to the need. **Unmeasured**.
**Test**: behavior at COMMIT, ROLLBACK, cursor close, session end; ON COMMIT DELETE/PRESERVE; cleanup with connection reuse.
**Source**: LCC course (temporary tables) — https://www.lacommunauteducobol.com/apprendre/sql/tables-temporaires-sql

### DB2-08 — Choose the isolation level per the required consistency
**Rule**: **never** add `WITH UR` by default to speed up a query: UR allows uncommitted reads (dirty reads) and inconsistencies. CS/RS/RR have other guarantees. Evaluate CURRENTDATA and concurrency options with the DBA.
**GAIN**: consistency per the business contract. **Unmeasured**.
**Test**: two-transaction scenarios; dirty reads, missing/duplicated data per scenario.
**Source**: IBM, choosing the isolation option — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=locks-choosing-isolation-option

### DB2-09 — Relate statistics to the package lifecycle
**Rule**: `RUNSTATS` does not imply that all **static** SQL accesses immediately use the new statistics: examine the packages concerned, the possible REBIND and the next PREPARE of dynamic SQL. Plan for PLANMGMT/APCOMPARE/APREUSE when suitable. **No automatic global REBIND during an audit.**
**GAIN**: up-to-date plans when the lifecycle allows. **Unmeasured**.
**Test**: capture plans, compare, plan the rollback.
**Source**: IBM, maintaining data organization and statistics — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-maintaining-data-organization-statistics

### DB2-10 — Reduce repeated preparation of dynamic SQL
**Problem**: in **dynamic** SQL, different literals produce distinct SQL texts: each text is prepared separately and the dynamic statement cache does not share them. **Static** SQL is optimized at BIND time and is not affected.
**Rule**: use parameter markers (host variables) with consistent types and reuse prepared statements when the context allows it. Do not rebuild the SQL text with each row's values. Do not promise a single PREPARE for life: commits, invalidations and options affect reuse. The degree of parallelism and BIND options also influence the plan. RELEASE(DEALLOCATE)/KEEPDYNAMIC are DBA choices with resource/concurrency trade-offs, not universal settings.
**GAIN**: potentially fewer repeated preparations. **Unmeasured** by default.
**Test**: count preparations, executions and preparation CPU; results kept on selective and non-selective values.
**Source**: IBM, keeping prepared statements after commit/rollback — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=idsp-methods-keeping-prepared-statements-after-point-commit-rollback; IBM, RELEASE option — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=locks-choosing-release-option

