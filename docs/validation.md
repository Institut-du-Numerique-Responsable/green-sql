# Validation results

Deterministic structural checks: `bash scripts/validate-structure.sh`
(run from the repository root; no secrets, no database, no model calls).

## What is validated (structure only)

- frontmatter name/folder match, description present, no `user-invocable` in the common core
- single discoverable entry point (no nested homonymous skill in `en/`)
- official CeCILL v2.1 license text + NOTICE embedded in the package
- FR/EN rule-ID parity
- `.vibe` mirror identical to the source package
- no invented counters/slogans left in the package
- isolated installs into temporary Vibe/Codex/Claude destinations produce an autonomous package

## What is NOT validated here

- Discovery and behavior inside a real host (Vibe, Codex, Claude Code): requires
  a real run per host and model — record date, host version, model, language,
  scenario, result and limits in the matrix below. Mark "not tested" otherwise.
- SQL semantics on a real DBMS: fixtures (NULL keys, duplicates, empty table,
  year-end dates, NOT IN with NULL) must be executed in the target dialect.
  SQLite illustrates relational properties only; it never validates PL/SQL or
  Oracle plans.
- PL/SQL batch loop on empty collection, last partial batch, mid-batch error:
  requires an identified Oracle instance; otherwise mark "not executed".

## Manual evaluation scenarios (one per agent, same cases)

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

## Matrix (fill after real runs)

| Date | Host | Host version | Model | Language | Scenario | Result | Limits |
|---|---|---|---|---|---|---|---|
| — | — | — | — | — | — | not tested | — |

Policy: no commit/push is required by tests or by the skill; the user keeps
control of commits. Preserve author `gridboy`; never commit as Codex/Mistral.
