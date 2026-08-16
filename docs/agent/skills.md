# Skills routing

Invoke skills **before** acting. Precedence: user explicit instructions override skills; skills override default agent behavior.

Several packs below overlap deliberately — see [Resolving overlap](#resolving-overlap) before invoking two skills for the same job.

## Tier 1 — Superpowers (process spine)

Install in Cursor: `/add-plugin superpowers`. Claude Code: `/plugin install superpowers@claude-plugins-official`. Harnesses with no plugin system (Codex, Copilot, CI agents) get no skills at all — [tdd.md](tdd.md) and these docs are the whole policy there, which is why they are written to stand alone.

Invoke `using-superpowers` every session. Process skills before implementation:

| Skill | When |
|-------|------|
| `brainstorming` | Non-trivial features — feeds the [design doc](design-docs.md) |
| `writing-plans` | Before multi-file work |
| `test-driven-development` | New behavior — RED, verify RED, GREEN, refactor |
| `systematic-debugging` | Bugs |
| `verification-before-completion` | Before claiming done |
| `executing-plans` / `subagent-driven-development` | Large or batched work |
| `dispatching-parallel-agents` | Independent work fanned out |
| `using-git-worktrees` | Isolated branch work |
| `requesting-code-review` / `receiving-code-review` | After major tasks / on feedback |
| `writing-skills` | Authoring new project skills |
| `finishing-a-development-branch` | End of branch |

**When the plugin is not installed**, the discipline is still repo policy — [tdd.md](tdd.md) carries the load-bearing rules (Iron Law, verify-RED, the verification gate) so the workflow does not silently degrade to default agent behavior. Skills evolve; read the current version rather than working from memory.

## Tier 2 — Karpathy guidelines (always-on coding discipline)

[multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) — one skill, **`karpathy-guidelines`**, holding four dispositions rather than a workflow. They apply to **every** change, alongside whatever else is invoked.

```
/plugin marketplace add forrestchang/andrej-karpathy-skills   # required first — not in the default marketplace
/plugin install andrej-karpathy-skills@karpathy-skills
```

Cursor: copy their `.cursor/rules/karpathy-guidelines.mdc` into this repo's `.cursor/rules/` (not shipped here). Any other harness: vendor their `CLAUDE.md`. The four rows below are the substance — if you cannot install the pack, they still apply.

| Discipline | Rule |
|------------|------|
| **Think Before Coding** | State assumptions explicitly; surface confusion; present multiple interpretations; push back on unclear requests → the [design doc gate](design-docs.md) |
| **Simplicity First** | Minimum necessary code; no speculative features; no unasked abstractions |
| **Surgical Changes** | Change only what the request requires; preserve surrounding style; remove only what your change made obsolete |
| **Goal-Driven Execution** | Turn the request into measurable success criteria; verify at checkpoints; loop until confirmed |

North star: **every changed line traces directly to the user's request.** This is the same rule as "minimal diff" in [coding-standards.md](coding-standards.md) — Karpathy's version is the one to quote when tempted to drive-by refactor.

## Tier 3 — Matt Pocock skills (engineering workflow)

[mattpocock/skills](https://github.com/mattpocock/skills) — small, composable, model-agnostic.

```
claude plugins install mattpocock-skills      # Claude Code
npx skills@latest add mattpocock/skills       # Codex and others (editable)
```

Run `/setup-matt-pocock-skills` once per repo before the rest.

| Skill | When | Invocation |
|-------|------|------------|
| `codebase-design` | **Every non-trivial code change** — deep modules, seam placement ([architecture](coding-standards.md#architecture)) | model |
| `code-review` | Two-axis review (Standards + Spec) via parallel sub-agents | model |
| `diagnosing-bugs` | Bug work — minimize, hypothesize, instrument, fix, regression-test | model |
| `domain-modeling` | Vocabulary and domain shape are unclear | model |
| `research` | Questions needing primary sources, cited | model |
| `prototype` | A design question a throwaway build would answer faster than argument | model |
| `grill-me` / `grill-with-docs` | Interrogate a design until no branch is unresolved — before the design doc | `/grill-me` |
| `to-spec` / `to-tickets` | Turn an agreed design into a spec or tracer-bullet tickets | `/to-spec` |
| `improve-codebase-architecture` | Periodic entropy sweep — not per-task | `/improve-codebase-architecture` |
| `resolving-merge-conflicts` | Conflict resolution by intent, hunk by hunk | model |
| `writing-for-agents` | Editing `AGENTS.md`, `docs/agent/`, or any skill in this repo | model |

## Tier 4 — Stack skills (repo-specific quality)

**Every coding task invokes the quality skill for the stack it touches** — architecture discipline is stack-agnostic, but idiom is not. The `onboard-repo` skill fills this table during setup; if a row is still a placeholder, run it. Install per stack (Cursor plugins / marketplace):

| Stack | Skills |
|-------|--------|
| Next.js / React (example — replace if not your stack) | `nextjs`, `react-best-practices`, `shadcn`, `auth`, `deployments-cicd` |
| {{STACK_NAME}} | {{STACK_SKILLS}} |

Customize this table for the repo. If no skill exists for your stack, [coding-standards.md](coding-standards.md) is the substitute — keep it specific enough to be one.

## Tier 5 — Project skills

Path: `.claude/skills/` (repo-local playbooks)

| Skill | Purpose |
|-------|---------|
| `onboard-repo` | One-time setup — detect the stack, fill placeholders, write stack standards and review references |
| `independent-verification` | Fresh-context sub-agents audit the change before done/PR |
| `adversarial-pr-review` | Bugbot playbook pointer — `.cursor/BUGBOT.md` |

Add repo-specific skills here (seed scripts, domain QA, release steps).

## Resolving overlap

The packs cover some of the same ground. Pick one per job — running two is wasted context and produces contradictory framing.

| Job | Use | Not |
|-----|-----|-----|
| TDD loop | Superpowers `test-driven-development` (the spine of this repo's workflow) | Matt Pocock `tdd` — equivalent; use it instead only if Superpowers is unavailable |
| Debugging | Superpowers `systematic-debugging` **or** `diagnosing-bugs` — either, not both | — |
| Pre-PR review | Project `independent-verification`, which delegates to `code-review` when installed | Invoking `code-review` separately as well |
| Design interrogation | `brainstorming` for greenfield; `grill-me` when a design exists and needs stress-testing | — |
| Module design | `codebase-design` | — |

## Priority when several apply

1. Process skills (brainstorming, grilling, debugging) — set the approach
2. Karpathy dispositions — always on, constrain everything below
3. Implementation skills (TDD, `codebase-design`)
4. Stack skills
5. Project domain skills

## Writing project skills

- **Frontmatter `description` decides whether the skill is found** — name the triggers ("Use when creating components, forms, API routes"), not just the topic.
- **Mark expensive or interactive skills user-invoke-only** with `disable-model-invocation: true` (browser QA, seed scripts, anything mutating shared state).
- **Point at repo paths, don't restate them** — a skill duplicating `docs/agent/` drifts.
- **One skill per workflow**, not per topic. Use `writing-for-agents` when authoring.

## Bugbot composed skills

Installed under `.github/skills/` via `scripts/install-github-review-skills.sh` (Next.js/React):

- `vercel-react-best-practices`, `vercel-composition-patterns`, `next-best-practices`, `web-design-guidelines`, `shadcn`

Orchestrator routes the diff to these plus local references in `adversarial-pr-review/references/`.

## Telemetry

Superpowers optional telemetry: `SUPERPOWERS_DISABLE_TELEMETRY=1` to disable.
