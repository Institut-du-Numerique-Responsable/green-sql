<!--
green-sql — Copyright (c) 2026 Guillaume Gallon (gridboy)
Distributed under CeCILL v2.1 license (see LICENSE). Author attribution required.
-->

# green-sql 🌱 (English)

> **Lean SQL.** green-sql helps AI agents audit SQL queries, PL/SQL code and
> database schemas to reduce the resources they use. The corpus comes from
> Oracle and Merise courses; its recommendations are conditional and must be
> adapted to the DBMS and its version. The skill preserves business results and
> distinguishes measured gains from gains still to be verified.

An **Agent Skills** package (Vibe, Claude Code, Codex, and any compatible agent)
with sourced eco-design rules for the data layer.

<!-- Stickers / Badges -->
<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-CeCILL%20v2.1-blue.svg?style=for-the-badge" alt="Licence CeCILL v2.1"></a>
  <img src="https://img.shields.io/badge/type-Agent%20Skill-8A2BE2.svg?style=for-the-badge" alt="Agent Skill">
  <img src="https://img.shields.io/badge/Green%20IT-Lean%20SQL-00C853.svg?style=for-the-badge" alt="Green IT">
  <img src="https://img.shields.io/badge/language-English-0055D4.svg?style=for-the-badge" alt="English">
  <img src="https://img.shields.io/badge/SQL-Oracle%20%2B%20Merise-orange.svg?style=for-the-badge" alt="SQL Oracle + Merise">
  <img src="https://img.shields.io/badge/agents-Vibe%20%7C%20Claude%20Code%20%7C%20Codex-black.svg?style=for-the-badge" alt="Compatible agents">
  <a href="#author--license"><img src="https://img.shields.io/badge/author-Guillaume%20Gallon%20(gridboy)-green.svg?style=for-the-badge" alt="Author"></a>
</p>

🇫🇷 [Version française](README.md)

## Why?

A poorly written query can use far more resources than a lean one. A useless
index slows every write. A schema with accidental redundancy wastes storage on
every read. **green-sql** gives your AI agent sourced rules to detect and fix
these issues while preserving business results, classifying each gain as
**measured**, **estimated with assumptions**, or **unmeasured**.

## Scope and limits

The skill covers three DBMS families, **without transposing one engine's rules to another**:

| Family | Folder | Examples |
|---|---|---|
| Oracle (historical documentary baseline) | `02`–`06` | PL/SQL, ASSM, tablespaces, `DBMS_STATS`, `CONNECT BY` |
| Open source | `07-open/` | PostgreSQL (`EXPLAIN ANALYZE`, partial indexes), MySQL/MariaDB (`ANALYZE TABLE`), SQLite (relational properties only) |
| Mainframe | `08-mainframe/` | Db2 for z/OS (`RUNSTATS`, `PLAN_TABLE`, BIND/host variables, `FETCH FIRST`, APPLCOMPAT, keyset pagination, isolation, packages) + embedded COBOL SQL / CICS / IMS (bounded rowsets, SQLCA, NULL indicators, CICS syncpoint, batch restart, GETPAGE/MIPS metrics) |

The skill provides **instructions**: it embeds no SQL engine and no automatic connection
to production. Less resource usage is an intermediate indicator, not a direct measure
of energy saved.

## Example

```sql
-- ❌ Before: function on the column -> no index, full scan
--    (same projection, same business need: orders of year 2026)
SELECT id, total_amount, created_at
FROM orders
WHERE EXTRACT(YEAR FROM created_at) = 2026;

-- ✅ After: sargable half-open interval on the DATE column
SELECT id, total_amount, created_at
FROM orders
WHERE created_at >= DATE '2026-01-01'
  AND created_at <  DATE '2027-01-01';
```

**Problem**: `EXTRACT(YEAR FROM created_at)` prevents using an index on `created_at`.
**Fix**: half-open interval `>= start AND < next year start` (covers all of Dec 31).
**GAIN**: unmeasured by default — potential reduction in the share of the table read, to be measured (logical reads before/after).
**Protocol**: same data, same binds, documented repetitions, multiset comparison of results.

