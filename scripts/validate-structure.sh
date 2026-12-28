#!/usr/bin/env bash
# validate-structure.sh — deterministic structural checks for the green-sql package.
# No secrets, no database, no model calls. Run from the repository root:
#   bash scripts/validate-structure.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PKG="$ROOT/skills/green-sql"
fail=0
ok()   { echo "PASS: $1"; }
bad()  { echo "FAIL: $1"; fail=1; }

# 1. Frontmatter: name matches folder, description non-empty, no user-invocable in common core
name="$(sed -n 's/^name: *//p' "$PKG/SKILL.md" | head -1)"
[ "$name" = "green-sql" ] && ok "frontmatter name matches folder" || bad "frontmatter name '$name' != folder"
grep -q '^description:' "$PKG/SKILL.md" && ok "description present" || bad "description missing"
if grep -q '^user-invocable:' "$PKG/SKILL.md"; then bad "user-invocable present in common frontmatter"; else ok "no user-invocable in common frontmatter"; fi

# 1b. Claude constraints (same as Anthropic's quick_validate.py): allowed top-level
#     keys only, description ≤ 1024 characters, no angle brackets
fm="$(awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{exit} f' "$PKG/SKILL.md")"
extra="$(echo "$fm" | grep -oE '^[A-Za-z][A-Za-z0-9_-]*:' | tr -d ':' | grep -vxE 'name|description|license|allowed-tools|metadata|compatibility' || true)"
[ -z "$extra" ] && ok "frontmatter keys accepted by Claude" || bad "frontmatter keys rejected by Claude: $extra"
desc="$(echo "$fm" | awk '/^description:/{f=1;next} f&&/^[A-Za-z]/{exit} f' | sed 's/^ *//' | tr '\n' ' ' | sed 's/ *$//')"
dlen="$(printf '%s' "$desc" | wc -m | tr -d ' ')"
[ "$dlen" -le 1024 ] && ok "description length $dlen ≤ 1024" || bad "description too long ($dlen > 1024)"
if printf '%s' "$desc" | grep -q '[<>]'; then bad "description contains < or >"; else ok "description has no angle brackets"; fi

# 2. Single discoverable entry point: no nested SKILL.md declaring the same name
nested="$(grep -rl '^name: *green-sql' "$PKG/en" 2>/dev/null || true)"
[ -z "$nested" ] && ok "no nested homonymous entry point in en/" || bad "nested entry point: $nested"

# 3. License and NOTICE embedded in the package
[ -f "$PKG/LICENSE" ] && ok "LICENSE embedded in package" || bad "LICENSE missing from package"
[ -f "$PKG/NOTICE" ] && ok "NOTICE embedded in package" || bad "NOTICE missing from package"
head -5 "$PKG/LICENSE" | grep -qi "CeCILL" && head -5 "$PKG/LICENSE" | grep -q "2013-06-21" \
  && ok "LICENSE is official CeCILL 2.1 (2013-06-21)" || bad "LICENSE is not the official CeCILL 2.1 text"

# 4. FR/EN parity of rule IDs
fr_ids="$(grep -rhoE '^(### (Règle )?[A-Z0-9]+-[0-9]+|### SA-[0-9]+|### PL-A?[0-9]+)' "$PKG" --include='*.md' | grep -v '/en/' | sed -E 's/### (Règle )?//' | sort -u)"
en_ids="$(grep -rhoE '^(### (Rule )?[A-Z0-9]+-[0-9]+|### SA-[0-9]+|### PL-A?[0-9]+)' "$PKG/en" --include='*.md' | sed -E 's/### (Rule )?//' | sort -u)"
if [ "$fr_ids" = "$en_ids" ]; then ok "FR/EN rule ID parity ($(echo "$fr_ids" | wc -l | tr -d ' ') IDs)"; else
  bad "FR/EN rule ID mismatch"; diff <(echo "$fr_ids") <(echo "$en_ids"); fi

# 5. Mirrors identical to source (Vibe and Claude plugin)
for MIR in "$ROOT/.vibe/skills/green-sql" "$ROOT/plugins/green-sql/skills/green-sql"; do
  if diff -r "$PKG" "$MIR" >/dev/null 2>&1; then
    ok "mirror identical: ${MIR#$ROOT/}"
  else
    bad "mirror differs: ${MIR#$ROOT/} (run: bash scripts/sync-mirrors.sh)"
  fi
done

# 6. No invented-gain slogans left in rule files
if grep -rniE 'toujours chiffrer|un octet non lu|10× à 1000×|128 règles|41 points' "$PKG" --include='*.md'; then
  bad "marketing counters/slogans still present"
else
  ok "no invented counters/slogans in package"
fi

# 7. Isolated install test in a temp HOME
TMP="$(mktemp -d)"
mkdir -p "$TMP/.vibe/skills" "$TMP/.agents/skills" "$TMP/.claude/skills"
cp -r "$PKG" "$TMP/.vibe/skills/green-sql"
cp -r "$PKG" "$TMP/.agents/skills/green-sql"
cp -r "$PKG" "$TMP/.claude/skills/green-sql"
for d in "$TMP/.vibe/skills/green-sql" "$TMP/.agents/skills/green-sql" "$TMP/.claude/skills/green-sql"; do
  [ -f "$d/SKILL.md" ] && [ -f "$d/LICENSE" ] && ok "autonomous install: $d" || bad "incomplete install: $d"
done
# 8. Claude app/API zip: one top folder green-sql/ with SKILL.md at its root
bash "$ROOT/scripts/package-skill.sh" "$TMP/green-sql.zip" >/dev/null
if unzip -Z1 "$TMP/green-sql.zip" | grep -qx 'green-sql/SKILL.md' \
  && ! unzip -Z1 "$TMP/green-sql.zip" | grep -qvE '^green-sql/' \
  && ! unzip -Z1 "$TMP/green-sql.zip" | grep -q '\.DS_Store'; then
  ok "Claude zip: green-sql/SKILL.md at the root of the archive"
else
  bad "Claude zip layout invalid"
fi
rm -rf "$TMP"

# 9. Guide: every page translated, no broken link, rule counts up to date
if python3 "$ROOT/scripts/publish-wiki.py" >/dev/null; then ok "guide pages (site/guide)"; else bad "guide pages (site/guide)"; fi

echo
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASSED"; else echo "SOME CHECKS FAILED"; exit 1; fi
