# Architecture and distribution

## Canonical source

The single editorial source of the skill package is:

```
skills/green-sql/
```

The tree `.vibe/skills/green-sql/` is a **generated mirror** kept identical to
`skills/green-sql/` (verified by `scripts/validate-structure.sh`). Edit only
`skills/green-sql/`; regenerate the mirror with:

```bash
rm -rf .vibe/skills/green-sql && cp -r skills/green-sql .vibe/skills/green-sql
```

## Package layout

```
skills/green-sql/
├── SKILL.md                  ← single discoverable entry point (frontmatter: name=green-sql)
├── README.md                 ← short package readme (French)
├── LICENSE                   ← official CeCILL v2.1 text (French), unmodified
├── NOTICE                    ← project/author mentions
├── 01-essentiel/             ← top 25 rules + audit checklist
├── 02-requetes/             ← SQL rules, basic and advanced
├── 03-conception/            ← schema, index, physical structure rules
├── 04-plsql/                 ← PL/SQL rules
├── 05-sgbd-oracle/           ← DBMS admin + Oracle tuning rules
├── 06-avance/                ← advanced cross-cutting practices
├── 07-open/                  ← open-source DBMS rules (PostgreSQL, MySQL/MariaDB, SQLite)
├── 08-mainframe/             ← mainframe rules (DB2 for z/OS)
└── en/                       ← English translation (same rule IDs)
    ├── SKILL.md             ← plain English guide (NOT a second entry point)
    └── ...                   ← mirrors the FR folders
```

## DBMS families covered (no cross-engine transposition)

| Family | Folders | Examples |
|---|---|---|
| Oracle (historical documentary baseline) | `02`–`06` | PL/SQL, ASSM, tablespaces, `DBMS_STATS`, `CONNECT BY` |
| Open source | `07-open/` | PostgreSQL, MySQL/MariaDB, SQLite |
| Mainframe | `08-mainframe/` | Db2 for z/OS + embedded COBOL SQL, CICS/IMS. Three files: `regles-mainframe-db2.md` (MF-1..7), `regles-db2-zos.md` (DB2-01..10), `regles-cobol-cics.md` (COBOL-01..09). Load only when Db2/z/OS/COBOL/CICS is involved |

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
