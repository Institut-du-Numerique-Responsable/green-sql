---
name: green-sql
description: >
  Load this skill to audit, fix and optimize SQL queries, PL/SQL code and
  database schemas for lower environmental impact (sobriety / green IT).
  Use it when the user asks to optimize SQL performance, review a database
  schema, reduce the resource footprint of a DBMS, apply eco-design rules to
  the data layer, or mentions green/sobriety concerns about SQL/PL/SQL/DB
  code. 128 sourced rules with quantified gains, from Oracle 9i courses and
  Merise. Author: Guillaume Gallon (gridboy), CeCILL v2.1 license.
user-invocable: true
license: CeCILL-2.1
compatibility: Agent Skills standard (Vibe, Claude Code, Codex, OpenCode, Cursor)
metadata:
  display-name: "Green SQL — lean & performant SQL"
  short-description: "Queries and schemas that consume fewer resources"
  author: "Guillaume Gallon (gridboy) — Institut du Numérique Responsable"
  author-url: "https://institutnr.org"
  lang: en
---

# Green SQL — lean & performant SQL

> **Author**: Guillaume Gallon (gridboy) — Institut du Numérique Responsable
> https://institutnr.org — guillaume.gallon@gmail.com
> **License**: CeCILL v2.1 (free, attribution required). See `LICENSE` at repo root.
> 🇫🇷 French version: `../SKILL.md` and sibling folders.

## Mission

Turn Oracle/Merise best practices into actionable eco-design rules for code.
Goal: **less CPU, less disk I/O, less memory, less storage = less energy consumed**.

## Layout (recommended reading order)

```
green-sql/
├── SKILL.md / en/SKILL.md            ← entry point (FR / EN)
├── 01-essentiel/                     ← ⭐ START HERE
│   ├── regles-essentielles.md         ← top 25 rules by impact (Tier 1/2/3)
│   └── checklist-audit.md            ← 41-point audit checklist
├── 02-requetes/                      ← SQL QUERIES
├── 03-conception/                    ← SCHEMA & PHYSICAL STRUCTURE
├── 04-plsql/                         ← PL/SQL
├── 05-sgbd-oracle/                   ← DBMS ADMIN & ORACLE TUNING
└── 06-avance/                        ← ADVANCED CROSS-CUTTING PRACTICES
```

English translations live under `en/` mirroring the same structure.

## Rule format (identical in every file)

```
### Rule XX-N — Short title
**Problem**: what wastes resources (1 sentence)
**Rule**: the action to apply (imperative)
**Example**: ❌ bad code → ✅ lean code
**GAIN**: resource(s) saved + order of magnitude (e.g. "disk I/O ÷ 100")
**Source**: course/document the rule comes from
```

When you apply a rule, always answer with: **Problem → Fix → GAIN**.

## Audit procedure

1. **Read `01-essentiel/regles-essentielles.md`** (or `en/...`) for the top 25.
2. **Go deeper** in the relevant folder (02–06) for the code domain.
3. **Check** with the 41-point checklist.
4. For each issue found:
   - **Problem**: what wastes resources
   - **Rule applied**: which one (number + title)
   - **Fix**: lean code (diff if existing code)
   - **GAIN**: I/O / CPU / memory / storage saved, quantified when possible
5. Never delete data or change a production schema without explicit user approval.

## Cross-cutting principles

- **Measure before optimizing**: EXPLAIN PLAN / execution plans.
- **Sobriety > brute force**: a well-written query beats oversized hardware.
- **No redundancy**: store each piece of data once.
- **Limit writes**: every DML = redo/undo = disk I/O.
- **Always quantify the GAIN** (÷10, ÷100, ×1000 less I/O).

## Out of scope (do not load this skill for)

- purely functional SQL with no performance/sobriety concern
- business modeling (UML, MCD outside Merise)
- non-DBMS infrastructure (network, hosting, containers)
- license/author questions about the skill itself
