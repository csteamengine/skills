# Voice Profile Analysis Guide

This reference describes how to build and update the voice profile. Only read this file when
creating a new voice profile or updating an existing one.

## When to Run

- No voice profile exists and the user wants to build one
- The user explicitly asks to rebuild or update it ("re-analyze my scripts", "update my voice
  profile", "add these new videos to my profile")

---

## Step 1 — Gather Scripts and Performance Data

Search the vault for existing scripts:

```bash
find "$OBSIDIAN_PRIMARY_VAULT" -name "Script.md" -path "*/Planning/*" | sort
```

List them and ask the user:

> "Which of these videos performed well, and which didn't? Rough ratings (good/bad/okay), view
> counts, or just gut feel — all useful. I'll weight the analysis so your best videos define what
> to replicate, and the weaker ones define what to avoid."

Wait for their response. If they don't want to rate, proceed with equal weighting and note it.

Tag each script `[HIGH]`, `[LOW]`, or `[UNRATED]`.

---

## Step 2 — Hook & Opener Analysis

Analyze the first 30-60 seconds of each script. Compare HIGH vs LOW.

**Extract:**
- Cold open style per script
- Hook type (see `references/hook-taxonomy.md`)
- Word count before first substantive sentence
- What the opener implicitly or explicitly promises the viewer
- Preamble or greetings present — does it correlate with LOW performance?

---

## Step 3 — Tone Fingerprint

Extract specific, measurable tone characteristics. Not "conversational" — concrete observations
like "uses contractions in ~100% of sentences, addresses camera directly about 3x per minute,
never uses second-person imperatives like 'you should' or 'you'll want to'."

Assess and compare HIGH vs LOW:
- **Formality**: contractions, sentence fragments, slang
- **Humor**: style (self-deprecating, dry, absurdist), frequency, placement
- **Confidence register**: how uncertainty is expressed, hedging patterns
- **Audience relationship**: peer/teacher/entertainer, assumed knowledge level
- **Technical depth**: jargon usage, when things get explained vs. assumed
- **Energy arc**: how intensity changes across the video

---

## Step 4 — Structural Patterns

Map the skeleton across scripts. Compare HIGH vs LOW:
- Section count and typical lengths
- Transition style between sections
- Whether a mid-video re-hook appears (and where)
- How decisions are narrated
- Ending style and CTA placement

---

## Step 5 — Signature Phrases & Verbal Patterns

List only phrases that genuinely appear in the scripts — no invented examples:
- Transition phrases
- Self-qualifiers
- Enthusiasm markers
- Hedges
- Verbal tics

---

## Step 6 — Anti-Patterns

From LOW scripts specifically:
- Opener types that didn't work
- Structural choices that likely hurt retention
- Patterns absent in HIGH videos

Also document things the creator simply never does across all videos — these are hard constraints.

---

## Step 7 — Save the Voice Profile

Save to `$OBSIDIAN_PRIMARY_VAULT/.claude/voice-profile.md` with this frontmatter:

```yaml
---
generated: {date}
last_updated: {date}
scripts_analyzed: {count}
high_performers: [list of titles]
low_performers: [list of titles]
unrated: [list of titles]
---
```

The profile body should be **named rules and constraints**, not narrative prose. Claude references
specific rules during writing — it can't act on general descriptions.

Example format:
```markdown
## Confidence Register
- RULE: Express uncertainty as self-aware humor, not hedging
- RULE: Never use "you'll want to" — frame as "I went with X because..."
- CONSTRAINT: Never opens with a greeting or channel plug

## Signature Phrases
- "So. Here we are." — used when confronting an unexpected problem
- "I'm not gonna lie..." — precedes an honest assessment
```

After saving, confirm: "Voice profile saved. Analyzed {N} scripts ({H} high performers, {L} low)."

---

## Updating an Existing Profile

- **Add new videos:** Merge new analysis into the existing profile. Update `last_updated` and
  the scripts_analyzed count. Don't discard existing rules — add, refine, or note conflicts.
- **Full rebuild:** Re-run the full analysis on all scripts. Replace the profile entirely.
