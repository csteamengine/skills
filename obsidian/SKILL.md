---
name: obsidian
description: "Read from and write to the user's Obsidian vaults. Use when the user asks about notes, projects, video prep, scripts, talking points, shots lists, YouTube descriptions, or wants to look something up from past projects. Also trigger when working on a project and context from the vault would be useful — don't wait to be asked. Default to the primary vault unless the user mentions secondary/personal topics."
---

# Obsidian Vault Skill

Read and write to the user's Obsidian vaults using Claude Code. Supports a primary vault (default) and an optional secondary vault.

## Setup

Set these environment variables (e.g., in `~/.claude/.env` or your shell profile):

| Variable | Required | Description |
|---|---|---|
| `OBSIDIAN_PRIMARY_VAULT` | **Yes** | Absolute path to the primary Obsidian vault |
| `OBSIDIAN_SECONDARY_VAULT` | No | Absolute path to a secondary vault |
| `OBSIDIAN_PRIMARY_LABEL` | No | Display name for the primary vault (default: directory name) |
| `OBSIDIAN_SECONDARY_LABEL` | No | Display name for the secondary vault (default: directory name) |

## Preflight check

Before doing anything, verify the vault paths are configured and exist:

```bash
if [ -z "$OBSIDIAN_PRIMARY_VAULT" ]; then
  echo "ERROR: OBSIDIAN_PRIMARY_VAULT is not set. See the obsidian skill README for setup instructions."
  exit 1
fi
if [ ! -d "$OBSIDIAN_PRIMARY_VAULT" ]; then
  echo "ERROR: Primary vault not found at $OBSIDIAN_PRIMARY_VAULT"
  exit 1
fi
```

If either check fails, tell the user to set the env var and point them to the setup section above.

## Vault resolution

- Always use the primary vault (`$OBSIDIAN_PRIMARY_VAULT`) by default
- Only switch to the secondary vault (`$OBSIDIAN_SECONDARY_VAULT`) when the user explicitly asks or the topic clearly belongs there
- Refer to vaults by their label env vars when talking to the user (fall back to the directory basename)

## Expected vault structure

This skill works best with vaults organized like this, but adapt to whatever structure the vault actually uses — run `ls` on the vault root and key subdirectories first:

```
vault/
├── Notes/           ← Quick notes, learnings, one-off references
├── Planning/        ← One folder per project
│   └── <Project>/
│       ├── Planning.md       ← Design decisions, open questions
│       ├── Build.md          ← Build notes, specs, part choices
│       ├── Script.md         ← Video/content script
│       ├── Notes.md          ← Misc notes for the project
│       └── ...
├── Projects/        ← High-level project index files
├── Topics/          ← Deep-dive learning notes by subject
└── Resources/       ← Useful links and references
```

## Reading context

When starting work on a project, proactively check the vault:

```bash
ls "$OBSIDIAN_PRIMARY_VAULT"
```

Then explore relevant subdirectories and read the most relevant files (Planning.md, Build.md, Notes.md). Surface key decisions, open questions (`#question` tags), and TODOs (`#Todo` tags) so you have the full context before responding.

To search across the vault for a topic:
```bash
grep -r "search term" "$OBSIDIAN_PRIMARY_VAULT" --include="*.md" -l
```

## Writing to the vault

Match the existing style of the vault — read a few files first to pick up the tone, formatting conventions, and tagging style (e.g., `[[wikilinks]]`, `#question`, `#Todo`).

**Never overwrite a file** — always read it first, then append or edit specific sections. Preserve existing content.

When adding a new note, pick the right location based on the vault's actual structure:
- Factual learning → `Notes/` (or equivalent)
- Deep topic reference → `Topics/<Topic>/` (or equivalent)
- Project-specific → `Planning/<Project>/` (or equivalent)
- Resource or link → `Resources/` (or equivalent)

## Content creation support

### Scripts (Script.md)
If the vault has video/content scripts, study the existing style before writing. Look for tone (formal vs. conversational), structure (prose vs. bullets), and markers (e.g., `<intro>`, `<outro>`). Match what's already there.

Structure scripts as flowing prose — the way it would actually be spoken. Keep sentences punchy.

### Shots list (Shots to Capture.md)
Bullet list of specific visual moments to capture. Be concrete: "Overhead of soldering diodes", not "footage of PCB work". Group by phase if the shoot is complex.

### Descriptions / Release Checklists
Look for existing templates or checklists in the vault and reuse them for new projects rather than inventing from scratch.

## Obsidian links after updates

After every vault write, tell the user which file was updated and that they can say **"open it"** to open it in Obsidian. Example:

> Updated `Planning/MaxMake HiMill D1S/Planning.md` — say "open it" to open in Obsidian.

When the user says "open it" (or "open that", "open the file", etc.), run:

```bash
open "obsidian://open?vault=<VaultLabel>&file=<URL-encoded-relative-path>"
```

- `VaultLabel` is the vault directory basename (e.g. `ModernHobbyist`)
- `<URL-encoded-relative-path>` is the file path relative to the vault root, with spaces as `%20` and slashes as `%2F`
- If multiple files were updated and the user says "open it", open the most recently / most importantly changed one
- Remember the last file written across the conversation so "open it" always works

## Common operations

**Search the vault:**
```bash
grep -r "keyword" "$OBSIDIAN_PRIMARY_VAULT" --include="*.md" -l
```

**List projects (if Planning/ exists):**
```bash
ls "$OBSIDIAN_PRIMARY_VAULT/Planning/" 2>/dev/null || ls "$OBSIDIAN_PRIMARY_VAULT"
```

**Read a whole project's notes quickly:**
```bash
find "$OBSIDIAN_PRIMARY_VAULT/Planning/<Project>" -name "*.md" | sort | xargs -I{} sh -c 'echo "=== {} ===" && cat "{}"'
```

**Switch to secondary vault:**
```bash
ls "$OBSIDIAN_SECONDARY_VAULT"
```
