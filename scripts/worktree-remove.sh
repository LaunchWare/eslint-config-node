#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <branch-name> [--force]"
  echo ""
  echo "  Tears down the worktree created by scripts/worktree-create.sh for the"
  echo "  given branch. The branch itself is kept. A worktree with uncommitted changes"
  echo "  is left alone unless --force is given, which discards them."
  exit 1
}

BRANCH=""
FORCE=false
while [ $# -gt 0 ]; do
  case "$1" in
    --force) FORCE=true ;;
    --help | -h) usage ;;
    -*) echo "Unknown flag: $1"; usage ;;
    *) BRANCH="$1" ;;
  esac
  shift
done

[ -z "$BRANCH" ] && usage

# shellcheck source=worktree-utils/common.sh
source "$(dirname "$0")/worktree-utils/common.sh"

SLUG=$(slugify "$BRANCH")
WORKTREE_DIR=$(worktree_directory_for "$SLUG")
META_FILE="$WORKTREE_DIR/.worktree-meta"

if [ ! -f "$META_FILE" ]; then
  echo "❌ No .worktree-meta found at $WORKTREE_DIR"
  echo "   Was this worktree created with scripts/worktree-create.sh?"
  exit 1
fi

CHANGES=$(uncommitted_changes "$WORKTREE_DIR")
if [ -n "$CHANGES" ] && ! $FORCE; then
  echo "❌ $BRANCH has uncommitted changes:"
  echo "$CHANGES"
  echo "   Commit them, or run this again with --force to discard them."
  exit 1
fi

# ── Herdr ─────────────────────────────────────────────────────────────────────
# HERDR_ENV is exported into every herdr pane. If the worktree is open as a herdr
# workspace it carries an open_workspace_id, and that workspace has to be closed
# before the checkout is deleted so herdr is not left holding panes rooted in a
# directory that no longer exists. Detect it up front so the self-close case can
# bail out before anything destructive happens.
HERDR_WORKSPACE_TO_CLOSE=""
if [ -n "${HERDR_ENV:-}" ] && command -v herdr > /dev/null 2>&1; then
  if command -v jq > /dev/null 2>&1; then
    HERDR_WORKSPACE_TO_CLOSE=$(
      herdr worktree list --cwd "$REPO_ROOT" --json 2> /dev/null \
        | jq -r --arg path "$WORKTREE_DIR" \
          '.result.worktrees[]? | select(.path == $path) | .open_workspace_id // empty'
    ) || HERDR_WORKSPACE_TO_CLOSE=""
  else
    echo "⚠️  jq not found, cannot detect the herdr workspace for this worktree"
    echo ""
  fi
fi

if [ -n "$HERDR_WORKSPACE_TO_CLOSE" ] && [ "$HERDR_WORKSPACE_TO_CLOSE" = "${HERDR_WORKSPACE_ID:-}" ]; then
  echo "❌ This worktree is open in the herdr workspace you are running from."
  echo "   Closing it would kill this script partway through teardown."
  echo "   Switch to the main repo workspace and run this again."
  exit 1
fi

echo "Removing worktree for branch: $BRANCH"
echo ""

if [ -n "$HERDR_WORKSPACE_TO_CLOSE" ]; then
  echo "Closing herdr workspace $HERDR_WORKSPACE_TO_CLOSE..."
  if herdr workspace close "$HERDR_WORKSPACE_TO_CLOSE" > /dev/null; then
    echo "  ✅ Closed"
  else
    echo "  ⚠️  Could not close it, continuing"
  fi
fi

# ── Worktree ──────────────────────────────────────────────────────────────────
# --force because git counts .worktree-meta as a change on a branch that does not
# ignore it. Uncommitted work was checked for above.
echo "Removing git worktree..."
git -C "$REPO_ROOT" worktree remove "$WORKTREE_DIR" --force
echo "  ✅ Removed"

echo ""
echo "✅ Worktree $BRANCH torn down. Branch $BRANCH was kept."
