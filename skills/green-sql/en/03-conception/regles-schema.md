# Schema rules — lean design (Merise)

Format: **Problem → Rule → Example → GAIN → Source**.

---

### Rule SCH-1 — Normalize to eliminate redundancy
**Problem**: duplicated data = more storage, multiple writes, inconsistency risk.
**Rule**: apply Merise rules (primary key, no partial/transitive dependency, correct cardinalities).
**GAIN**: stored volume reduced accordingly; one update = one write instead of N.
**Source**: Merise ch.3.2 (rules 1 to 5).

### Rule SCH-2 — Optimize the LDM to reduce clutter and access times
**Problem**: an unoptimized logical model = more disk accesses.
**Rule**: when going conceptual → logical → physical, optimize to reduce clutter (group frequently joined tables, size right).
**GAIN**: fewer blocks read per query = less I/O.
**Source**: Merise ch.1.2: *"Optimizing the LDM to reduce clutter or limit access times."*

### Rule SCH-3 — Tight data types
**Problem**: `VARCHAR2(4000)` for a name, `NUMBER(38)` for an age → longer rows = fewer rows per block.
**Rule**: use the smallest sufficient type. `DATE` (7 bytes) rather than a string for dates.
**GAIN**: rows 2× shorter = 2× more rows per disk block = 2× less I/O for the same data volume.
**Source**: DBA I ch.11 (Oracle data types).

### Rule SCH-4 — `NOT NULL` when the column is always filled
**Problem**: nullable columns cost 1 extra byte and make integrity constraints less efficient.
**Rule**: declare `NOT NULL` whenever the data is mandatory.
**GAIN**: shorter rows + cheaper integrity constraints.
**Source**: DBA I ch.11.

### Rule SCH-5 — Short primary keys
**Problem**: a long primary key (e.g. long string) bloats every secondary index referencing it.
**Rule**: prefer `NUMBER` or a compact UUID as primary key.
**GAIN**: smaller secondary indexes = less I/O on joins.
**Source**: design principle.

### Rule SCH-6 — Denormalize with discernment (read-dominant only)
**Problem**: frequent joins on consultation screens cost I/O on every read.
**Rule**: denormalize (stored computed column, materialized view) ONLY if read/write ratio > 100:1. Document the choice.
**GAIN**: removes the join = 1 access instead of 2 per displayed row. Trade-off: write cost accepted.
**Source**: b10736 (Data Warehousing), Merise ch.1.2.
