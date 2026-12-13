# green-sql 🌱

Eco-design skill for the data layer: **less CPU, less I/O, less memory, less storage**.
Recommendations are conditional on the DBMS and its version; gains are classified
measured / estimated / unmeasured.

## Author

**Guillaume Gallon (gridboy)** — guillaume.gallon@gmail.com

## License

Distributed under the **CeCILL v2.1 license** (see the `LICENSE` file at the
repository root). See the repository root for the full license text and
copyright notices.

## Tree

```
green-sql/
├── SKILL.md                  ← entry point
├── README.md                 ← this file
├── 01-essentiel/             ← ⭐ top 25 rules + audit checklist
├── 02-requetes/              ← SQL: basic and advanced
├── 03-conception/            ← Merise schema, indexes, physical structure
├── 04-plsql/                 ← lean PL/SQL, basic and advanced
├── 05-sgbd-oracle/           ← DBMS admin + Oracle tuning
├── 06-avance/                ← advanced cross-cutting practices
├── 07-open/                  ← SGBD open source (PostgreSQL, MySQL/MariaDB, SQLite)
├── 08-mainframe/             ← mainframe (DB2 for z/OS)
└── en/                       ← English version (same rules, plain guide in en/SKILL.md)
```

Each rule: **Problem → Rule → Example ❌→✅ → GAIN with proof status → Source**.

## Install

From the repository root:

```bash
# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/

# Codex (OpenAI)
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/

# Claude Code
mkdir -p ~/.claude/skills && cp -r skills/green-sql ~/.claude/skills/
```

Never silently overwrite an existing installation. Uninstall by deleting the
`green-sql` directory from the host's `skills` folder.
