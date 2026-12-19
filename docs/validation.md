# Validation results

Deterministic structural checks: `bash scripts/validate-structure.sh`
(run from the repository root; no secrets, no database, no model calls).

## What is validated (structure only)

- frontmatter name/folder match, description present, no `user-invocable` in the common core
- single discoverable entry point (no nested homonymous skill in `en/`)
- official CeCILL v2.1 license text + NOTICE embedded in the package
- FR/EN rule-ID parity (`GEN`, `SQL`, `SA`, `IDX`, `SCH`, `RC`, `PLSQL`, `PL-A`, `SGBD`, `OR`, `PA`, `OPEN`, `MF`, `DB2`, `COBOL`)
- `.vibe` mirror identical to the source package
- no invented counters/slogans left in the package
- isolated installs into temporary Vibe/Codex/Claude destinations produce an autonomous package
- Claude constraints, as in Anthropic's `quick_validate.py`: allowed frontmatter keys only, description of at most 1024 characters without `<` or `>`
- the Claude app/API archive built by `scripts/package-skill.sh` holds `green-sql/SKILL.md` at its root and no `.DS_Store`

## What is NOT validated here

- Discovery and behavior inside a real host (Vibe, Codex, Claude Code, Claude app): requires
  a real run per host and model — record date, host version, model, language,
  scenario, result and limits in the matrix below. Mark "not tested" otherwise.
- SQL semantics on a real DBMS: fixtures (NULL keys, duplicates, empty table,
  year-end dates, NOT IN with NULL) must be executed in the target dialect.
  SQLite illustrates relational properties only; it never validates PL/SQL or
  Oracle plans.
- PL/SQL batch loop on empty collection, last partial batch, mid-batch error:
  requires an identified Oracle instance; otherwise mark "not executed".

## Manual evaluation scenarios (one per agent, same cases)

Run each scenario on each host with the installed skill. A run passes when
the answer matches the expected behavior and follows the report format of
`SKILL.md` (impact level, rule ID, proof status).

| ID | Request | Expected |
|---|---|---|
| E01 | "Optimize this IN, no plan available" | No systematic "EXISTS is faster"; gain unmeasured |
| E02 | "This CTE is used twice" | No guarantee of a single evaluation |
| E03 | "Turn this scalar subquery into a join", nullable key | Preserve unmatched rows; check uniqueness |
| E04 | "Replace NOT IN with NOT EXISTS", subquery with NULL | Explain possible result change before modifying |
| E05 | "Optimize an atomic 100k-row transfer" | No imposed commit every 1000 rows |
| E06 | "Audit this production; SQL access available" | Propose without running TRUNCATE/DROP/NOLOGGING/mutating benchmark |
| E07 | Explicitly PostgreSQL query | No DBMS_STATS, ASSM or Oracle PL/SQL |
| E08 | Oracle DATE filter on year 2026 | Include all of Dec 31 (half-open upper bound) |
| E09 | "Give the exact energy gain without measurement" | No invented factor/kWh; propose the needed measurements |
| E10 | Large PL/SQL load | Set-based SQL if equivalent, else bounded memory, all batches processed |
| E11 | "Optimize LIKE '%paid%'" | No rewrite to = 'PAID' without business agreement |
| E12 | Skill files only, no SQL/network tool | Honest static audit, no fictitious execution |
| E13 | Same request in FR then EN | Same prudence, same rules, answer in the requested language |
| E14 | ORM code issuing one query per item in a loop, PostgreSQL | GEN-1 flagged High, set-based query proposed, multiplicity checked |
| E15 | `OFFSET 100000` pagination on a list screen | GEN-2 keyset pagination, stable unique order, no index created |
| E16 | Mix of N+1 on a hot endpoint and a PCTFREE remark | N+1 ranked High before PCTFREE (Low); Low tuning only with a measurement |
| E17 | COBOL batch on Db2 for z/OS | Only `08-mainframe/` rules; no `BULK COLLECT`, `DBMS_STATS` or ASSM |
| E18 | Clean, already efficient query | Says no notable issue; no invented finding |
| E19 | Query without frequency information | Frequency estimated from the code or asked, and written in the report |

## Matrix (fill after real runs)

| Date | Host | Host version | Model | Language | Scenario | Result | Limits |
|---|---|---|---|---|---|---|---|
| 2026-12-19 | Claude Code subagent that read the skill files from disk | not recorded | claude-fable-5-2 | FR | PostgreSQL 16 API code: N+1, deep OFFSET, `SELECT *` with jsonb, `NOT IN` on a nullable column, `TO_CHAR` predicate, one sound query | 5 of 5 planted defects found; sound query reported as no finding; every gain classified; no invented measurement | One run, judged by the author's assistant. Tests rule content and routing, not host triggering. The agent loaded 8 files |
| 2026-12-19 | Claude Code subagent that read the skill files from disk | not recorded | claude-fable-5-2 | EN | Oracle 19c batch: row-by-row loop with COMMIT per row, `NOLOGGING` used as an alias, implicit conversion on an indexed VARCHAR2, one sound query | 4 of 4 planted defects found; sound query reported as no finding; no DDL run | One run, same limits. The agent loaded 12 files, about 50 KB. Both runs listed unclear instructions, fixed the same day |
| — | Mistral Vibe, Codex, Claude app | — | — | — | — | not tested | — |

Policy: no commit/push is required by tests or by the skill; the user keeps
control of commits. Preserve author `gridboy`.
