#!/usr/bin/env bash
# Gather PR review context for adversarial-pr-review orchestrator.
#
# Usage:
#   .github/skills/adversarial-pr-review/scripts/pr-review-context.sh [PR_NUMBER]

set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$REPO_ROOT"

SKILL_ROOT=".github/skills/adversarial-pr-review"
PR_NUM=""
BRANCH=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --branch) BRANCH="${2:-}"; shift 2 ;;
    *) PR_NUM="$1"; shift ;;
  esac
done

if [[ -z "$PR_NUM" && -z "$BRANCH" ]]; then
  BRANCH="$(git branch --show-current)"
  PR_NUM="$(gh pr list --head "$BRANCH" --json number --jq '.[0].number' 2>/dev/null || true)"
fi

collect_files() {
  if [[ -n "$PR_NUM" && "$PR_NUM" != "null" ]]; then
    gh pr view "$PR_NUM" --json files --jq '.files[].path'
  else
    BASE="${BASE_BRANCH:-origin/main}"
    git fetch origin main 2>/dev/null || true
    git diff "${BASE}...${BRANCH:-HEAD}" --name-only 2>/dev/null || true
  fi
}

route_references() {
  local files="$1"
  echo "--- reference routing ---"
  if echo "$files" | grep -qE 'src/app/|middleware\.|next\.config|vercel\.|env\.'; then
    echo "  -> $SKILL_ROOT/references/nextjs-vercel.md"
  fi
  if echo "$files" | grep -qE '\.(ts|tsx)$'; then
    echo "  -> $SKILL_ROOT/references/typescript-react.md"
  fi
  if echo "$files" | grep -qE 'components/'; then
    echo "  -> $SKILL_ROOT/references/shadcn-accessibility.md"
  fi
  echo "  -> $SKILL_ROOT/references/project-domains.md"
}

echo "=== Adversarial PR Review Context ==="
echo "orchestrator: $SKILL_ROOT/SKILL.md"
echo "bugbot entry: .cursor/BUGBOT.md"
echo ""

FILES="$(collect_files)"

if [[ -n "$PR_NUM" && "$PR_NUM" != "null" ]]; then
  echo "--- PR #$PR_NUM ---"
  gh pr view "$PR_NUM" --json title,author,baseRefName,headRefName \
    --jq '"title: \(.title)\nauthor: \(.author.login)\nbase: \(.baseRefName) <- \(.headRefName)"'
  BODY="$(gh pr view "$PR_NUM" --json body --jq .body)"
  for section in Plan Approval Changes Tests "Review Notes"; do
    if echo "$BODY" | grep -q "## $section"; then echo "  [present] ## $section"
    else echo "  [MISSING] ## $section"; fi
  done
else
  echo "--- branch diff vs origin/main ---"
  git diff origin/main...HEAD --stat 2>/dev/null | tail -15 || true
fi

echo ""
route_references "$FILES"
