# Schema rules — Lean design (Merise)

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.

---

### Rule SCH-1 — Normalize to remove accidental redundancy
**Problem**: duplicated data = more storage, multiple writes, risk of inconsistency.
**Rule**: apply Merise rules (primary key, no partial/transitive dependency, correct cardinalities), but keep **deliberate business snapshots** (price billed at order time, customer name at a date). Do not merge frequently joined tables without proof of benefit (SCH-6).
**Example**: do not store `customer_name` in `orders` if the `customer` table already holds it, unless the snapshot at order date is a business need.
**GAIN**: stored volume reduced for accidental redundancy. **Unmeasured** by default.
**Source**: Merise ch.3.2 (rules 1 to 5).

### Rule SCH-2 — Optimize the logical model only with proof of benefit
**Problem**: merging frequently joined tables is not a universal rule — each merge costs writes and consistency.
**Rule**: when going MCD→MLD→MPD, merge frequently joined tables only with proven benefit, the cost of joins evaluated.
**GAIN**: **unmeasured**; depends on the real workload.
**Source**: Merise ch.1.2.

### Rule SCH-3 — Right-sized data types (no universal physical claim)
**Problem**: oversized types define the domain poorly and may affect some buffers and estimates. The declared size does not tell the space used: that depends on the engine.
**Rule**: use the smallest type that fits the business domain (`DATE` rather than a string for a date, `VARCHAR2(50)`/`VARCHAR(50)` rather than `VARCHAR2(4000)`/`TEXT` when 50 is enough, `NUMBER(3)` for a small integer). Measure the real effect: depending on the engine, storage is variable, compressed or out of line. Oracle `VARCHAR2` and `NUMBER` store **variable-length** values: declaring 4000 instead of 50 does not reserve 4000 bytes per row. PostgreSQL moves large values out of line (TOAST). `NOT NULL` expresses a business constraint (SCH-4); its physical effect depends on the engine. Check the data before any domain reduction.
**GAIN**: **unmeasured**: no reduction of declared size is an automatic physical saving.
**Source**: DBA I ch.11; Oracle, Data Types; PostgreSQL, TOAST; MySQL, storage requirements; Oracle 19c, Tables and Table Clusters — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/tables-and-table-clusters.html; Oracle 19c, Data Types — https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Data-Types.html

### Rule SCH-4 — `NOT NULL` as a business constraint
**Problem**: a nullable column allows missing values, which can weaken integrity constraints.
**Rule**: declare `NOT NULL` whenever the data is mandatory business-wise. Its physical effect (row length) depends on the engine and NULL layout — do not promise shorter rows, and do not claim "NULL costs one extra byte" as a universal rule.
**GAIN**: more reliable integrity constraints. **Unmeasured** on storage.
**Source**: DBA I ch.11; Oracle 19c, Data Integrity — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-integrity.html

### Rule SCH-5 — Compact primary keys, depending on table organization
**Problem**: a long primary key weighs down the indexes that reference it.
**Rule**: prefer a numeric key (`NUMBER`, sequence/identity) as primary key. A UUID takes 16 bytes in binary (36 as text): it is not compact. A random UUID (v4) scatters inserts across the index; a time-ordered UUID (v7) limits this. Choose a UUID only for a real need (distributed generation, exposed identifier). Oracle secondary indexes on a heap table reference a **ROWID**, not automatically the whole primary key: distinguish Oracle heap, IOT and clustered-index engines before generalizing.
**GAIN**: compact keys may reduce foreign keys and their indexes — without generalizing to all secondary indexes. **Estimated with assumptions**.
**Source**: design principle; Oracle, managing tables; Oracle 19c, Indexes and Index-Organized Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/indexes-and-index-organized-tables.html; Oracle 19c, Managing Tables — https://docs.oracle.com/en/database/oracle/oracle-database/19/admin/managing-tables.html

### Rule SCH-6 — Denormalize with discernment (justified by load, not a universal threshold)
**Problem**: frequent joins cost I/O on every read.
**Rule**: denormalize (stored computed column, materialized view) justifying by **workload**, maintenance costs, freshness and consistency constraints. No read/write ratio is enough on its own to justify it. Document the choice.
**GAIN**: possibly one join removed = one access instead of two per displayed row. Trade-off: accepted write cost. **Unmeasured** by default.
**Source**: b10736 (Data Warehousing), Merise ch.1.2; Oracle 19c, Basic Materialized Views — https://docs.oracle.com/en/database/oracle/oracle-database/19/dwhsg/basic-materialized-views.html
