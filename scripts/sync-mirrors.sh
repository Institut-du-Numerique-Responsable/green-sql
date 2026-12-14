#!/usr/bin/env bash
# sync-mirrors.sh — copy the source skill skills/green-sql into its generated
# mirrors: .vibe/skills/green-sql (Mistral Vibe) and
# plugins/green-sql/skills/green-sql (Claude plugin submitted to the directory).
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/skills/green-sql"
for DST in "$ROOT/.vibe/skills/green-sql" "$ROOT/plugins/green-sql/skills/green-sql"; do
  rm -rf "$DST"
  mkdir -p "$(dirname "$DST")"
  cp -R "$SRC" "$DST"
  find "$DST" -name .DS_Store -delete
done
echo "mirrors synced"
