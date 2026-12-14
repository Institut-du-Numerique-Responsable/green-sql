#!/usr/bin/env bash
# package-skill.sh — build dist/green-sql.zip for upload to the Claude app
# (claude.ai, Claude Desktop: Settings > Capabilities > Skills) or to the
# Claude API (/v1/skills). The zip holds one top folder, green-sql/, with
# SKILL.md at its root. Run from anywhere:
#   bash scripts/package-skill.sh
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/dist/green-sql.zip}"
mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
cd "$ROOT/skills"
zip -qr -X "$OUT" green-sql -x '*.DS_Store' -x '*/Thumbs.db'
echo "$OUT"
