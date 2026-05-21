---
name: diff
description: "Open the current git diff in a visual diff viewer (WebStorm, IntelliJ, VS Code, etc.). Compares the working tree (including uncommitted and untracked changes) against the upstream tracking branch. Use when the user says /diff, 'show me the diff', 'open diff viewer', 'review my changes', 'what changed vs remote', or wants a visual side-by-side comparison of branch changes."
---

# Diff — Visual branch diff in your IDE

Open a side-by-side directory diff comparing the current working tree against the upstream tracking branch (e.g., `origin/main` or `origin/feature-branch`).

## Setup

The script auto-detects your diff viewer by checking (in order):

1. `DIFF_VIEWER_CMD` env var (if set, used as-is)
2. `webstorm`, `wstorm`, `idea`, `code` on your `PATH`
3. JetBrains apps in `/Applications/` (macOS)
4. JetBrains Toolbox scripts directory (macOS)

To override, set the env var in `~/.claude/.env` or your shell profile:

```bash
# JetBrains IDE (the command should accept: <cmd> <left-dir> <right-dir>)
export DIFF_VIEWER_CMD='webstorm diff'

# VS Code
export DIFF_VIEWER_CMD='code --diff'

# Any custom tool
export DIFF_VIEWER_CMD='/path/to/my-diff-tool'
```

## Usage

Run the script from within a git repository:

```bash
bash ~/.claude/skills/diff/scripts/open-diff.sh
```

No arguments needed — it auto-detects the branch, tracking remote, and changed files.

## What it does

1. Finds the upstream tracking branch for the current branch
2. Collects all changed files (committed, staged, unstaged, and untracked)
3. Extracts the remote versions into a temp directory
4. Copies the local working tree versions into another temp directory
5. Opens the diff viewer comparing the two directories

## Requirements

- Must be run inside a git repository
- Current branch must have an upstream tracking branch (push first if it doesn't)
- A supported diff viewer installed (see Setup above)

## Error cases

- **No diff viewer found**: Lists supported viewers and shows how to set `DIFF_VIEWER_CMD`
- **No tracking branch**: Suggests `git push -u origin <branch>`
- **No changes**: Prints a message and exits cleanly

## Cleanup

Temp files are automatically cleaned up after 2 minutes, giving the viewer time to load them.
