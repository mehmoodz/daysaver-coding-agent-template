# Design docs — required before coding

**No non-trivial code without a written design that the user has verified.** Not a plan
in chat that scrolls away, not a mental model — a file in the repo, reviewed before
implementation starts.

Design first is cheap; the alternative is discovering the design by writing the wrong
code and rewriting it. It also gives the [independent verification](../../.claude/skills/independent-verification/SKILL.md)
pass something to check the diff *against* — without a design doc, the Spec axis has no
reference and can only say "this code does what this code does".

## When required

**Required** for anything touching more than one file, changing a data shape or public
interface, adding a dependency, or affecting [domain invariants](domain-invariants.md).

**Not required** for typo and copy changes, version bumps, config tweaks, or a one-line
fix with an obvious cause. Say which you judged it to be, so the user can disagree cheaply.

Between the two, write the doc. A design that takes ten minutes is not the expensive part
of the task.

## Update before you create

Check `specs/` for an existing design covering this area **first**. If one exists, update
it — supersede the section, note what changed and why. A second doc describing the same
subsystem differently is worse than no doc: the next agent will read the stale one.

```bash
ls specs/ && grep -ril '<subsystem>' specs/
```

## Location and naming

```
specs/YYYY-MM-DD-<topic>-design.md
```

Repo root, committed with the work. (This overrides Superpowers `brainstorming`, which
defaults to `docs/superpowers/specs/`.)

## What it contains

Short and decision-dense. A design doc nobody reads has failed; length is not rigor.

| Section | Content |
|---------|---------|
| **Problem** | What's broken or missing, and for whom. Include the evidence — ticket, log, user report. |
| **Assumptions** | What you are taking as true but have not verified. **State these explicitly** — unstated assumptions are where designs fail silently. |
| **Approach** | The design. Data shapes, interfaces, control flow. Name real files, helpers, tables, and routes. |
| **Alternatives** | What else you considered and why you rejected it. One line each. Prevents re-litigating the choice three PRs later. |
| **Test plan** | Which behaviors get covered at which layer ([testing.md](testing.md)). |
| **Risks / rollback** | What breaks if this is wrong, and how to undo it. |
| **Open questions** | Anything needing a human decision — call these out rather than resolving them by guessing. |

Grep [agent-learning/pr-retro.md](../../agent-learning/pr-retro.md) for the area before
writing the doc, and fold what you find into Assumptions and Risks.

## Verify before coding

The doc is a **gate**, not a formality:

1. **Present it and ask for approval.** Name the assumptions and open questions directly.
   Do not bury them at the bottom and treat silence as agreement.
2. **Surface confusion instead of resolving it yourself.** If the request has more than
   one reasonable reading, present the readings — do not pick one quietly and build it.
3. **Push back on requests that look wrong.** State the concern in a sentence or two. If
   the user reaffirms, that is their decision — build it as asked and note the concern in
   the doc.
4. **Wait for approval before implementation.** This is the first of the workflow's two gates; the second is [independent verification](../../.claude/skills/independent-verification/SKILL.md) before anything is called done.

Skills that do this well: Superpowers `brainstorming` and `writing-plans`; Matt Pocock
`grill-me` / `grill-with-docs` (interrogates every unresolved branch), `to-spec`,
`domain-modeling`; the Karpathy *Think Before Coding* discipline.

## Keep it true

The design is a live document, not a historical artifact:

- Reality diverges during implementation? **Update the doc in the same PR** and say what
  changed. A silently-outdated design is worse than none.
- A divergence that changes scope or user-visible behavior goes back to the user before
  you continue coding.
- Link the design doc from the PR's `## Plan` section ([git-policy.md](git-policy.md)) —
  that is what makes the plan-vs-diff review in [Bugbot](pr-review.md) possible.
