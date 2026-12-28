---
lang: en
ref: home
order: 1
section: users
nav: "Home"
title: "Audit your SQL with an AI agent: the green-sql guide"
description: "Have an AI agent review your SQL queries and schemas with green-sql, learn how to check the fixes it suggests, and measure what they really save."
---

green-sql is a skill: a set of instructions you give to an AI agent such as Claude, Mistral Vibe or Codex. With it, the agent can review your queries, PL/SQL, schemas or the SQL inside your COBOL programs, and point out the work your database is doing for nothing.

A database runs whatever it is asked to run, however clumsy the request. A page that fires one query per row looks fine in development with thirty rows, then keeps a production server busy all day. The agent looks for that kind of situation, starts with whatever weighs most, and suggests a rewrite that returns the same result. It only makes suggestions, and applying them is up to you.

## Finding your way around

To try it, [install the skill](getting-started.md) and give it a file. How good the answer is depends a lot on what you say about your context, so [Ask for an audit](ask-for-an-audit.md) offers requests you can adapt.

With a report in front of you, [Read a report](read-a-report.md) helps you judge what is worth fixing. Before a fix goes to production, see [how to measure a gain](measure-a-gain.md) on your own database.

If you would rather look before installing anything, the [SQL examples](sql-examples.md) show six queries before and after a fix, and [Engines and rules](engines-and-rules.md) lists what is covered for Oracle, PostgreSQL, SQL Server and the rest. Teams on GitHub can also try the [automatic pull request review](pull-request-review.md). Anything else may well be in the [FAQ](faq.md).

## Helping the project

The rules need to be tested against real databases. If one of them got your case wrong, or proved its worth, [let us know](contributing.md). You can also [write a rule](write-a-rule.md), and [Skill architecture](architecture.md) explains how the repository is laid out.

## Reference documents

The [README](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/README.en.md) covers the project in full. The [audit contract](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/audit-contract.md) sets out what an audit is allowed to do, and the [list of sources](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/sources.md) gives the date each one was consulted. [Releases](https://github.com/Institut-du-Numerique-Responsable/green-sql/releases) are on GitHub.
