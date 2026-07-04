#!/usr/bin/env bash
# Install maintained review skills into .github/skills/ (Next.js/React repos).
# Usage: ./scripts/install-github-review-skills.sh

set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

AGENT_FLAGS=(--agent github-copilot -y --copy)

echo "Installing review skills..."

npx skills add vercel-labs/agent-skills \
  --skill vercel-react-best-practices \
  --skill vercel-composition-patterns \
  --skill web-design-guidelines \
  "${AGENT_FLAGS[@]}"

npx skills add vercel-labs/openreview \
  --skill next-best-practices \
  "${AGENT_FLAGS[@]}" || echo "WARN: next-best-practices install failed"

npx skills add shadcn/ui \
  --skill shadcn \
  "${AGENT_FLAGS[@]}"

echo ""
echo "Syncing to .github/skills/ ..."
for skill in vercel-react-best-practices vercel-composition-patterns web-design-guidelines next-best-practices shadcn; do
  if [[ -d ".agents/skills/$skill" ]]; then
    rm -rf ".github/skills/$skill"
    cp -r ".agents/skills/$skill" ".github/skills/$skill"
    echo "  -> .github/skills/$skill"
  fi
done

echo ""
ls -1 .github/skills/ 2>/dev/null || true
echo ""
echo "Enable Bugbot: Cursor dashboard -> Bugbot -> enable on this repo"
