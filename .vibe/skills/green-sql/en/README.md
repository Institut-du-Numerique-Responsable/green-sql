# green-sql 🌱 (English)

Eco-design skill for the data layer: **less CPU, less I/O, less memory, less storage**.

## Author

**Guillaume Gallon (gridboy)** — Institut du Numérique Responsable
https://institutnr.org — guillaume.gallon@gmail.com

## License

**CeCILL v2.1** (French free license, see `LICENSE` at repo root). Free use,
including commercial, **with mandatory author attribution**:

> "green-sql, Copyright (c) 2026 Guillaume Gallon (gridboy) — Institut du
> Numérique Responsable, distributed under CeCILL v2.1 license"

## Layout

```
green-sql/
├── SKILL.md / en/SKILL.md     ← entry point (FR / EN)
├── 01-essentiel/             ← ⭐ top 25 rules + 41-point checklist
├── 02-requetes/              ← SQL: basic and advanced
├── 03-conception/            ← Merise schema, indexes, physical structure
├── 04-plsql/                 ← lean PL/SQL, basic and advanced
├── 05-sgbd-oracle/           ← DBMS admin + Oracle tuning
└── 06-avance/                ← advanced cross-cutting practices
```

Every rule follows: **Problem → Rule → Example ❌→✅ → quantified GAIN → Source** (128 rules).

## Install

```bash
# Vibe
cp -r green-sql ~/.vibe/skills/

# Claude Code
cp -r green-sql ~/.claude/skills/
```

🇫🇷 French documentation: see the parent folder.
