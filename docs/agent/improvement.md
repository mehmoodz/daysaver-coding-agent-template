# Skill improvement loop (optional)

Periodic quality pass for agent instructions — not required for daily work.

1. After a failed or noisy agent session, note what instruction was missing or wrong.
2. **Edit the file that owns the topic** ([README.md](README.md#which-file-owns-what)) — one file, not everything at once. If the rule is already stated elsewhere, fix it there and leave a pointer rather than adding a second copy.
3. Prefer examples over abstract rules, and name real files, helpers, and columns.
4. Open a small PR; tag **Review Notes** with what agent behavior should change.

Constraints that keep this set followable:

- `AGENTS.md` stays under ~100 lines — detail goes to `docs/agent/`
- One rule, one owner. Duplicated rules drift, and a drifted rule is worse than a missing one.
- Invoke `writing-for-agents` when editing anything here — these files are agent-consumed documents.

Repeated gotchas belong in [agent-learning/pr-retro.md](../../agent-learning/pr-retro.md) instead; promote one into these docs only when it has bitten more than once.
