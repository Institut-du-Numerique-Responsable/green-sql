---
lang: en
ref: ci
order: 8
section: users
nav: "Pull request review"
title: "Get the SQL in a pull request reviewed by an AI agent"
description: "An example GitHub Actions workflow that comments on the SQL changed in your pull requests with green-sql: setup, cost, security and limits."
---

The green-sql repository includes an example GitHub Actions workflow. When a pull request touches SQL, an agent reads the changed lines and leaves a comment with five findings at most. The idea is to catch an expensive query before it reaches production, while it is still easy to change.

**This workflow hasn't run in real conditions yet.** Try it on a pull request that doesn't matter before you rely on it, and [tell us](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues) what you see.

## Setting it up

1. Copy [sql-review.yml](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/examples/github-action/sql-review.yml) to the `.github/workflows/` folder of your repository.
2. Add your API key to the repository secrets, under the name `ANTHROPIC_API_KEY`.
3. Adapt the `paths` filter to the folders that hold your SQL.

Take some care over that filter. Each run calls a model that is billed to your key, and a review triggered by a pull request without SQL is money spent for nothing.

## What the agent is allowed to do

Anyone can put text in a pull request to mislead the agent. The workflow takes that as a given and limits the damage it could do. The agent can read the files and the diff, then write its review to a file, but it has no means of posting or pushing anything. A separate step posts the comment.

The job itself asks for two permissions only, reading the code and writing on pull requests. The actions it uses are pinned to a full SHA, so a new version can't slip in without you choosing it. If you adapt the file, keep these protections.

## What it won't see

The agent connects to no database, so the gains it reports are estimated or unmeasured. It doesn't know how often a query runs or on what volumes either. Put that in the pull request description and it will rank the problems better.

By default, the action skips pull requests that come from a fork. And its comment is only an opinion: someone on the team has to decide, after a try on a test database.

The [workflow documentation](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/ci-review.md) explains these choices in more detail.
