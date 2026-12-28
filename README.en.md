<!--
green-sql — Copyright (c) 2026 Guillaume Gallon (gridboy)
Distributed under CeCILL v2.1 license (see LICENSE). Author attribution required.
-->

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Institut-du-Numerique-Responsable/.github/main/profile/assets/inr-logo-horizontal-blanc.svg">
    <img src="https://raw.githubusercontent.com/Institut-du-Numerique-Responsable/.github/main/profile/assets/inr-logo-horizontal-couleur.svg" alt="Institut du Numérique Responsable" width="300">
  </picture>
</p>

# green-sql 🌱 (English)

🇫🇷 [Version française](README.md)

> **Lean SQL.** green-sql is a skill for AI agents (Claude Code, Claude app, Codex, Mistral
> Vibe and any Agent Skills host). It audits SQL queries, PL/SQL, embedded COBOL
> SQL and schemas, ranks each issue by real impact and proposes fixes that keep
> the business result unchanged.

<!-- Stickers / Badges -->
<p align="center">
  <a href="https://github.com/Institut-du-Numerique-Responsable/green-sql/releases/latest"><img src="https://img.shields.io/github/v/release/Institut-du-Numerique-Responsable/green-sql?style=for-the-badge" alt="Latest release"></a>
  <a href="https://github.com/Institut-du-Numerique-Responsable/green-sql/actions/workflows/validate.yml"><img src="https://img.shields.io/github/actions/workflow/status/Institut-du-Numerique-Responsable/green-sql/validate.yml?style=for-the-badge&label=validation" alt="Structure validation"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-CeCILL%20v2.1-blue.svg?style=for-the-badge" alt="Licence CeCILL v2.1"></a>
  <img src="https://img.shields.io/badge/type-Agent%20Skill-8A2BE2.svg?style=for-the-badge" alt="Agent Skill">
  <img src="https://img.shields.io/badge/Green%20IT-Lean%20SQL-00C853.svg?style=for-the-badge" alt="Green IT">
  <img src="https://img.shields.io/badge/language-English%20%7C%20Français-0055D4.svg?style=for-the-badge" alt="English and French">
  <img src="https://img.shields.io/badge/DBMS-Oracle%20%7C%20PostgreSQL%20%7C%20MySQL%20%7C%20Db2%20z%2FOS-orange.svg?style=for-the-badge" alt="Supported DBMS">
  <img src="https://img.shields.io/badge/agents-Vibe%20%7C%20Claude%20%7C%20Codex-black.svg?style=for-the-badge" alt="Compatible agents">
  <a href="#author--license"><img src="https://img.shields.io/badge/author-Guillaume%20Gallon%20(gridboy)-green.svg?style=for-the-badge" alt="Author"></a>
</p>

<p align="center"><strong>Website</strong>: <a href="https://institut-du-numerique-responsable.github.io/green-sql/en/">institut-du-numerique-responsable.github.io/green-sql/en</a></p>

---

## What the skill does

You give your agent a query, a PL/SQL file, a COBOL program or application code
that queries a database. The agent:

1. identifies the DBMS, its version, the execution frequency and the volumes;
2. loads only the relevant rules (Oracle, PostgreSQL, MySQL/MariaDB, SQLite, Db2 for z/OS);
3. rates each issue **High**, **Medium** or **Low** from
   `frequency × volume × avoidable cost`;
4. proposes a semantically equivalent fix (same rows, NULLs, order, atomicity);
5. classifies each gain **measured**, **estimated with assumptions** or **unmeasured**, and gives the measurement protocol.

The audit stays read-only. The agent runs no DML, no DDL, no `TRUNCATE`, no
mutating benchmark, and invents no figure.

## Sample finding

```markdown
### [High] orders_api.py:42: N+1 query on customer
- Problem: one customer query per open order (~500 per call, ~20,000 calls/day).
- DBMS / preconditions: PostgreSQL 16; customer.id primary key; orders.customer_id NOT NULL.
- Rule: GEN-1, remove N+1 queries.
- Fix:
  SELECT o.id, c.name FROM orders o JOIN customer c ON c.id = o.customer_id WHERE o.status = 'open';
- Semantic check: join on a unique key with a NOT NULL FK, so the same rows.
- Gain: ~10 M queries/day avoided, estimated with assumptions; measure with pg_stat_statements.
- Trade-offs / risks: no index added; check the join plan.
```

