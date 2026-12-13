# Essential rules — Top 25 of SQL/DBMS eco-design

25 high-impact rules, ranked by priority. Each gain is classified:
**measured**, **estimated with assumptions**, or **unmeasured**.
Format: **Problem → Rule → Example → GAIN → Source**.

---

## TIER 1 — Impact 🔥 (apply systematically, with care)

### Rule 1 — Project only the columns you need
**Problem**: reading all columns, including unused BLOB/CLOB/JSON, increases network transfer and client decoding.
**Rule**: explicitly list the columns used by the application. `SELECT *` may remain intentional in some cases (e.g. `EXISTS (SELECT * ...)`): do not forbid it as a blanket rule.
**Example**:
```sql
-- ❌ SELECT * FROM orders;  -- also loads raw_payload, internal_notes...
-- ✅ SELECT id, status, total_amount, created_at FROM orders;
```
**GAIN**: **unmeasured by default**. Projection reduces bytes transferred if the app does not read the removed columns; the number of blocks read may stay the same. Measure network bytes and logical reads before/after.
**Source**: fundamental principle, DBA I ch.9 (block contents).

### Rule 2 — Keep filters sargable (no function on indexed columns)
**Problem**: `WHERE UPPER(email) LIKE '%gmail%'` prevents any B-tree index → full table scan.
**Rule**: write conditions so an index can be used (equality/range directly on the column). For Oracle `DATE` ranges, use a half-open interval.
**Example**:
```sql
-- ❌ WHERE TO_CHAR(created_at,'YYYY') = '2026'   -- full scan
-- ✅ WHERE created_at >= DATE '2026-01-01' AND created_at < DATE '2027-01-01'
```
**GAIN**: full scan (100% of table read) → possible index range scan (<1% if selective). **Estimated with assumptions**: depends on selectivity and the index actually chosen. Never announce guaranteed index usage.
**Source**: pratiques-avancees.md #9 (sargability), b10736 ch.22.

### Rule 3 — Test existence with `EXISTS`, compare plans
**Problem**: the choice between `IN`, `EXISTS` and correlated subquery depends on semantics (NULL) and the plan chosen, not on a universal hierarchy.
**Rule**: prefer `EXISTS (SELECT 1 ...)` for a pure existence test, but compare plans; `IN` and `EXISTS` may become the same semi-join. `SELECT 1` expresses intent, not a guaranteed gain.
**Example**:
```sql
-- ✅ WHERE EXISTS (SELECT 1 FROM dept d WHERE d.id = e.dept_id)
```
**GAIN**: **unmeasured**. `EXISTS` may stop at the first match; check the actual plan.
**Source**: Oracle, query transformations.

### Rule 4 — Normalized schema (Merise), without destroying business snapshots
**Problem**: duplicated data = extra storage + multiple writes + inconsistency risk.
**Rule**: apply Merise normalization rules to accidental redundancy — but keep **voluntary business snapshots** (price charged at order time, customer name as of that date). Do not merge frequently joined tables without proof of benefit.
**GAIN**: storage reduced directly for accidental redundancy. **Unmeasured** by default.
**Source**: Merise ch.3.2.

### Rule 5 — Targeted indexes, verifiable decisions (no automatic prescriptions)
**Problem**: each index slows INSERT/UPDATE/DELETE (maintenance = redo) and takes disk — but a justified index (rare value, composite, constraint, covering query) can help even on a small table or a low-cardinality column.
**Rule**: index by predicate selectivity, not just column cardinality. Observed non-use does not prove uselessness: check the observation window, rare jobs, PK/UNIQUE constraints and FK dependencies before any drop. Never run a DROP INDEX during an audit.
**GAIN**: an index dropped after proof = faster writes + freed disk. **Unmeasured**: remove any fabricated ratio (e.g. "20% write I/O saved").
**Source**: DBA I ch.12-14, 12-30.

---

## TIER 2 — Impact ⚡ (strong)

### Rule 6 — `WITH` (CTE) to factorize, no guarantee of single evaluation
**Problem**: a costly block may be recomputed at each occurrence if inlined.
**Rule**: use `WITH name AS (...)` to factorize — but a CTE may be merged/inlined or materialized depending on the engine, its version and the plan. Check effective recomputations.
**GAIN**: **unmeasured**. May divide evaluations by the number of occurrences if materialized; no gain otherwise.
**Source**: Advanced SQL V1 4-26; Oracle, query transformations.

### Rule 7 — `UNION ALL` when multiplicity is acceptable
**Problem**: `UNION` deduplicates (sort or hash) even when useless.
**Rule**: use `UNION ALL` when duplicates are impossible or acceptable. `UNION`, `UNION ALL`, `INTERSECT` and `MINUS` do not have the same semantics: change only if the required multiplicity allows it.
**GAIN**: removes a full deduplication. **Estimated with assumptions**.
**Source**: SQL Avancé ch.4.2.

