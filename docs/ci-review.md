# Reviewing pull requests with green-sql

`examples/github-action/sql-review.yml` is a workflow you copy into your own
repository. On each pull request that touches SQL, an agent loads the green-sql
plugin, reads the diff and posts one comment with its findings.

## Status

The workflow follows the inputs of `anthropics/claude-code-action@v1` as read on
2026-12-19 (`plugin_marketplaces`, `plugins`, `prompt`, `claude_args`). Nobody
has run it in CI yet. Test it on a draft pull request before you rely on it,
and report what you see in an issue.

## Setup

1. Copy the file to `.github/workflows/sql-review.yml`.
2. Add the repository secret `ANTHROPIC_API_KEY`.
3. Adapt the `paths` filter to where your SQL lives.

## Cost and sobriety

Each run calls a model: it costs money and energy. The workflow limits that in
three ways. It starts only when a file matching `paths` changes. It reviews the
diff, not the repository. It asks for five findings at most.

Tighten the `paths` filter before anything else. A review that runs on every
pull request, SQL or not, spends more than it saves.

## Security

A pull request is untrusted input: its diff can contain text written to
mislead the agent. The workflow limits what a misled agent could do.

- The agent may read files, search them, read the diff of this pull request
  and write one file. It has no other shell command and cannot post, push or
  call the network.
- A separate step posts the file the agent wrote, with the job's own
  `GITHUB_TOKEN`.
- The job asks for `contents: read` and `pull-requests: write` only.
- The prompt tells the agent to treat the diff as data.

- Both actions are pinned to a full commit SHA, with the tag as a comment. A
  moved tag cannot change the code that receives your secrets. Update the SHA
  yourself, or let Dependabot do it.

Keep these limits if you adapt the workflow. Do not widen `--allowedTools` to
free-form `gh` or shell commands on a public repository.

## Limits

- The agent reads code. It never connects to a database and measures nothing:
  every gain it reports is estimated or unmeasured.
- It does not know execution frequency or volumes unless the code or the pull
  request description gives them. Write them in the description when you can.
- Pull requests from forks are skipped by default by the action.
- A comment is advice. A human decides and verifies on a test database.

## Other hosts

The same idea works with any agent that supports Agent Skills and can run in
CI. This repository ships only the Claude Code example.
