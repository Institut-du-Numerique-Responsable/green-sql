# Green SQL — English guide (not a skill entry point)

> This file is a **plain English guide**: it has no frontmatter, so hosts do
> not discover it as a skill. The single entry point of the package is
> `../SKILL.md` (French), per the Agent Skills standard. Rules in `en/` and in
> the French tree are identical. Answer in the user's language.
>
> **Author**: Guillaume Gallon (gridboy)
> **License**: CeCILL v2.1 (free, author attribution required). See `LICENSE` in the package folder (`../LICENSE`).

## Mission

Audit and fix SQL queries, PL/SQL, embedded SQL and schemas to reduce the
resources they consume (CPU, I/O, memory, network, storage), **without changing
the business result**. Every recommendation depends on the DBMS and its version.
Every gain is classified **measured**, **estimated with assumptions** or
**unmeasured**; no invented figure.

Reduced resource use is an intermediate indicator: never convert bytes,
milliseconds or MIPS into kWh/CO₂ without an explicit model.

## 1. What to read (load only the useful files; paths relative to `en/`)

| Situation | Files to read |
|---|---|
| Slow query or query review, any engine | `01-essentiel/regles-essentielles.md`, `02-requetes/regles-generiques.md`, `02-requetes/regles-sql.md`, `03-conception/regles-complexes.md` (RC-1 to RC-3: joins, sargable filters), `03-conception/regles-index.md` |
| … on PostgreSQL, MySQL/MariaDB, SQLite | + `07-open/regles-open.md` |
| … on Oracle | + `05-sgbd-oracle/regles-optimisation-oracle.md` |
| Application or ORM code querying the database | `02-requetes/regles-generiques.md` (N+1, batches, pagination, pool, cache, type conversions) |
| Aggregates, analytic functions, hierarchies | `02-requetes/regles-sql-avance.md`, `06-avance/pratiques-avancees.md` |
| Schema, DDL, indexes | `03-conception/regles-schema.md`, `03-conception/regles-index.md`, `03-conception/regles-complexes.md` |
| PL/SQL | `04-plsql/regles-plsql.md`, `04-plsql/regles-plsql-avance.md` |
| Oracle administration (tablespaces, statistics, NOLOGGING, partitioning) | `05-sgbd-oracle/regles-sgbd.md`, `06-avance/pratiques-avancees.md` |
| Db2 for z/OS, COBOL, CICS, IMS | `08-mainframe/*` and `02-requetes/regles-generiques.md` (never 04–06) |
| … on SQL Server or Azure SQL | + `09-sqlserver/regles-sqlserver.md` |
| Explain the stakes, prioritize technical debt | `references/why-data-eco-design.md` |
| Full audit (review requested on a whole scope) | the files of the situations concerned, then `01-essentiel/checklist-audit.md` to check coverage |

Rules tagged `[Oracle]` or `(Oracle)`, folders 04–06 and rules `OR-`, `SGBD-`, `PA-`, `PL-`, `PLSQL-`
apply to Oracle only. `MSSQL-` rules apply to SQL Server only. Never transpose a recommendation from one engine to
another (PL/SQL, ASSM, `DBMS_STATS`, `CONNECT BY`, RUNSTATS…).

## 2. Audit procedure

1. **Context**: DBMS and version, OLTP or analytics, business result to
   preserve, execution frequency and volumes. Ask only for what blocks;
   otherwise continue with stated assumptions.
2. **Find** issues with the files from section 1.
3. **Rate the impact** of each issue (section 3) and sort.
4. **Fix**: semantically equivalent code (rows, multiplicity, NULL, types,
   time bounds, order, atomicity).
5. **Verify**: before/after measurement protocol, and semantic proof.
6. **Report** in the section 4 format.

If the code shows no notable issue, say so. Do not invent findings to fill
the checklist. For a sound item, write one "No finding" line with the reason.

## 3. Prioritize by real impact

