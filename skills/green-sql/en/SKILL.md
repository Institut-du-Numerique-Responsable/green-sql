# Green SQL — English guide (not a skill entry point)

> This file is a **plain English guide**, intentionally *not* named `SKILL.md`
> content: the single discoverable entry point of the package is `../SKILL.md`
> (the French one), per the Agent Skills standard (one `SKILL.md` per package,
> `name` matching the folder). The agent answers in the user's language.
>
> **Author**: Guillaume Gallon (gridboy) — guillaume.gallon@gmail.com
> **License**: CeCILL v2.1. See `LICENSE` at the repository root.
> 🇫🇷 French version: `../SKILL.md` and sibling folders.

## Mission

Help AI agents audit SQL queries, PL/SQL code and database schemas to reduce the
resources they use. The corpus comes from Oracle and Merise courses; its
recommendations are **conditional** and must be adapted to the DBMS and its
version. The skill **preserves business results** and distinguishes **measured**
gains from gains **to be verified**.

Reduced resource usage is an intermediate indicator, not a direct measure of
energy saved: never convert bytes or milliseconds into kWh/CO₂ without an
explicit model and assumptions.

## Audit procedure (English rules live in this `en/` tree)

1. **Identify** the DBMS, its version, the context (OLTP/analytics), the business
   result to preserve and the available information. Ask only for what blocks;
   continue static analysis with stated assumptions.
2. Read `01-essentiel/regles-essentielles.md` (top rules), then the relevant
   folder (02–08): 02–06 = Oracle, 07 = open-source DBMS (PostgreSQL,
   MySQL/MariaDB, SQLite), 08 = mainframe (Db2 for z/OS, embedded COBOL SQL,
   CICS/IMS) — **load folder 08 only when Db2/z/OS/COBOL/CICS is involved**.
   Never transpose a recommendation from one engine to another (PL/SQL, ASSM,
   `DBMS_STATS`, `CONNECT BY`, RUNSTATS...). Do not transpose Oracle to
   PostgreSQL/MySQL/SQL Server, nor the reverse.
3. Verify with `01-essentiel/checklist-audit.md`.
4. For each issue: **Location → Problem → Preconditions/DBMS → Rule → Fix →
   Semantic check → Gain and proof status → Trade-offs/risks**.
5. **An audit is a read and a proposal.** It authorizes no DML, DDL, logging change,
   index drop or costly collection on production. Never execute TRUNCATE, DROP,
   NOLOGGING or a mutating benchmark during an audit. Never claim a plan was
   executed or a gain measured without having done it. Without database access,
   provide a verification protocol and state that limit.

## Gain classification

Every gain is classified **measured**, **estimated with assumptions**, or
**unmeasured**. Without data: "potential gain to be measured", never an invented
factor. Distinguish latency, CPU, logical/physical reads, writes, network volume,
peak memory, storage and maintenance time. An optimizer's estimated cost is not an
execution measurement.
