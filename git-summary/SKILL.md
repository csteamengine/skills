---
name: git-summary
description: "Generate a concise, human-readable summary of recent git activity on the current branch. Use whenever the user asks 'what have I done?', 'summarize my changes', 'what's on this branch?', or wants a quick recap of recent commits or diffs."
---

# Git Summary

Produce a terse, human-readable summary of recent git activity so the user can quickly orient — useful at the start of a session or before writing a PR description.

## Steps

1. **Collect context** (run in parallel):
   - `git log --oneline -20` — recent commits
   - `git diff main...HEAD --stat` — files changed vs. main (or `origin/main` if `main` doesn't exist locally)
   - `git status --short` — any uncommitted work

2. **Synthesize** — produce a short report in this structure:

```
## Branch summary: <branch-name>

**N commits ahead of main**

### What changed
- <bullet per logical area of change, not per file>

### Files touched
<compact list from diff --stat>

### Uncommitted work
<if any; omit section if clean>
```

Keep bullets tight (one line each). Group related files into a single bullet rather than listing every file. If there are no commits ahead of main, say so and skip the sections.

## Notes

- If `main` doesn't exist, fall back to `origin/main`, then `master`.
- Never include raw commit hashes in the output unless the user asks.
- If the diff is very large (>500 lines), summarize by directory rather than file.
