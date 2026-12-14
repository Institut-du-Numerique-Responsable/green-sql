# Why eco-design databases, SQL and mainframe applications?

[Version française](../../references/pourquoi-ecoconcevoir-les-donnees.md)

The data layer deserves a place in software eco-design: queries, writes and
copies use resources whenever the service runs, and throughout data retention
and maintenance. A design decision can therefore create recurring costs for years.

This does not mean that databases dominate every service's footprint. Assess
their contribution within the whole service, while preserving the required
usefulness, correctness, availability and recovery capabilities.

## 1. Frequency matters as much as the cost of one query

A screen can issue several queries, a job can process millions of rows, and a
batch can run every night. An unnecessary read, sort or call may seem negligible
on its own and become significant at that scale. Look for the largest cumulative
costs, not only the query with the longest response time.

**Illustrative example, not a benchmark:** if a change saves 2 ms of CPU per
execution, across one million comparable daily executions, that amounts to
2,000 seconds of cumulative CPU avoided: 33 minutes and 20 seconds. This is
neither 33 minutes saved on service elapsed time nor a quantity of energy.
Measurements must confirm both the unit saving and actual execution frequency.

Possible targets include N+1 calls, unused columns, unnecessary sorts and
avoidable recomputation. Reducing transferred bytes does not necessarily reduce
pages read; each change needs an appropriate metric.

## 2. Data costs extend beyond initial storage

Depending on the architecture, data is accompanied by indexes, logs, replicas,
backups, extracts and test copies. A change can require maintenance of several
structures. Retained data may also add work to backups, restores and processing
that scans it.

Start by asking what data is needed, at what precision, for what purpose and for
how long. France's RGESN 2024 includes defining retention periods and monitoring
stored volumes. Archiving and deletion must respect business requirements and
applicable obligations. [Source: RGESN, criterion 7.2](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/).

A recovery replica or a historical invoice record is not inherently wasteful.
Identify its purpose before removing it. Likewise, deletion does not necessarily
shrink physical files immediately or remove copies already held in backups.

## 3. Schemas and SQL influence physical work

The engine chooses how to find, join, aggregate and modify data from the SQL,
available structures and statistics. Teams can reduce the requested work through
appropriate granularity, predicates, projections and set-based operations when
these preserve the business result.

Evaluate trade-offs across the whole workload:

| Decision | Possible benefit | Cost to include |
|---|---|---|
| Add a targeted index | Fewer pages accessed for some queries | Storage, write overhead and maintenance |
| Cache or materialize | Avoid repeated computation | Memory/storage, refresh and consistency |
| Compress | Reduce some stored or transferred volumes | Compression/decompression CPU |
| Process bounded batches | Reduce calls and bound memory | Latency, restart behavior and atomicity |
| Archive cold data | Reduce the active data set | Archiving, retrieval and remaining retention costs |

A faster query can consume more total CPU through greater parallelism. A cache
can reduce reads while increasing reserved memory. Performance is useful
evidence, but does not by itself establish resource efficiency.

## 4. Mainframe applications belong in this assessment

Mainframes are designed, among other uses, to sustain high transaction workloads
and process large data volumes in batches, with availability and integrity
requirements. **Scale makes eco-design particularly relevant: a small per-operation
overhead can recur millions of times.** Processing capacity does not remove the
cost of unnecessary work; it also makes that work repeatable at scale. Establish
actual volumes for each application rather than assuming every job is massive.

