---
lang: en
ref: ask
order: 3
section: users
nav: "Ask for an audit"
title: "Ask an AI agent for an SQL audit"
description: "What to tell the agent, and requests to copy to audit a query, a schema, PL/SQL, T-SQL or a COBOL Db2 batch."
---

A good SQL audit starts from five facts: the engine and its version, the frequency, the volumes, the constraints and the result to preserve. Give them to the agent with the query.

## What to say

| Information | Why |
| ----------- | --- |
| Engine and version | Rules change from one engine to another |
| Execution frequency | A query run a million times a day comes before a monthly job |
| Volumes | A full read costs little on 200 rows, a lot on 200 million |
| Constraints: unique key, `NOT NULL`, foreign key | They prove that a fix returns the same rows |
| Result to keep: ordering, atomicity | The agent must not change them |

If you lack one of these, say so. The agent then states its assumption.

Remove passwords and personal data before you paste a query or a plan.

## Requests to copy

### A slow query

> Audit this Oracle 19c query. It runs 50,000 times a day. Keep results and transactions. Run nothing on the database.

### Application code

> Does this Python service run N+1 queries on PostgreSQL 16? Rank the problems by impact.

### An execution plan

> Here is the query and its `EXPLAIN (ANALYZE, BUFFERS)` plan, taken on our test database. Where does the work go?

### A schema

> Review these MySQL 8 tables and indexes. The `events` table receives 2 million rows a day. Which indexes cost without serving, and how do we check?

### PL/SQL

> This package processes 300,000 rows each night, row by row. Can set-based SQL replace it without changing the result?

### SQL Server

> This T-SQL procedure looks up a `varchar` code with an `nvarchar` parameter. What does that do to the index?

### A COBOL batch

> Review this COBOL batch program on Db2 12 for z/OS: SQL calls, commits, restart.

## What the agent does not do

During an audit, it runs no `INSERT`, `UPDATE`, `DELETE`, DDL or `TRUNCATE`. It presents a new index as a proposal, which you create yourself after testing it.

These limits are instructions given to the agent. For a guarantee, open the database with a read-only account, or give the agent no access.
