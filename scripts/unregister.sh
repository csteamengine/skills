#!/usr/bin/env bash
# unregister.sh — remove a user skill from the active Claude plugin
# Usage: unregister.sh <skill-name>

set -euo pipefail

# ── Auto-detect plugin directory ────────────────────────────────
PLUGIN_BASE="$HOME/Library/Application Support/Claude/local-agent-mode-sessions/skills-plugin"

if [ ! -d "$PLUGIN_BASE" ]; then
  echo "ERROR: Claude skills plugin directory not found at:"
  echo "  $PLUGIN_BASE"
  exit 1
fi

MANIFEST=$(find "$PLUGIN_BASE" -name "manifest.json" -maxdepth 3 2>/dev/null | head -1)

if [ -z "$MANIFEST" ]; then
  echo "ERROR: No manifest.json found under the skills plugin directory."
  exit 1
fi

PLUGIN_DIR=$(dirname "$MANIFEST")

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
