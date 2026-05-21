---
name: diff
description: "Open the current git diff in WebStorm's visual diff viewer. Compares the working tree (including uncommitted and untracked changes) against the upstream tracking branch. Use when the user says /diff, 'show me the diff', 'open diff viewer', 'review my changes', 'what changed vs remote', or wants a visual side-by-side comparison of branch changes."
---

# Diff — Visual branch diff in WebStorm

Open a side-by-side directory diff in WebStorm comparing the current working tree against the upstream tracking branch (e.g., `origin/main` or `origin/feature-branch`).

## What it does

1. Finds the upstream tracking branch for the current branch
2. Collects all changed files (committed, staged, unstaged, and untracked)
3. Extracts the remote versions into a temp directory
4. Copies the local working tree versions into another temp directory
5. Opens WebStorm's directory diff viewer comparing the two

## Usage

Run the script from within a git repository:

```bash
bash ~/.claude/skills/diff/scripts/open-diff.sh
```

That's it. No arguments needed — it auto-detects the branch, tracking remote, and changed files.

## Requirements

- Must be run inside a git repository
- Current branch must have an upstream tracking branch (push first if it doesn't)
- WebStorm installed at `/Applications/WebStorm.app`

## Error cases

- **No tracking branch**: The script will tell the user to push or set tracking. Suggest: `git push -u origin <branch>`
- **No changes**: Prints a message and exits cleanly
- **WebStorm not found**: The script will fail — verify WebStorm is installed at the expected path

## Cleanup

Temp files are automatically cleaned up after 2 minutes, giving WebStorm plenty of time to load them.
