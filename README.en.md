<!--
green-sql — Copyright (c) 2026 Guillaume Gallon (gridboy)
Distributed under CeCILL v2.1 license (see LICENSE). Author attribution required.
-->

# green-sql 🌱 (English)

> **Lean SQL.** Less CPU, less disk I/O, less memory, less storage — so less energy consumed.

An **Agent Skills** package (Vibe, Claude Code, and any compatible agent) that turns
Oracle 9i and Merise best practices into **128 actionable eco-design rules**,
each with a **quantified gain**.

<!-- Stickers / Badges -->
<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-CeCILL%20v2.1-blue.svg?style=for-the-badge" alt="Licence CeCILL v2.1"></a>
  <img src="https://img.shields.io/badge/rules-128-2ea44f.svg?style=for-the-badge" alt="128 rules">
  <img src="https://img.shields.io/badge/type-Agent%20Skill-8A2BE2.svg?style=for-the-badge" alt="Agent Skill">
  <img src="https://img.shields.io/badge/Green%20IT-Lean%20SQL-00C853.svg?style=for-the-badge" alt="Green IT">
  <img src="https://img.shields.io/badge/language-English-0055D4.svg?style=for-the-badge" alt="English">
  <img src="https://img.shields.io/badge/SQL-Oracle%20%2B%20Merise-orange.svg?style=for-the-badge" alt="SQL Oracle + Merise">
  <img src="https://img.shields.io/badge/agents-Vibe%20%7C%20Claude%20Code%20%7C%20Codex-black.svg?style=for-the-badge" alt="Compatible agents">
  <a href="#author--license"><img src="https://img.shields.io/badge/author-Guillaume%20Gallon%20(gridboy)-green.svg?style=for-the-badge" alt="Author"></a>
</p>

🇫🇷 [Version française](README.md)

## Why?

A poorly written query can consume **10× to 1000× more resources** than a lean one.
A useless index slows every write. A redundant schema wastes storage and energy on
every read. **green-sql** teaches your AI agent to detect and fix these issues
automatically, with the expected gain for each fix.

## Example

```sql
-- ❌ Before: full scan + useless BLOBs + correlated subqueries × N
SELECT * FROM orders o
WHERE UPPER(o.status) LIKE '%paid%'
  AND EXISTS (SELECT o2.id FROM orders o2 WHERE o2.customer_id = o.customer_id);

-- ✅ After green-sql:
-- GAIN: disk I/O ÷ 100, zero useless BLOBs, 1 pass instead of N
SELECT o.id, o.total_amount, o.created_at        -- only useful columns
FROM orders o
WHERE o.status = 'PAID'                          -- sargable → index used
  AND o.created_at >= DATE '2026-01-01'
  AND EXISTS (SELECT 1 FROM customer c WHERE c.id = o.customer_id AND c.active = 1);
```

## Contents — 128 rules with quantified GAIN

```
skills/green-sql/
├── SKILL.md / en/SKILL.md        ← entry point (FR / EN)
├── 01-essentiel/                ← ⭐ TOP 25 rules + 41-point checklist
├── 02-requetes/                 ← SQL: basic and advanced
├── 03-conception/               ← Merise schema, indexes, physical structure
├── 04-plsql/                    ← lean PL/SQL, basic and advanced
├── 05-sgbd-oracle/              ← DBMS admin + Oracle tuning
├── 06-avance/                   ← advanced cross-cutting practices
└── en/                          ← full English translation (mirrors the above)
```

### Rule format

```
### Rule SQL-2 — WITH clause to factorize
**Problem**: a costly block repeated is recomputed at each occurrence.
**Rule**: declare the block in a WITH so it is evaluated only once.
**Example**: ❌ ... → ✅ WITH agg AS (...) SELECT ...
**GAIN**: 2 evaluations → 1. CPU and temp I/O divided by the number of occurrences.
**Source**: Advanced SQL V1 4-26
```

### Flagship rules

| Rule | GAIN |
|---|---|
| No `SELECT *` | I/O ÷ 10 to ÷ 1000 |
| Sargable filters (no function on indexed columns) | full scan → <1% of table read |
| `EXISTS (SELECT 1)` over `IN`/correlated | N executions → stop at first match |
| Normalized schema (Merise) | less redundancy = less storage & I/O |
| `BULK COLLECT` + `FORALL` in PL/SQL | 100 000 context switches → 2 |
| Batch COMMIT (not per row) | 1000× less redo/undo I/O |
| Partition pruning | 90% of I/O saved over 10 years of data |
| Targeted indexes + drop unused ones | faster writes + freed disk |

## Install

```bash
# Vibe (Mistral)
cp -r skills/green-sql ~/.vibe/skills/
# then in Vibe: /reload then /green-sql

# Claude Code
cp -r skills/green-sql ~/.claude/skills/
# then in Claude: /green-sql

# Any Agent Skills-compatible tool: the package is at skills/green-sql/
# also auto-discovered by skills.sh (Vercel) via npx skills add gridboy/green-sql
```

## Usage

1. Load the skill (`/green-sql`)
2. Show it a SQL / PL/SQL file or a schema to audit
3. It applies the rules and answers with: **Problem → Fix → quantified GAIN**

## Sources

Oracle 9i courses (Introduction to SQL, Advanced SQL, PL/SQL, DBA Fundamentals I & II,
Performance Tuning Guide) and Merise (Supinfo).

## Author & License

**Guillaume Gallon (gridboy)** — ✉️ guillaume.gallon@gmail.com

Distributed under **CeCILL v2.1** (French free license, CEA/CNRS/Inria).
Free use, including commercial, **with mandatory author attribution**:

> "green-sql, Copyright (c) 2026 Guillaume Gallon (gridboy) — Institut du
> Numérique Responsable, distributed under CeCILL v2.1 license"

See [`LICENSE`](LICENSE) for the full text.

---

*Because an unread byte is a saved watt.* ⚡
