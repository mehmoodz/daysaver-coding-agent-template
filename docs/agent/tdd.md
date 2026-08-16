# TDD and verification — the harness-independent floor

Superpowers' `test-driven-development` and `verification-before-completion` skills are
the full treatment. **This file is what holds when the plugin isn't installed** — Codex,
plain Claude Code, Copilot, CI-run agents, or any harness without the marketplace. The
rules below are policy for this repo regardless of harness; the plugin adds depth, not
authority.

If the plugin *is* installed, invoke the skills — do not treat this page as a substitute.

## The Iron Law

```
NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST
```

Wrote code before the test? Delete it and implement fresh from the test. Not "keep as
reference", not "adapt it while writing tests" — that is testing after, which proves
nothing.

**Applies to:** new features, bug fixes, refactors, behavior changes.
**Ask before skipping:** throwaway prototypes, generated code, config files.

"Skip TDD just this once" is a rationalization, not an exception.

## Red → Green → Refactor

1. **RED** — one minimal test, clear name, one behavior, real code over mocks.
2. **Verify RED — mandatory.** Run it. Confirm it *fails*, not errors, and fails because
   the feature is missing rather than because of a typo. **A test you never watched fail
   is not evidence.** If it passes immediately, you are testing existing behavior.
3. **GREEN** — the simplest code that passes. No extra options, no YAGNI parameters.
4. **Verify GREEN — mandatory.** Test passes, other tests still pass, output pristine
   (no stray errors or warnings). Test fails? Fix the code, not the test.
5. **REFACTOR** — only once green. Remove duplication, improve names. No new behavior.

## Regression tests need the revert check

A regression test that has only ever passed proves nothing. Verify the full cycle:

```
write test → run (passes) → revert the fix → run (MUST FAIL) → restore fix → run (passes)
```

Bugfix PRs must include a test that fails without the fix. That is a P1 in
[adversarial PR review](pr-review.md) when missing.

## Tests ship in the same operation as the code

Do not finish the module and "add tests next". When you create a unit of behavior —
component, hook, route handler, service function — its test file is part of the same
change:

- ✅ Create the source file
- ✅ Create the test file, in [this repo's location convention](coding-standards.md#testing-conventions)
- ✅ Verify both exist before calling the task done

If you created the source without a test, stop and write the test before proceeding.

## The verification gate

Before claiming anything is complete, fixed, or passing:

```
1. IDENTIFY  — what command proves this claim?
2. RUN       — the full command, fresh, in this session
3. READ      — full output, exit code, failure count
4. VERIFY    — does the output actually confirm the claim?
5. ONLY THEN — make the claim, with the evidence
```

**If you have not run the command in this message, you cannot say it passes.** Report
**Verified** (command + result) separately from **Not verified** (blocked by env, secrets,
or deploy) — see [environment.md](environment.md) for traps that legitimately block
local verification.

| Claim | Requires | Not sufficient |
|-------|----------|----------------|
| Tests pass | Test output, 0 failures | An earlier run, "should pass" |
| Build succeeds | Build exit 0 | Linter passing, logs look fine |
| Bug fixed | Original symptom retested | Code changed, assumed fixed |
| Subagent finished | The diff, read | The agent's success report |
| Requirements met | Line-by-line against the plan | Tests passing |

Hedging words — "should", "probably", "seems to" — and satisfaction before evidence
("Done!", "Perfect!") are the signal that this gate was skipped.

## Where this is enforced

- [testing.md](testing.md) — what to test and at which layer
- [.cursor/BUGBOT.md](../../.cursor/BUGBOT.md) — missing failing-test on a bugfix is P1
- `## Tests` in the PR body — commands run and their results, per
  [git-policy.md](git-policy.md)
