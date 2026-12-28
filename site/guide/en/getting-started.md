---
lang: en
ref: start
order: 2
section: users
nav: "Getting started"
title: "Install green-sql in Claude, Mistral Vibe or Codex"
description: "Claude Code needs one command, Mistral Vibe and Codex a copied folder. Install green-sql and get your first SQL queries reviewed, with no database access."
---

You can install green-sql in Claude Code, the Claude app, Mistral Vibe or Codex. There is nothing to set up on the database side, because the agent works from the code you show it. Claude Code takes a single command; the others need an archive or a folder copied to the right place.

## Install the skill

### Claude Code

```
/plugin install green-sql --marketplace Institut-du-Numerique-Responsable/green-sql
```

### Claude app

Download [green-sql.zip](https://github.com/Institut-du-Numerique-Responsable/green-sql/releases/latest/download/green-sql.zip), then open Settings, Capabilities, Skills and import the archive without unzipping it. The app only accepts skills when code execution is turned on.

### Mistral Vibe and Codex

Both agents read skills from a folder in your home directory. Start by getting the repository:

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-sql.git
cd green-sql
```

Then copy the skill to the place your agent expects:

```bash
# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/

# Codex
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/
```

When you update green-sql later, delete the old folder before copying the new one, or files from both versions will end up mixed together. If you had adapted any rules, save your changes first.

## Get a first file reviewed

Open your project with the agent and tell it what you want, much as you would brief a colleague who has never seen the application:

> Audit the queries in `orders_api.py`. PostgreSQL 16, about 20,000 calls a day. Run nothing on the database.

The engine and version matter because the rules differ from one to the next. The number of calls helps the agent tell a query that really costs something from a minor detail.

The agent should load the skill by itself as soon as you mention SQL performance or sobriety. If it doesn't, call it by name: `/green-sql` in Claude Code and Vibe, `$green-sql` in Codex.

## What to do with the answer

You get a list of problems, heaviest first, each with a suggested fix. Before you apply one, take a moment to [read the report](read-a-report.md): it states the conditions under which the new query returns the same rows.

If the answer feels generic, it was probably missing some context. [Ask for an audit](ask-for-an-audit.md) shows what to add. You can also browse the [SQL examples](sql-examples.md) or learn how to [measure a gain](measure-a-gain.md).
