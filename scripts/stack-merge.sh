#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <pull-request-number> [--method squash|merge|rebase]"
  echo ""
  echo "  Merges a stacked pull request and every open one below it, in order, then"
  echo "  waits for the result. gh pr merge refuses stacked pull requests; GitHub"
  echo "  merges them only through its asynchronous merge API."
  echo ""
  echo "  --method  How each pull request lands (default: squash)"
  exit 1
}

NUMBER=""
METHOD="squash"
while [ $# -gt 0 ]; do
  case "$1" in
    --method)
      METHOD="${2:-}"
      shift
      ;;
    --help | -h) usage ;;
    -*)
      echo "Unknown flag: $1"
      usage
      ;;
    *) NUMBER="$1" ;;
  esac
  shift
done

[[ "$NUMBER" =~ ^[0-9]+$ ]] || usage
[[ "$METHOD" =~ ^(squash|merge|rebase)$ ]] || {
  echo "--method must be squash, merge or rebase"
  usage
}

POLL_SECONDS=3
MOST_POLLS=100
ENDPOINT="repos/{owner}/{repo}/pulls/$NUMBER/merge-async"

# A 409 means a merge is already pending, and its body names that request, so
# it is waited on like a new one.
RESPONSE=$(gh api -X PUT "$ENDPOINT" -f merge_method="$METHOD" 2> /dev/null) || {
  if ! jq -e '.details.uuid' <<< "$RESPONSE" > /dev/null 2>&1; then
    echo "❌ GitHub refused the merge: $(jq -r '.message // empty' <<< "$RESPONSE" 2> /dev/null || echo "$RESPONSE")"
    exit 1
  fi
}

STATUS=$(jq -r '.status' <<< "$RESPONSE")
UUID=$(jq -r '.details.uuid // empty' <<< "$RESPONSE")
echo "Merging #$NUMBER and the open pull requests below it ($METHOD)..."

polls=0
while [ "$STATUS" = "pending" ] && [ -n "$UUID" ]; do
  polls=$(( polls + 1 ))
  if [ $polls -gt $MOST_POLLS ]; then
    echo "⚠️  Still pending after $(( MOST_POLLS * POLL_SECONDS ))s. Check with: gh api $ENDPOINT/$UUID"
    exit 1
  fi
  sleep $POLL_SECONDS
  RESPONSE=$(gh api "$ENDPOINT/$UUID")
  STATUS=$(jq -r '.status' <<< "$RESPONSE")
done

case "$STATUS" in
  merged) echo "✅ Merged." ;;
  enqueued) echo "✅ Added to the merge queue." ;;
  *)
    echo "❌ $STATUS: $(jq -r '.details.message // empty' <<< "$RESPONSE")"
    exit 1
    ;;
esac
