#!/usr/bin/env bash
# Copy agent guardrails from this template into a target repository.
#
# Usage:
#   ./scripts/bootstrap-from-template.sh /path/to/target-repo
#   ./scripts/bootstrap-from-template.sh    # copies into current directory

set -euo pipefail

TEMPLATE_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="${1:-$(pwd)}"
TARGET="$(cd "$TARGET" && pwd)"

if [[ "$TARGET" == "$TEMPLATE_ROOT" ]]; then
  echo "ERROR: target cannot be the template repo itself" >&2
  exit 1
fi

echo "Bootstrapping agent guardrails"
echo "  from: $TEMPLATE_ROOT"
echo "  to:   $TARGET"
echo ""

copy_tree() {
  local src="$1" dest="$2"
  mkdir -p "$dest"
  cp -r "$src/." "$dest/"
}

# docs/agent
copy_tree "$TEMPLATE_ROOT/docs/agent" "$TARGET/docs/agent"

# .cursor
copy_tree "$TEMPLATE_ROOT/.cursor" "$TARGET/.cursor"
chmod +x "$TARGET/.cursor/hooks/"*.sh 2>/dev/null || true

# .github workflows + adversarial skill (not composed skills — install separately)
mkdir -p "$TARGET/.github/workflows" "$TARGET/.github/skills"
cp "$TEMPLATE_ROOT/.github/workflows/pr-template-check.yml" "$TARGET/.github/workflows/"
copy_tree "$TEMPLATE_ROOT/.github/skills/adversarial-pr-review" "$TARGET/.github/skills/adversarial-pr-review"
chmod +x "$TARGET/.github/skills/adversarial-pr-review/scripts/"*.sh 2>/dev/null || true

# .claude pointer
mkdir -p "$TARGET/.claude/skills"
copy_tree "$TEMPLATE_ROOT/.claude/skills/adversarial-pr-review" "$TARGET/.claude/skills/adversarial-pr-review"

# scripts
mkdir -p "$TARGET/scripts"
cp "$TEMPLATE_ROOT/scripts/install-github-review-skills.sh" "$TARGET/scripts/"
chmod +x "$TARGET/scripts/install-github-review-skills.sh"

# AGENTS.md from template if missing
if [[ ! -f "$TARGET/AGENTS.md" ]]; then
  cp "$TEMPLATE_ROOT/AGENTS.md.template" "$TARGET/AGENTS.md"
  echo "Created AGENTS.md from template — customize placeholders"
else
  echo "AGENTS.md exists — skipped (customize manually or merge from AGENTS.md.template)"
fi

# CLAUDE.md symlink
if [[ ! -e "$TARGET/CLAUDE.md" ]]; then
  ln -sf AGENTS.md "$TARGET/CLAUDE.md"
  echo "Created CLAUDE.md -> AGENTS.md"
fi

echo ""
echo "Done. Next steps:"
echo "  1. Edit $TARGET/AGENTS.md"
echo "  2. Customize $TARGET/docs/agent/coding-standards.md"
echo "  3. Customize $TARGET/.github/skills/adversarial-pr-review/references/project-domains.md"
echo "  4. Update $TARGET/.cursor/BUGBOT.md routing if not Next.js/React"
echo "  5. ./scripts/install-github-review-skills.sh  (Next.js/React only)"
echo "  6. Enable Bugbot in Cursor dashboard"
echo "  7. Commit and push"
