---
name: youtube-script
description: >
  Write YouTube video scripts or outlines that match the creator's established voice, tone, and
  pacing. Activate when the user asks to write, plan, draft, or outline a YouTube video script,
  analyze past scripts to extract their style, or continue working on an in-progress script.
  Also activate when they mention video prep, talking points, hooks, or want to plan a new video
  using notes from their Obsidian vault. Works alongside the obsidian skill for vault access.
---

# YouTube Script Writing Skill

Write scripts that sound authentically like the creator by maintaining a persistent **voice
profile** — analyzed from past scripts and weighted by video performance.

## Vault Integration

This skill uses the obsidian skill's environment variables for vault access:

- **`$OBSIDIAN_PRIMARY_VAULT`** — the vault root (required)
- Voice profile is stored at: `$OBSIDIAN_PRIMARY_VAULT/.claude/voice-profile.md`
- Scripts live in the vault's `Planning/` folders as `Script.md`

If `$OBSIDIAN_PRIMARY_VAULT` is not set, tell the user to configure it (see the obsidian skill
README) before proceeding.

## Existing Vault Structure

Each project in the vault typically has a planning folder with these files:

```
Planning/<Project>/
├── Script.md                  ← Video script (this skill's primary output)
├── Planning.md                ← Design decisions, specs (context for writing)
├── Build.md                   ← Build notes, part choices (context for writing)
├── Notes.md                   ← Misc notes (context for writing)
├── YouTube Description.md     ← Video description + links
├── Shots to Capture.md        ← B-roll and shot list
├── Release Checklist.md       ← Platform release tasks
└── BOM.md                     ← Bill of materials
```

Read `Planning.md`, `Build.md`, and `Notes.md` for context before writing — they contain the
technical decisions and thinking that the script should reflect.

---

## On Every Invocation — Load State

### 1. Check for Voice Profile

Look for `$OBSIDIAN_PRIMARY_VAULT/.claude/voice-profile.md`.

**If it exists:** Load it silently. These rules are hard constraints during writing.

**If it doesn't exist:** Don't block the user. When they ask to write a script, mention it:
"I don't have your voice profile yet — want me to build one from your existing scripts first,
or write without it for now?"

### 2. Check for In-Progress Script

If the user mentioned a specific video, check for an existing `Script.md` in the matching
planning folder before doing anything else.

**If found**, read it and summarize:

> "Found a script in progress for [video]. Here's where it stands:
> - Sections written: [list]
> - Approximate length: [word count / ~minutes]
> - Status: [from frontmatter]
>
> Want to continue from where you left off, revise a section, or start fresh?"

Wait for direction. **Do not rewrite anything unless asked.**

---

## Collaborative Editing Rules

These apply whenever an in-progress script exists:

- **Never rewrite a section that hasn't been flagged.** "Fix the hook" means touch the hook only.
- **Show a diff summary before saving.** "Updated the HOOK — rewrote the opening two sentences.
  Everything else unchanged."
- **Preserve the creator's words.** If a sentence is close, suggest a revision rather than
  replacing it: "You have X — would Y work better?"
- **Track status in frontmatter:** `outline` → `draft` → `in-progress` → `ready`
- **The planning folder is the source of truth.** Use sibling files for context but never
  overwrite them.

---

## Phase 1 — Voice Analysis

Only run when building or updating the profile. Read `references/voice-analysis.md` for the
full analysis procedure. It covers:

1. Gathering scripts and performance ratings from the user
2. Hook & opener analysis (HIGH vs LOW comparison)
3. Tone fingerprinting (measurable characteristics, not vague adjectives)
4. Structural pattern mapping
5. Signature phrase extraction (only real phrases from actual scripts)
6. Anti-pattern identification from LOW performers

The output is a voice profile saved to `$OBSIDIAN_PRIMARY_VAULT/.claude/voice-profile.md`
containing named rules and constraints, not narrative prose.

---

## Phase 2 — Video Planning

Before writing, gather context from the vault:

1. Read the project's `Planning.md`, `Build.md`, and `Notes.md` for technical context
2. Check for existing talking points or outline files
3. Read `references/hook-taxonomy.md` for hook type selection

Synthesize into a **Video Brief** for confirmation:

```
WORKING TITLE: (functional, not final)
REAL SUBJECT: (the narrative, not just the task)
STAKES / TENSION: (what makes it worth watching)
RECOMMENDED HOOK TYPE: (from taxonomy + rationale)
SECTION BREAKDOWN: (3-6 beats, rough)
OPEN QUESTIONS: (things to resolve before scripting)
VOICE PROFILE: loaded / missing
```

Wait for confirmation before writing.

---

## Phase 3 — Script Writing

Write using the voice profile as a hard constraint set. Profile rules override defaults.

### Format
- Spoken English. Contractions, fragments, natural run-ons — whatever matches the profile.
- Section breaks with functional labels: `--- HOOK`, `--- CONTEXT`, `--- THE PROBLEM`,
  `--- RESOLUTION`, `--- CLOSE`
- Bracketed delivery notes only where they change how a line reads: `[slower, to camera]`
- No b-roll descriptions unless asked.

### Pacing
- Alternate dense explanation with slower focused moments. Rhythm, not uniform density.
- Re-hook between 30-50% mark: a complication, something unexpected, the real problem emerging.
- Distribute interesting content throughout — don't front-load.

### Non-Tutorial Framing
When the video isn't a how-to:
- Never list steps.
- Every action is a decision the creator made: "I ran it through the top plate here because
  the path was cleaner" — not "You'll want to run it through the top plate."
- Process is backdrop. Story is the creator navigating it.
- Uncertainty is content.

### Voice Compliance
Before finalizing any section, verify against the profile:
- Confidence register matches
- No anti-patterns from LOW video analysis
- Signature phrases appear where natural, never forced
- Audience relationship and assumed knowledge level match

---

## Phase 4 — Save to Vault

Save to `$OBSIDIAN_PRIMARY_VAULT/Planning/{video-title}/Script.md` with frontmatter:

```yaml
---
status: draft
topic:
hook_type:
estimated_length:
voice_profile_version: {date from profile}
related_notes:
---
```

Link to any research or planning notes found in Phase 2.

After saving, confirm with an Obsidian URI link:
```
Saved [Planning/{video-title}/Script.md](obsidian://open?vault={VaultLabel}&file=Planning%2F{video-title}%2FScript.md). Status: draft.
```

---

## Updating the Voice Profile

- **Add new videos:** "Update my voice profile with these new scripts" — read
  `references/voice-analysis.md` and merge new analysis into the existing profile.
- **Full rebuild:** "Rebuild my voice profile" — re-run the full analysis from scratch.