[Reference: IBM, mainframe batch and transaction workloads](https://www.ibm.com/docs/en/zos-basic-skills?topic=today-mainframe-workloads-batch-online-transaction-processing).

The relevance of eco-design does not depend on a language's age. For COBOL
applications using Db2 for z/OS, examine SQL call frequency, pages accessed,
batch windows and units of work. An older application can be efficient and
stable; a recent rewrite can introduce extra copies, transfers and recomputation.

The [Db2 rules](../08-mainframe/regles-db2-zos.md) and
[COBOL/CICS rules](../08-mainframe/regles-cobol-cics.md) cover these opportunities:

- Replace row-by-row calls with equivalent set-based SQL or bounded rowsets
  where business requirements allow. A local COBOL/Db2 call is not necessarily
  a network round-trip.
- Avoid restarting an entire batch after an error when consistent, duplicate-free
  recovery is possible. Incidents and repeated processing count towards the cost.
- Examine access paths and packages with their version and APPLCOMPAT, instead
  of applying Oracle or PostgreSQL recipes.
- Preserve atomicity and CICS synchronization. An incomplete financial operation
  is not an acceptable optimization.

In Db2 measurements, a GETPAGE is a page request to the buffer manager, not a disk
read. Distinguish CPU time, waits and I/O.
[Source: IBM, Db2 accounting data](https://www.ibm.com/docs/en/cics-ts/6.x?topic=facility-data-types-in-db2-accounting-records).

A reduction in MIPS/MSU, software charges or general-purpose CPU is not a kWh
measurement. Work shifted to zIIP or another system must remain in the assessment
boundary. Neither retaining nor migrating a mainframe demonstrates a reduction
in environmental impact on its own.

### Which volumes to examine

Scale is not just database size. Distinguish the following dimensions to choose
an appropriate improvement:

| Dimension | Why it matters | Metric to track |
|---|---|---|
| Repeated transactions | Small access overhead recurs for each business operation | Execution count and cumulative CPU by operation |
| Rows and pages scanned | A few returned rows can require a large scan | Rows examined/returned, GETPAGE and physical I/O separately |
| COBOL/Db2 calls | One call per row can multiply application/engine interactions | SQL call count, rowset size and peak memory |
| Writes and copies | Indexes, logs, replication and backups can amplify work | Written, logged, replicated and backed-up volumes |
| Peaks and concurrency | Daily averages hide concentrated activity | Peak throughput, response time, waits and execution queues |
| Batches and recovery | Full reruns can repeat already completed work | Reprocessed rows, rerun frequency and remaining batch-window margin |

**Hypothetical repetition example:** saving 1 ms of CPU on an operation executed
20 million times daily amounts to 20,000 seconds: 5 hours, 33 minutes and
20 seconds of cumulative CPU per day. This does not mean a batch finishes five
hours earlier: processing can run concurrently and waits may dominate elapsed
time.

**Hypothetical batching example:** transferring 100 million rows to an application
with one FETCH per row requires 100 million calls returning data. Full rowsets of
500 rows reduce that count to 200,000, excluding control, end-of-cursor and error
handling calls. This does not divide CPU or disk reads by 500: the engine must
still produce the rows. Bound memory and handle the final partial rowset
correctly. [Mechanism reference: IBM, multi-row FETCH](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch).

### Growth can change processing behavior

A query that works well on a small data set can become expensive as volumes grow.
A sort may no longer fit in memory, the active data set may outgrow buffers, and
concurrent accesses may encounter more contention. Costs therefore do not always
grow in proportion to row count. Observe these changes rather than assuming a
universal threshold.

Batch windows add a deadline: results must be ready before the next service
opens or a business cutoff. Reducing unnecessary scans and recomputation can
create margin for growth and recovery. Increasing parallelism alone may instead
increase pressure on shared resources. Compare total resource use and service
quality, including during peaks.

### Technical debt becomes more consequential at scale

A query inside a loop, history fully rescanned every night or a batch without
checkpoints can remain tolerable at low volume. As usage grows, those choices
can create substantial daily overhead and make each incident more expensive to
recover from. Adding capacity may conceal the cause without correcting it.

Prioritize operations that combine **high frequency, avoidable work and growing
volumes**, then test changes against data representative of peaks and expected
growth. Small fixtures can verify some functional results, but do not establish
behavior at scale. Preserve transactions, recovery and complete results:
removing required business work is not an eco-design gain.

## 5. Technical debt can make waste recur

Here, technical debt means accumulated compromises that make changes more costly
or risky. Age alone does not establish debt. Well-tested older code is not debt
by definition; a poorly understood new architecture can be. Not every debt item
produces measurable resource overhead either.

Debt becomes an eco-design concern when it sustains avoidable work or prevents
teams from safely reducing that work:

| Observed debt | Possible resource effect | Evidence to collect | Incremental remediation |
|---|---|---|---|
| Query designed for a much smaller volume | Excessive scans, sorts or calls | Cumulative cost, cardinalities, plans and volumes | Revisit access using a representative workload |
| Indexes or extracts without an identified owner | Extra writes, storage and copies | Usage over a full business cycle, constraints and dependencies | Document purpose; remove only what is confirmed unnecessary |
| Data retained without a defined purpose or expiry | Growing storage and some maintenance costs | Copy inventory, sizes and usage | Define retention and controlled deletion/archiving |
| Batch that recomputes everything or lacks reliable recovery | Recalculation and reruns after incidents | Execution logs and reprocessed volumes | Evaluate incremental processing; test checkpoints, idempotency and reconciliation |
| Duplicated, undocumented business rules | Repeated computation and divergent corrections | Processing traces and result comparisons | Clarify ownership before sharing implementations |
| Insufficient tests and observability | Precautionary overprovisioning and blocked fixes | Incidents, actual capacity usage and missing baseline | Add focused tests and before/after measurements |

These mechanisms can reinforce one another: data grows, processing costs rise,
capacity is added to meet deadlines, and missing tests make correction riskier.
Verify this pattern on the system under review; it does not justify a wholesale
rewrite by default.

Repaying debt also has a cost: development, testing, migrations, index rebuilds
and possible parallel operation of old and new systems. Compare that effort and
resource use with expected recurring savings over an explicit time horizon.
A migration that retains unnecessary calls may move the problem rather than
resolve it.

## 6. From a technical gain to demonstrated environmental benefit

Lower resource use may reduce physical work, release capacity or defer an
expansion. However, a server may retain substantial baseline consumption after
optimization. Freeing logical storage does not immediately remove hardware.
Document actual capacity decisions; do not claim avoided equipment until there
is evidence for that outcome.

For carbon assessment, the SCI specification distinguishes consumed energy,
electricity carbon intensity and the allocated manufacturing emissions of
hardware, relative to a functional unit. This requires an explicit boundary and
assumptions; it cannot be derived from a SQL plan.
[Source: Green Software Foundation, SCI v1.1.0](https://sci.greensoftware.foundation/).

Eco-design extends beyond carbon: material resources and other lifecycle impacts
belong in the assessment when reliable data is available. green-sql does not
replace a lifecycle assessment.

Track both cost per useful outcome and the total over a period to expose rebound
effects. **Hypothetical example:** 20% less CPU per operation, with twice as many
operations, means 60% more total CPU under comparable conditions. This is a CPU
calculation, not an energy estimate.

## 7. Prioritize improvements and debt

1. Define the useful outcome: account consultation, confirmed order, statement
   produced or batch completed. Preserve results, service quality and recovery.
2. Identify cumulative costs: frequency × unit cost for an additive metric such
   as CPU, then storage and maintenance costs. Do not combine percentages,
   latency and gigabytes into a misleading score.
3. Connect each debt item to a symptom, owner, evidence and risk. Without evidence
   of overhead, describe it as a hypothesis to investigate.
4. Compare recurring benefit, effort, transition cost, business risk and rollback
   options. A targeted fix may be sufficient; a rewrite is not a prerequisite.
5. Verify results on representative data, including NULL, duplicates, concurrency,
   partial final batches and restart after failure.
6. Report **measured**, **estimated with assumptions** and **unmeasured** gains
   separately. Then track unit cost, usage volume and total cost.

A debt backlog should record at least the operation, frequency, baseline metric,
observed debt, proposed change, expected evidence, effort, risk, owner and review
date. Availability, integrity and retention obligations remain constraints, not
variables to sacrifice.

## Using this guide with green-sql

Read this guide to explain the rationale or prioritize debt. For code audits,
use the relevant engine references and the
[audit checklist](../01-essentiel/checklist-audit.md). Do not load this entire
rationale for every small SQL correction.

External sources consulted on 14 December 2026. Numerical examples and the debt
framework are teaching aids, not measurements from this repository or a
production database.
