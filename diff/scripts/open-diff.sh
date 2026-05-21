#!/bin/bash
set -euo pipefail

# ── Resolve git context ─────────────────────────────────────────
REPO_ROOT=$(git rev-parse --show-toplevel)
BRANCH=$(git rev-parse --abbrev-ref HEAD)
TRACKING=$(git rev-parse --abbrev-ref @{upstream} 2>/dev/null) || {
    echo "ERROR: No upstream tracking branch for '$BRANCH'."
    echo "Push first or set tracking: git push -u origin $BRANCH"
    exit 1
}

echo "Comparing working tree ($BRANCH) against $TRACKING"

# ── Build temp directories with readable names ──────────────────
SAFE_TRACKING=$(echo "$TRACKING" | tr '/' '-')
TMPDIR=$(mktemp -d -t "diff-XXXXXX")
REMOTE_DIR="$TMPDIR/$SAFE_TRACKING"
LOCAL_DIR="$TMPDIR/$BRANCH (working-tree)"
mkdir -p "$REMOTE_DIR" "$LOCAL_DIR"

# ── Collect changed files ───────────────────────────────────────
# git diff against tracking shows committed + staged + unstaged vs upstream
CHANGED=$(git diff --name-only "$TRACKING" 2>/dev/null || true)

# Also grab untracked files (new files not yet committed)
UNTRACKED=$(git ls-files --others --exclude-standard 2>/dev/null || true)

ALL_FILES=$(printf '%s\n%s' "$CHANGED" "$UNTRACKED" | sort -u)

if [ -z "$ALL_FILES" ]; then
    echo "No differences found between working tree and $TRACKING"
    rm -rf "$TMPDIR"
    exit 0
fi

# ── Extract files into temp dirs ────────────────────────────────
while IFS= read -r file; do
    [ -z "$file" ] && continue

    dir=$(dirname "$file")

    # Remote version (from tracking branch)
    mkdir -p "$REMOTE_DIR/$dir"
    git show "$TRACKING:$file" > "$REMOTE_DIR/$file" 2>/dev/null || true

    # Local version (from working tree)
    mkdir -p "$LOCAL_DIR/$dir"
    if [ -f "$REPO_ROOT/$file" ]; then
        cp "$REPO_ROOT/$file" "$LOCAL_DIR/$file"
    fi
    # If file doesn't exist locally (deleted), the empty/missing file
    # in LOCAL_DIR will show as a deletion in the diff viewer
done <<< "$ALL_FILES"

FILE_COUNT=$(echo "$ALL_FILES" | grep -c . || true)
echo "Opening $FILE_COUNT changed file(s) in WebStorm diff viewer..."

# ── Open WebStorm diff viewer ───────────────────────────────────
"/Applications/WebStorm.app/Contents/MacOS/webstorm" diff "$REMOTE_DIR" "$LOCAL_DIR" &

# Clean up temp files after a delay (give WebStorm time to read them)
(sleep 120 && rm -rf "$TMPDIR") &

echo "Done. Temp files will be cleaned up in 2 minutes."
