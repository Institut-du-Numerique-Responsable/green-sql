# Schema rules — Lean design (Merise)

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.

---

### Rule SCH-1 — Normalize to remove accidental redundancy
**Problem**: duplicated data = more storage, multiple writes, inconsistency risk.
**Rule**: apply Merise rules (primary key, no partial/transitive dependency, correct cardinalities) — but keep **voluntary business snapshots** (price charged at order time, name as of date).
**GAIN**: storage reduced for accidental redundancy. **Unmeasured** by default.
**Source**: Merise ch.3.2 (rules 1 to 5).

### Rule SCH-2 — Optimize the logical model only with proof of benefit
**Problem**: merging frequently joined tables is not a universal rule — each merge costs writes and consistency.
**Rule**: when going MCD→MLD→MPD, merge frequently joined tables only with proven benefit, the cost of joins evaluated.
**GAIN**: **unmeasured**; depends on the real workload.
**Source**: Merise ch.1.2.

### Rule SCH-3 — Right-sized data types (no universal physical claim)
**Problem**: oversized types blur the domain and may affect some buffers/estimates.
**Rule**: use the smallest sufficient type (`DATE` rather than `VARCHAR2` for dates). Oracle `VARCHAR2` and `NUMBER` store **variable-length** values: declaring 4000 instead of 50 does not reserve 4000 bytes per row. Check data before shrinking a domain.
**GAIN**: **unmeasured** — no declared size reduction is an automatic physical saving.
**Source**: DBA I ch.11; Oracle, Data Types.

### Rule SCH-4 — `NOT NULL` as a business constraint
**Problem**: a nullable column allows missing values, which can weaken integrity constraints.
**Rule**: declare `NOT NULL` whenever the data is mandatory business-wise. Its physical effect (row length) depends on the engine and NULL layout — do not promise shorter rows, and do not claim "NULL costs one extra byte" as a universal rule.
**GAIN**: more reliable integrity constraints. **Unmeasured** on storage.
**Source**: DBA I ch.11.

### Rule SCH-5 — Compact primary keys, depending on table organization
**Problem**: a long primary key weighs down the indexes that reference it.
**Rule**: prefer `NUMBER` or a compact UUID as primary key. Oracle secondary indexes on a heap table reference a **ROWID**, not automatically the whole primary key: distinguish Oracle heap, IOT and clustered-index engines before generalizing.
**GAIN**: compact keys may reduce foreign keys and their indexes — without generalizing to all secondary indexes. **Estimated with assumptions**.
**Source**: design principle; Oracle, managing tables.

### Rule SCH-6 — Denormalize with discernment (justified by load, not a universal threshold)
**Problem**: frequent joins cost I/O on every read.
**Rule**: denormalize (stored computed column, materialized view) justifying by **workload**, maintenance costs, freshness and consistency constraints — remove the universal "read/write > 100:1" threshold. Document the choice.
**GAIN**: possibly one access instead of two per displayed row. Trade-off: accepted write cost. **Unmeasured** by default.
**Source**: b10736 (Data Warehousing), Merise ch.1.2.
