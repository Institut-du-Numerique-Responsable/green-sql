# Sources

## Historical documentary sources (referenced, NOT redistributed)

- Oracle 9i courses: Introduction to SQL, Advanced SQL, PL/SQL Avancé,
  DBA Fundamentals I & II, Performance Tuning Guide.
- Merise (Supinfo).

These courses are cited as historical sources. Their rights holders retain all
rights; this repository does not redistribute them, and a historical citation
does not prove a current gain. The `md/` folder is git-ignored and must not be
assumed present on a user machine.

## Official versioned references (consulted 2026-12-13)

- Oracle, DBMS_XPLAN: https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_XPLAN.html
- Oracle, Query transformations: https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/query-transformations.html
- Oracle, Hierarchical queries: https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Hierarchical-Queries.html
- Oracle, logging_clause: https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/logging_clause.html
- Oracle, TRUNCATE TABLE: https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/TRUNCATE-TABLE.html
- Oracle, Data Types: https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Data-Types.html
- Oracle, Managing tables: https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html
- Oracle, Physical attributes clause: https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/physical_attributes_clause.html
- Oracle, Bulk SQL and bulk binding: https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/bulk-sql-and-bulk-binding.html
- Oracle, PL/SQL error handling: https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/plsql-error-handling.html
- PostgreSQL, EXPLAIN (incl. ANALYZE): https://www.postgresql.org/docs/current/sql-explain.html
- PostgreSQL, partial indexes: https://www.postgresql.org/docs/current/indexes-partial.html
- PostgreSQL, VACUUM: https://www.postgresql.org/docs/current/sql-vacuum.html
- MySQL/MariaDB, ANALYZE TABLE: https://dev.mysql.com/doc/refman/8.0/en/analyze-table.html
- IBM DB2 for z/OS documentation (RUNSTATS, EXPLAIN/PLAN_TABLE, BIND, DECLARE CURSOR, FETCH FIRST, monitoring/accounting, APPLCOMPAT, isolation): https://www.ibm.com/docs/en/db2-for-zos
- IBM CICS TS documentation (commit processing, Db2 accounting records, deadlocks): https://www.ibm.com/docs/en/cics-ts
- La Communauté du COBOL — parcours SQL (appui pédagogique, paraphrasé et cité, non recopié) : https://www.lacommunauteducobol.com/apprendre/sql
- Agent Skills specification: https://agentskills.io/specification
- Codex skills: https://developers.openai.com/codex/skills
- Mistral Vibe skills: https://docs.mistral.ai/vibe/code/cli/skills
- Claude Code skills: https://code.claude.com/docs/en/skills
- CeCILL v2.1 official texts: https://cecill.info/licences/Licence_CeCILL_V2.1-fr.html (FR),
  https://www.cecill.info/licences/Licence_CeCILL_V2.1-en.html (EN)

## Generic rules GEN-1 to GEN-7 and 2026-12-14 corrections (consulted 2026-12-14)

- PostgreSQL, LIMIT and OFFSET (GEN-2): https://www.postgresql.org/docs/current/queries-limit.html
  The server still computes the rows that OFFSET skips, so a large OFFSET can be inefficient.
- PostgreSQL, Populating a Database (GEN-6): https://www.postgresql.org/docs/current/populate.html
  Recommends `COPY`, or several INSERTs in one transaction.
- MySQL 8.0, Optimizing INSERT Statements (GEN-6): https://dev.mysql.com/doc/refman/8.0/en/insert-optimization.html
  Multi-row `VALUES` lists and `LOAD DATA` beat single-row INSERTs.
- MySQL 8.0, EXPLAIN Statement (OPEN-3): https://dev.mysql.com/doc/refman/8.0/en/explain.html
  `EXPLAIN ANALYZE`, available since 8.0.18, runs the statement.
- MariaDB, ANALYZE Statement (OPEN-3): https://mariadb.com/kb/en/analyze-statement/
  Runs the statement and reports the rows actually read (`r_rows`).
- Oracle, UPDATE (SA-7): https://docs.oracle.com/en/database/oracle/oracle-database/23/sqlrf/UPDATE.html
  Recent versions add `from_using_clause` for direct joins in UPDATE. SA-7 stays
  version-agnostic: it leads with `MERGE` and the key-preserved updatable view,
  valid on every version, and tells the agent to check direct-join support on
  the target.
- GDPR, article 5(1)(e), storage limitation (GEN-3), ELI permalink: https://eur-lex.europa.eu/eli/reg/2016/679/oj
  EUR-Lex answers automated checks with HTTP 202 and an empty body; the ELI
  permalink is the official stable identifier of Regulation (EU) 2016/679.
- CNIL, Les durées de conservation des données (GEN-3): https://www.cnil.fr/fr/les-durees-de-conservation-des-donnees
  Verified HTTP 200 on 2026-12-14: personal data cannot be kept indefinitely;
  the controller sets the retention period from the purpose of collection.
