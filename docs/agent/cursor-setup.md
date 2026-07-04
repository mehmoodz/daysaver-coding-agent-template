# Cursor setup (enforcement layer)

Canonical policies: [git-policy.md](git-policy.md), [coding-standards.md](coding-standards.md).

## Files (copy from template repo)

### `.cursor/rules/pr-safety.mdc`

`alwaysApply: true` — link to `docs/agent/git-policy.md`.

### `.cursor/rules/coding-standards.mdc`

Globs: `**/*.{ts,tsx}` (adjust for stack) — link to `docs/agent/coding-standards.md`.

### `.cursor/hooks.json`

`beforeShellExecution` matcher: `gh pr create|git push|gh pr merge|git push --force` → `ask-before-git-publish.sh`, `failClosed: true`.

### `.cursor/hooks/ask-before-git-publish.sh`

Executable; returns `permission: "ask"` for publish commands.

### `.cursor/BUGBOT.md`

Bugbot adversarial PR playbook — links to `.github/skills/adversarial-pr-review/`. See [pr-review.md](pr-review.md).

## Superpowers

`/add-plugin superpowers` in Cursor Agent chat.

Optional: `export SUPERPOWERS_DISABLE_TELEMETRY=1`
