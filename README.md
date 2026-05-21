# Claude Code Skills

A collection of reusable [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skills. Clone the repo into `~/.claude/skills/`, configure a few env vars, and the skills are available globally across all your Claude Code sessions — no registration needed.

## Quick Start

```bash
# 1. Clone into your Claude config directory
git clone git@github.com:csteamengine/skills.git ~/.claude/skills

# 2. Set any required environment variables (see skill docs below)
#    Add to ~/.claude/.env, ~/.zshrc, or wherever you manage env vars

# 3. Restart Claude Code — skills auto-load from ~/.claude/skills/
```

Claude Code automatically discovers skills in `~/.claude/skills/` (global, follows you across all repos) and `.claude/skills/` (project-specific). Each subdirectory with a `SKILL.md` is loaded as a skill. No registration or manifest editing required.

## Skills

### `/git-summary`

Generate a concise, human-readable summary of recent git activity on the current branch.

**No configuration needed** — works in any git repo.

| Trigger | Example |
|---|---|
| "what have I done?" | Summarizes commits, changed files, uncommitted work |
| "summarize my changes" | Groups related files into logical bullets |
| "what's on this branch?" | Shows commits ahead of main |

---

### `/diff`

Open a visual side-by-side diff comparing your working tree against the upstream tracking branch.

**Auto-detects** your diff viewer, or set one explicitly:

| Variable | Required | Description |
|---|---|---|
| `DIFF_VIEWER_CMD` | No | Override the diff viewer command (auto-detects if unset) |

Auto-detection checks (in order):
1. `webstorm`, `wstorm`, `idea`, `code` on your `PATH`
2. JetBrains apps in `/Applications/` (macOS)
3. JetBrains Toolbox scripts directory (macOS)

```bash
# Examples
export DIFF_VIEWER_CMD='webstorm diff'        # JetBrains WebStorm
export DIFF_VIEWER_CMD='idea diff'            # IntelliJ IDEA
export DIFF_VIEWER_CMD='code --diff'          # VS Code
export DIFF_VIEWER_CMD='/path/to/custom-tool' # Anything that accepts: <cmd> <left-dir> <right-dir>
```

**Requires:** Git, a supported diff viewer

---

### `/obsidian`

Read from and write to [Obsidian](https://obsidian.md) vaults. Supports a primary vault (used by default) and an optional secondary vault. Useful for pulling project context into Claude sessions and writing notes, scripts, or planning docs back to your vault.

| Variable | Required | Description |
|---|---|---|
| `OBSIDIAN_PRIMARY_VAULT` | **Yes** | Absolute path to your primary Obsidian vault |
| `OBSIDIAN_SECONDARY_VAULT` | No | Absolute path to a secondary vault |
| `OBSIDIAN_PRIMARY_LABEL` | No | Display name for the primary vault (default: directory name) |
| `OBSIDIAN_SECONDARY_LABEL` | No | Display name for the secondary vault (default: directory name) |

```bash
# Example
export OBSIDIAN_PRIMARY_VAULT="$HOME/Documents/MyVault"
export OBSIDIAN_SECONDARY_VAULT="$HOME/Documents/WorkVault"
export OBSIDIAN_PRIMARY_LABEL="Personal"
export OBSIDIAN_SECONDARY_LABEL="Work"
```

The skill adapts to your vault's structure — it scans the directory layout on first use rather than assuming a fixed structure. It works especially well with vaults that have organized subdirectories (e.g., `Notes/`, `Projects/`, `Planning/`).

**Features:**
- Proactively reads vault context when relevant to your current work
- Writes notes in your vault's existing style (detects formatting, tags, wikilinks)
- Helps with content creation: scripts, shot lists, descriptions, checklists

**Requires:** An Obsidian vault (just a folder of markdown files — Obsidian itself isn't needed)

---

### `/youtube-script`

Write YouTube video scripts that match your established voice, tone, and pacing. Builds a persistent voice profile by analyzing your past scripts (weighted by video performance), then uses it as a constraint set when writing new scripts.

**Uses the same vault config as `/obsidian`** — no additional env vars needed. The voice profile is stored at `$OBSIDIAN_PRIMARY_VAULT/.claude/voice-profile.md`.

| Feature | Description |
|---|---|
| Voice profiling | Analyzes past scripts, extracts measurable tone/pacing rules, weights by performance |
| Collaborative editing | Resumes in-progress scripts, preserves your words, shows diffs before saving |
| Hook taxonomy | 7 hook types for DIY/maker content with format-specific recommendations |
| Non-tutorial framing | Frames builds as narrative decisions, not step-by-step instructions |

**Workflow:**
1. Build a voice profile from existing scripts (one-time, updates as you publish)
2. Plan a video — reads project notes from the vault, produces a brief for approval
3. Write or continue a script using the profile as hard constraints
4. Save back to the vault with status tracking in frontmatter

**Requires:** `/obsidian` skill configured (`$OBSIDIAN_PRIMARY_VAULT` set), existing scripts in the vault for voice analysis

---

## Creating Your Own Skills

Each skill is a directory with a `SKILL.md` file and optional bundled resources:

```
my-skill/
├── SKILL.md          ← Required: YAML frontmatter + markdown instructions
├── scripts/          ← Optional: executable helpers
├── references/       ← Optional: reference docs loaded on demand
└── assets/           ← Optional: templates, icons, etc.
```

The `SKILL.md` frontmatter needs at minimum:

```yaml
---
name: my-skill
description: "When to trigger this skill. Be descriptive — this is what Claude uses to decide whether to invoke it."
---
```

The body contains the instructions Claude follows when the skill is triggered.

### Updating skills

After pulling new changes, just restart Claude Code:

```bash
git -C ~/.claude/skills pull
# Restart Claude Code or open a new session
```

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- macOS or Linux

## Environment Variables

All configurable values are set via environment variables. Add them to `~/.claude/.env` (Claude Code picks this up automatically) or your shell profile (`~/.zshrc`, `~/.bashrc`, etc.).

| Variable | Used by | Required | Description |
|---|---|---|---|
| `DIFF_VIEWER_CMD` | `/diff` | No | Override diff viewer command |
| `OBSIDIAN_PRIMARY_VAULT` | `/obsidian`, `/youtube-script` | Yes* | Path to primary Obsidian vault |
| `OBSIDIAN_SECONDARY_VAULT` | `/obsidian` | No | Path to secondary vault |
| `OBSIDIAN_PRIMARY_LABEL` | `/obsidian` | No | Display name for primary vault |
| `OBSIDIAN_SECONDARY_LABEL` | `/obsidian` | No | Display name for secondary vault |

*Required if you use the obsidian or youtube-script skills.
