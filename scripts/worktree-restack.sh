#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0"
  echo ""
  echo "  Brings the checked-out branch up to date with the stack it sits in. Run it"
  echo "  inside the branch's worktree. It never pushes."
  echo ""
  echo "  1. Follows a pull request GitHub retargeted after its parent merged"
  echo "  2. Catches up with a rewrite GitHub made of the branch, keeping unpushed commits"
  echo "  3. Rebases onto the parent's latest commits, including unpushed ones"
  exit 1
}

[ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ] && usage

# shellcheck source=worktree-utils/stack.sh
source "$(dirname "$0")/worktree-utils/stack.sh"

BRANCH=$(git symbolic-ref --quiet --short HEAD) || {
  echo "❌ Not on a branch."
  exit 1
}

if [ -n "$(git status --porcelain)" ]; then
  echo "❌ $BRANCH has uncommitted changes. Commit or stash them first."
  exit 1
fi

trap 'echo ""; echo "❌ Stopped. If a rebase is in progress, resolve it with git rebase --continue or --abort, then run this again."' ERR

PARENT=$(stack_parent "$BRANCH")
echo "Branch: $BRANCH"
echo "Parent: $PARENT"

# This branch's own commits start where it forked from its parent. Found
# before fetching, since a fetch prunes a merged parent's remote branch.
OWN_BASE=$(git merge-base --fork-point "$(parent_ref "$PARENT")" HEAD 2> /dev/null \
  || git merge-base "$(parent_ref "$PARENT")" HEAD 2> /dev/null \
  || true)

git fetch --quiet --prune origin

# ── Retarget ──────────────────────────────────────────────────────────────────
# When a parent merges, GitHub points the pull request above it at the
# parent's own base. The pull request is the record of where the branch now
# belongs.
if command -v gh > /dev/null 2>&1; then
  PULL_REQUEST=$(open_pull_request "$BRANCH" "$(repository_owner)" || true)
  PR_BASE=${PULL_REQUEST#* }
  if [ -n "$PULL_REQUEST" ] && [ "$PR_BASE" != "$PARENT" ]; then
    echo "Pull request #${PULL_REQUEST%% *} now targets $PR_BASE, not $PARENT"
    PARENT=$PR_BASE
    set_stack_parent "$BRANCH" "$PARENT"
  fi
fi

# ── Remote rewrite ────────────────────────────────────────────────────────────
# GitHub rewrites a stacked branch when a branch below it merges. A branch
# restacked here but not yet pushed diverges from origin too, so divergence
# alone proves nothing: only a remote tip that changed since the last run is
# news. This branch's own commits are replayed onto it, and any GitHub already
# carries become empty and drop out.
REMOTE="refs/remotes/origin/$BRANCH"
SEEN_KEY="branch.$BRANCH.stack-seen"
if git show-ref --verify --quiet "$REMOTE"; then
  REMOTE_TIP=$(git rev-parse "$REMOTE")
  SEEN=$(git config --get "$SEEN_KEY" || true)

  if ! git merge-base --is-ancestor "$REMOTE_TIP" HEAD && [ "$REMOTE_TIP" != "$SEEN" ]; then
    if [ -z "$OWN_BASE" ]; then
      echo "❌ Cannot tell which commits are $BRANCH's own: $PARENT is gone locally and on origin."
      echo "   Compare with git log HEAD...origin/$BRANCH and reconcile by hand."
      exit 1
    fi
    echo "Catching up with origin/$BRANCH..."
    git rebase --quiet --onto "$REMOTE_TIP" "$OWN_BASE"
  fi

  git config "$SEEN_KEY" "$REMOTE_TIP"
fi

# ── Parent ────────────────────────────────────────────────────────────────────
# --fork-point reads the parent's reflog, so a parent that was amended or
# rebased does not replay its old commits onto this branch.
UPSTREAM=$(parent_ref "$PARENT")
if ! git show-ref --verify --quiet "$UPSTREAM"; then
  echo "❌ $PARENT exists neither locally nor on origin."
  exit 1
fi

if git merge-base --is-ancestor "$UPSTREAM" HEAD; then
  echo "Already on the latest $PARENT."
else
  echo "Rebasing onto $PARENT..."
  git rebase --quiet --fork-point "$UPSTREAM"
fi

echo ""
echo "✅ $BRANCH is up to date with its stack."
if git show-ref --verify --quiet "$REMOTE" && [ "$(git rev-parse HEAD)" != "$(git rev-parse "$REMOTE")" ]; then
  echo "   Push with: git push --force-with-lease origin $BRANCH"
fi
