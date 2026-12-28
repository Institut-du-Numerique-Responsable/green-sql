---
lang: en
ref: faq
order: 9
section: users
nav: "FAQ"
title: "green-sql FAQ: database access, privacy, gains, indexes"
description: "Database access, privacy, engines, tested agents, CeCILL licence: answers to common questions about green-sql."
---

This page answers common questions about green-sql: access to your database, privacy, agents tried, stated gains, proposed indexes and use at work.

## Will the agent change my database?

The skill tells it to read and propose, without running any write. It holds no connection to a database. If your agent already has access, give it a read-only account: an instruction does not replace a permission.

## Do my queries go anywhere?

green-sql collects nothing and makes no network call. Your agent does send what you show it to the model provider. Read the provider's terms and remove personal data. See the [privacy page](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/PRIVACY.md).

## Why does the agent not use the skill?

Call it by name: `/green-sql` in Claude Code and Vibe, `$green-sql` in Codex. Also check that `SKILL.md` sits in the `green-sql` folder, and not in a `green-sql/green-sql` subfolder.

## Which agents did you try it with?

The maintainers ran two full tests, with a Claude Code agent that read the skill files. Mistral Vibe, Codex and the Claude app have no recorded test yet. The [test matrix](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md) gives the detail. Your feedback counts.

## Is the stated gain guaranteed?

No. Read its status: measured, estimated or unmeasured. [Measure a gain](measure-a-gain.md) shows how to check.

## What if the fix changes my result?

A precondition is probably false, such as a column that accepts `NULL`. Give your schema to the agent and ask for a new check. If the rule itself is wrong, [report it](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose).

## Should I create the proposed indexes?

Test first. An index speeds up some reads, takes space and slows writes. Before you drop one, read rule IDX-3: an index with no observed read may serve once a year.

## What if my engine is not in the list?

The agent can apply the general rules. Check the syntax and the behaviour in your engine's documentation. You can also [propose rules](write-a-rule.md).

## Can I use it at work?

Yes. CeCILL v2.1 is a free software licence. It allows commercial use and asks you to credit the author. If you distribute a modified version, read the [licence](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/LICENSE.en.txt).

## Where can I ask another question?

- Question or test report: [open a discussion](https://github.com/Institut-du-Numerique-Responsable/green-sql/discussions)
- Wrong or missing rule: [open an issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose)
- Security flaw: follow the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md) (in French), without a public issue
