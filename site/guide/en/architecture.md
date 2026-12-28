---
lang: en
ref: architecture
order: 12
section: contributors
nav: "Skill architecture"
title: "How green-sql is built: skill, rules and copies"
description: "How a Markdown skill leads an AI agent to the right SQL rules, how the repository is organised, and what its automated checks cannot tell you."
---

green-sql contains hardly any code. It is a set of Markdown files that the agent reads during an audit, with one entry point, `SKILL.md`, that leads it to the rules for your engine. The repository ships no SQL engine, no parser and no database connection: the reasoning is left to the model.

## How an audit unfolds

The agent starts with `SKILL.md`. A routing table tells it which files to open for the engine and the situation, which spares it from loading Oracle rules for a PostgreSQL database. It then gathers the context: version, frequency, volumes and the result to preserve.

From there it ranks the problems by impact and writes a block for each one, with the rule identifier and the proof status of the gain.

Because a model does the judging, two audits of the same code can differ. The [audit contract](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/audit-contract.md) sets out what must not vary from one run to the next.

## What the repository contains

| Folder | Content |
| ------ | ------- |
| `skills/green-sql/` | The source: `SKILL.md` and the rules in French |
| `skills/green-sql/en/` | The English translation |
| `.vibe/skills/green-sql/` | Generated copy for Mistral Vibe |
| `plugins/green-sql/` | Claude plugin, with a generated copy of the skill |
| `site/` | The site, including this guide |
| `docs/` | Audit contract, measurement, validation, sources |
| `examples/github-action/` | The review workflow |
| `scripts/` | Copy, archive, checks, wiki |

Rules are written in `skills/green-sql/`. The copies for Vibe and for the Claude plugin are generated from there, with these scripts:

| Command | Effect |
| ------- | ------ |
| `sync-mirrors.sh` | Replaces both copies with the source |
| `package-skill.sh` | Builds `dist/green-sql.zip` for the Claude app and API |
| `validate-structure.sh` | Checks the structure, the copies, language parity and this guide |
| `publish-wiki.py` | Checks this guide and copies it to the GitHub wiki |

## What the checks do not prove

`validate-structure.sh` looks at files. It runs neither SQL nor an agent, so it can't say whether a rule is right or whether an agent applies it well. To find out, [`docs/validation.md`](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md) describes 19 scenarios to run by hand, with a matrix for recording the results.

## Why it is built this way

Only one `SKILL.md` is active. The one in `en/` deliberately has no header, otherwise an agent would find two skills with the same name.

Identifiers never change, because reports cite them: `GEN-1` should still mean the same rule two years from now. For consistency too, a rule is written in one place only, and the index of essential rules points to it without copying it.

Finally, no rule promises a gain. It says what is known about it, and what would need to be measured.

## The site

GitHub Pages builds the `site/` folder with Jekyll. The two home pages are HTML and published as they are. The pages of this guide are Markdown, laid out by `site/_layouts/guide.html`, and Jekyll also produces the sitemap.
