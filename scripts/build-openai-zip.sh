#!/usr/bin/env bash
# Build the ZIP for the ChatGPT and Codex plugin directory upload.
# Usage: scripts/build-openai-zip.sh [output.zip]
# The upload needs the OAuth endpoints written on the server entry in mcp.json.
# They are added only to the copy in the ZIP, so the repo's mcp.json stays
# valid against the Agent Plugins 1.0.0 schema for every other client.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-$root/dist/cap-openai.zip}
case "$out" in /*) ;; *) out=$PWD/$out ;; esac

stage=$(mktemp -d)
trap 'rm -r "$stage"' EXIT

mkdir -p "$stage/cap"
cp -R "$root/plugin.json" "$root/README.md" "$root/LICENSE" "$root/skills" "$root/assets" "$stage/cap/"

python3 - "$root/mcp.json" "$stage/cap/mcp.json" <<'EOF'
import json, sys
src, dest = sys.argv[1], sys.argv[2]
data = json.load(open(src))
data["mcpServers"]["cap"]["extensions"] = {
    "com.openai": {
        "auth": {
            "type": "oauth",
            "authorizationUrl": "https://cap.so/mcp/authorize",
            "tokenUrl": "https://cap.so/api/mcp/oauth/token",
            "registrationUrl": "https://cap.so/api/mcp/oauth/register",
            "client": {"mode": "dcr"},
        }
    }
}
json.dump(data, open(dest, "w"), indent=2)
open(dest, "a").write("\n")
EOF

mkdir -p "$(dirname "$out")"
rm -f "$out"
(cd "$stage/cap" && COPYFILE_DISABLE=1 zip -qrX "$out" . -x '.*' -x '*/.DS_Store')
echo "Wrote $out"
unzip -l "$out"
