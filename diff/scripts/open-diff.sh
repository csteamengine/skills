#!/bin/bash
set -euo pipefail

# ── Resolve diff viewer command ────────────────────────────────
# Override with DIFF_VIEWER_CMD env var, or auto-detect
resolve_diff_viewer() {
    # 1. Explicit env var takes priority
    if [ -n "${DIFF_VIEWER_CMD:-}" ]; then
        echo "$DIFF_VIEWER_CMD"
        return
    fi

    # 2. Check PATH for known IDE CLI commands
    for cmd in webstorm wstorm idea code; do
        if command -v "$cmd" &>/dev/null; then
            if [ "$cmd" = "code" ]; then
                echo "code --diff"
            else
                echo "$cmd diff"
            fi
            return
        fi
    done

    # 3. Check common macOS app bundle locations
    for app in WebStorm IntelliJ\ IDEA PhpStorm GoLand PyCharm\ Professional; do
        local app_path="/Applications/${app}.app/Contents/MacOS/$(echo "$app" | tr '[:upper:]' '[:lower:]' | tr -d ' ')"
        # WebStorm's binary is just "webstorm"
        if [ -f "/Applications/${app}.app/Contents/MacOS/webstorm" ]; then
            echo "\"/Applications/${app}.app/Contents/MacOS/webstorm\" diff"
            return
        fi
    done

    # 4. Check JetBrains Toolbox scripts directory
    local toolbox_scripts="$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
    if [ -d "$toolbox_scripts" ]; then
        for cmd in webstorm idea phpstorm goland pycharm; do
            if [ -f "$toolbox_scripts/$cmd" ]; then
                echo "\"$toolbox_scripts/$cmd\" diff"
                return
            fi
        done
    fi

    return 1
}

DIFF_CMD=$(resolve_diff_viewer) || {
    echo "ERROR: No diff viewer found."
    echo ""
    echo "Install one of these, or set DIFF_VIEWER_CMD:"
    echo "  - WebStorm / IntelliJ IDEA / other JetBrains IDE"
    echo "  - VS Code (code)"
    echo ""
    echo "Or set the env var to any command that accepts 'diff <left> <right>':"
    echo "  export DIFF_VIEWER_CMD='/path/to/your/ide diff'"
    exit 1
}

echo "Using diff viewer: $DIFF_CMD"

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
echo "Opening $FILE_COUNT changed file(s) in diff viewer..."

# ── Open diff viewer ───────────────────────────────────────────
eval $DIFF_CMD "$REMOTE_DIR" "$LOCAL_DIR" &

# Clean up temp files after a delay (give the viewer time to read them)
(sleep 120 && rm -rf "$TMPDIR") &

echo "Done. Temp files will be cleaned up in 2 minutes."
