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

## Install composed skills (Next.js/React)

```bash
./scripts/install-github-review-skills.sh
```

## References (local, deterministic)

- [nextjs-vercel.md](../../.github/skills/adversarial-pr-review/references/nextjs-vercel.md)
- [typescript-react.md](../../.github/skills/adversarial-pr-review/references/typescript-react.md)
- [shadcn-accessibility.md](../../.github/skills/adversarial-pr-review/references/shadcn-accessibility.md)
- [project-domains.md](../../.github/skills/adversarial-pr-review/references/project-domains.md)

## Severity

| Level | Merge gate |
|-------|------------|
| P0 Critical | BLOCK |
| P1 Important | REQUEST CHANGES |
| P2 Minor | Note |
| P3 Nit | Omit |

## CI companion

`.github/workflows/pr-template-check.yml` validates required PR body sections.
