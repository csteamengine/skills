#!/usr/bin/env bash
# register.sh — sync a skill from ~/.claude/skills into the active Claude plugin
# Usage: register.sh <skill-name>
#        register.sh --all   (registers/updates every skill in the repo)

set -euo pipefail

SKILLS_REPO="$HOME/.claude/skills"
ORG_ID="c95ddcd9-f237-4823-9095-dcce887d6509"
USER_ID="f5ad5a2a-e9d4-419e-aa8e-d60d550d6fa3"
PLUGIN_DIR="$HOME/Library/Application Support/Claude/local-agent-mode-sessions/skills-plugin/$ORG_ID/$USER_ID"
MANIFEST="$PLUGIN_DIR/manifest.json"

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

  # Extract description from SKILL.md frontmatter
  local description
  description=$(python3 - <<'PYEOF'
import sys, re
with open(sys.argv[1]) as f:
    content = f.read()
m = re.search(r'^---\s*\n.*?^description:\s*["\']?(.*?)["\']?\s*$.*?^---', content, re.MULTILINE | re.DOTALL)
print(m.group(1).strip('"\'') if m else "")
PYEOF
"$skill_src/SKILL.md")

  # Copy skill files into plugin
  rm -rf "$skill_dst"
  cp -r "$skill_src" "$skill_dst"

  # Update manifest using Python
  python3 - "$MANIFEST" "$skill_name" "$description" <<'PYEOF'
import json, sys, time

manifest_path, skill_name, description = sys.argv[1], sys.argv[2], sys.argv[3]

with open(manifest_path) as f:
    manifest = json.load(f)

# Remove existing entry for this skill if present
manifest["skills"] = [s for s in manifest["skills"] if s["skillId"] != skill_name]

# Add updated entry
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

print(f"Registered skill: {skill_name}")
PYEOF
}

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
