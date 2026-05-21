#!/usr/bin/env bash
# register.sh — sync a skill from the skills repo into the active Claude plugin
# Usage: register.sh <skill-name>
#        register.sh --all   (registers/updates every skill in the repo)

set -euo pipefail

SKILLS_REPO="$(cd "$(dirname "$0")/.." && pwd)"

# ── Auto-detect plugin directory ────────────────────────────────
# The skills plugin lives under:
#   ~/Library/Application Support/Claude/local-agent-mode-sessions/skills-plugin/<org-id>/<user-id>/
# We find it by looking for the manifest.json
PLUGIN_BASE="$HOME/Library/Application Support/Claude/local-agent-mode-sessions/skills-plugin"

if [ ! -d "$PLUGIN_BASE" ]; then
  echo "ERROR: Claude skills plugin directory not found at:"
  echo "  $PLUGIN_BASE"
  echo ""
  echo "Make sure Claude Code (or Claude Desktop with the skills plugin) is installed."
  exit 1
fi

MANIFEST=$(find "$PLUGIN_BASE" -name "manifest.json" -maxdepth 3 2>/dev/null | head -1)

if [ -z "$MANIFEST" ]; then
  echo "ERROR: No manifest.json found under the skills plugin directory."
  echo "  $PLUGIN_BASE"
  echo ""
  echo "Open Claude Code at least once to initialize the skills plugin."
  exit 1
fi

PLUGIN_DIR=$(dirname "$MANIFEST")
echo "Using plugin directory: $PLUGIN_DIR"

# ── Helper scripts ──────────────────────────────────────────────

EXTRACT_DESC_PY='
import sys, re
with open(sys.argv[1]) as f:
    content = f.read()
m = re.search(r"^description:\s*[\"'"'"']?(.*?)[\"'"'"']?\s*$", content, re.MULTILINE)
print(m.group(1).strip("\"'"'"'") if m else "")
'

UPDATE_MANIFEST_PY='
import json, sys, time
manifest_path, skill_name, description = sys.argv[1], sys.argv[2], sys.argv[3]
with open(manifest_path) as f:
    manifest = json.load(f)
manifest["skills"] = [s for s in manifest["skills"] if s["skillId"] != skill_name]
manifest["skills"].append({
    "skillId": skill_name,
    "name": skill_name,
    "description": description,
    "creatorType": "user",
    "updatedAt": None,
    "enabled": True,
})
manifest["lastUpdated"] = int(time.time() * 1000)
with open(manifest_path, "w") as f:
    json.dump(manifest, f, indent=4)
print(f"Registered: {skill_name}")
'

# ── Register a single skill ────────────────────────────────────

register_skill() {
  local skill_name="$1"
  local skill_src="$SKILLS_REPO/$skill_name"
  local skill_dst="$PLUGIN_DIR/skills/$skill_name"

  if [[ ! -d "$skill_src" ]]; then
    echo "ERROR: skill directory not found: $skill_src" >&2
    exit 1
  fi
  if [[ ! -f "$skill_src/SKILL.md" ]]; then
    echo "ERROR: $skill_src/SKILL.md is missing" >&2
    exit 1
  fi

  local description
  description=$(python3 -c "$EXTRACT_DESC_PY" "$skill_src/SKILL.md")

  rm -rf "$skill_dst"
  cp -r "$skill_src" "$skill_dst"

  python3 -c "$UPDATE_MANIFEST_PY" "$MANIFEST" "$skill_name" "$description"
}

# ── Main ────────────────────────────────────────────────────────

if [[ "${1:-}" == "--all" ]]; then
  for dir in "$SKILLS_REPO"/*/; do
    skill="$(basename "$dir")"
    [[ "$skill" == "scripts" ]] && continue
    [[ -f "$dir/SKILL.md" ]] && register_skill "$skill"
  done
else
  [[ $# -eq 0 ]] && { echo "Usage: register.sh <skill-name> | --all"; exit 1; }
  register_skill "$1"
fi
