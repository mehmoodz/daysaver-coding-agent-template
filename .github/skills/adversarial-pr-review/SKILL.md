---
name: adversarial-pr-review
description: >-
  Adversarial PR review orchestrator. Default playbook for Cursor Bugbot on
  every PR. Routes changed files to stack-specific references, composes with
  Vercel/shadcn skills when installed, enforces PR template and evidence-based
  P0-P3 findings.
---

# Adversarial PR Review (orchestrator)

**Goal:** Break the PR before merge. Find missing requirements, untested regressions, auth/cache holes, and plan drift.

**Default:** Cursor **Bugbot** via [.cursor/BUGBOT.md](../../../.cursor/BUGBOT.md). Local `/review-bugbot` uses same playbook as `Custom Instructions`.

## Severity (P0–P3)

| Level | Merge gate | Definition |
|-------|------------|------------|
| **P0** | BLOCK | Exploitable security, authz bypass, secrets/PII leak, data loss, outage — **traced path** from this diff |
| **P1** | REQUEST CHANGES | Confirmed regression, missing required test, PR template violation, plan drift |
| **P2** | Note | Defensive hardening gap **not** introduced by this PR |
| **P3** | Omit | Style, speculation, pre-existing issues |

Every P0/P1: file citation + executable path + test gap.

## Phase 0 — Context

```bash
.github/skills/adversarial-pr-review/scripts/pr-review-context.sh [PR_NUMBER]
```

Read PR body sections, full diff, config delta (`package.json`, lockfile, tsconfig, framework config, middleware, migrations, env schema).

## Phase 1 — Attack hypothesis

1. Worst incident if this ships?
2. New public surfaces reachable?
3. Authz assumptions?
4. Cache/serialization risks?
5. Missing regression test?

## Phase 2 — Route references

| Diff touches | Load |
|--------------|------|
| App routes, middleware, config, env, jobs | [nextjs-vercel.md](references/nextjs-vercel.md) |
| `*.ts`, `*.tsx` | [typescript-react.md](references/typescript-react.md) |
| UI components, forms | [shadcn-accessibility.md](references/shadcn-accessibility.md) |
| Business logic | [project-domains.md](references/project-domains.md) |
| UI/UX | `.github/skills/web-design-guidelines/` (if installed) |
| React perf | `.github/skills/vercel-react-best-practices/` (if installed) |
| Composition, server/client split | `.github/skills/vercel-composition-patterns/` (if installed) |

Install composed skills: `scripts/install-github-review-skills.sh`

## Phase 3 — Repo gates

- PR template sections with substance ([git-policy](../../../docs/agent/git-policy.md))
- Plan vs diff alignment
- Tests per [testing.md](../../../docs/agent/testing.md)

## Phase 4 — Report

Verdict: `BLOCK` | `REQUEST CHANGES` | `APPROVE WITH NOTES`

Findings P0 → P1 → P2. Omit P3.

## Integration

| Layer | Tool |
|-------|------|
| Bugbot | `.cursor/BUGBOT.md` |
| Superpowers | `requesting-code-review`, `verification-before-completion` |

## Do not

- Approve without reading full diff for application source changes
- Report style or unrelated legacy debt
- Merge/push unless user asks