## Contents

```
skills/green-sql/                  ← single source package
├── SKILL.md                        ← entry point, audit procedure
├── 01-essentiel/                   ← ⭐ top 25 rules + audit checklist
├── 02-requetes/                    ← SQL: basic and advanced
├── 03-conception/                  ← Merise schema, indexes, physical structure
├── 04-plsql/                       ← lean PL/SQL, basic and advanced
├── 05-sgbd-oracle/                 ← DBMS admin + Oracle tuning
├── 06-avance/                      ← advanced cross-cutting practices
├── 07-open/                        ← open-source DBMS: PostgreSQL, MySQL/MariaDB, SQLite
├── 08-mainframe/                   ← mainframe: DB2 for z/OS (RUNSTATS, PLAN_TABLE, MIPS...)
└── en/                             ← English translation (same rules)
```

### Rule format

```
### Rule SQL-2 — WITH (CTE) to factorize
**Problem**: a costly block may be recomputed at each occurrence.
**Rule**: declare the block in a WITH (may be merged/materialized depending on the plan).
**Example**: ❌ ... → ✅ WITH agg AS (...) SELECT ...
**GAIN**: unmeasured by default — proof status stated (measured / estimated / unmeasured).
**Source**: Advanced SQL V1 4-26 ; Oracle, query transformations
```

### Flagship rules

| Rule | Gain |
|---|---|
| Project only useful columns | less network traffic — **unmeasured** by default |
| Sargable filters (half-open interval on DATE) | potentially less of the table read |
| `EXISTS` chosen by semantics and plan | unmeasured — compare plans |
| Normalized schema (accidental redundancy) | less storage and fewer writes |
| Bounded `BULK COLLECT` + `FORALL` in PL/SQL | fewer round-trips depending on batch count |
| Commit boundary per business contract | redo/undo I/O to evaluate, not guaranteed |
| Partition pruning (Oracle, justified) | only relevant partitions read — to be measured |
| Targeted indexes, verifiable decisions | write cost included in the audit |

## Quick install per host

From the clone root, the single source package is `skills/green-sql/`.

```bash
# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/
# then in Vibe: /green-sql

# Codex (OpenAI)
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/
# then in Codex: $green-sql

# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/green-sql ~/.claude/skills/
# then in Claude: /green-sql
```

- **Existing install**: never silently overwrite — remove the old directory or copy explicitly after checking.
- **Uninstall**: delete the `green-sql` directory from the host's `skills` folder.
- **Project-level variants**: some hosts accept project-level skills — see their docs.

## Usage

1. Load the skill (`/green-sql` in Vibe/Claude, `$green-sql` in Codex)
2. Show it a SQL / PL/SQL file or a schema to audit
3. It answers with: **Location → Problem → Preconditions/DBMS → Rule → Fix →
   Semantic check → Gain and proof status → Trade-offs/risks**

Suggested first prompt:
> "Audit this Oracle 19c query. Preserve results and transactions. Give the
> problems, proposed fixes, and the measurements needed. Do not execute anything
> on the database."

## Validation and compatibility

| Host | Structure | Real test |
|---|---|---|
| Mistral Vibe | Agent Skills frontmatter validated | see validation docs |
| Codex | Agent Skills frontmatter validated | see validation docs |
| Claude Code | Agent Skills frontmatter validated | see validation docs |

Compatibility concerns the **host** that loads the files; a bare API call to a model
does not discover a skills folder. Mark "not tested" when no real run was performed.

## Sources

Oracle 9i courses (Introduction to SQL, Advanced SQL, PL/SQL, DBA Fundamentals I & II,
Performance Tuning Guide) and Merise (Supinfo) — historical sources, not redistributed.
See `docs/` for versioned official references.

## Author & License

**Guillaume Gallon (gridboy)** — ✉️ guillaume.gallon@gmail.com

Distributed under **CeCILL v2.1** (French free license, CEA/CNRS/Inria).
See [`LICENSE`](LICENSE) for the license text and copyright notices.