- IBM Db2 for z/OS 13, precise pages (MF-1, MF-2, MF-5, MF-7, DB2-04, DB2-10):
  - EXPLAIN statement: https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-explain
  - DECLARE CURSOR statement: https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declare-cursor
  - Accounting trace: https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=traces-accounting-trace
  - Maintaining data organization and statistics: https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-maintaining-data-organization-statistics
  - Fetching a limited number of rows: https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=selection-fetching-limited-number-rows
  - MF-6 (sorting) still cites the documentation root: no dedicated page identified.
- GEN-1 (N+1), GEN-4 (connection pool) and GEN-5 (result cache) state engineering
  principles. They cite no external reference; ORM and pool documentation
  (fetch join, batch fetching, HikariCP, PgBouncer) describe the mechanisms.

## Duplicate removal (2026-12-14)

Each rule now exists in one place. Merged into the reference rule, with every
nuance kept: SA-1 → SQL-7, SA-3 → SQL-4, SA-4 → SQL-1 (NOT IN versus NOT
EXISTS with NULL), SA-5 → SQL-2, SA-9 → RC-3, RC-5 → SQL-5, RC-8 → SA-6,
RC-9 → OR-4, OR-3 and OR-11 → SGBD-7, OR-5 → SGBD-4, OR-6 → SGBD-5,
PL-A3 → PLSQL-1, PA-1 → SA-2, PA-3 → RC-4 and SGBD-1, PA-9 → RC-3,
PA-11 → SGBD-8, SGBD-9 → GEN-1, OPEN-4 → SCH-3, PLSQL-2 and OPEN-5 → GEN-7,
MF-3 → DB2-10, MF-4 → DB2-04 and DB2-05. The 25 essential rules became an index
that points to these reference rules.

For any corrected recommendation, give the precise URL, the version and the
consultation date.

## Audit corrections (2026-12-19)

Rules merged or renamed, with every nuance kept: PA-10 → GEN-8 (implicit type
conversions apply to every engine), PL-A4 → PLSQL-3, PL-A8 → PLSQL-4,
OR-8 → OR-2. New rules OPEN-8 to OPEN-11. Sources consulted 2026-12-19:

- MySQL 8.4, Row Constructor Expression Optimization (GEN-2): https://dev.mysql.com/doc/refman/8.4/en/row-constructor-optimization.html
  A row constructor that does not cover an index prefix makes less complete use
  of the index than the equivalent expanded expression.
- MySQL 8.4, Type Conversion in Expression Evaluation (GEN-8): https://dev.mysql.com/doc/refman/8.4/en/type-conversion.html
  Comparing a string column with a number prevents index lookups on that column.
- Oracle 19c, DBA_OBJECT_USAGE (IDX-3): https://docs.oracle.com/en/database/oracle/oracle-database/19/refrn/DBA_OBJECT_USAGE.html
- PostgreSQL, Cumulative Statistics System (IDX-3, OPEN-9): https://www.postgresql.org/docs/current/monitoring-stats.html
- MySQL 8.4, schema_unused_indexes (IDX-3): https://dev.mysql.com/doc/refman/8.4/en/sys-schema-unused-indexes.html
  Meaningful only once the server has run a representative workload.
- PostgreSQL, pg_stat_statements (OPEN-8): https://www.postgresql.org/docs/current/pgstatstatements.html
- MySQL 8.4, Statement Summary Tables (OPEN-8): https://dev.mysql.com/doc/refman/8.4/en/performance-schema-statement-summary-tables.html
- PostgreSQL, Routine Vacuuming (OPEN-9): https://www.postgresql.org/docs/current/routine-vacuuming.html
- MySQL 8.4, Clustered and Secondary Indexes (OPEN-10): https://dev.mysql.com/doc/refman/8.4/en/innodb-index-types.html
  Each secondary index record contains the primary key columns.
- SQLite, FAQ 19, WAL and EXPLAIN QUERY PLAN (OPEN-11): https://www.sqlite.org/faq.html#q19,
  https://www.sqlite.org/wal.html, https://www.sqlite.org/eqp.html
- PostgreSQL, pg_trgm (RC-3): https://www.postgresql.org/docs/current/pgtrgm.html

- PostgreSQL 8.3 release notes (GEN-8): https://www.postgresql.org/docs/release/8.3.0/
  Non-character data types are no longer automatically cast to text, so
  `text = integer` raises an error instead of converting.

MF-6 names no Db2 sort component: the IBM pages on sort sizing could not be
read on that date, so the rule sends the question to the DBA.

### Oracle 19c pages added to the rules (2026-12-19)

Each Oracle rule that cited only course material now also cites a page of the
Oracle Database 19c documentation, in its own **Source** line. The 61 URLs
answered HTTP 200 on that date. A page documents the mechanism the rule relies
on; it does not prove every sentence of the rule. Rules changed after reading
the pages:

- SGBD-1: a dictionary-managed tablespace can trigger recursive operations on
  the data dictionary. The rule no longer says it generates undo at each
  extent allocation.
- SGBD-2: the risk of sorts in SYSTEM concerns old dictionary-managed
  databases. A locally managed SYSTEM requires a default temporary tablespace.
- IDX-5: Oracle recommends indexing foreign keys, except when the parent key
  is never updated or deleted.
