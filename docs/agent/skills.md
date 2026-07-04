# Skills routing

## Tier 1 — Superpowers (primary)

Install in Cursor: `/add-plugin superpowers`

Invoke `using-superpowers` every session. Process skills before implementation:

| Skill | When |
|-------|------|
| `brainstorming` | Non-trivial features |
| `writing-plans` | Before multi-file work |
| `test-driven-development` | New behavior |
| `systematic-debugging` | Bugs |
| `verification-before-completion` | Before claiming done |
| `requesting-code-review` | After major tasks |
| `finishing-a-development-branch` | End of branch |

## Tier 2 — Stack plugins

Install per stack (Cursor plugins / MCP). Examples for Next.js repos:

- `nextjs`, `shadcn`, `react-best-practices`, `auth`, `deployments-cicd`

## Tier 3 — Project skills

Path: `.claude/skills/` (on-demand playbooks)

| Skill | Purpose |
|-------|---------|
| `adversarial-pr-review` | Bugbot playbook pointer — `.cursor/BUGBOT.md` |

Add repo-specific skills here (seed scripts, domain QA, etc.).

## Bugbot composed skills

Installed under `.github/skills/` via `scripts/install-github-review-skills.sh` (Next.js/React):

- `vercel-react-best-practices`, `vercel-composition-patterns`, `next-best-practices`, `web-design-guidelines`, `shadcn`

Orchestrator routes diff to these + local references in `adversarial-pr-review/references/`.
