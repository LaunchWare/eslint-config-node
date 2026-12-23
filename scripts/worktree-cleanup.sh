#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0"
  echo ""
  echo "  Removes every worktree created by scripts/worktree-create.sh, after one"
  echo "  confirmation, then prunes stale entries. Branches are kept, and so are"
  echo "  worktrees with uncommitted changes."
  exit 1
}

[ $# -gt 0 ] && usage

# shellcheck source=worktree-utils/common.sh
source "$(dirname "$0")/worktree-utils/common.sh"
# The main checkout's copy, since this may run from a worktree that is about to go.
SCRIPT_DIR="$REPO_ROOT/scripts"

branch_of() {
  grep '^BRANCH=' "$1/.worktree-meta" | cut -d= -f2
}

remove_all_worktrees() {
  local worktrees removable=() dir confirm
  mapfile -t worktrees < <(managed_worktrees)

  for dir in "${worktrees[@]}"; do
    if [ -n "$(uncommitted_changes "$dir")" ]; then
      echo "Keeping $(branch_of "$dir"), which has uncommitted changes  ($dir)"
    else
      removable+=("$dir")
    fi
  done

  if [ ${#removable[@]} -eq 0 ]; then
    echo "No worktrees to remove."
    return
  fi

  echo "Worktrees to remove (branches are kept):"
  for dir in "${removable[@]}"; do
    echo "  $(branch_of "$dir")  ($dir)"
  done

  echo ""
  read -r -p "Remove all of the above? [y/N] " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo "Skipped worktree removal."; return; }

  cd "$REPO_ROOT"
  for dir in "${removable[@]}"; do
    echo ""
    "$SCRIPT_DIR/worktree-remove.sh" "$(branch_of "$dir")" \
      || echo "⚠️  Could not remove $dir, continuing"
  done
}

remove_all_worktrees

# Worktree directories deleted by hand leave entries behind in git.
echo ""
echo "Pruning stale worktree entries..."
git -C "$REPO_ROOT" worktree prune --verbose
