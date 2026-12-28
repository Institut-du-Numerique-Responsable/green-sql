---
lang: en
ref: rules
order: 6
section: users
nav: "Engines and rules"
title: "SQL eco-design rules by engine"
description: "118 rules for Oracle, PostgreSQL, MySQL, MariaDB, SQLite, SQL Server and Db2 for z/OS: what green-sql covers and where to read each rule."
---

The skill holds 118 rules, in French and in English, with the same identifiers.

| Area | Prefixes | Rules | Files |
| ---- | -------- | ----- | ----- |
| Queries, all engines | GEN, SQL, SA | 22 | [02-requetes](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/02-requetes) |
| Schema, indexes, joins | SCH, IDX, RC | 19 | [03-conception](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/03-conception) |
| Oracle and PL/SQL | PLSQL, PL-A, SGBD, OR, PA | 33 | [04-plsql](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/04-plsql), [05-sgbd-oracle](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/05-sgbd-oracle), [06-avance](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/06-avance) |
| PostgreSQL, MySQL, MariaDB, SQLite | OPEN | 9 | [07-open](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/07-open) |
| Db2 for z/OS, COBOL, CICS, IMS | MF, DB2, COBOL | 24 | [08-mainframe](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/08-mainframe) |
| SQL Server, Azure SQL | MSSQL | 11 | [09-sqlserver](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/09-sqlserver) |

A rule marked "(Oracle)" in the first two families applies to Oracle only. A number missing from a series means a rule merged into another one.

## Where to start

| You work on | Rules to read first |
| ----------- | ------------------- |
| An application with an ORM | GEN-1 (N+1), GEN-2 (pagination), GEN-6 (batched writes) |
| PostgreSQL | OPEN-1 (executed plan), OPEN-2 (partial indexes), OPEN-8 (most expensive queries) |
| MySQL or MariaDB | OPEN-3 (plan and statistics), OPEN-10 (InnoDB primary key) |
| SQLite | OPEN-11 (writes in one transaction) |
| Oracle | SGBD-5 (read plans), PLSQL-1 (batch processing), OR-7 (bind variables) |
| SQL Server | MSSQL-1 (actual plan), MSSQL-2 (Query Store), MSSQL-3 (conversions) |
| Db2 for z/OS | MF-2 (PLAN_TABLE), DB2-02 (predicates), DB2-09 (statistics and packages) |
| COBOL with embedded SQL | COBOL-01 (rowsets), COBOL-02 (last batch), COBOL-06 (restart) |

The [index of essential rules](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/skills/green-sql/en/01-essentiel/regles-essentielles.md) ranks them by impact.

## What a rule contains

1. The problem.
2. The rule and its conditions.
3. An example, when it helps.
4. The expected gain and its proof status.
5. The source.

## No advice carried from one engine to another

The agent reads the files of your engine and leaves the others. `BULK COLLECT` does not exist in Db2, and `NOLOCK` makes no sense on PostgreSQL. Give your engine and its version in the request.

## Out of scope

- SQL with no resource issue.
- Network, hosting and containers.
- Engines missing from the table. The agent can apply the general rules, with no rule specific to that engine.
