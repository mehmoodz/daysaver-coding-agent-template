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

### `.cursor/settings.json`

Enables the Superpowers plugin for everyone who opens this repo in Cursor:

```json
{ "plugins": { "superpowers": { "enabled": true } } }
```

Each developer still installs the plugin once (`/add-plugin superpowers`); this file only
saves them from enabling it per repo.

### `.cursor/BUGBOT.md`

Bugbot adversarial PR playbook — links to `.github/skills/adversarial-pr-review/`. See [pr-review.md](pr-review.md).

## Project skills in Cursor

Project playbooks live in `.claude/skills/` (`onboard-repo`, `independent-verification`,
`adversarial-pr-review`). If Cursor does not pick them up from there, mirror each into
`.cursor/skills/` — a symlink per skill keeps one source of truth:

```bash
mkdir -p .cursor/skills
for s in .claude/skills/*/; do ln -sfn "../../$s" ".cursor/skills/$(basename "$s")"; done
```

## Superpowers

`/add-plugin superpowers` in Cursor Agent chat.

Optional: `export SUPERPOWERS_DISABLE_TELEMETRY=1`
