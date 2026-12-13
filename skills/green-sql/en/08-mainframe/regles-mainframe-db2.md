# Mainframe rules — DB2 for z/OS

Format: **Problem → Rule → Example → GAIN (with proof status) → Source**.
These rules concern **DB2 for z/OS (mainframe)** and specific versions:
do not transpose them to Oracle, PostgreSQL or MySQL.

---

### MF-1 — Up-to-date statistics via RUNSTATS, reasoned collection (DB2 z/OS)
**Problem**: stale statistics → the DB2 optimizer picks bad access paths (table scan instead of index).
**Rule**: targeted `RUNSTATS` on significantly changed tables, with `HISTOGRAM` when the distribution is skewed. Examine estimate vs reality and the cost of collection; avoid blind global collects.
**GAIN**: better access paths when stats are relevant. **Unmeasured** by default.
**Source**: IBM, RUNSTATS — https://www.ibm.com/docs/en/db2-for-zos

### MF-2 — Read the plan via EXPLAIN / PLAN_TABLE (DB2 z/OS)
**Problem**: optimizing without the DB2 plan can make things worse.
**Rule**: `EXPLAIN PLAN FOR <query>` then query `PLAN_TABLE` (access method, join method, estimated cardinalities). Distinguish the estimated plan from actual execution measurements (DB2 monitoring). Do not promise measurements without collection.
**GAIN**: target the right fix. **Estimated** (plan) or **measured** (monitoring) depending on collection.
**Source**: IBM, EXPLAIN and PLAN_TABLE — https://www.ibm.com/docs/en/db2-for-zos

### MF-3 — BIND and host variables: share plans (DB2 z/OS)
**Problem**: different literals in the SQL re-optimize the statement on each execution (costly re-optimization on z/OS).
**Rule**: use **host variables** (bind variables) with consistent types to share the plan across executions. On DB2, the parallelism degree and BIND options also influence the plan.
**GAIN**: potentially fewer re-optimizations. **Unmeasured** by default.
**Source**: IBM, BIND and REOPT — https://www.ibm.com/docs/en/db2-for-zos

### MF-4 — Lean pagination: `FETCH FIRST n ROWS ONLY` + stable order (DB2 z/OS)
**Problem**: fetching all rows to display only 20 client-side wastes CPU, memory and network (expensive on a mainframe: MIPS and network transfers).
**Rule**: write pagination explicitly (`OFFSET ... FETCH FIRST n ROWS ONLY`) with a stable `ORDER BY` (unique key last) to avoid duplicates/omissions between pages. Do not rely on implicit behavior.
**GAIN**: less data transferred and server-side sorting reduced. **Estimated with assumptions**.
**Source**: IBM, FETCH FIRST — https://www.ibm.com/docs/en/db2-for-zos

### MF-5 — `WITH HOLD` cursors and commit boundaries per contract (DB2 z/OS)
**Problem**: one COMMIT per row = log I/O each iteration on z/OS (expensive in MIPS); one giant transaction = huge log/undo and long locks.
**Rule**: the commit boundary comes from the **business contract**. On DB2, choose `WITH HOLD` or not depending on whether the cursor must survive the COMMIT, and document the locking impact.
**GAIN**: **unmeasured**; depends on the contract and lock policy.
**Source**: IBM, DECLARE CURSOR — https://www.ibm.com/docs/en/db2-for-zos

### MF-6 — Large-volume batch: external sort and memory (DB2 z/OS)
**Problem**: sorting a large volume can spill to external work datasets on disk = massive I/O.
**Rule**: size the sort (sort options, pre-sorted index access when possible) and prefer an already index-ordered scan over an explicit sort when the business allows.
**GAIN**: potentially less external-sort I/O. **Unmeasured** by default.
**Source**: IBM, DB2 for z/OS sorting — https://www.ibm.com/docs/en/db2-for-zos

### MF-7 — Mainframe resources: real cost in MIPS, not just seconds
**Problem**: on z/OS, a query's cost is also measured in **MIPS** (billable CPU), not just response time.
**Rule**: measure CPU (MIPS), I/O and response time separately; a plan "faster in wall-clock" may cost more total CPU when parallel. Do not convert to kWh/CO₂ without a documented model.
**GAIN**: intermediate indicator only. **Unmeasured** by default.
**Source**: IBM, DB2 for z/OS monitoring and accounting — https://www.ibm.com/docs/en/db2-for-zos
