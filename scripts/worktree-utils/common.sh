#!/usr/bin/env bash
# Shared helpers for worktree-*.sh scripts. Source this file, do not execute it.

# The main checkout, even when a script runs from inside a worktree: every
# worktree shares the main checkout's .git directory.
REPO_ROOT=$(cd "$(git rev-parse --path-format=absolute --git-common-dir)/.." && pwd)
PARENT_DIR=$(dirname "$REPO_ROOT")

WORKTREE_PREFIX="wt-"

worktree_directory_for() {
  echo "$PARENT_DIR/$WORKTREE_PREFIX$1"
}

slugify() {
  echo "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed 's/[^a-z0-9-]/-/g' \
    | sed 's/-\+/-/g' \
    | sed 's/^-\|-$//g'
}

# Tracked changes and untracked files that removing the worktree would lose.
# .worktree-meta is left out because a branch older than these scripts does not
# ignore it.
uncommitted_changes() {
  git -C "$1" status --porcelain -- . ':(exclude).worktree-meta'
}

# Worktrees these scripts created: siblings of the main checkout that carry a
# .worktree-meta. Anything else git knows about is left alone.
managed_worktrees() {
  local path
  git -C "$REPO_ROOT" worktree list --porcelain \
    | sed -n 's/^worktree //p' \
    | while IFS= read -r path; do
        if [ "$(dirname "$path")" = "$PARENT_DIR" ] && [ -f "$path/.worktree-meta" ]; then
          echo "$path"
        fi
      done
}
