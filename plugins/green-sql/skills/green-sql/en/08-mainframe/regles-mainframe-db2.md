# Mainframe rules — Db2 for z/OS

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.
These rules concern **Db2 for z/OS (mainframe)** and specific versions:
do not transpose them to Oracle, PostgreSQL or MySQL.

---

### MF-1 — Up-to-date statistics via RUNSTATS, reasoned collection (Db2 z/OS)
**Problem**: stale statistics → the Db2 optimizer picks bad access paths (table scan instead of index).
**Rule**: targeted `RUNSTATS` on significantly changed tables, with `HISTOGRAM` when the distribution is skewed. Examine estimate vs reality and the cost of collection; avoid blind global collects.
**GAIN**: better access paths when stats are relevant. **Unmeasured** by default.
**Source**: IBM, maintaining data organization and statistics — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-maintaining-data-organization-statistics

### MF-2 — Read the plan via EXPLAIN / PLAN_TABLE (Db2 z/OS)
**Problem**: optimizing without the Db2 plan can make things worse.
**Rule**: `EXPLAIN PLAN FOR <query>` then query `PLAN_TABLE` (access method, join method, estimated cardinalities). Distinguish the estimated plan from actual execution measurements (Db2 monitoring). Do not promise measurements without collection.
**GAIN**: target the right fix. **Estimated** (plan) or **measured** (monitoring) depending on collection.
**Source**: IBM, EXPLAIN — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-explain

### MF-5 — `WITH HOLD` cursors and commit boundaries per contract (Db2 z/OS)
**Problem**: one COMMIT per row = log I/O each iteration on z/OS (expensive in MIPS); one giant transaction = high log volume, long recovery and long locks.
**Rule**: the commit boundary comes from the **business contract**. On Db2, choose `WITH HOLD` or not depending on whether the cursor must survive the COMMIT, and document the locking impact.
**GAIN**: **unmeasured**; depends on the contract and lock policy.
**Source**: IBM, DECLARE CURSOR — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declare-cursor

### MF-6 — Large-volume batch: external sort and memory (Db2 z/OS)
**Problem**: sorting a large volume can spill to external work datasets on disk = massive I/O.
**Rule**: prefer an already index-ordered scan over an explicit sort when the business allows. Otherwise, have the DBA check sort sizing (sort pool, workfile database) from the observed spills.
**GAIN**: potentially less external-sort I/O. **Unmeasured** by default.
**Source**: IBM, Db2 for z/OS sorting — https://www.ibm.com/docs/en/db2-for-zos

### MF-7 — Mainframe resources: real CPU cost, not just seconds
**Problem**: on z/OS, a query's cost is also measured in **CPU time** (expressed in MIPS for capacity, in MSU for software billing), not just response time.
**Rule**: measure CPU time, GETPAGE, I/O and response time separately (see COBOL-09); a plan "faster in wall-clock" may cost more total CPU when parallel. Do not convert to kWh/CO₂ without a documented model.
**GAIN**: intermediate indicator only. **Unmeasured** by default.
**Source**: IBM, accounting trace — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=traces-accounting-trace
