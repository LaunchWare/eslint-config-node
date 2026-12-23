#!/usr/bin/env bash
# Helpers for stacking branches across worktrees. Source this file, do not execute it.
#
# A branch's parent lives in git config as branch.<name>.stack-parent rather
# than in a worktree's .worktree-meta: config is shared by every worktree,
# outlives the worktree, and is deleted by git along with the branch.

TRUNK="${STACK_TRUNK:-main}"

stack_parent() {
  git config --get "branch.$1.stack-parent" || echo "$TRUNK"
}

set_stack_parent() {
  if [ "$2" = "$TRUNK" ]; then
    git config --unset "branch.$1.stack-parent" || true
  else
    git config "branch.$1.stack-parent" "$2"
  fi
}

# The ref a branch should sit on: a stacked parent's local branch, which holds
# commits another worktree has not pushed yet, or the remote trunk, since the
# local trunk is rarely kept current.
parent_ref() {
  if [ "$1" != "$TRUNK" ] && git show-ref --verify --quiet "refs/heads/$1"; then
    echo "refs/heads/$1"
  else
    echo "refs/remotes/origin/$1"
  fi
}

repository_owner() {
  gh api 'repos/{owner}/{repo}' --jq '.owner.login'
}

# Empty when the branch has no open pull request.
open_pull_request() {
  gh api "repos/{owner}/{repo}/pulls?head=$2:$1&state=open" --jq '.[0] // empty | "\(.number) \(.base.ref)"'
}
