# Charlie's Personal Claude Skills

Personal skills for Claude Code. Each subdirectory is one skill — a `SKILL.md` plus optional bundled resources.

## Structure

```
skills/
├── README.md          ← this file
├── SKILLS_MANIFEST.md ← tracks which skills are registered and their IDs
└── <skill-name>/
    ├── SKILL.md       ← required: frontmatter (name, description) + instructions
    ├── scripts/       ← optional: executable helpers
    ├── references/    ← optional: reference docs loaded on demand
    └── assets/        ← optional: templates, icons, etc.
```

## Adding a skill

1. Create a new directory under `~/.claude/skills/<skill-name>/`
2. Write `SKILL.md` with the required frontmatter:
   ```markdown
   ---
   name: skill-name
   description: "One-line description of when to trigger this skill."
   ---

   # Skill Title
   ...instructions...
   ```
3. Register it (see below)

## Registering skills

Skills are registered in the Claude Code skills manifest at:

```
~/Library/Application Support/Claude/local-agent-mode-sessions/skills-plugin/
  <org-id>/<user-id>/manifest.json
```

Run the registration helper script:

```sh
~/.claude/skills/scripts/register.sh <skill-name>
```

Or register manually by adding an entry to `manifest.json`:

```json
{
  "skillId": "skill-name",
  "name": "skill-name",
  "description": "...",
  "creatorType": "user",
  "enabled": true
}
```

Then copy the skill directory to the skills plugin path.
