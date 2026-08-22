# Adversarial PR review (Bugbot)

**Goal:** Break the PR before merge. Evidence-based findings only — no style nits, speculation, or pre-existing debt outside the diff.

Read the full orchestrator: [.github/skills/adversarial-pr-review/SKILL.md](../.github/skills/adversarial-pr-review/SKILL.md)

## Severity (P0–P3)

| Level | Merge gate | Definition |
|-------|------------|------------|
| **P0** | BLOCK | Exploitable security flaw, authz bypass, secrets/PII leak, data loss, or production outage with a **traced executable path** from this diff |
| **P1** | REQUEST CHANGES | Confirmed regression from this diff, missing required test for changed behavior, PR template violation, plan drift with user impact |
| **P2** | Note | Missing defensive hardening **not** introduced by this PR |
| **P3** | **Omit** | Style, naming taste, speculation, unrelated legacy issues |

Every P0/P1 finding **must** include: file + line, executable path (request → handler → data → response), and the test that would catch it.

## Procedure (every review)

1. **Attack hypothesis** — From changed files only: worst incident, new public surfaces, authz assumptions, cache/serialization risks, missing regression test.
2. **Route references** — Load only what the diff touches. Do not shallow-tick every checklist.
3. **PR template** — Substantive `## Plan`, `## Approval`, `## Changes`, `## Tests`, `## Review Notes` ([git-policy](../docs/agent/git-policy.md)). Missing → P1.
4. **Plan vs diff** — Read the design doc linked from `## Plan` (`specs/`). Flag files not in it; design items without code/test evidence; behavior in the diff that no design or request asked for.
5. **Tests** — Bugfix needs failing-without-fix test. New components/API routes need tests or justified omission ([testing](../docs/agent/testing.md)).
6. **Config delta** — If deps, lockfile, tsconfig, framework config, middleware, migrations, or env schema changed, inspect explicitly.
7. **Retro entry** — PR must add an entry to `agent-learning/pr-retro.md` ([git-policy](../docs/agent/git-policy.md)). Missing → P2, unless the PR body says what it would have said.

## Route changed files

| Diff touches | Read |
|--------------|------|
| App routes, middleware, framework config, env, jobs | [nextjs-vercel](../.github/skills/adversarial-pr-review/references/nextjs-vercel.md) |
| `*.ts`, `*.tsx` logic/hooks | [typescript-react](../.github/skills/adversarial-pr-review/references/typescript-react.md) |
| UI components, forms, dialogs | [shadcn-accessibility](../.github/skills/adversarial-pr-review/references/shadcn-accessibility.md) |
| **Project business logic** | [project-domains](../.github/skills/adversarial-pr-review/references/project-domains.md) |
| UI/UX, layout | `.github/skills/web-design-guidelines/` |
| React perf | `.github/skills/vercel-react-best-practices/` |
| Component composition, server/client split | `.github/skills/vercel-composition-patterns/` |
| Next.js patterns | `.github/skills/next-best-practices/` |
| shadcn | `.github/skills/shadcn/` |

The last five are **composed skills** — present only after `scripts/install-github-review-skills.sh`
has run. Check the path exists before loading; skip the row if it doesn't.

**Before reviewing UI primitives:** check `package.json` / `components.json` for Radix vs Base UI — do not assume.

## Security

Treat Route Handlers, Server Actions, and webhooks as **public endpoints**. Authz inside each mutation. [OWASP Cheat Sheets](https://cheatsheetseries.owasp.org/).

**Domain invariants:** a diff that introduces or worsens a violation of [domain-invariants](../docs/agent/domain-invariants.md) (tenant isolation, authz, PII exposure, money/idempotency) is **P0**. Mirrored for review routing in [project-domains](../.github/skills/adversarial-pr-review/references/project-domains.md).

## Do not

- Flag pre-existing issues outside the diff unless this PR worsens them
- Treat missing hardening as P0/P1 unless this PR introduces the vulnerability
- Approve source changes without reading the full diff
- Report P3/style findings
