---
lang: en
ref: architecture
order: 12
section: contributors
nav: "Skill architecture"
title: "green-sql architecture: skill, rules and copies"
description: "Repository layout, routing table, copies for Mistral Vibe and Claude, scripts and checks: the internals of green-sql."
---

green-sql is a Markdown skill: a `SKILL.md` file directs the agent to the rules for your SQL engine. The repository generates copies of it for Mistral Vibe and the Claude plugin.

## The repository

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

The skill holds Markdown. It embeds no SQL engine, no parser and no connection to a database.

## The path of an audit

1. The agent reads `SKILL.md`, the single entry point.
2. The routing table points it to the files for your engine and your situation. It leaves the others.
3. It collects the context: version, frequency, volumes, result to keep.
4. It ranks the problems by impact.
5. It writes one block per finding, with the rule identifier and the proof status.

A model judges, not a program. Two audits of the same code can differ. The [audit contract](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/audit-contract.md) sets what must not vary.

## The scripts

| Command | Effect |
| ------- | ------ |
| `sync-mirrors.sh` | Replaces both copies with the source |
| `package-skill.sh` | Builds `dist/green-sql.zip` for the Claude app and API |
| `validate-structure.sh` | Checks the structure, the copies, language parity and this guide |
| `publish-wiki.py` | Checks this guide and copies it to the GitHub wiki |

## What the checks do not prove

`validate-structure.sh` runs neither SQL nor an agent. It does not tell whether a rule is right, or whether an agent applies it well. For that, [`docs/validation.md`](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/validation.md) offers 19 scenarios to run by hand and a matrix to fill in.

## The site

GitHub Pages builds the `site/` folder with Jekyll. The two home pages are HTML and pass through unchanged. The pages of this guide are Markdown and use `site/_layouts/guide.html`. Jekyll also generates the sitemap.

## Choices to know

- **A single active `SKILL.md`.** The one in `en/` has no header, so that an agent does not find two skills with the same name.
- **Stable identifiers.** A report cites `GEN-1`, and that name must stay valid.
- **One rule, one place.** The index of essential rules points to the rules without copying them.
- **No promised gain.** Each gain carries its proof status.
