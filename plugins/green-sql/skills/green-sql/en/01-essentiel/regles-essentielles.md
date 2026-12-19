# Essential rules of SQL/DBMS eco-design — index by impact

Index of the rules to examine first, ranked by impact (see the impact grid in `SKILL.md`, section 3). Each line points to the reference rule: open the listed file for the problem, the example, the gain's proof status and the source. Numbers come from a former list of 25 and stay stable; the order follows impact, not numbering. Rules without a number were added since.

**Scope**: rules tagged `[Oracle]` apply to Oracle only. The others are portable principles: check the target engine's syntax and behavior.

---

## TIER 1 — High impact 🔥 (examine first in every audit)

Repeated per-row work or useless reads on a hot path.

| No. | Rule | Reference |
|---|---|---|
| — | Remove N+1 queries | GEN-1 (`02-requetes/regles-generiques.md`) |
| — | Keyset pagination rather than deep OFFSET | GEN-2 (`02-requetes/regles-generiques.md`) |
| — | Batched writes rather than row by row | GEN-6 (`02-requetes/regles-generiques.md`) |
| 1 | Project only the columns you need | SQL-5 (`02-requetes/regles-sql.md`) |
| 2 | Make filters sargable | RC-3 (`03-conception/regles-complexes.md`) |
| 5 | Targeted indexes, verifiable decisions | IDX-2 and IDX-3 (`03-conception/regles-index.md`) |
| 11 | [Oracle] Bounded `BULK COLLECT` + `FORALL` in PL/SQL | PLSQL-1 (`04-plsql/regles-plsql.md`) |
| 12 | Transaction boundary from the business contract | GEN-7 (`02-requetes/regles-generiques.md`) |

## TIER 2 — Medium impact ⚡ (depending on frequency and volume)

| No. | Rule | Reference |
|---|---|---|
| 3 | Test existence with `EXISTS`, comparing plans | SQL-1 (`02-requetes/regles-sql.md`) |
| 4 | Normalized schema, without destroying business snapshots | SCH-1 (`03-conception/regles-schema.md`) |
| 6 | `WITH` (CTE) to factor, without a single-evaluation guarantee | SQL-2 (`02-requetes/regles-sql.md`) |
| 7 | `UNION ALL` when multiplicity is acceptable | SQL-4 (`02-requetes/regles-sql.md`) |
| 8 | Targeted `GROUPING SETS` rather than systematic `CUBE` | SA-2 (`02-requetes/regles-sql-avance.md`) |
| 13 | [Oracle] External tables for one-off file reads | PA-5 (`06-avance/pratiques-avancees.md`) |
| 14 | [Oracle] `TRUNCATE`: DDL operation, authorization required | PA-12 (`06-avance/pratiques-avancees.md`) |
| 20 | [Oracle] Multitable INSERT for ETL | SQL-9 (`02-requetes/regles-sql.md`) |
| 22 | [Oracle] Partitioning justified by measurements | SGBD-6 (`05-sgbd-oracle/regles-sgbd.md`) |
| 23 | Avoid implicit type conversions | GEN-8 (`02-requetes/regles-generiques.md`) |
| 24 | [Oracle] Up-to-date statistics, reasoned collection | SGBD-4 (`05-sgbd-oracle/regles-sgbd.md`) |

## TIER 3 — Low impact ✅ (settings to apply only once the problem is measured)

| No. | Rule | Reference |
|---|---|---|
| 9, 25 | [Oracle] Tablespaces in `EXTENT MANAGEMENT LOCAL` + ASSM when compatible | SGBD-1 (`05-sgbd-oracle/regles-sgbd.md`) |
| 10 | [Oracle] PCTFREE adapted to real growth | RC-4 (`03-conception/regles-complexes.md`) |
| 15 | Right-sized data types | SCH-3 (`03-conception/regles-schema.md`) |
| 16 | [Oracle] Read-only tablespace for archives, with an initial backup | SGBD-8 (`05-sgbd-oracle/regles-sgbd.md`) |
| 17 | [Oracle] Resource Manager to share CPU by group | PA-6 (`06-avance/pratiques-avancees.md`) |
| 18 | [Oracle] Shared Server for many short connections | PA-7 (`06-avance/pratiques-avancees.md`) |
| 19 | [Oracle] Global temporary tables for intermediate results | PA-8 (`06-avance/pratiques-avancees.md`) |
| 21 | [Oracle] `NOLOGGING` + direct-path load, authorized scenario only | SGBD-7 (`05-sgbd-oracle/regles-sgbd.md`) |

---

## Anti-patterns to ban

| ❌ | ✅ | Reference |
|---|---|---|
| One query per displayed row (N+1) | one set-based query or a batch | GEN-1 |
| Deep `OFFSET` to paginate | resume after the last key | GEN-2 |
| Systematic `SELECT *` | useful columns only | SQL-5 |
| `WHERE TO_CHAR(col,'YYYY') = '2026'` | half-open interval on the column | RC-3 |
| `WHERE col LIKE '%x%'` on a large volume | full-text/trigram index, or need revised with the business | RC-3 |
| Systematic correlated subquery | `EXISTS` or join depending on semantics and plan | SQL-1, SQL-3 |
| Imposed COMMIT every N rows | commit boundary from the business contract | GEN-7 |
| Cursor + row-by-row DML | set-based SQL, otherwise bounded `BULK COLLECT` + `FORALL` (Oracle) | PLSQL-1 |
| Index on every column | targeted index, verifiable decisions | IDX-2 |
| `UNION` when `UNION ALL` is enough | `UNION ALL` if multiplicity allows | SQL-4 |
| `CUBE` when a few groupings suffice | targeted `GROUPING SETS` | SA-2 |
| `DELETE FROM t` to empty without checks | `TRUNCATE` only after FK/privilege/authorization checks | PA-12 |
| Denormalized schema without justification | normalize accidental redundancy, keep business snapshots | SCH-1 |
