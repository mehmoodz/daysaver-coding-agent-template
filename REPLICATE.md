# Replicate agent guardrails on any repo

Hand this document (or the bootstrap prompt below) to a coding agent.

## Architecture

```
AGENTS.md (<100 lines, entry)
    └── docs/agent/ (progressive disclosure)
.cursor/BUGBOT.md (Bugbot on every PR)
    └── .github/skills/adversarial-pr-review/ (orchestrator + references)
.cursor/rules + hooks (Cursor publish gate only)
```

**Principles:** agent-agnostic policy in `docs/agent/`; Cursor-only enforcement in `.cursor/`; Bugbot reads `BUGBOT.md` and follows markdown links; Superpowers is the primary implementation workflow.

## Bootstrap prompt (paste into coding agent)

```markdown
# Task: Bootstrap agent guardrails from daysaver-coding-agent-template

Clone or copy from https://github.com/mehmoodz/daysaver-coding-agent-template

Run scripts/bootstrap-from-template.sh in this repo OR copy:
- docs/agent/
- .cursor/
- .github/workflows/pr-template-check.yml
- .github/skills/adversarial-pr-review/
- .claude/skills/adversarial-pr-review/
- scripts/install-github-review-skills.sh
- AGENTS.md.template → AGENTS.md (customize)

Customize for THIS repo:
- Project name, description, stack
- Repo layout table (code paths only)
- Commands: install, test, build, dev
- docs/agent/coding-standards.md
- docs/agent/project-domains.md (business-specific review gates)
- .cursor/BUGBOT.md routing table (if not Next.js/React)

Universal policies (do not weaken):
- NEVER commit/push/PR unless user explicitly asks
- NEVER invent authors, co-authors, reviewers, assignees
- PR sections: ## Plan, ## Approval, ## Changes, ## Tests, ## Review Notes
- Superpowers: brainstorm → plan → approval → TDD → verify
- Bugbot P0-P3 with evidence; attack hypothesis before checklists

Wait for plan approval before editing. Do not commit unless asked.
```

## Per-repo customization

| File | Customize |
|------|-----------|
| `AGENTS.md` | Always |
| `project-domains.md` | Always — your business rules |
| `coding-standards.md` | Stack, ORM, forms |
| `testing.md` | Test commands, E2E tool |
| `BUGBOT.md` routing | Non–Next.js stacks |
| Composed skills | Skip if not React/Next |

## Bugbot severity (copy verbatim)

| Level | Gate | Definition |
|-------|------|------------|
| P0 | BLOCK | Traced security/data/outage path from this diff |
| P1 | REQUEST CHANGES | Regression, missing test, PR template violation |
| P2 | Note | Defensive gap not introduced here |
| P3 | Omit | Style, speculation, pre-existing debt |

## Rollout checklist

- [ ] `AGENTS.md` + `CLAUDE.md` → `AGENTS.md`
- [ ] `docs/agent/git-policy.md`
- [ ] `.cursor/BUGBOT.md` + orchestrator
- [ ] `project-domains.md` filled in
- [ ] Cursor rules + publish hook
- [ ] `pr-template-check.yml`
- [ ] Bugbot enabled in dashboard
- [ ] Test PR — Bugbot comments with structured findings
