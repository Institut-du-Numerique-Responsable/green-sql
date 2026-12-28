---
lang: en
ref: ask
order: 3
section: users
nav: "Ask for an audit"
title: "How to ask an AI agent for an SQL audit"
description: "Engine, frequency, volumes, constraints: what an AI agent needs to know before it audits your SQL, with seven requests to adapt, from ORM code to COBOL."
---

To get a useful audit from green-sql, give the agent your query along with what the code cannot tell it: the engine and version, how often the query runs, how big the tables are, which constraints exist and what must not change in the result. Without that, it has to guess.

## Why the context matters

The engine and version determine which rules apply. Good practice on Oracle may not even exist on PostgreSQL.

Frequency and volumes are what the agent uses to rank problems. A query that runs a million times a day deserves more attention than a monthly job, and reading a whole table is harmless when it holds 200 rows. With 200 million, it is a different matter.

Constraints make it possible to prove that a rewrite is safe. Sometimes a unique key, a `NOT NULL` or a foreign key is all it takes to guarantee that two queries return the same rows. Mention what you care about too, such as the order of the results, or the fact that the whole job must roll back if something fails.

If you don't know one of these, say so. The agent will write down the assumption it made, and you can correct it. And remember to strip passwords and personal data before you paste a query or a plan.

## Requests you can adapt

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

## What if the agent can reach the database?

The skill tells it to change nothing during an audit: no `INSERT`, `UPDATE`, `DELETE`, DDL or `TRUNCATE`. If it thinks an index is missing, it suggests one, and you are the one who tests and creates it.

These are instructions, though, and a model can stray from them. Real protection comes from the permissions on the account. Open the database read-only, or don't give the agent access at all; it can do its job from the code and the plans you provide.
