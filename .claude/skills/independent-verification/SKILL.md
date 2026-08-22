---
name: independent-verification
description: >-
  Spin off fresh-context sub-agents to independently verify a code change before
  claiming it done or opening a PR. Reviews the diff against the design doc,
  repo standards, and test coverage to find gaps the implementing session is
  blind to. Use after finishing any non-trivial change, when the user asks to
  double-check work, or before finishing a development branch.
---

# Independent verification

The session that wrote the code is the worst judge of it. It knows what it *meant*,
remembers why each shortcut was fine, and reads the diff through the plan it already
believes it followed. This skill spends fresh context to get an unbiased read.

**Independence is the whole point.** Sub-agents get the diff and the reference documents
— never your reasoning, your summary of what you did, or your assessment of what's risky.
Handing them your narrative reproduces your blind spots in a second voice.

If Matt Pocock's `code-review` skill is installed, invoke it for the Standards and Spec
axes and add the Gaps axis below. Otherwise run all three from here.

## When to run

- Before claiming a non-trivial change is complete
- Before `finishing-a-development-branch` or opening a PR
- After a long session where the plan drifted
- Whenever the user asks you to double-check, audit, or find gaps

Skip only for trivial, mechanical edits (copy changes, version bumps).

This is **session-time** verification, distinct from [Bugbot](../../../docs/agent/pr-review.md),
which runs at **PR time** against the pushed diff. Both exist because the cheapest bug to
fix is the one caught before the PR.

## Procedure

### 1. Pin the diff

```bash
git diff <merge-base-or-branch-point>...HEAD    # three-dot: change only, not upstream drift
```

Uncommitted work: `git diff HEAD` (and `git status` for untracked files — a missing test
file is invisible in a diff). Verify the diff is non-empty before spawning anything.

### 2. Gather references

- The design doc for this work ([design-docs.md](../../../docs/agent/design-docs.md))
- [coding-standards.md](../../../docs/agent/coding-standards.md) and
  [domain-invariants.md](../../../docs/agent/domain-invariants.md)
- [testing.md](../../../docs/agent/testing.md) for expected coverage by layer

### 3. Spawn the axes in parallel

One sub-agent per axis, each with the diff and only the references its axis needs. Cap
each at ~400 words so the reports stay usable.

| Axis | Brief |
|------|-------|
| **Standards** | Violations of documented standards (cite the file and line) and code smells — mysterious names, duplication, feature envy, data clumps, shallow modules. Separate hard breaches from judgment calls. Skip anything the linter already enforces. |
| **Spec** | Compare against the design doc. Requirements missing or partially implemented; behavior added that nobody asked for (scope creep); implementations that look wrong against the stated intent. Quote the design doc lines. |
| **Gaps** | What is *not* in the diff but should be. Untested branches and error paths; callers of a changed signature left unupdated; missing migration, config, env var, or feature flag; docs and types that drifted from behavior; a bugfix without a regression test. |

The Gaps axis is the one that pays for this skill. Standards and Spec ask "is what's here
right?" — Gaps asks "what's missing?", which is exactly what the implementing session
cannot see.

For a risky or security-relevant change, add a fourth adversarial sub-agent: *try to break
this — find the input, ordering, or permission that makes it misbehave.*

### 4. Report

Present each axis under its own heading, unmerged — flawless code implementing the wrong
thing and correct behavior violating every convention are different failures, and merging
them lets one mask the other. Never rank findings across axes.

Then decide, and say which:

- **Fix now** — real defects in this change. Fix them, then re-run the affected axis.
- **Note in `## Review Notes`** — judgment calls and pre-existing issues the change worsens.
- **Discard** — style preferences and speculation.

## Honesty rules

- **A clean report is a real outcome.** Do not manufacture findings to look thorough.
- **Do not defend the code to the sub-agents.** If a finding is wrong, say why in your
  own report — do not re-prompt until the axis agrees with you.
- Verify fixes by running the commands, not by asserting them
  ([tdd.md](../../../docs/agent/tdd.md#the-verification-gate)).
- Findings you chose not to fix belong in the PR body, not in silence.