The report ends with a summary table sorted by impact, the assumptions, the
measurement protocol and the list of what was not verified.

## Why the data layer?

A query run on every screen, a write echoed into several indexes or a batch
rerun every night use CPU, memory, I/O and storage on each run. A small cost
repeated a million times a day outweighs a large monthly one, so green-sql
ranks by frequency.

Data kept without limit also takes storage, backups and maintenance. The French
[RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/)
covers retention periods.

On the mainframe, COBOL/Db2 applications handle large transactional and batch
volumes. A row-by-row SQL call or a full batch restart repeats millions of
times there. Measure frequency, GETPAGE, CPU time and written volumes, not only
the duration of one query.

Technical debt keeps these costs alive: a query written for a small table, an
index nobody can explain, a batch without reliable restart. A targeted,
measured and reversible fix often costs less than a rewrite, because migration
and parallel running cost resources too.

A drop in response time, GETPAGE or MSU does not measure saved kWh. Compare
resources per useful outcome and in total.

→ [Guide: SQL, mainframe and technical-debt stakes](skills/green-sql/en/references/why-data-eco-design.md)

## Scope

| Family | Folder | Content |
|---|---|---|
| All engines | `01-essentiel/`, `02-requetes/` | essential rules by impact, N+1, keyset pagination, batched writes, retention, connection pool, cache, sargability, EXISTS, CTE, UNION ALL |
| Design | `03-conception/` | Merise normalization, indexes, types, primary keys, joins |
| Oracle | `04-plsql/`, `05-sgbd-oracle/`, `06-avance/` | PL/SQL (`BULK COLLECT`, `FORALL`), `DBMS_XPLAN` plans, statistics, NOLOGGING, partitioning |
| Open source | `07-open/` | PostgreSQL (`EXPLAIN ANALYZE`, partial indexes), MySQL/MariaDB (`ANALYZE TABLE`, `EXPLAIN ANALYZE`), SQLite |
| SQL Server | `09-sqlserver/` | actual plan and reads, Query Store, implicit conversions, `sp_executesql`, `NOLOCK`, scalar functions, filtered indexes |
| Mainframe | `08-mainframe/` | Db2 for z/OS (RUNSTATS, PLAN_TABLE, APPLCOMPAT, isolation, packages) and embedded COBOL/CICS/IMS SQL (rowsets, SQLCA, syncpoint, batch restart) |

The agent transposes no rule from one engine to another. The skill
holds instructions only, with no SQL engine and no automatic database connection.

## Install

**Claude Code, in one command** (plugin):

```
/plugin install green-sql --marketplace Institut-du-Numerique-Responsable/green-sql
```

Or copy the folder, from the clone root:

```bash
# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/green-sql ~/.claude/skills/

# Codex (OpenAI)
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/

# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/
```

**Claude app (claude.ai, Claude Desktop)**: build the archive, then upload it in
*Settings > Capabilities > Skills* (code execution must be enabled).

```bash
bash scripts/package-skill.sh   # writes dist/green-sql.zip
```

The same archive works with the Claude API (`/v1/skills` endpoint).

- **Update**: delete the old `green-sql` folder before copying. Do not overwrite it unchecked.
- **Uninstall**: delete the `green-sql` folder from the host's `skills` folder.
- **Project level**: some hosts accept a per-project skills folder; see their documentation.

## Usage

Invoke the skill (`/green-sql` on Claude Code and Vibe, `$green-sql` on Codex),
or describe your request: the host loads it when the request concerns SQL
performance or sobriety.

Sample requests:

> "Audit this Oracle 19c query. Preserve results and transactions. It runs
> 50,000 times a day. Run nothing on the database."

> "Does this Python service issue N+1 queries on PostgreSQL 16? Rank the issues by impact."

> "Review this COBOL batch program on Db2 12: SQL calls, commits, restart."

Give the execution frequency and volumes when you know them: the agent rates
impact more accurately.

## Automatic pull request review

`examples/github-action/sql-review.yml` is a GitHub workflow to copy into your
repository: on each pull request that touches SQL, an agent loads green-sql,
reads the diff and posts a comment. Each run calls a model, so it has a cost.
The workflow has not run in CI yet. See [docs/ci-review.md](docs/ci-review.md).

