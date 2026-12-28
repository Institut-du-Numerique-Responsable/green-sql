---
lang: en
ref: contributing
order: 10
section: contributors
nav: "Contributing"
title: "Contribute to green-sql: field tests, rules and fixes"
description: "A test on a real database, an SQL rule to correct, a page to translate: how to help green-sql and get your pull request accepted."
---

You can contribute to green-sql without writing a single rule. What we lack most is testing on real databases: an audit compared with your own measurements teaches us more than any amount of proofreading. You can also report a mistake, improve this guide or propose a rule with its source.

## What you can bring

If you have tried green-sql on a real database, tell us about it in an [issue](https://github.com/Institut-du-Numerique-Responsable/green-sql/issues/new/choose). Say which engine and version you use, what the agent got right and where it went wrong. Remember to remove any confidential data. The issue forms are in French, but you can write in English.

For a wrong or outdated rule, give its identifier, your engine and a page of the official documentation that shows the mistake. If you have an idea for a new rule, [Write a rule](write-a-rule.md) describes what we expect.

Found a typo or a confusing explanation in this guide? Fix the page in `site/guide/` and open a pull request straight away.

Security flaws are the one exception: don't open a public issue, and follow the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/SECURITY.md) (in French).

## Set up your machine

You need `bash`, `python3`, `zip` and `unzip`. Fork the repository on GitHub, then:

```bash
git clone https://github.com/YOUR-ACCOUNT/green-sql.git
cd green-sql
git checkout -b my-contribution
```

## Check your work

```bash
bash scripts/validate-structure.sh
```

The last line should read `ALL CHECKS PASSED`. The same checks then run on every pull request. They look at the files and execute no SQL, so it is up to you to try your examples on the engine concerned.

## Open the pull request

Stick to one topic, because a small pull request is much quicker to review. The project exists in two languages, so a change in English must be made in French as well. Cite your sources with their URL, and fill in the checklist from the template.

## Edit or translate this guide

The pages are in `site/guide/fr/` and `site/guide/en/`. The site publishes them, and a maintainer can then copy them to the GitHub wiki:

```bash
python3 scripts/publish-wiki.py          # checks the pages and lists the files
python3 scripts/publish-wiki.py --push   # replaces the wiki content
```

A page and its translation share the same `ref` in their header. The script stops if a translation is missing, a link is broken or the stated number of rules is out of date.

Please don't edit the wiki online, even to fix a typo: the next copy would erase your correction.

## Licence

green-sql is published under the CeCILL v2.1 licence. By contributing, you agree that it applies to your work. The [code of conduct](https://github.com/Institut-du-Numerique-Responsable/green-sql/blob/main/CODE_OF_CONDUCT.md) covers every exchange around the project.
