# Agent documentation

Canonical entry: [AGENTS.md](../../AGENTS.md) (symlinked as `CLAUDE.md`). Start there —
it carries the non-negotiables and the lifecycle. These files expand one topic each.

| Read when | Doc |
|-----------|-----|
| Starting any task — which skill to invoke, and which wins when packs overlap | [skills.md](skills.md) |
| You need the full lifecycle and its two gates | [workflow.md](workflow.md) |
| Before writing any non-trivial code | [design-docs.md](design-docs.md) |
| While writing code — conventions, architecture, stack idiom | [coding-standards.md](coding-standards.md) |
| Writing tests — the discipline, and the verification gate | [tdd.md](tdd.md) |
| Deciding what to test and at which layer | [testing.md](testing.md) |
| Touching tenant scope, authz, PII, money, audit | [domain-invariants.md](domain-invariants.md) |
| The app won't boot, or there's no `.env` | [environment.md](environment.md) |
| Committing, opening a PR, writing a retro entry | [git-policy.md](git-policy.md) |
| Reviewing a PR | [pr-review.md](pr-review.md) |
| Setting up Cursor rules and hooks | [cursor-setup.md](cursor-setup.md) |
| These instructions failed you and need fixing | [improvement.md](improvement.md) |

## Which file owns what

Overlapping topics are split deliberately. When two files seem to disagree, the owner wins:

| Topic | Owner | Others hold |
|-------|-------|-------------|
| TDD discipline, verification gate, Verified/Not-verified reporting | [tdd.md](tdd.md) | Pointers only |
| Which layer a test belongs at, pyramid balance | [testing.md](testing.md) | Pointers only |
| Where test files live in this repo, what they must cover | [coding-standards.md](coding-standards.md#testing-conventions) | [tdd.md](tdd.md) and [testing.md](testing.md) link here |
| Lifecycle step numbers and gates | [workflow.md](workflow.md) | [AGENTS.md](../../AGENTS.md) mirrors the table — keep numbering in sync |
| Git, PR body, retro-**writing** rules | [git-policy.md](git-policy.md) | [workflow.md](workflow.md) owns the retro **reading** recipe |
| Severity levels (P0–P3) | [.cursor/BUGBOT.md](../../.cursor/BUGBOT.md) | [pr-review.md](pr-review.md) points at it |
| Skill routing, install commands, overlap | [skills.md](skills.md) | [workflow.md](workflow.md) names skills per step |

Keep it that way when editing: add detail to the owner, and leave a pointer elsewhere.
Duplicated rules drift, and a drifted rule is worse than a missing one.
