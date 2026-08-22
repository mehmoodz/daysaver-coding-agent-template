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

When the user explicitly asks for a PR, the body must include these sections (enforced by CI when the workflow is enabled):

- `## Plan`
- `## Approval`
- `## Changes`
- `## Tests`
- `## Review Notes`

Each section needs real content, not empty checklists. The scaffold lives in
[.github/pull_request_template.md](../../.github/pull_request_template.md) — fill it in
before running `gh pr create`, not after CI fails.

## PR retro

The retro log is a loop: **read it before coding, append to it before the PR.**

**Write (required):** before opening every PR, append one short entry to
[agent-learning/pr-retro.md](../../agent-learning/pr-retro.md): the most useful,
non-obvious thing learned while doing the work (a gotcha, a wrong assumption
corrected, hard-won repo-specific context). 1-3 bullets, newest entry at the top,
in the same commit as the PR's changes. This is a process requirement for every
PR, not optional polish — skip it only when a PR genuinely taught nothing new.

Write entries for the next agent: name the file, helper, table, or status string
involved, so the entry is findable by `grep`.

**Read (required for non-trivial work):** grep the same log for the area you are
about to change before you plan or implement. Recipe and rules of use:
[workflow.md](workflow.md#learn-from-past-prs).

## Security

- Never commit secrets, API keys, or credentials.
- Do not read or suggest committing `.env`, `.env.local`, or other env files with secrets.
- Repo-specific hard boundaries (tenant isolation, authz, PII, money): [domain-invariants.md](domain-invariants.md).

## Human workflow reference

Code conventions: [coding-standards.md](coding-standards.md). Pre-push hook (if present): see repo `package.json` / CI config.
