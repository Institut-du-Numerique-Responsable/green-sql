#!/usr/bin/env python3
"""Check site/guide/ and copy it to the GitHub wiki. site/guide/ stays the source.

Usage: publish-wiki.py [--push]   (without --push: check, then list the pages)
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GUIDE = ROOT / "site/guide"
SKILL = ROOT / "skills/green-sql"
REPO = "https://github.com/Institut-du-Numerique-Responsable/green-sql"
SITE = "https://institut-du-numerique-responsable.github.io/green-sql/"
SECTIONS = {"fr": {"users": "Utiliser", "contributors": "Contribuer"},
            "en": {"users": "Use", "contributors": "Contribute"}}
LANGS = {"fr": "Français", "en": "English"}
RULE_AREAS = [("02",), ("03",), ("04", "05", "06"), ("07",), ("08",), ("09",)]


def load():
    pages = []
    for path in sorted(GUIDE.glob("*/*.md")):
        _, head, body = path.read_text(encoding="utf-8").split("---\n", 2)
        page = {k: v.strip().strip('"') for k, v in (line.split(":", 1) for line in head.splitlines())}
        page.update(path=path, body=body.lstrip())
        # The wiki has one flat namespace: its page names come from `nav`.
        page["wiki"] = page["nav"].replace(" ", "-")
        if page["ref"] == "home":
            page["wiki"] = "Home" if page["lang"] == "fr" else "English"
        pages.append(page)
    return sorted(pages, key=lambda p: (p["lang"] != "fr", int(p["order"])))


def anchors(body):
    titles = re.findall(r"^#+ (.+)$", re.sub(r"^(`{3,}).*?^\1$", "", body, flags=re.M | re.S), re.M)
    return {re.sub(r"[^\w\- ]", "", t.lower()).replace(" ", "-") for t in titles}


def check(pages):
    errors = []
    refs = {lang: {p["ref"] for p in pages if p["lang"] == lang} for lang in LANGS}
    errors += [f"no translation for: {ref}" for ref in sorted(refs["fr"] ^ refs["en"])]
    # `nav` becomes a file name: refuse path separators and the reserved `_` prefix.
    errors += [f"invalid wiki name: {p['wiki']}" for p in pages if not re.fullmatch(r"[^\W_][\w'’-]*", p["wiki"])]
    if len({p["wiki"].lower() for p in pages}) != len(pages):
        errors.append("two pages share the same wiki name")
    by_file = {(p["lang"], p["path"].name): p for p in pages}
    for page in pages:
        where = page["path"].relative_to(ROOT)
        if page["path"].parent.name != page["lang"]:
            errors.append(f"{where}: lang does not match the folder")
        for name, anchor in re.findall(r"\]\(([\w-]+\.md)(?:#([^)]*))?\)", page["body"]):
            target = by_file.get((page["lang"], name))
            if not target or (anchor and anchor not in anchors(target["body"])):
                errors.append(f"{where}: broken link {name}#{anchor}")
    counts = [sum(len(re.findall(r"^### ", f.read_text(encoding="utf-8"), re.M))
                  for area in areas for f in SKILL.glob(area + "-*/*.md")) for areas in RULE_AREAS]
    for page in (p for p in pages if p["ref"] == "rules"):
        shown = [int(n) for n in re.findall(r"^\|[^|]+\|[^|]+\| (\d+) \|", page["body"], re.M)]
        if shown != counts or {int(n) for n in re.findall(r"(\d+) (?:règles|rules)", page["description"] + page["body"])} != {sum(counts)}:
            errors.append(f"{page['path'].relative_to(ROOT)}: rule counts must be {counts}, total {sum(counts)}")
    return errors


def build(pages):
    names = {(p["lang"], p["path"].name): p["wiki"] for p in pages}
    files = {}
    for page in pages:
        body = re.sub(r"\]\(([\w-]+\.md)(#[^)]*)?\)",
                      lambda m: f"]({names[page['lang'], m[1]]}{m[2] or ''})", page["body"])
        other = next(p for p in pages if p["ref"] == page["ref"] and p is not page)
        files[page["wiki"] + ".md"] = f"*[{LANGS[other['lang']]}]({other['wiki']})*\n\n{body}"
    menu = []
    for lang, sections in SECTIONS.items():
        menu.append(f"### {LANGS[lang]}")
        for key, label in sections.items():
            links = [f"- [{p['nav']}]({p['wiki']})" for p in pages if p["lang"] == lang and p["section"] == key]
            menu.append(f"**{label}**\n\n" + "\n".join(links))
    files["_Sidebar.md"] = "\n\n".join(menu) + "\n"
    files["_Footer.md"] = (f"green-sql, Guillaume Gallon (gridboy) · [GitHub]({REPO}) · [Site]({SITE}) · "
                           f"[Source]({REPO}/tree/main/site/guide) · CeCILL v2.1\n")
    return files


def main():
    pages = load()
    errors = check(pages)
    if errors:
        sys.exit("\n".join(errors))
    files = build(pages)
    if "--push" not in sys.argv:
        print("\n".join(files))
        return
    with tempfile.TemporaryDirectory() as tmp:
        def git(*args):
            return subprocess.run(["git", "-C", tmp, *args], check=True, capture_output=True, text=True).stdout
        subprocess.run(["git", "clone", "-q", REPO + ".wiki.git", tmp], check=True)
        for old in Path(tmp).glob("*.md"):
            old.unlink()
        for name, text in files.items():
            (Path(tmp) / name).write_text(text, encoding="utf-8")
        git("add", "-A")
        if not git("status", "--porcelain"):
            print("OK - wiki already up to date")
            return
        for key in ("user.name", "user.email"):
            git("config", key, subprocess.run(["git", "-C", str(ROOT), "config", key], check=True,
                                              capture_output=True, text=True).stdout.strip())
        git("commit", "-q", "-m", "Update from site/guide")
        git("push", "-q")
        print(f"OK - {len(files)} files pushed to the wiki")


if __name__ == "__main__":
    main()
