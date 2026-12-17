#!/usr/bin/env bash
# Run every plugin validator that is available on this machine.
# Usage: scripts/validate.sh
# Set USE_NPX=1 to run the Gemini CLI validator through npx when gemini is not installed.
# Set CAP_REPO=<path> to also check the skill matches the Cap repo (ref CAP_REF, default origin/main).
set -uo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

results=()
failed=0

record() {
  results+=("$1|$2")
  if [ "$2" = "FAIL" ]; then failed=1; fi
}

run() {
  local label=$1
  shift
  echo "==> $label"
  if "$@"; then record "$label" PASS; else record "$label" FAIL; fi
  echo
}

skip() {
  echo "==> $1"
  echo "skipped: $2"
  echo
  record "$1" "SKIP ($2)"
}

repo_checks() {
  local ok=0
  local links
  links=$(find . -path ./.git -prune -o -type l -print)
  if [ -n "$links" ]; then echo "symlinks are not allowed: $links"; ok=1; fi
  local junk
  junk=$(find . -path ./.git -prune -o \( -name .DS_Store -o -name '._*' \) -print)
  if [ -n "$junk" ]; then echo "remove these files: $junk"; ok=1; fi
  if [ -e bin ]; then echo "a top-level bin/ makes claude.ai refuse the plugin"; ok=1; fi
  if [ -f .gitmodules ]; then echo "submodules are not allowed"; ok=1; fi
  local big
  big=$(find . -path ./.git -prune -o -type f -size +256k \
    ! -name '*.png' ! -name '*.svg' ! -name '*.jpg' ! -name '*.jpeg' ! -name '*.webp' -print)
  if [ -n "$big" ]; then echo "non-image files over 256 KiB: $big"; ok=1; fi
  [ -f LICENSE ] || { echo "LICENSE is missing"; ok=1; }
  local words
  words=$(wc -w < README.md | tr -d ' ')
  if [ "$words" -lt 40 ]; then echo "README.md has $words words, needs at least 40"; ok=1; fi
  local f
  while IFS= read -r f; do
    python3 -m json.tool "$f" > /dev/null || { echo "invalid JSON: $f"; ok=1; }
  done < <(find . -path ./.git -prune -o -name '*.json' -type f -print)
  local name
  for f in skills/*/SKILL.md; do
    name=$(sed -n 's/^name: *//p' "$f" | head -1)
    if [ "$name" != "$(basename "$(dirname "$f")")" ]; then
      echo "$f: frontmatter name '$name' does not match its folder"; ok=1
    fi
  done
  python3 - <<'EOF' || ok=1
import json, sys
names = {}
for path in ["plugin.json", ".claude-plugin/plugin.json", ".cursor-plugin/plugin.json",
             ".antigravity-plugin/plugin.json", "gemini-extension.json"]:
    data = json.load(open(path))
    names[path] = (data.get("name"), data.get("version"))
if len(set(names.values())) != 1:
    print("name and version differ between manifests:", names)
    sys.exit(1)
desc = json.load(open(".antigravity-plugin/plugin.json"))["description"]
if not 120 <= len(desc) <= 160:
    print(f"Antigravity wants a 120 to 160 character description, got {len(desc)}")
    sys.exit(1)
if len(json.load(open("server.json"))["description"]) > 100:
    print("server.json description is over 100 characters")
    sys.exit(1)
EOF
  [ $ok -eq 0 ] && echo "ok"
  return $ok
}

schema_check() {
  uvx --quiet check-jsonschema --schemafile "$1" "$2"
}

run "Repo rules (symlinks, sizes, README, LICENSE, JSON, names)" repo_checks

if command -v uvx > /dev/null; then
  run "Agent Plugins 1.0.0 schema: plugin.json" \
    schema_check https://agent-plugins.org/schemas/1.0.0/plugin.schema.json plugin.json
  run "Agent Plugins 1.0.0 schema: mcp.json" \
    schema_check https://agent-plugins.org/schemas/1.0.0/mcp.schema.json mcp.json
  run "MCP Registry schema: server.json" \
    schema_check "$(jq -r '."$schema"' server.json)" server.json
  run "Antigravity schema: .antigravity-plugin/plugin.json" \
    schema_check https://antigravity.google/schemas/v1/plugin.json .antigravity-plugin/plugin.json
else
  skip "JSON schemas" "uvx not installed"
fi

if command -v claude > /dev/null; then
  run "claude plugin validate --strict (plugin)" claude plugin validate --strict .claude-plugin/plugin.json
  run "claude plugin validate --strict --profile directory" \
    claude plugin validate --strict --profile directory .claude-plugin/plugin.json
  run "claude plugin validate --strict --profile directory (claude/)" \
    claude plugin validate --strict --profile directory claude/.claude-plugin/plugin.json
  run "claude/ skill is derived from the root skill" sh -c 'python3 scripts/claude-skill.py >/dev/null && git diff --exit-code -- claude/skills/cap/SKILL.md'
  run "claude plugin validate --strict (marketplace)" claude plugin validate --strict .claude-plugin/marketplace.json
else
  skip "claude plugin validate" "claude not installed"
fi

if command -v grok > /dev/null; then
  run "grok plugin validate" grok plugin validate .
else
  skip "grok plugin validate" "grok not installed"
fi

if command -v agy > /dev/null; then
  run "agy plugin validate" agy plugin validate .
  # Strict, minus the warnings Antigravity's docs list as expected in a multi-tool repo:
  # files meant for other agents (.mcp.json, mcp.json, GEMINI.md) and the root plugin.json
  # that .antigravity-plugin/plugin.json shadows.
  agy_strict_filtered() {
    agy plugin validate --json . | jq -e '
      .manifest as $manifest |
      [.findings[] | select(
        .severity == "error" or (
          .severity == "warning" and
          (.file != ".mcp.json" and .file != "mcp.json" and .file != "AGENTS.md" and .file != "GEMINI.md") and
          (.file != "plugin.json" or $manifest == "plugin.json")
        )
      )] | length == 0'
  }
  run "agy plugin validate --strict (multi-tool filter)" agy_strict_filtered
else
  skip "agy plugin validate" "agy not installed"
fi

if command -v gemini > /dev/null; then
  run "gemini extensions validate" gemini extensions validate "$root"
elif [ "${USE_NPX:-0}" = "1" ]; then
  run "gemini extensions validate (npx)" npx -y @google/gemini-cli@latest extensions validate "$root"
else
  skip "gemini extensions validate" "gemini not installed, set USE_NPX=1"
fi

if command -v mcp-publisher > /dev/null; then
  run "mcp-publisher validate" mcp-publisher validate server.json
else
  skip "mcp-publisher validate" "mcp-publisher not installed"
fi

if [ -n "${CAP_REPO:-}" ]; then
  skill_in_sync() {
    diff <(git -C "$CAP_REPO" show "${CAP_REF:-origin/main}:apps/cli/skill/cap/SKILL.md") skills/cap/SKILL.md > /dev/null \
      && echo "skills/cap/SKILL.md matches ${CAP_REF:-origin/main}"
  }
  run "skill matches the Cap repo" skill_in_sync
fi

echo "Summary"
for r in "${results[@]}"; do
  printf '  %-58s %s\n' "${r%%|*}" "${r#*|}"
done
exit $failed
