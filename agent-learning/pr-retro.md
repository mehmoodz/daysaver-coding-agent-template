# PR Retro Log

One short entry per PR — the single most useful, non-obvious thing learned
while doing the work. This is not a changelog (that's the PR description) and
not a decision record (that's `## Review Notes` in the PR body). It's for
gotchas, wrong assumptions, and hard-won context that would save the next
agent (or human) time on a similar task.

```bash
# Read before planning or coding — grep the area you're touching
grep -in -A4 'billing\|invoice' agent-learning/pr-retro.md
```

- **Reading rules** (entries are dated snapshots, not current truth; grep rather
  than loading the whole file): [workflow.md](../docs/agent/workflow.md#learn-from-past-prs)
- **Writing rules** (required before every PR, 1-3 bullets, newest at top):
  [git-policy.md](../docs/agent/git-policy.md#pr-retro)

Write for the next agent, not for yourself: "be careful with the sync job"
helps nobody; "`isSyncEligible` excluded `Pending`, so mandatory-approval
accounts never synced" does.

Format:

```
## PR #<number> — <short title>
- <1-3 sentence learning, or a couple of short bullets>
```

---

<!-- Newest entry at the top. Delete this comment and the example below once real entries exist. -->

## PR #0 — Example entry (delete me)

- Name the exact symbol so it is greppable: `resolveAccountScope()` returns
  `null` (not a throw) for unknown tenants, so callers that `try/catch` silently
  pass an unscoped query downstream.
