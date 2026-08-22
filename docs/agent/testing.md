# Testing — what to test, at which layer

One of three testing docs, split by owner ([the full map](README.md#which-file-owns-what)):

- **[tdd.md](tdd.md)** — *how* tests get written: Iron Law, verify-RED, the verification gate
- **This file** — *which layer* a behavior belongs at, and how the pyramid stays balanced
- **[coding-standards.md](coding-standards.md#testing-conventions)** — where test files physically live in this repo, and what they must cover

## Pyramid — balanced, not top-heavy or bottom-heavy

Coverage is a **shape**, not a number. A suite that is all unit tests passes while the
system is broken at the seams; a suite that is all E2E is slow, flaky, and tells you
something failed without telling you where.

| Layer | Covers | Rough share | Cost |
|-------|--------|-------------|------|
| **Unit** | Pure logic, validators, utilities, reducers | ~60-70% | ms, no I/O |
| **Integration / API** | Route handlers, service layer, DB contracts, module seams | ~20-30% | seconds |
| **Component** | UI behavior of changed components — interaction, validation, a11y | with the component | seconds |
| **E2E** | Load-bearing user journeys only | a handful, ~5% | minutes, flaky |

Treat the shares as a smell test, not a quota. Nobody should add a unit test to hit a ratio.

**Which layer does this behavior belong at?** Push each test to the *lowest* layer that
can actually catch the failure:

- Logic that can be wrong on its own → **unit**
- Two pieces that can disagree about a contract (handler ↔ service, service ↔ schema, module ↔ its seam) → **integration**. This is the layer teams under-invest in, and where `codebase-design` seams pay off — a deep module with a small interface is cheap to test here.
- Something a user does, end to end, that would be a headline if broken → **E2E**

**E2E has a budget.** Each one is a standing maintenance cost. Adding one means naming the
journey it protects and why a lower layer can't catch it — in the PR's `## Tests` section.
When an E2E test and an integration test would both catch a bug, write the integration test.

Every layer above unit is only as good as its seams: if a behavior can't be tested without
booting the whole app, that's a design signal, not a testing problem.

## Rules

- Tests ship in the **same operation** as the code they cover — not "next PR" ([tdd.md](tdd.md#tests-ship-in-the-same-operation-as-the-code))
- Bugfix PRs include a test that **fails without the fix**, proved by the revert check ([tdd.md](tdd.md#regression-tests-need-the-revert-check))
- New/changed units of behavior get a test in [this repo's location convention](coding-standards.md#testing-conventions)
- Changes to public entry points (routes, handlers, exported APIs) need tests at the integration layer, or an explicit justification in **Review Notes**
- Run the narrowest relevant verification before claiming done:

```bash
{{TEST_CMD}} -- <paths-from-diff>
{{BUILD_CMD}}   # when app/router/schema/config touched
```

## Heavyweight frameworks are reserved (customize)

If this repo has a contract-first / golden-scenario / cross-layer test framework, say so
here and **fence it off**. Agents otherwise apply the most elaborate pattern they can find
to ordinary features, and every small PR grows a schema.

Template wording:

> **Hard rule:** the `<framework>` framework is reserved for `<load-bearing flows>`.
> Do **not** apply it to ordinary features, refactors, or UI tweaks — use plain unit +
> component tests. Promoting a new scenario requires `<explicit steps>`.
>
> A flow qualifies only if at least one is true:
> 1. It is a load-bearing product promise.
> 2. Behavior spans 3+ surfaces where shape drift is invisible to single-layer tests.
> 3. A regression would be customer-visible and hard to roll back.

Delete this section if the repo has no such framework.

## Customize

Replace `{{TEST_CMD}}` / `{{BUILD_CMD}}` with this repo's commands (e.g. `npm test`,
`pytest`, `go test ./...`). Test file location is set in
[coding-standards.md](coding-standards.md#testing-conventions), not here.

Before claiming any of it passes, run it — [the verification gate](tdd.md#the-verification-gate).
