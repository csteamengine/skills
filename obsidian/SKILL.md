---
name: obsidian
description: "Read from and write to Charlie's Obsidian vaults (ModernHobbyist and Personal). Use when the user asks about notes, projects, video prep, scripts, talking points, shots lists, YouTube descriptions, or wants to look something up from past projects. Also trigger when working on any ModernHobbyist project and context from the vault would be useful — don't wait to be asked. Default to the ModernHobbyist vault unless the user mentions personal stuff."
---

# Obsidian Vault Skill

Charlie has two Obsidian vaults:

| Vault | Path | Default? |
|---|---|---|
| ModernHobbyist | `/Users/charliesteenhagen/workspace/ModernHobbyist` | **Yes** |
| Personal | `/Users/charliesteenhagen/workspace/Personal` | No |

Always use ModernHobbyist unless the topic is clearly personal/non-channel.

## ModernHobbyist Vault Structure

```
ModernHobbyist/
├── Notes/           ← Quick notes, learnings, one-off references
├── Planning/        ← One folder per project (see below)
│   └── <Project>/
│       ├── Planning.md       ← Design decisions, open questions
│       ├── Build.md          ← Build notes, specs, part choices
│       ├── Script.md         ← YouTube video script
│       ├── Shots to Capture.md ← B-roll and shot list
│       ├── YouTube Description.md ← Video description + links
│       ├── Release Checklist.md   ← Platform release tasks
│       ├── Notes.md          ← Misc notes for the project
│       └── BOM.md            ← Bill of materials (if relevant)
├── Projects/        ← High-level project index files (0000, 0001, etc.)
├── Topics/          ← Deep-dive learning notes (KiCad, CNC, etc.)
└── Resources/       ← Useful links and references
```

## Reading context

When starting work on a ModernHobbyist project, proactively check the vault:

```bash
ls "/Users/charliesteenhagen/workspace/ModernHobbyist/Planning/"
```

Then read the most relevant files for that project (Planning.md, Build.md, Notes.md). Surface key decisions, open questions (#question tags), and TODOs (#Todo tags) so you have the full context before responding.

To search across the vault for a topic:
```bash
grep -r "search term" "/Users/charliesteenhagen/workspace/ModernHobbyist/" --include="*.md" -l
```

## Writing to the vault

Match the existing style: casual but technical, bullet points, Obsidian `[[wikilinks]]`, `#question` and `#Todo` tags for open items.

**Never overwrite a file** — always read it first, then append or edit specific sections. Preserve existing content.

When adding a new note, pick the right location:
- Factual learning → `Notes/`
- Deep topic reference → `Topics/<Topic>/`
- Project-specific → `Planning/<Project>/` (usually Notes.md or Planning.md)
- Resource or link → `Resources/Useful Links.md`

## YouTube video prep

### Script (Script.md)
The ModernHobbyist voice is: conversational, self-aware, enthusiastic but not hype-y. Charlie speaks directly to viewers, references past projects casually, uses first person. Look at `Planning/Keyboard Midi Lights/Script.md` as the style reference.

Structure scripts as flowing prose (not headers + bullets) — the way it would actually be spoken. Include `<intro>` or `<outro>` markers at section breaks. Keep sentences punchy.

### Shots list (Shots to Capture.md)
Bullet list of specific visual moments to capture. Be concrete: "Overhead of soldering diodes", not "footage of PCB work". Group by phase if the shoot is complex.

### YouTube Description (YouTube Description.md)
Include: short project summary, key links (project page, GitHub, PCBWay, Printables, Patreon), learning resources, support links. Follow the format in `Planning/Mist/YouTube Description.md`.

### Release Checklist
The standard checklist is at `Planning/Release Checklist.md`. For a new project, copy it into `Planning/<Project>/Release Checklist.md` and customize as needed.

## Personal vault

Path: `/Users/charliesteenhagen/workspace/Personal/`

Structure is more freeform — home planning, career, finances, etc. Only use when the user's question is clearly personal rather than channel-related.

## Common operations

**Find which project a topic belongs to:**
```bash
grep -r "topic keyword" "/Users/charliesteenhagen/workspace/ModernHobbyist/Planning/" --include="*.md" -l
```

**List all projects:**
```bash
ls "/Users/charliesteenhagen/workspace/ModernHobbyist/Planning/"
```

**Read a whole project's notes quickly:**
```bash
find "/Users/charliesteenhagen/workspace/ModernHobbyist/Planning/<Project>" -name "*.md" | sort | xargs -I{} sh -c 'echo "=== {} ===" && cat "{}"'
```
