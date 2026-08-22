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

# Never clobber a file the target has already customized. docs/agent/*.md and
# .cursor/BUGBOT.md are meant to be edited per repo, so re-running to pick up new
# template files must not silently revert that work. FORCE=1 overrides.
copy_tree() {
  local src="$1" dest="$2"
  mkdir -p "$dest"
  if [[ "${FORCE:-0}" == "1" ]]; then
    cp -R "$src/." "$dest/"
  else
    cp -Rn "$src/." "$dest/" 2>/dev/null || true
  fi
}

preserved_note() {
  [[ "${FORCE:-0}" == "1" ]] && return
  echo "Existing files were left untouched (customizations preserved)."
  echo "  Re-run with FORCE=1 to overwrite them with template versions."
}

# docs/agent
copy_tree "$TEMPLATE_ROOT/docs/agent" "$TARGET/docs/agent"

# .cursor
copy_tree "$TEMPLATE_ROOT/.cursor" "$TARGET/.cursor"
chmod +x "$TARGET/.cursor/hooks/"*.sh 2>/dev/null || true

# .github workflows + PR template + adversarial skill (not composed skills — install separately)
mkdir -p "$TARGET/.github/workflows" "$TARGET/.github/skills"
cp -n "$TEMPLATE_ROOT/.github/workflows/pr-template-check.yml" "$TARGET/.github/workflows/" 2>/dev/null || true

if [[ ! -f "$TARGET/.github/pull_request_template.md" ]]; then
  cp "$TEMPLATE_ROOT/.github/pull_request_template.md" "$TARGET/.github/"
else
  echo "PR template exists — skipped (must contain the 5 required sections)"
fi

# agent-learning log (never overwrite — it accumulates repo history)
mkdir -p "$TARGET/agent-learning"
if [[ ! -f "$TARGET/agent-learning/pr-retro.md" ]]; then
  cp "$TEMPLATE_ROOT/agent-learning/pr-retro.md" "$TARGET/agent-learning/"
else
  echo "agent-learning/pr-retro.md exists — skipped (existing entries preserved)"
fi

copy_tree "$TEMPLATE_ROOT/.github/skills/adversarial-pr-review" "$TARGET/.github/skills/adversarial-pr-review"
chmod +x "$TARGET/.github/skills/adversarial-pr-review/scripts/"*.sh 2>/dev/null || true

# .claude project skills (adversarial-pr-review pointer + independent-verification)
mkdir -p "$TARGET/.claude/skills"
copy_tree "$TEMPLATE_ROOT/.claude/skills" "$TARGET/.claude/skills"

# specs/ — design docs live here, written before code
mkdir -p "$TARGET/specs"
[[ -f "$TARGET/specs/.gitkeep" ]] || touch "$TARGET/specs/.gitkeep"

# scripts
mkdir -p "$TARGET/scripts"
cp "$TEMPLATE_ROOT/scripts/install-github-review-skills.sh" "$TARGET/scripts/"
chmod +x "$TARGET/scripts/install-github-review-skills.sh"

# install-github-review-skills.sh writes a skills cache to .agents/. Without this
# entry the first repo to run it commits the whole cache.
ensure_gitignore() {
  local entry="$1" file="$TARGET/.gitignore"
  [[ -f "$file" ]] || : > "$file"
  if grep -qxF "$entry" "$file"; then
    return
  fi
  # Don't glue the entry onto an unterminated last line
  if [[ -s "$file" && -n "$(tail -c1 "$file")" ]]; then
    echo "" >> "$file"
  fi
  echo "$entry" >> "$file"
  echo "Added $entry to .gitignore (skills installer cache)"
}
ensure_gitignore ".agents/"

# AGENTS.md from template if missing
if [[ ! -f "$TARGET/AGENTS.md" ]]; then
  cp "$TEMPLATE_ROOT/AGENTS.md.template" "$TARGET/AGENTS.md"
  echo "Created AGENTS.md from template — customize placeholders"
else
  cp "$TEMPLATE_ROOT/AGENTS.md.template" "$TARGET/AGENTS.md.template"
  echo "AGENTS.md exists — left alone; copied AGENTS.md.template alongside it to merge from"
fi

# CLAUDE.md symlink
if [[ ! -e "$TARGET/CLAUDE.md" ]]; then
  ln -sf AGENTS.md "$TARGET/CLAUDE.md"
  echo "Created CLAUDE.md -> AGENTS.md"
fi

echo ""
preserved_note
echo ""
echo "Done. Next step — open $TARGET in your coding agent and run:"
echo ""
echo "      /onboard-repo"
echo ""
echo "  It detects the stack, fills every {{PLACEHOLDER}}, writes stack-specific"
echo "  standards and review references, records real env/boot traps, and verifies"
echo "  by running the commands it wrote. Skill: .claude/skills/onboard-repo/"
echo ""
echo "Doing it by hand instead: checklist + placeholder index in the template's"
echo "  REPLICATE.md (Per-repo customization). Verify nothing was missed with:"
echo "    grep -rn '{{' $TARGET --exclude-dir=.git --exclude-dir=.claude --exclude='AGENTS.md.template'"
echo ""
echo "Either way, finish with:"
echo "  - ./scripts/install-github-review-skills.sh  (Next.js/React only)"
echo "  - Install skill packs: superpowers, mattpocock-skills, karpathy guidelines"
echo "  - Enable Bugbot in Cursor dashboard"
echo "  - Commit and push"
