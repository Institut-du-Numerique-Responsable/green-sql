---
lang: en
ref: contributing
order: 10
section: contributors
nav: "Contributing"
title: "Contribute to green-sql, the SQL eco-design skill"
description: "Report a wrong SQL rule, share a test on a real database, fix the guide or translate: where to start."
---

You can help green-sql by reporting a trial on a real database, flagging a wrong rule or proposing a rule with its source. This page goes from the first clone to the pull request.

## Choose a contribution

| You have | Do this |
| -------- | ------- |
| Tried green-sql on a real database | Tell us in an [issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose): engine, version, what was right, what was wrong |
| Found a wrong or outdated rule | Give its identifier, your engine and a page of the official documentation |
| A rule idea | Read [Write a rule](write-a-rule.md) |
| A mistake in this guide | Fix the page in `site/guide/` and open a PR |
| A security flaw | Follow the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md) (in French), without a public issue |

An audit compared with your own measurements remains the most useful help. Remove all confidential data.

The issue forms are in French. You can write in English.

## Set up your machine

You need `bash`, `python3`, `zip` and `unzip`. Fork the repository, then:

```bash
git clone https://github.com/YOUR-ACCOUNT/green-sql.git
cd green-sql
git checkout -b my-contribution
```

## Check

```bash
bash scripts/validate-structure.sh
```

The command must end with `ALL CHECKS PASSED`. CI runs it on each PR. It executes no SQL: try your examples yourself on the engine concerned.

## Open the pull request

1. Cover one topic per PR.
2. Change both French and English.
3. Cite your sources with their URL.
4. Fill in the checklist of the PR template.

## Edit or translate this guide

The pages live in `site/guide/fr/` and `site/guide/en/`. The site publishes them, and a maintainer can copy them to the GitHub wiki:

```bash
python3 scripts/publish-wiki.py          # checks the pages and lists the files
python3 scripts/publish-wiki.py --push   # replaces the wiki content
```

Each page exists in both languages, with the same `ref` in its header. The script rejects a missing translation, a broken link or an outdated number of rules.

Do not edit the wiki online: the next copy overwrites those changes.

## Licence

The project is under the CeCILL v2.1 licence. By contributing, you accept that it applies to your work. Also read the [code of conduct](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/CODE_OF_CONDUCT.md).
