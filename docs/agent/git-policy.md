# Git and PR policy

Canonical policy for **all coding agents** (Cursor, Codex, Claude Code, Copilot, etc.). Cursor enforces this via `.cursor/rules/pr-safety.mdc` and publish hooks.

## Publishing

- **NEVER** create a branch, commit, push, or open a PR unless the user explicitly asks.
- **NEVER** invent author names, co-authors, reviewers, or assignees from git history, blame, comments, or code.
- Use only this repo's configured git identity (`git config user.name` / `user.email`).
- PR titles and bodies describe the change only — no attributing work to other people unless the user names them.
- Before `gh pr create`, show the draft title and body and wait for approval.
- Do not push to `main`. Do not force-push unless explicitly requested.
- Do not amend commits that have been pushed unless explicitly requested.

## Branches

- Default branch: `main`
- Naming: `{user}/{short-description}` or `feat/`, `fix/`, `refactor/`, `hotfix/` prefixes

## Commits

Conventional commits when the user asks for a commit:

- `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`

## Pull requests

When the user explicitly asks for a PR, the body must include these sections (enforced by CI when workflow is enabled):

- `## Plan`
- `## Approval`
- `## Changes`
- `## Tests`
- `## Review Notes`

Each section needs real content, not empty checklists.

## Security

- Never commit secrets, API keys, or credentials.
- Do not read or suggest committing `.env`, `.env.local`, or other env files with secrets.

## Human workflow reference

Code conventions: [coding-standards.md](coding-standards.md). Pre-push hook (if present): see repo `package.json` / CI config.
