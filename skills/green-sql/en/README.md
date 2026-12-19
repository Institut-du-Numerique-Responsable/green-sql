# green-sql 🌱 (English)

Eco-design skill for the data layer: less CPU, I/O, memory and storage, with the
same business result. Recommendations depend on the DBMS and its version; each
gain is classified measured, estimated with assumptions or unmeasured.

🇫🇷 Français : [`../README.md`](../README.md)

## Usage

The host (Claude Code, Codex, Mistral Vibe) loads `../SKILL.md`. That file tells
the agent which rule files to read for each situation, how to rank each issue
by impact (`frequency × volume × avoidable cost`) and which report to return.
`en/SKILL.md` gives the same instructions in English.

Sample request:

> "Audit this PostgreSQL 16 query, run 50,000 times a day.
> Rank the issues by impact. Run nothing on the database."

The audit stays read-only: no DML, DDL or mutating benchmark.

## Why the data layer?

Repeated queries, retained copies and batch jobs use CPU, memory, I/O and
storage on every run. Technical debt can amplify those costs or prevent safe
correction, including in COBOL/Db2 applications. Measure resources per useful
outcome and in total: faster execution does not prove energy savings.

→ [SQL, mainframe and technical-debt guide](references/why-data-eco-design.md)

## Tree

```
green-sql/
├── SKILL.md            ← entry point (French): routing, procedure, impact grid, report format
├── 01-essentiel/       ← index of the essential rules by impact + audit checklist
├── 02-requetes/        ← generic rules for all engines (GEN), basic and advanced SQL
├── 03-conception/      ← Merise schema, indexes, physical structure
├── 04-plsql/           ← basic and advanced PL/SQL
├── 05-sgbd-oracle/     ← Oracle administration and tuning
├── 06-avance/          ← advanced practices
├── 07-open/            ← PostgreSQL, MySQL/MariaDB, SQLite
├── 08-mainframe/       ← Db2 for z/OS, COBOL/CICS/IMS
├── 09-sqlserver/       ← SQL Server and Azure SQL (MSSQL)
├── references/         ← stakes and technical-debt guide
└── en/                 ← this English tree (same rules, guide in en/SKILL.md)
```

Each rule: **Problem → Rule → Example ❌/✅ → GAIN with proof status → Source**.

## Install

From the repository root:

```bash
# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/green-sql ~/.claude/skills/

# Codex (OpenAI)
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/

# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/
```

Do not overwrite an existing installation unchecked. To uninstall, delete the
`green-sql` folder from the host's `skills` folder.

## Author and license

**Guillaume Gallon (gridboy)** — guillaume.gallon@gmail.com

License **CeCILL v2.1**. The `LICENSE` and `NOTICE` files in the package folder
(`../`) hold the license text and copyright notices.
