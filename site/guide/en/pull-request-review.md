---
lang: en
ref: ci
order: 8
section: users
nav: "Pull request review"
title: "Have an agent review the SQL of a pull request"
description: "An example GitHub Actions workflow that reviews changed SQL with green-sql and posts a comment: setup, cost, security and limits."
---

The repository ships an example GitHub workflow. On each pull request that touches SQL, an agent reads the diff and posts a comment with five findings at most.

**This workflow has not run in CI yet.** Try it on a test pull request before you rely on it, and [tell us](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues) what you see.

## Set up

1. Copy [sql-review.yml](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/examples/github-action/sql-review.yml) to `.github/workflows/` in your repository.
2. Add the `ANTHROPIC_API_KEY` secret in the repository settings.
3. Adapt the `paths` filter to the folders that hold your SQL.

## Cost

Each run calls a model, billed to your API key. Tighten the `paths` filter first: a review started on a pull request without SQL spends for nothing.

## Security

The text of a pull request can try to mislead the agent. The workflow limits what the agent can do:

- The agent reads the files and the diff, then writes one file. It can neither post nor push.
- A separate step posts that file as a comment.
- The job asks to read the code and to write on pull requests, nothing else.
- A full SHA pins the version of each action.

Keep these limits if you adapt the file.

## Limits

- The agent connects to no database. Its gains are estimated or unmeasured.
- It knows neither frequency nor volumes. Write them in the pull request description.
- The action skips pull requests from forks by default.
- The comment gives an opinion. A person decides and checks on a test database.

The [workflow documentation](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/docs/ci-review.md) gives the detail.
