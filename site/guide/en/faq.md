---
lang: en
ref: faq
order: 9
section: users
nav: "FAQ"
title: "green-sql FAQ: database access, privacy, gains, licence"
description: "Can the agent change my database? Are my queries sent anywhere? Is the gain guaranteed? Answers to the usual questions about green-sql."
---

Are you wondering what green-sql could do to your database, where your queries go, or what a stated gain is worth? These are the questions that come up most often, with their answers. If yours isn't here, the last section tells you where to ask it.

## Will the agent change my database?

No, the skill tells it to read and suggest without writing anything, and the skill itself has no connection to a database. But if your agent already has access of its own, that instruction doesn't technically stop it. Give it a read-only account.

## Are my queries sent anywhere?

green-sql collects nothing and makes no network calls, but your agent sends what you show it to its model provider. That provider's terms are the ones that apply. Remove personal data before you paste a query or a plan. The [privacy page](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/PRIVACY.md) says more.

## Why doesn't the agent use the skill?

Most often it didn't connect the skill with your request, so call it by name: `/green-sql` in Claude Code and Vibe, `$green-sql` in Codex. If that changes nothing, check where `SKILL.md` is. It should sit directly in the `green-sql` folder, and a misplaced copy sometimes puts it in `green-sql/green-sql`.

## Which agents has green-sql been tried with?

Only Claude Code so far: the maintainers ran two full tests with an agent that read the skill files. No test has been recorded yet for Mistral Vibe, Codex or the Claude app. The [test matrix](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md) has the details, and your feedback would help us fill it in.

## Is the stated gain guaranteed?

No, unless it is marked "measured", and even then only for the conditions of that measurement. An estimated gain depends on the agent's assumptions. [Measure a gain](measure-a-gain.md) explains how to check it on your side.

## What if the fix changes my result?

Don't apply the fix, and look for the precondition that turned out to be false. It is often a column that accepts `NULL` when the agent thought it couldn't. Give the agent your schema and ask it to go through its check again. If the rule itself is wrong, [report it](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose).

## Should I create the indexes it suggests?

Not before testing them: an index speeds up some reads, but it takes up space and slows down writes. Caution applies the other way round too. An index that looks unused may serve once a year, at year-end closing, so read rule IDX-3 before you drop one.

## What if my engine isn't on the list?

You can still ask for an audit, based on the general rules alone. In that case, check the syntax and behaviour in your engine's documentation. If you know that engine well, [suggest some rules](write-a-rule.md).

## Can I use green-sql at work?

Yes, CeCILL v2.1 is a free software licence that allows commercial use. It asks you to credit the author. If you plan to distribute a modified version, read the [licence](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/LICENSE.en.txt) first.

## Where can I ask another question?

For a question or a test report, open a [discussion](https://github.com/Institut-du-Numerique-Responsable/green-sql/discussions). If a rule is wrong or missing, open an [issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose) instead. Security flaws shouldn't be described in public: the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md) (in French) explains how to reach us.