- PA-6: `CPU_P1` is deprecated in 19c; `UTILIZATION_LIMIT` sets a strict cap.
- PLSQL-1: no 19c page states that a cursor FOR loop fetches 100 rows at a
  time. The rule now asks for a trace.
- OR-10: 19c calls the feature "dynamic statistics".

Not checked against a page: the direct-path option of a multitable insert
(SQL-9), the 2^n grouping sets of CUBE (SA-2), the leading-wildcard LIKE
(RC-3) and the UUID behaviour (SCH-5).

## SQL Server rules MSSQL-1 to MSSQL-11 (consulted 2026-12-19)

Each page answered HTTP 200 and its text was searched for the sentence that
supports the rule.

- SET STATISTICS IO (MSSQL-1): https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-io-transact-sql
- Monitor performance by using the Query Store (MSSQL-2): https://learn.microsoft.com/en-us/sql/relational-databases/performance/monitoring-performance-by-using-the-query-store
- Data type precedence (MSSQL-3): https://learn.microsoft.com/en-us/sql/t-sql/data-types/data-type-precedence-transact-sql
  The operand with the lower precedence is converted; `nvarchar` ranks above `varchar`.
- JDBC connection properties (MSSQL-3, consulted 2026-12-28): https://learn.microsoft.com/en-us/sql/connect/jdbc/setting-the-connection-properties
  `sendStringParametersAsUnicode` is `true` by default: strings are sent as Unicode.
- Microsoft Q&A, index scan after an nvarchar conversion (MSSQL-3, consulted 2026-12-28):
  https://learn.microsoft.com/en-us/answers/questions/640059/nvarchar-convert-to-varchar-cause-index-scan
  Scan with a SQL collation, seek still possible with a Windows collation. These are community
  answers, not product documentation.
- sp_executesql (MSSQL-4): https://learn.microsoft.com/en-us/sql/relational-databases/system-stored-procedures/sp-executesql-transact-sql
  With a constant text and changing parameter values, the optimizer is likely to reuse the plan.
- Query processing architecture guide (MSSQL-4): https://learn.microsoft.com/en-us/sql/relational-databases/query-processing-architecture-guide
- SET NOCOUNT (MSSQL-5): https://learn.microsoft.com/en-us/sql/t-sql/statements/set-nocount-transact-sql
  For procedures with loops, NOCOUNT ON greatly reduces network traffic.
- Create filtered indexes, Create indexes with included columns (MSSQL-6): https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-filtered-indexes,
  https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-indexes-with-included-columns
- Tune nonclustered indexes with missing index suggestions (MSSQL-7): https://learn.microsoft.com/en-us/sql/relational-databases/indexes/tune-nonclustered-missing-index-suggestions
  Suggestions come from the estimate of a single query and are not tested.
- sys.dm_db_index_usage_stats (MSSQL-7): https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-db-index-usage-stats-transact-sql
  Counters are initialized to empty whenever the engine starts.
- Table hints (MSSQL-8): https://learn.microsoft.com/en-us/sql/t-sql/queries/hints-transact-sql-table
- Scalar UDF inlining (MSSQL-9): https://learn.microsoft.com/en-us/sql/relational-databases/user-defined-functions/scalar-udf-inlining
  Without inlining, the engine invokes a scalar UDF once per qualifying tuple.
- Intelligent query processing (MSSQL-10): https://learn.microsoft.com/en-us/sql/relational-databases/performance/intelligent-query-processing-details
  Deferred compilation replaces the original one-row guess for table variables.
- Optimize index maintenance (MSSQL-11): https://learn.microsoft.com/en-us/sql/relational-databases/indexes/reorganize-and-rebuild-indexes

No rule was run on a SQL Server instance.

## Eco-design rationale (consulted 2026-12-14)

- [RGESN 2024, version 2](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/):
  service usefulness and data retention, including criterion 7.2. This reference
  does not establish a universal percentage of impact attributable to databases.
- [Green Software Foundation, SCI specification v1.1.0](https://sci.greensoftware.foundation/):
  carbon assessment boundary, functional unit, operational energy and allocated
  embodied emissions. It does not provide a fixed conversion from CPU or bytes.
- [IBM CICS TS 6.x, data types in Db2 accounting records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=facility-data-types-in-db2-accounting-records):
  GETPAGE and I/O interpretation.
- [IBM z/OS Basic Skills, mainframe workloads](https://www.ibm.com/docs/en/zos-basic-skills?topic=today-mainframe-workloads-batch-online-transaction-processing):
  high-volume batch and online transaction processing contexts.
- [IBM Db2 for z/OS 13, FETCH](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch):
  multi-row retrieval; the guide's call-count examples are hypothetical, not CPU
  or energy benchmarks.

The [French guide](../skills/green-sql/references/pourquoi-ecoconcevoir-les-donnees.md)
and [English guide](../skills/green-sql/en/references/why-data-eco-design.md) use these
sources alongside clearly labelled hypothetical calculations and a practical
technical-debt assessment framework. They do not claim measured energy savings
or lifecycle-assessment results for green-sql.
