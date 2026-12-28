---
lang: en
ref: start
order: 2
section: users
nav: "Getting started"
title: "Install green-sql in Claude, Mistral Vibe or Codex"
description: "Install the green-sql SQL eco-design skill in your AI agent and run a first query audit, with no connection to your database."
---

You install green-sql as a skill in Claude Code, the Claude app, Mistral Vibe or Codex. Then ask your agent to audit a file, and name the SQL engine and its version.

## 1. Install

### Claude Code

```
/plugin install green-sql --marketplace Institut-du-Numerique-Responsable/green-sql
```

### Claude app

1. Download [green-sql.zip](https://github.com/Institut-du-Numerique-Responsable/green-sql/releases/latest/download/green-sql.zip).
2. Open Settings, Capabilities, Skills and import the archive. Code execution must be on.

### Mistral Vibe and Codex

Clone the repository:

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-sql.git
cd green-sql
```

Then copy the skill to your agent's folder:

```bash
# Mistral Vibe
mkdir -p ~/.vibe/skills && cp -r skills/green-sql ~/.vibe/skills/

# Codex
mkdir -p ~/.agents/skills && cp -r skills/green-sql ~/.agents/skills/
```

To update, delete the old `green-sql` folder first. Check that you changed nothing in it.

## 2. Make a first request

Open your project with the agent and describe your need:

> Audit the queries in `orders_api.py`. PostgreSQL 16, about 20,000 calls a day. Run nothing on the database.

Your agent loads the skill when the request is about SQL performance or sobriety. To call it yourself, type `/green-sql` in Claude Code and Vibe, or `$green-sql` in Codex.

## 3. Read the answer

The agent sorts problems by impact and proposes a fix for each one. [Read a report](read-a-report.md) explains the fields.

## Next

- [Ask for an audit](ask-for-an-audit.md): the information that changes the result
- [SQL examples](sql-examples.md)
- [Measure a gain](measure-a-gain.md)
