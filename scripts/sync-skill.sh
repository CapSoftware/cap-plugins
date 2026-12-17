#!/usr/bin/env bash
# Copy the cap skill from a Cap monorepo checkout into this plugin.
# Usage: scripts/sync-skill.sh <path-to-Cap-checkout> [git-ref]
# The ref defaults to origin/main. The checkout itself is never modified.
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <path-to-Cap-checkout> [git-ref]" >&2
  exit 2
fi

cap_repo=$1
ref=${2:-origin/main}
root=$(cd "$(dirname "$0")/.." && pwd)
src=apps/cli/skill/cap/SKILL.md
dest=$root/skills/cap/SKILL.md

git -C "$cap_repo" cat-file -e "$ref:$src"
tmp=$(mktemp)
git -C "$cap_repo" show "$ref:$src" > "$tmp"
mkdir -p "$(dirname "$dest")"
mv "$tmp" "$dest"
chmod 644 "$dest"
mkdir -p "$root/claude/skills/cap"
cp "$dest" "$root/claude/skills/cap/SKILL.md"

commit=$(git -C "$cap_repo" rev-parse --short "$ref")
echo "Copied $src from $ref ($commit) to skills/cap/SKILL.md"
git -C "$root" diff --stat -- skills/cap/SKILL.md claude/skills/cap/SKILL.md || true
