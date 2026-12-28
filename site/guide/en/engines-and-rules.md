---
lang: en
ref: rules
order: 6
section: users
nav: "Engines and rules"
title: "SQL tuning rules by engine: Oracle, PostgreSQL, Db2…"
description: "Which SQL rules should you read for Oracle, PostgreSQL, MySQL, SQLite, SQL Server or Db2 for z/OS? The 118 green-sql rules and where to start."
---

green-sql brings together 118 rules for Oracle, PostgreSQL, MySQL, MariaDB, SQLite, SQL Server and Db2 for z/OS. Some hold on every engine and the others are specific to one. The agent picks those that match your code, but you can read them yourself too, as each is only a few lines long.

| Area | Prefixes | Rules | Files |
| ---- | -------- | ----- | ----- |
| Queries, all engines | GEN, SQL, SA | 22 | [02-requetes](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/02-requetes) |
| Schema, indexes, joins | SCH, IDX, RC | 19 | [03-conception](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/03-conception) |
| Oracle and PL/SQL | PLSQL, PL-A, SGBD, OR, PA | 33 | [04-plsql](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/04-plsql), [05-sgbd-oracle](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/05-sgbd-oracle), [06-avance](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/06-avance) |
| PostgreSQL, MySQL, MariaDB, SQLite | OPEN | 9 | [07-open](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/07-open) |
| Db2 for z/OS, COBOL, CICS, IMS | MF, DB2, COBOL | 24 | [08-mainframe](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/08-mainframe) |
| SQL Server, Azure SQL | MSSQL | 11 | [09-sqlserver](https://github.com/Institut-du-Numerique-Responsable/green-sql/tree/main/skills/green-sql/en/09-sqlserver) |

In the first two families, a rule marked "(Oracle)" applies to Oracle only. If a number is missing from a series, that rule was merged into another. The texts exist in French and in English under the same identifiers.

## Where to start

There is no need to read everything. Depending on what you use, these rules deal with the most common problems:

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

The [index of essential rules](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/skills/green-sql/en/01-essentiel/regles-essentielles.md) is another way in, sorted by impact.

## What a rule tells you

A rule describes the problem first, then what to do about it and under which conditions. There is an example when one helps. It ends with the expected gain, its [proof status](read-a-report.md), and the source behind it.

## Why you should name your engine

Sound advice for one engine can be nonsense on another. `BULK COLLECT` doesn't exist in Db2, and `NOLOCK` means nothing on PostgreSQL. To avoid mixing them up, the agent reads only the files for your engine, which it can only do if it knows which one you use. Name it in your request, with its version.

If your engine isn't in the table, the agent can still apply the general rules. It just won't have anything specific to offer.

green-sql doesn't deal with networks, hosting or containers. Nor is it meant to comment on SQL that poses no resource problem.