### Rule 8 — Targeted `GROUPING SETS` rather than systematic `CUBE`
**Problem**: `CUBE(a,b,c)` computes 2^3 = 8 grouping sets even if only some are useful.
**Rule**: use `GROUPING SETS ((a,b),(a),(b))` to compute only the requested levels. Note: CUBE on n columns produces 2^n **grouping sets**, not necessarily 2^n scans. Use `GROUPING()` to tell a real NULL from a subtotal NULL.
**GAIN**: fewer aggregates computed. **Unmeasured** by default.
**Source**: Advanced SQL V1 3-13.

### Rule 9 — ASSM on compatible tablespaces (Oracle)
**Problem**: manual management (free lists) creates contention on concurrent INSERTs.
**Rule**: create the relevant tablespaces with `SEGMENT SPACE MANAGEMENT AUTO`. ASSM applies to compatible objects/tablespaces — do not prescribe it "everywhere" or transpose it to other engines. Under ASSM, `PCTUSED` does not play the same role.
**GAIN**: better density and concurrency on INSERT. **Estimated with assumptions**.
**Source**: DBA I 9-16 to 9-18.

### Rule 10 — PCTFREE adapted to real growth (Oracle)
**Problem**: PCTFREE too low on a table with growing UPDATEs causes row migration/chaining; too high wastes storage.
**Rule**: adapt PCTFREE to the real growth profile. Changing PCTFREE does not instantly reclaim space and does not guarantee zero migration. Distinguish row migration from row chaining.
**GAIN**: **unmeasured**. An adapted PCTFREE reduces observed migrations; measure chaining before/after.
**Source**: DBA I 9-13/9-14.

### Rule 11 — Bounded `BULK COLLECT` + `FORALL` in PL/SQL
**Problem**: one FETCH or INSERT per row = one SQL↔PL/SQL switch per row.
**Rule**: read in batches (`FETCH ... BULK COLLECT ... LIMIT`) and write in batches (`FORALL`), handling the last partial batch and stopping cleanly on an empty collection. Never load a whole table into memory without a limit (`SELECT * BULK COLLECT` without LIMIT can exhaust the PGA): prefer set-based SQL when it preserves the business rules.
**GAIN**: fewer round-trips depending on batch count. **Unmeasured**: a "N switches → 2" ratio is not a total CPU measure.
**Source**: Oracle, Bulk SQL and bulk binding.

### Rule 12 — Transaction boundary per business need (PL/SQL)
**Problem**: one COMMIT per row = redo/undo I/O each iteration; one giant transaction = huge undo, not recoverable by a simple ROLLBACK.
**Rule**: choose the commit boundary from the **business contract** (atomicity, recovery, idempotence), not from a fixed number. Never impose "COMMIT every N rows" as a universal rule. A single final COMMIT may be correct.
**GAIN**: fewer commits may reduce redo sync waits; this does not divide DML redo/undo volume by the same factor. **Unmeasured** by default.
**Source**: PL/SQL Avancé ch.3.5; Oracle, PL/SQL error handling.

### Rule 13 — External tables for one-off file reads (Oracle)
**Problem**: loading a CSV into a table = double storage + loading phase.
**Rule**: `ORGANIZATION EXTERNAL` avoids the persistent copy but generates **real reads** on the file at each access — it is not free.
**GAIN**: zero copy in the database for a one-off job; external read cost to measure. **Unmeasured** by default.
**Source**: Advanced SQL V1 ch.6-18 to 6-23.

### Rule 14 — `TRUNCATE`: a DDL to handle with care (Oracle)
**Problem**: `DELETE` removes rows one by one (redo/undo per row). But `TRUNCATE` on an ordinary table is a **DDL**: different transactional effects, no simple rollback, not the same triggers/constraints as DELETE.
**Rule**: do not automatically replace DELETE with TRUNCATE. Check FKs, privileges, rollback need, deletion scope and **explicit authorization** before running anything. Distinguish reusable space in the tablespace from file size returned to the OS. Do not generalize to PostgreSQL.
**GAIN**: minimal I/O on the deleted volume. **Unmeasured**; never guarantee "disk space freed immediately" at file level.
**Source**: DBA I ch.11-24; Oracle, TRUNCATE TABLE.

### Rule 15 — Right-sized data types (no universal physical claim)
**Problem**: oversized types blur the domain and may affect some buffers/estimates.
**Rule**: pick the smallest sufficient type. Oracle `VARCHAR2` stores a **variable-length** value: declaring 4000 instead of 50 does not reserve 4000 bytes per row. `NOT NULL` expresses a business constraint; its physical effect depends on the engine. Check data before shrinking a domain.
**GAIN**: **unmeasured** — no declared size reduction is an automatic physical saving.
**Source**: regles-schema.md; Oracle, Data Types.

