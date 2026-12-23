#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <branch-name> [--new] [--base <base-branch>]"
  echo ""
  echo "  <branch-name>         Existing branch to check out, or name for new branch with --new"
  echo "  --new                 Create a new branch (defaults to branching from main)"
  echo "  --base <base-branch>  With --new, the branch to create it from (default: main)"
  echo ""
  echo "  Creates a git worktree next to the main checkout, with dependencies"
  echo "  installed and the package built, ready for pnpm test and pnpm lint."
  exit 1
}

BRANCH=""
NEW_BRANCH=false
BASE_BRANCH="main"
while [ $# -gt 0 ]; do
  case "$1" in
    --new) NEW_BRANCH=true ;;
    --base)
      BASE_BRANCH="${2:-}"
      [ -z "$BASE_BRANCH" ] && { echo "--base requires a branch name"; usage; }
      shift
      ;;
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

# ── Worktree ─────────────────────────────────────────────────────────────────
if [ -e "$WORKTREE_DIR" ]; then
  echo "❌ Worktree directory already exists: $WORKTREE_DIR"
  echo "   Run scripts/worktree-remove.sh $BRANCH to remove it first."
  exit 1
fi

echo "Branch:    $BRANCH"
echo "Location:  $WORKTREE_DIR"
echo ""

echo "Creating worktree..."
if $NEW_BRANCH; then
  git -C "$REPO_ROOT" fetch origin "$BASE_BRANCH"
  git -C "$REPO_ROOT" worktree add --no-track "$WORKTREE_DIR" -b "$BRANCH" "origin/$BASE_BRANCH"
else
  if ! git -C "$REPO_ROOT" show-ref --verify --quiet "refs/heads/$BRANCH"; then
    git -C "$REPO_ROOT" fetch origin "$BRANCH"
  fi
  git -C "$REPO_ROOT" worktree add "$WORKTREE_DIR" "$BRANCH"
fi

# Written straight away so a later failure still leaves a worktree that
# worktree-remove.sh recognises.
cat > "$WORKTREE_DIR/.worktree-meta" << EOF
BRANCH=$BRANCH
SLUG=$SLUG
EOF

cd "$WORKTREE_DIR"

# ── Dependencies ──────────────────────────────────────────────────────────────
echo "Installing dependencies..."
pnpm install --frozen-lockfile

# ── Build ─────────────────────────────────────────────────────────────────────
# eslint.config.mjs loads this package's own build, so lint needs dist/.
echo "Building..."
pnpm build

echo ""
echo "✅ Worktree ready!"
echo ""
echo "   Location:  $WORKTREE_DIR"
echo ""

# ── Herdr ─────────────────────────────────────────────────────────────────────
# HERDR_ENV is exported into every herdr pane, so its presence means this script
# is running inside a live herdr session and the worktree can be handed straight
# to it as a workspace.
if [ -n "${HERDR_ENV:-}" ] && command -v herdr > /dev/null 2>&1; then
  echo "   Opening in herdr..."
  if herdr worktree open \
    --path "$WORKTREE_DIR" \
    --cwd "$REPO_ROOT" \
    --label "$BRANCH" \
    --focus > /dev/null; then
    exit 0
  fi
  echo "   ⚠️  herdr could not open the worktree, open it manually"
fi

echo "   cd $WORKTREE_DIR"
