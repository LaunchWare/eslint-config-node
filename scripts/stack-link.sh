#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <top-branch>"
  echo ""
  echo "  Links the pull requests of <top-branch> and every parent below it, down to"
  echo "  main, into one stack on GitHub. Each branch needs an open pull request; this"
  echo "  never pushes a branch, since another worktree may be partway through it."
  exit 1
}

[ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ] && usage
[ -z "${1:-}" ] && usage

# shellcheck source=worktree-utils/stack.sh
source "$(dirname "$0")/worktree-utils/stack.sh"

MOST_LAYERS=20

chain=()
branch="$1"
while [ "$branch" != "$TRUNK" ]; do
  chain=("$branch" "${chain[@]}")
  if [ ${#chain[@]} -gt $MOST_LAYERS ]; then
    echo "❌ More than $MOST_LAYERS parents above $TRUNK. Is there a cycle in branch.*.stack-parent?"
    exit 1
  fi
  branch=$(stack_parent "$branch")
done

if [ ${#chain[@]} -lt 2 ]; then
  echo "❌ $1 sits directly on $TRUNK, so there is nothing to stack."
  echo "   Record a parent with: git config branch.$1.stack-parent <parent-branch>"
  exit 1
fi

OWNER=$(repository_owner)
pull_requests=()
missing=false
for branch in "${chain[@]}"; do
  found=$(open_pull_request "$branch" "$OWNER")
  if [ -z "$found" ]; then
    echo "❌ $branch has no open pull request. Push it and open one against $(stack_parent "$branch")."
    missing=true
  else
    echo "  #${found%% *}  $branch"
    pull_requests+=("${found%% *}")
  fi
done
$missing && exit 1

echo ""
gh stack link --base "$TRUNK" "${pull_requests[@]}"
