# Adversarial PR review

**Default on every PR** via Cursor **Bugbot** + [.cursor/BUGBOT.md](../../.cursor/BUGBOT.md).

## Canonical paths

| Path | Role |
|------|------|
| [.cursor/BUGBOT.md](../../.cursor/BUGBOT.md) | Bugbot entry — always loaded on PR review |
| [.github/skills/adversarial-pr-review/SKILL.md](../../.github/skills/adversarial-pr-review/SKILL.md) | Full orchestrator |

## Enable Bugbot (one-time)

1. [Cursor dashboard](https://cursor.com/dashboard) → **Bugbot** → connect GitHub → enable repo
2. Automatic on every PR update (or `cursor review` / `bugbot run` on demand)
3. Optional: require `Cursor Bugbot` check in branch protection

Bugbot reads `.cursor/BUGBOT.md` and follows markdown links to reference files.

## Local review (`/review-bugbot`)

```text
Custom Instructions: Follow .cursor/BUGBOT.md and .github/skills/adversarial-pr-review/SKILL.md entirely. P0-P3 severity, attack hypothesis first, route references by changed files, evidence only.
```

## Install composed skills (Next.js/React only — skip and delete for other stacks)

```bash
./scripts/install-github-review-skills.sh
```

## References (local, deterministic)

`project-domains.md` applies to every repo; the other three ship as Next.js/React examples — **replace them with your stack's equivalents** and update the routing table in `.cursor/BUGBOT.md` to match.

- [project-domains.md](../../.github/skills/adversarial-pr-review/references/project-domains.md) — your business rules
- [nextjs-vercel.md](../../.github/skills/adversarial-pr-review/references/nextjs-vercel.md) *(example)*
- [typescript-react.md](../../.github/skills/adversarial-pr-review/references/typescript-react.md) *(example)*
- [shadcn-accessibility.md](../../.github/skills/adversarial-pr-review/references/shadcn-accessibility.md) *(example)*

## Severity

P0 BLOCK / P1 REQUEST CHANGES / P2 Note / P3 Omit. Definitions and evidence requirements
live in [.cursor/BUGBOT.md](../../.cursor/BUGBOT.md) — that file is canonical because it is
what Bugbot actually loads. Do not restate the table here; it will drift.

## Before the PR

Bugbot reviews the pushed diff. Session-time gaps are cheaper to catch earlier — run
[independent-verification](../../.claude/skills/independent-verification/SKILL.md) before
opening the PR, not instead of Bugbot.

## CI companion

`.github/workflows/pr-template-check.yml` validates required PR body sections.
