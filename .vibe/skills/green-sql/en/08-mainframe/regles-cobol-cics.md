# Mainframe application rules — embedded COBOL SQL, CICS, IMS, batch

Format: **ID — Title. Environment → Preconditions → Problem → Rule → Example/counter-example → GAIN (proof status) → Test → Source**.
These rules concern **embedded COBOL SQL** and **Db2 batch, CICS, IMS** environments on
z/OS. No Oracle advice applies here. Real compilation/execution marked "not tested"
until an actual mainframe run has been documented.

---

### COBOL-01 — Reduce per-row SQL calls with bounded rowsets
**Environment**: COBOL + Db2 for z/OS (batch or CICS).
**Rule**: if an equivalent set-based SQL is not enough, consider multi-row FETCH and array INSERTs of host variables. Size arrays and memory per the program. **Do not copy Oracle's BULK COLLECT/FORALL.**
**GAIN**: potential reduction in application/Db2 calls — not necessarily network round-trips in local execution. **Estimated with assumptions**.
**Test**: batches of 0, 1, size−1, size, size+1 and several batches; measure CPU, calls, memory.
**Source**: IBM, FETCH — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch ; INSERT — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-insert

### COBOL-02 — Never lose the last partial rowset
**Rule**: a multi-row FETCH may return **SQLCODE +100 with rows still valid**. Read the number actually returned — notably `SQLERRD(3)` in the COBOL SQLCA — and process those rows before ending. Row errors and diagnostics need distinct handling; do not blindly reuse the whole array.
**GAIN**: every expected row processed exactly once. **Unmeasured** (correctness rule).
**Test**: incomplete last batch, empty result, exact multiple of the size, error mid-batch.
**Source**: IBM, FETCH and SQLCA — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch

### COBOL-03 — Align host variables, NULL indicators and encodings
**Rule**: match type, precision, length and representation of COBOL variables to the columns; provide an **indicator** for any potentially NULL output (including via LEFT JOIN or aggregate). Test the indicator before using the area: a stale value may remain. Do not drop a necessary conversion at the price of data corruption.
**GAIN**: data integrity. **Unmeasured** (safety rule).
**Test**: NULL after a non-null value, truncation, extreme decimals, accented data, CCSID/EBCDIC/Unicode conversions.
**Source**: IBM, host variables — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=v-host-variables ; LCC course (NULL).

### COBOL-04 — Declare cursors per their real use
**Rule**: specify `FOR READ ONLY` / `FOR FETCH ONLY` when the cursor is never used for positioned UPDATE/DELETE (may enable block fetching). Do not add `WITH HOLD` or a scrollable cursor without need. Do not turn an updatable cursor into read-only just to "optimize".
**GAIN**: block processing when allowed. **Estimated with assumptions**.
**Test**: behavior at commit, resources held, real updatability, close on error.
**Source**: IBM, improving applications that access distributed data (block fetch) — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-improving-applications-that-access-distributed-data

### COBOL-05 — Respect the transaction manager
**Environment**: CICS / IMS / Db2 batch.
**Rule**: distinguish Db2 batch from CICS/IMS-managed applications. Under CICS, use the CICS syncpoint mechanism per the transactional contract — **`EXEC SQL COMMIT` is not the general solution**. For IMS, document its protocol separately after IBM verification. Do not prescribe COMMIT every 1000 rows.
**GAIN**: consistency per the contract. **Unmeasured**.
**Test**: consistency between Db2 and other participating resources, rollback, unit-of-work boundaries.
**Source**: IBM CICS, commit processing — https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-commit-processing

### COBOL-06 — Design batches for consistent recovery
**Rule**: define business units of work, a checkpoint consistent with the writes, and a restart mechanism without loss or duplication. Do not mark a batch done before its updates are durable. Out-of-transaction files/messages need an explicit consistency protocol. Measure the lock-duration / logging / memory / restart-cost trade-off.
**GAIN**: idempotent restart. **Unmeasured**.
**Test**: interruption before/after commit, resume from the last batch, idempotence.
**Source**: IBM Db2 for z/OS — unit of work and batch restart.

### COBOL-07 — Handle timeouts/deadlocks without blind retry loops
**Rule**: interpret SQLCODE/SQLSTATE, reason code and attachment environment. Do not treat -911 and -913 as identical, nor assume the same rollback scope everywhere. Retry only a unit whose state is known, with a bounded policy and useful logging. Under CICS, account for DROLLBACK behavior.
**GAIN**: no double updates. **Unmeasured** (safety rule).
**Test**: injected conflict between two transactions, cursor state, absence of double update.
**Source**: IBM CICS TS, handling deadlocks in a CICS environment — https://www.ibm.com/docs/en/cics-ts/5.5.0?topic=db2-handling-deadlocks-in-cics-environment

### COBOL-08 — Include utilities in the total processing cost
**Rule**: for large loads or reorganizations, compare the SQL approach with the site-suitable utilities (LOAD, REORG). Include the exploitation window, availability, logging, copy/restore, indexes and statistics. Do not automatically convert a batch INSERT into LOAD, nor run REORG periodically without proof. Execution only within an authorized perimeter.
**GAIN**: controlled total cost. **Unmeasured** by default.
**Test**: business result, recovery, total cost, availability.
**Source**: IBM, loading data via INSERT vs LOAD — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-loading-data-by-issuing-insert-statements

### COBOL-09 — Measure frugality with distinct mainframe metrics
**Rule**: compare at identical load: number of SQL calls, Db2 CPU and available application CPU, **GETPAGE**, physical reads, wait time, sorts/workfiles, log volume, total elapsed. Use existing monitoring data; do not systematically activate costly traces.
**Mandatory distinctions**: GETPAGE is not a disk read; elapsed time is not CPU; shifting general CPU to zIIP is not automatically a total energy reduction. Do not convert MIPS/MSU, CPU or I/O into kWh/CO₂ without a validated model.
**GAIN**: intermediate indicator only. **Unmeasured** by default; gains classified measured/estimated/unmeasured.
**Test**: identical measurement scope and instrumentation, trace cost declared.
**Source**: IBM CICS, Db2 accounting records — https://www.ibm.com/docs/en/cics-ts/6.x?topic=facility-data-types-in-db2-accounting-records ; IBM, accounting trace — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=traces-accounting-trace ; IBM, minimizing the processing cost of Db2 traces — https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=consumption-minimizing-processing-cost-db2-traces
