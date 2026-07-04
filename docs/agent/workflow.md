# Workflow — Superpowers

## Default lifecycle

1. **Start** — `using-superpowers`; check [skills.md](skills.md).
2. **Design** — `brainstorming` for non-trivial work; user approves design.
3. **Plan** — `writing-plans` with file paths and verification steps; **wait for approval**.
4. **Implement** — `test-driven-development`; match [coding-standards.md](coding-standards.md).
5. **Debug** — `systematic-debugging`.
6. **Verify** — targeted tests + build when appropriate; see [testing.md](testing.md).
7. **Finish** — `finishing-a-development-branch`; PR **only if user explicitly asked** ([git-policy.md](git-policy.md)).

## Multi-step work

- `subagent-driven-development` or `executing-plans` for large tasks
- `using-git-worktrees` for isolated experiments
- `requesting-code-review` between major tasks

## Policy overrides

| Superpowers default | Template override |
|--------------------|-------------------|
| May offer PR at finish | PR only when user explicitly asks |
| Autonomous publish | Git publish gated ([git-policy.md](git-policy.md), Cursor hooks) |

User explicit instructions always win.

## Cursor vs other agents

- **Cursor:** Superpowers + `.cursor/rules/` + publish hooks
- **Other agents:** `AGENTS.md` + `docs/agent/`; no hooks — rely on [git-policy.md](git-policy.md)
