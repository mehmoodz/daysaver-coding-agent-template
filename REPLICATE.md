# Replicate agent guardrails on any repo

Hand this document (or the bootstrap prompt below) to a coding agent.

## Architecture

```
AGENTS.md (<100 lines, entry)
    └── docs/agent/ (progressive disclosure)
agent-learning/pr-retro.md (read before coding, append before PR)
.cursor/BUGBOT.md (Bugbot on every PR)
    └── .github/skills/adversarial-pr-review/ (orchestrator + references)
.cursor/rules + hooks + settings.json (Cursor enforcement + plugin enablement)
.github/pull_request_template.md + pr-template-check.yml (PR body contract)
```

**Principles:** agent-agnostic policy in `docs/agent/`; Cursor-only enforcement in `.cursor/`; Bugbot reads `BUGBOT.md` and follows markdown links; Superpowers is the primary implementation workflow; the repo accumulates its own gotchas in `agent-learning/`.

## Bootstrap prompt (paste into coding agent)

```markdown
# Task: Bootstrap agent guardrails from daysaver-coding-agent-template

Clone or copy from https://github.com/mehmoodz/daysaver-coding-agent-template

Run scripts/bootstrap-from-template.sh in this repo OR copy:
- docs/agent/
- agent-learning/pr-retro.md (do not overwrite if it already has entries)
- .cursor/
- .github/workflows/pr-template-check.yml
- .github/pull_request_template.md
- .github/skills/adversarial-pr-review/
- .claude/skills/           (onboard-repo, independent-verification, adversarial-pr-review)
- specs/                    (empty dir for design docs)
- scripts/install-github-review-skills.sh
- AGENTS.md.template → AGENTS.md (customize)
- .gitignore                (must contain `.agents/` — the skills installer's cache)

Then run the /onboard-repo skill (.claude/skills/onboard-repo/) — it detects the
stack, fills or deletes every placeholder, writes stack-specific standards and
review references, boots the app to record env traps, and verifies by running
the commands it wrote. If you cannot invoke skills in this harness, follow that
SKILL.md as a checklist manually. It covers:
- Project name, description, stack; repo layout; install/test/build/dev commands
- docs/agent/coding-standards.md — stack idiom, test location
- docs/agent/domain-invariants.md (hard boundaries — or delete it AND its links)
- docs/agent/environment.md (env vars, boot traps, optional services)
- The five Next.js-flavored review files, if this is not a React repo

Universal policies (do not weaken):
- NEVER commit/push/PR unless user explicitly asks
- NEVER invent authors, co-authors, reviewers, assignees
- PR sections: ## Plan, ## Approval, ## Changes, ## Tests, ## Review Notes
- Read agent-learning/pr-retro.md before coding; append an entry before every PR
- Superpowers: brainstorm → plan → approval → TDD → verify
- TDD floor holds without the plugin: failing test first, watch it fail, no completion claim without a fresh command run (docs/agent/tdd.md)
- Design doc in specs/ written and user-verified BEFORE any non-trivial code
- independent-verification sub-agents audit the diff (Standards / Spec / Gaps) before done or PR
- codebase-design + the stack quality skill on every non-trivial change
- Balanced test pyramid: lowest layer that catches the failure; E2E needs justification
- Bugbot P0-P3 with evidence; attack hypothesis before checklists

Wait for plan approval before editing. Do not commit unless asked.
```

## Per-repo customization

## Placeholders — every `{{TOKEN}}` in the template

Grep for leftovers before you call the setup done: `grep -rn '{{' . --exclude-dir=.git`

| Placeholder | Lives in | Fill with |
|-------------|----------|-----------|
| `{{PROJECT_NAME}}`, `{{ONE_LINE_DESCRIPTION}}`, `{{STACK_SUMMARY}}` | `AGENTS.md` | Repo identity |
| `{{SOURCE_ROOT}}`, `{{TEST_ROOT}}` | `AGENTS.md` | Code and test paths |
| `{{INSTALL_CMD}}`, `{{DEV_CMD}}`, `{{TEST_CMD}}`, `{{BUILD_CMD}}` | `AGENTS.md`, `docs/agent/testing.md` | Real commands |
| `{{STACK_SKILLS}}` | `AGENTS.md`, `docs/agent/skills.md` | Your stack's quality skills |
| `{{STACK_NAME}}` | `docs/agent/skills.md` | Your stack's name, in the Tier 4 table |
| `{{PROJECT_SKILLS}}` | `AGENTS.md` | Repo-local `.claude/skills/` entries |
| `{{TEST_LOCATION}}` | `docs/agent/coding-standards.md` | e.g. colocated `__tests__/`, `*_test.go` |
| `{{INVARIANT_SUMMARY_LINE}}`, `{{INVARIANT_AREAS}}` | `AGENTS.md` | Your hard boundaries — or delete those lines and `domain-invariants.md` |
| `{{GATE_1}}`–`{{GATE_4}}`, `{{DOMAIN_AREA_1}}`/`_2`, `{{PATH_GLOB_1}}`/`_2`, `{{CRITICAL_FLOW_1}}`/`_2`, `{{AUTH_PATHS}}`, `{{SCHEMA_PATHS}}`, `{{JOBS_PATHS}}` | `.github/skills/adversarial-pr-review/references/project-domains.md` | Review-time business rules and the paths Bugbot treats as sensitive |

## Per-repo customization

| File | Customize |
|------|-----------|
| `AGENTS.md` | Always |
| `project-domains.md` | Always — your business rules (review time) |
| `domain-invariants.md` | Always — hard boundaries (build time), or delete |
| `environment.md` | Always — what a fresh cloud agent needs to boot the app |
| `coding-standards.md` | Stack, ORM, forms |
| `testing.md` | Test commands, E2E tool, reserved frameworks |
| `agent-learning/pr-retro.md` | Seed only — grows per PR, never overwrite |
| `BUGBOT.md` routing | Non–Next.js stacks |
| Composed skills | Skip if not React/Next |

## Bugbot severity

P0 BLOCK / P1 REQUEST CHANGES / P2 Note / P3 Omit. **Copy the definitions from
`.cursor/BUGBOT.md` — do not retype them here.** That file is what Bugbot loads, so a
paraphrase in this doc drifts out of sync the first time the real table is edited.

## Rollout checklist

- [ ] `AGENTS.md` + `CLAUDE.md` → `AGENTS.md`
- [ ] `docs/agent/git-policy.md`
- [ ] `.cursor/BUGBOT.md` + orchestrator
- [ ] `project-domains.md` filled in
- [ ] `domain-invariants.md` filled in or deleted
- [ ] `environment.md` filled in (verified on a fresh machine, not guessed)
- [ ] `agent-learning/pr-retro.md` present
- [ ] `specs/` exists; design-doc gate understood by the team
- [ ] `.claude/skills/` present — `onboard-repo`, `independent-verification`, `adversarial-pr-review`
- [ ] `/onboard-repo` run (or its SKILL.md followed by hand), and its report reviewed
- [ ] Seeded example entry deleted from `agent-learning/pr-retro.md`
- [ ] Skill packs installed (superpowers, mattpocock, karpathy) + Tier 4 stack table filled
- [ ] Cursor rules + publish hook + `settings.json`
- [ ] `.gitignore` contains `.agents/` (bootstrap adds it; check if you copied by hand)
- [ ] `pr-template-check.yml` **and** `.github/pull_request_template.md`
- [ ] Bugbot enabled in dashboard
- [ ] Test PR — Bugbot comments with structured findings, PR Template Check passes
