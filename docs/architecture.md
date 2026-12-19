# Architecture and distribution

## Canonical source

The single editorial source of the skill package is:

```
skills/green-sql/
```

Two trees are **generated mirrors** kept identical to `skills/green-sql/`
(verified by `scripts/validate-structure.sh`):

- `.vibe/skills/green-sql/` for Mistral Vibe;
- `plugins/green-sql/skills/green-sql/` inside the Claude plugin. The Claude
  plugin directory accepts only Markdown, JSON, YAML and images from
  unverified publishers, so the plugin lives in its own folder, away from the
  scripts, the site and the CI of the repository.

Edit only `skills/green-sql/`, then regenerate both mirrors:

```bash
bash scripts/sync-mirrors.sh
```

## Package layout

```
skills/green-sql/
├── SKILL.md                  ← single entry point: routing table, audit procedure, impact grid, report format
├── README.md                 ← short package readme (French)
├── LICENSE                   ← official CeCILL v2.1 text (French), unmodified
├── NOTICE                    ← project/author mentions
├── 01-essentiel/             ← index of the essential rules ranked by impact + audit checklist
├── 02-requetes/             ← SQL rules: generic (all engines), basic and advanced
├── 03-conception/            ← schema, index, physical structure rules
├── 04-plsql/                 ← PL/SQL rules
├── 05-sgbd-oracle/           ← DBMS admin + Oracle tuning rules
├── 06-avance/                ← advanced cross-cutting practices
├── 07-open/                  ← open-source DBMS rules (PostgreSQL, MySQL/MariaDB, SQLite)
├── 08-mainframe/             ← mainframe rules (Db2 for z/OS, COBOL/CICS/IMS)
├── 09-sqlserver/             ← SQL Server and Azure SQL rules (MSSQL)
├── references/               ← eco-design rationale and technical-debt guide
└── en/                       ← English translation (same rule IDs)
    ├── SKILL.md              ← plain English guide without frontmatter (not a second entry point)
    └── ...                   ← mirrors the FR folders
```

## DBMS families covered (no cross-engine transposition)

| Family | Folders | Examples |
|---|---|---|
| All engines | `01`, `02` | essential rules (those tagged `[Oracle]` excepted), `regles-generiques.md` (GEN-1..8: N+1, keyset pagination, retention, pool, cache, batched writes, transaction boundary, implicit type conversions), portable SQL rules |
| Design | `03` | schema, indexes, physical structure; Oracle examples, principles mostly portable |
| Oracle | `04`–`06` | PL/SQL, ASSM, tablespaces, `DBMS_STATS`, `CONNECT BY` |
| Open source | `07-open/` | PostgreSQL, MySQL/MariaDB, SQLite |
| SQL Server | `09-sqlserver/` | MSSQL-1..11: actual plan, Query Store, implicit conversions, `sp_executesql`, `NOLOCK`, scalar functions |
| Mainframe | `08-mainframe/` | Db2 for z/OS + embedded COBOL SQL, CICS/IMS. Three files: `regles-mainframe-db2.md` (MF-1, MF-2, MF-5..7), `regles-db2-zos.md` (DB2-01..10), `regles-cobol-cics.md` (COBOL-01..09). Load only when Db2/z/OS/COBOL/CICS is involved |

## How an agent uses the package

`SKILL.md` drives the agent in four steps:

1. a routing table maps each situation (slow query, ORM code, schema, PL/SQL,
   Oracle administration, mainframe, SQL Server) to the files to load, so the
   agent never reads the whole corpus;
2. the audit procedure collects context, frequency and volumes;
3. the impact grid (`frequency × volume × avoidable cost`) ranks findings High,
   Medium or Low;
4. the report format gives one block per finding, with the rule ID and the proof
   status, then a summary table.

Each rule exists in one place only, so copies cannot drift. The essential
rules in `01-essentiel/regles-essentielles.md` form an index ranked by impact:
each line points to the reference rule (GEN-1, SQL-5, RC-3…). The numbers come
from a former list of 25 and stay stable when the order changes; findings cite
the reference ID.

SQL Server has its own rules in `09-sqlserver/` (MSSQL prefix), loaded on top
of the generic rules.

## Eco-design rationale and technical debt

The installed package includes a [French rationale](../skills/green-sql/references/pourquoi-ecoconcevoir-les-donnees.md)
and its [English translation](../skills/green-sql/en/references/why-data-eco-design.md).
They explain recurring data costs, mainframe workloads, technical debt,
remediation trade-offs and the limits of environmental claims. README files and
the skill guides link to them; agents load them for explanations or debt
prioritization, not for every SQL audit. Relative links stay inside the installed
package.

## Languages and entry point

- One `SKILL.md` per installed package; `name` matches the folder (`green-sql`).
- `en/SKILL.md` is intentionally a plain Markdown guide, not a second skill entry
  point: two nested skills with the same `name` would break the Agent Skills
  name/folder rule and create ambiguous discovery.
- The agent answers in the user's language; the English references live under `en/`.

## Host discovery (Agent Skills standard)

| Host | User destination | Invocation |
|---|---|---|
| Mistral Vibe | `~/.vibe/skills/green-sql` | `/green-sql` |
| Codex (OpenAI) | `~/.agents/skills/green-sql` | `$green-sql` |
| Claude Code | `~/.claude/skills/green-sql` | `/green-sql` |
| Claude Code (plugin) | `/plugin install green-sql --marketplace Institut-du-Numerique-Responsable/green-sql` (marketplace in `.claude-plugin/`, plugin in `plugins/green-sql/`) | `/green-sql` |
| Claude app (claude.ai, Desktop) | upload `dist/green-sql.zip` in Settings > Capabilities > Skills | automatic, from the description |
| Claude API | upload `dist/green-sql.zip` to `/v1/skills` | `container.skills` in the request |

`bash scripts/package-skill.sh` builds the archive: one top folder `green-sql/`
with `SKILL.md` at its root, without `.DS_Store`. One frontmatter serves every
host: it uses only the keys Claude accepts (`name`, `description`, `license`,
`compatibility`, `metadata`), which Vibe and Codex read too. The description
stays under 1024 characters and lists French trigger words for French requests.

Compatibility concerns the **host** that loads the files: a bare API call to a
model does not discover a skills folder. The package embeds no SQL engine, no
credentials and no automatic connection to any database.

Install (from the repository root), never silently overwriting an existing install:

```bash
mkdir -p ~/.vibe/skills    && cp -r skills/green-sql ~/.vibe/skills/
mkdir -p ~/.agents/skills  && cp -r skills/green-sql ~/.agents/skills/
mkdir -p ~/.claude/skills  && cp -r skills/green-sql ~/.claude/skills/
```

## Validation

Deterministic structural checks (no secrets, no production database, no model
calls): `scripts/validate-structure.sh`. See `docs/validation.md` for the results
matrix and its limits.