## Package content

```
skills/green-sql/
├── SKILL.md            ← entry point: routing, procedure, impact grid, report format (French)
├── 01-essentiel/       ← index of the essential rules by impact + audit checklist
├── 02-requetes/        ← generic rules (GEN), basic SQL (SQL) and advanced SQL (SA)
├── 03-conception/      ← schema (SCH), indexes (IDX), physical structure (RC)
├── 04-plsql/           ← PL/SQL (PLSQL, PL-A)
├── 05-sgbd-oracle/     ← Oracle administration (SGBD) and tuning (OR)
├── 06-avance/          ← advanced practices (PA)
├── 07-open/            ← PostgreSQL, MySQL/MariaDB, SQLite (OPEN)
├── 08-mainframe/       ← Db2 for z/OS (MF, DB2) and COBOL/CICS/IMS (COBOL)
├── 09-sqlserver/       ← SQL Server and Azure SQL (MSSQL)
├── references/         ← stakes and technical-debt guide
└── en/                 ← English translation and guide, same rule IDs
```

Every rule follows the same format:

```
### GEN-2 — Keyset pagination rather than deep OFFSET
**Problem** → **Rule** (preconditions) → **Example** ❌/✅ → **GAIN** + proof status → **Source**
```

### High-impact rules

| Rule | Typical impact |
|---|---|
| GEN-1: remove N+1 queries | N+1 round-trips cut to 1 or a few batches |
| GEN-2: keyset pagination | rows read per page independent of depth |
| GEN-6 and PLSQL-1: batched writes | fewer round-trips and executions |
| RC-3: sargable filters | index access possible instead of a full scan |
| SQL-5: project useful columns | fewer bytes transferred, above all with LOBs |
| GEN-7: commit boundary from the business contract | fewer log waits without breaking atomicity |
| GEN-3: retention and purge | less storage, backup and maintenance |

No gain is guaranteed: the agent measures it or gives the protocol to do so.

## Documentation

Start with the [guide](https://institut-du-numerique-responsable.github.io/green-sql/guide/en/): getting started, SQL examples, measuring a gain, contributing. Its pages live in [`site/guide/`](site/guide/).

| Document | Content |
|---|---|
| [`docs/audit-contract.md`](docs/audit-contract.md) | what an audit may and may not do, invariants, prioritization |
| [`docs/measurement.md`](docs/measurement.md) | estimated and executed plans, before/after protocol, metrics per engine |
| [`docs/architecture.md`](docs/architecture.md) | package layout, Vibe mirror, host discovery |
| [`docs/validation.md`](docs/validation.md) | structural checks, evaluation scenarios, test matrix |
| [`docs/sources.md`](docs/sources.md) | historical sources and dated official references |

Structural check: `bash scripts/validate-structure.sh`.

## Compatibility

| Host | Agent Skills structure | Real run |
|---|---|---|
| Claude Code | validated by the script | see `docs/validation.md` |
| Claude app, Claude API | `dist/green-sql.zip` archive validated by the script | see `docs/validation.md` |
| Codex | validated by the script | see `docs/validation.md` |
| Mistral Vibe | validated by the script | see `docs/validation.md` |

The host loads the skill files. Without an uploaded skill (archive or folder),
a direct API call to a model does not discover it.

## Sources

Oracle 9i courses (Introduction to SQL, Advanced SQL, PL/SQL Avancé, DBA
Fundamentals I & II, Performance Tuning Guide) and Merise (Supinfo), cited but
not redistributed, plus the official Oracle, PostgreSQL, MySQL, MariaDB and IBM
documentation. Dated list: [`docs/sources.md`](docs/sources.md).

## Contributing

A wrong rule, a missing rule, a trial on a real database: see
[CONTRIBUTING.md](CONTRIBUTING.md) (issues and pull requests in English are
welcome). The most useful feedback is an audit compared with your own
measurements.

## Author & License

**Guillaume Gallon (gridboy)** — ✉️ guillaume.gallon@gmail.com

Distributed under **CeCILL v2.1** (French free license, CEA/CNRS/Inria).
See [`LICENSE`](LICENSE) for the license text and copyright notices.
