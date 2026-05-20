#!/usr/bin/env bash
# unregister.sh — remove a user skill from the active Claude plugin
# Usage: unregister.sh <skill-name>

set -euo pipefail

ORG_ID="c95ddcd9-f237-4823-9095-dcce887d6509"
USER_ID="f5ad5a2a-e9d4-419e-aa8e-d60d550d6fa3"
PLUGIN_DIR="$HOME/Library/Application Support/Claude/local-agent-mode-sessions/skills-plugin/$ORG_ID/$USER_ID"
MANIFEST="$PLUGIN_DIR/manifest.json"

[[ $# -eq 0 ]] && { echo "Usage: unregister.sh <skill-name>"; exit 1; }
skill_name="$1"

rm -rf "$PLUGIN_DIR/skills/$skill_name"

python3 - "$MANIFEST" "$skill_name" <<'PYEOF'
import json, sys, time
manifest_path, skill_name = sys.argv[1], sys.argv[2]
with open(manifest_path) as f:
    manifest = json.load(f)
before = len(manifest["skills"])
manifest["skills"] = [s for s in manifest["skills"] if s["skillId"] != skill_name]
manifest["lastUpdated"] = int(time.time() * 1000)
with open(manifest_path, "w") as f:
    json.dump(manifest, f, indent=4)
removed = before - len(manifest["skills"])
print(f"Removed {removed} entry for '{skill_name}'")
PYEOF
