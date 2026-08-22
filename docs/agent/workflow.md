# Workflow — the lifecycle and its two gates

Expands the summary table in [AGENTS.md](../../AGENTS.md). Skills come from several packs;
[skills.md](skills.md) says which one wins for each job.

## Default lifecycle

```mermaid
flowchart LR
  A[using-superpowers] --> A2[read pr-retro]
  A2 --> B[brainstorming / grill-me]
  B --> C[4 design doc — GATE]
  C --> D[5 TDD + codebase-design + stack skill]
  D --> E[6 independent-verification — GATE]
  E --> F[7 verify locally]
  F --> G[8 finish + append pr-retro]
  E -.gaps found.-> D
```

1. **Start** — `using-superpowers`; check [skills.md](skills.md).
2. **Learn** — grep [agent-learning/pr-retro.md](../../agent-learning/pr-retro.md) for the area you are about to touch (see below).
3. **Design** — `brainstorming` (greenfield) or `grill-me` (stress-test an existing design); state assumptions, present competing interpretations rather than picking one silently.
4. **Write or update the design doc** — [design-docs.md](design-docs.md). **Hard stop: the user verifies it before any code is written.** Update the existing doc for the area rather than adding a second one.
5. **Implement** — `test-driven-development` ([tdd.md](tdd.md) if the plugin is absent), plus `codebase-design` for module shape and the [stack quality skill](skills.md#tier-4--stack-skills-repo-specific-quality) for idiom. Match [coding-standards.md](coding-standards.md) and [domain-invariants.md](domain-invariants.md).
6. **Verify independently** — invoke [`independent-verification`](../../.claude/skills/independent-verification/SKILL.md): fresh-context sub-agents audit the diff against the design doc, standards, and coverage. Fix what they find, then re-run the affected axis.
7. **Verify locally** — targeted tests + build when appropriate; [testing.md](testing.md) and the [verification gate](tdd.md#the-verification-gate).
8. **Finish** — `finishing-a-development-branch`; PR **only if user explicitly asked** ([git-policy.md](git-policy.md)), with a new retro entry and the design doc linked from `## Plan`.

**Debugging is a mode, not a step** — enter it from anywhere something breaks, using `systematic-debugging` or `diagnosing-bugs` rather than ad-hoc guessing, then return to where you were.

Steps 4 and 6 are the two gates: nothing is coded before the design is verified, and nothing is called done before something other than the implementing session has looked at it. Step numbers match the table in [AGENTS.md](../../AGENTS.md) — keep them in sync when editing either.

## Learn from past PRs

[agent-learning/pr-retro.md](../../agent-learning/pr-retro.md) is this repo's learning log: one entry per PR recording the non-obvious thing that PR taught. It is an **input to new work**, not just a file you append to at the end.

Before writing code — and before finalizing a plan:

1. **Skim the newest ~5 entries.** Recent gotchas are the most likely to still bite.
2. **Search for the area you are touching**, using nouns from the task: route paths, table or column names, helper names, status strings, ticket IDs, feature words.

   ```bash
   grep -in -A4 'billing\|invoice' agent-learning/pr-retro.md
   grep -in -A4 'auth\|session\|token' agent-learning/pr-retro.md
   ```

3. **Act on hits.** Name the entry in the plan (or in chat) and let it change the approach — reuse the helper it points at instead of inventing a parallel one, and re-check the trap it describes before assuming it is gone.

Rules of use:

- **Entries are dated, not authoritative.** Verify the file, helper, or status name still exists before relying on it.
- **Fix stale entries in place**, in the same PR that disproves them.
- **Don't dump the whole log into context** — grep it.
- **A retro bullet is not a to-do list.** It informs how you do the current task; it does not expand scope.

Writing entries (required before every PR): [git-policy.md](git-policy.md#pr-retro).

## Multi-step work

- `subagent-driven-development` or `executing-plans` for large tasks
- `using-git-worktrees` for isolated experiments
- `requesting-code-review` to ask a human or another agent to look — distinct from step 6's
  `independent-verification`, which you run yourself and always

## Verification before completion

Two separate obligations, both required:

| | What | Where |
|---|------|-------|
| **Step 6** | Independent sub-agents audit the diff for gaps you can't see | [independent-verification](../../.claude/skills/independent-verification/SKILL.md) |
| **Step 7** | You run the commands and report evidence, not confidence | [the verification gate](tdd.md#the-verification-gate) |

Reporting rules (Verified vs Not verified) belong to [tdd.md](tdd.md#the-verification-gate);
traps that legitimately block local verification belong to [environment.md](environment.md).

## Policy overrides

| Pack default | Template override |
|--------------|-------------------|
| May offer PR at finish | PR only when user explicitly asks |
| Autonomous publish | Git publish gated ([git-policy.md](git-policy.md), Cursor hooks) |
| Broad TDD everywhere | Heavyweight test frameworks reserved for load-bearing flows ([testing.md](testing.md)) |
| `brainstorming` writes specs to `docs/superpowers/specs/` | Write specs to `specs/YYYY-MM-DD-<topic>-design.md` at repo root |
| Plan approval is advisory | Design doc approval is a **hard stop** before coding ([design-docs.md](design-docs.md)) |
| Self-review before finishing | Independent fresh-context sub-agents, not the implementing session |

User explicit instructions always win.

## Cursor vs other agents

- **Cursor:** Superpowers + `.cursor/rules/` + publish hooks
- **Other agents:** `AGENTS.md` + `docs/agent/`; no hooks — rely on [git-policy.md](git-policy.md)