---

## TIER 3 — Impact ✅ (context-dependent)

### Rule 16 — Read-only tablespace for archives (with initial backup)
**Rule**: an archive requires an **initial backup** and a verified restore strategy. READ ONLY neither moves nor purges data from an active table, and does not dispense with backups. Later savings depend on the chosen strategy.
**GAIN**: **unmeasured**; depends on the backup policy.
**Source**: DBA I 8-26.

### Rule 17 — Resource Manager to share CPU by group (Oracle)
**Rule**: an allocated CPU share is not automatically a hard cap — describe the mechanism of the target version.
**GAIN**: prevents one batch from monopolizing the server. **Unmeasured**.
**Source**: DBA I ch.14-28.

### Rule 18 — Shared Server for many short connections (Oracle)
**Rule**: distinguish PGA, UGA and SGA with Shared Server — do not announce a universal percentage (e.g. "90% memory saved"). Also compare with application pooling.
**GAIN**: process memory replaced by a shared pool. **Estimated with assumptions**.
**Source**: DBA II ch.5.

### Rule 19 — GTT for intermediate results (Oracle)
**Rule**: a GTT has a population cost, temp/undo, a duration (session or transaction) and cleanup to plan with pooling. Reusing a result is not free.
**GAIN**: avoids re-scanning the source each time — GTT cost to account for. **Unmeasured**.
**Source**: DBA I ch.11-17.

### Rule 20 — Multitable INSERT for ETL (Oracle)
**GAIN**: the source may be read once instead of N times. **Estimated with assumptions**.
**Source**: Advanced SQL V1 6-4.

### Rule 21 — `NOLOGGING`: table property + direct-path load, authorized scenario only (Oracle)
**Rule**: `INSERT /*+ APPEND */ INTO t NOLOGGING` does **not** enable NOLOGGING at that position. Distinct operations: set the table property (`ALTER TABLE staging NOLOGGING`), then direct-path load (`INSERT /*+ APPEND */`), then restore the agreed logging policy. The COMMIT belongs to the load contract. Switching back to LOGGING does not recreate missing redo. Plan backup or rebuild per the recovery policy. Never guarantee "zero redo".
**GAIN**: redo reduced on eligible operations, residual redo exists. **Unmeasured**.
**Source**: DBA II ch.6/19; Oracle, logging_clause.

### Rule 22 — Partitioning justified by measurements (Oracle)
**Rule**: a big table does not automatically require partitioning. Justify with observed pruning, maintenance and version/edition constraints.
**GAIN**: partition pruning = only relevant partitions read. **Estimated with assumptions**; measure before/after.
**Source**: b10736 ch.5.

### Rule 23 — Avoid implicit type conversions
**Problem**: comparing a `NUMBER` column to a string may prevent index use — but Oracle does not systematically convert the numeric column; inspect the plan predicates.
**Rule**: use correctly typed binds, explicitly handle text-column-to-NUMBER conversions and data errors.
**GAIN**: index usable = potentially reduced I/O. **Unmeasured** by default.
**Source**: Intro SQL I/II; Oracle, Data Types.

### Rule 24 — Up-to-date statistics (`DBMS_STATS`, Oracle)
**Rule**: fresh statistics help the optimizer — they do not guarantee an index will be chosen. A full scan is not necessarily bad. Examine estimate vs reality, distribution and collection cost; avoid blind global collects.
**GAIN**: better plans from the start, without guarantee. **Unmeasured**.
**Source**: b10736 ch.13/17.

### Rule 25 — `EXTENT MANAGEMENT LOCAL` tablespaces (Oracle)
**GAIN**: bitmaps generate no undo (vs DICTIONARY) = less undo I/O. **Estimated with assumptions**.
**Source**: DBA I 8-12 to 8-14.

---

## Anti-patterns to ban

| ❌ | ✅ |
|---|---|
| Systematic `SELECT *` | only the columns you need |
| `WHERE UPPER(col) LIKE '%x%'` | sargable condition or function-based index |
| Systematic correlated subquery | `EXISTS` or join per semantics and plan |
| Imposed COMMIT every N rows | commit boundary per business contract |
| Row-by-row cursor + DML | bounded `BULK COLLECT` + `FORALL` |
| Index on every column | targeted index, verifiable decisions |
| `UNION` when `UNION ALL` suffices | `UNION ALL` if multiplicity allows |
| `CUBE` when a few grouping sets suffice | targeted `GROUPING SETS` |
| `DELETE FROM t` to empty, unchecked | `TRUNCATE` only after FK/privilege/authorization checks |
| Denormalized schema without justification | normalize accidental redundancy, keep business snapshots |