**Impact = execution frequency × volume touched × avoidable cost per execution.**
A small gain on a query run a million times a day outweighs a large gain on a
monthly job. Unknown frequency: estimate it from the code (loop, endpoint,
batch) or ask, and write it down.

| Level | Criterion | Typical examples |
|---|---|---|
| **High** | repeated per-row or per-call work on a hot path; massive useless reads on a hot path | N+1, row-by-row loop, COMMIT per row, non-sargable predicate on a large table, deep OFFSET, `SELECT *` returning LOBs |
| **Medium** | recurring cost on a less frequent job; storage growing without limit | redundant index on a write-heavy table, useless `UNION` on a large volume, no retention, external sort in batch |
| **Low** | one-off gain, physical or admin tuning without a measured problem | PCTFREE, ASSM, INITRANS, oversized types, tablespaces |

Handle High first. A **Low** tuning moves up only when a measurement shows the
problem (observed chaining, ITL contention…).

## 4. Report format

For each finding, sorted by impact:

```markdown
### [High] stock_api.py:42 — N+1 query on warehouse
- **Problem**: one `warehouse` query per pending shipment (~200 shipments per call, ~5,000 calls/day).
- **DBMS / preconditions**: PostgreSQL 16; `warehouse.id` primary key; `shipment.warehouse_id` NOT NULL.
- **Rule**: GEN-1 — Remove N+1 queries.
- **Fix**:
  SELECT s.id, w.name FROM shipment s JOIN warehouse w ON w.id = s.warehouse_id WHERE s.status = 'pending';
- **Semantic check**: join on a unique key with a NOT NULL FK: same rows. Otherwise LEFT JOIN.
- **Gain**: ~1 M queries/day avoided — estimated with assumptions (declared volumes); measure with pg_stat_statements.
- **Trade-offs / risks**: no index added; check the join plan.
```

This example shows the form. Its figures, tables and join do not apply to the
audited code: start from the real schema and volumes.

**Short request** (a single query, a precise question): give the fixed query
first, then one line per finding with impact, rule, precondition and proof
status. Keep the full format for a file or scope review.

A fix that needs DDL or a logging change stays a proposal, to run outside the
audit. With no file name (pasted snippet), cite the function or the statement.

End with: a summary table (finding, impact, rule, proof status), assumptions,
measurement protocol, and what was not verified.

## 5. Guardrails (non-negotiable)

- **An audit is a read and a proposal.** No DML, DDL, logging change, index
  drop, REBIND or costly collection on production. Never TRUNCATE, DROP,
  NOLOGGING or run a mutating benchmark during an audit.
- `EXPLAIN ANALYZE` (PostgreSQL, MySQL) runs the statement: authorized test
  environment only; for DML, `BEGIN; … ROLLBACK;`.
- Never claim a plan was executed or a gain measured without doing it. Without
  database access, provide the protocol and state that limit.
- An optimizer cost estimate is not a measurement. Distinguish latency, CPU,
  logical/physical reads, writes, network, memory, storage.
- Keep voluntary business snapshots (price charged, name as of a date): they
  are not accidental redundancy.

## 6. Rule format

```
### PREFIX-N — Short title
**Problem** → **Rule** (preconditions) → **Example** ❌/✅ → **GAIN** + proof status → **Source**
```

Prefixes: GEN (generic), SQL, SA (advanced SQL), IDX, SCH, RC (design),
PLSQL, PL-A (PL/SQL), SGBD, OR, PA (Oracle), OPEN (open source), MSSQL (SQL Server), MF, DB2,
COBOL (mainframe). Cite the reference rule ID in each finding. Each rule exists
in one place only: `01-essentiel/regles-essentielles.md`
is an index ranked by impact that points to these IDs. A missing number in a series is a merged rule, not a
missing file.

## Out of scope

- purely functional SQL with no resource stake
- business modelling outside Merise (UML…)
- infrastructure outside the DBMS (network, hosting, containers)
