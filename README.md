# Daysaver coding agent template

Portable guardrails that make coding agents (Cursor, Claude Code, Codex, Copilot) work the
same disciplined way across every repo — design before code, tests before implementation,
independent review before "done", and nothing published without a human asking for it.

Reference implementation: [mehmoodz/sophie](https://github.com/mehmoodz/sophie).

---

## The problem this solves

Left to their defaults, coding agents fail in predictable ways. They start coding before
anyone agrees what to build. They write tests after the code, which proves nothing. They
declare victory without running anything. They review their own work and find it excellent.
They accumulate no memory, so every agent rediscovers the same trap. And they will happily
open a PR nobody asked for.

Each of those has a countermeasure below. None of them is exotic — the value is that they
are written down, wired into tooling, and applied the same way in every repo.

---

## How the coding process works

```mermaid
flowchart TD
  A[1-2 Orient<br/>invoke skills · grep the retro log] --> B[3 Design<br/>brainstorm · grill · state assumptions]
  B --> C{{"4 GATE — design doc approved by a human"}}
  C --> D[5 Implement<br/>TDD · codebase-design · stack idiom]
  D --> E{{"6 GATE — independent sub-agents audit the diff"}}
  E -->|gaps found| D
  E --> F[7 Verify locally<br/>run the commands, report evidence]
  F --> G[8 Finish<br/>retro entry · PR only if asked]
  G --> H[Bugbot adversarial review on the PR]
```

[workflow.md](docs/agent/workflow.md) owns the canonical steps and gate numbering, mirrored
as a table in the entry doc every agent reads. This section explains *why* each part exists.

**1-2 · Orient.** The agent invokes its skills before acting, then greps
`agent-learning/pr-retro.md` for the area it's about to touch. That log is one entry per
PR recording the non-obvious thing that PR taught — a wrong assumption, a helper that
already exists, a trap. Without it, every agent starts from zero and relearns the same
lessons at the same cost.

**3-4 · Design, then the first gate.** A design doc lands in `specs/` and a human approves
it before any code exists. The doc states assumptions explicitly, presents alternatives, and
names open questions rather than resolving them by guessing. This is the cheapest possible
moment to discover the agent understood the task differently than you did. It also gives
step 6 something to check the diff *against* — without a design, "does this do the right
thing?" has no reference point.

The gate applies to **non-trivial** changes; [design-docs.md](docs/agent/design-docs.md)
defines exactly where that line falls, and requires the agent to say which side it judged
the task to be on, so you can disagree cheaply.

**5 · Implement.** Test first, watch it fail, then write the minimum code to pass — the
"watch it fail" step is what makes the test evidence rather than decoration. Alongside it,
the agent applies architecture discipline (substantial behavior behind small interfaces)
and the quality skill for whatever stack it's touching. Rules:
[tdd.md](docs/agent/tdd.md), [coding-standards.md](docs/agent/coding-standards.md).

**6 · The second gate: independent verification.** When the change is done, fresh-context
sub-agents audit it along three axes — **Standards** (conventions and code smells),
**Spec** (diff vs the approved design), and **Gaps** (what's missing: untested error paths,
unupdated callers, a missing migration, a bugfix with no regression test).

They get the diff and the reference docs, never a narrative of what the agent did or why.
That constraint is the whole point — handing a reviewer your reasoning reproduces your
blind spots in a second voice. The implementing session cannot see what it forgot; that's
what the Gaps axis is for. Procedure and honesty rules:
[independent-verification](.claude/skills/independent-verification/SKILL.md).

**7 · Verify locally.** The agent runs the commands and reports evidence rather than
confidence, separating what it verified from what it couldn't. The
[verification gate](docs/agent/tdd.md#the-verification-gate) spells out what counts.

**8 · Finish.** Append the retro entry, closing the learning loop for the next agent. A PR
happens only if you explicitly asked for one — see [git-policy.md](docs/agent/git-policy.md).

---

## How the instruction set is organized

### Layered by audience

| Layer | Read by | Contents |
|-------|---------|----------|
| **Entry** — `AGENTS.md` (symlinked `CLAUDE.md`) | Every agent, every session | Non-negotiables, the step table, pointers. Capped at ~100 lines |
| **Policy** — `docs/agent/*.md` | The agent, on demand by topic | The actual rules, one topic per file |
| **Playbooks** — `.claude/skills/` | The agent, when the task matches | Procedures with steps: repo onboarding, independent verification, PR review |
| **Enforcement** — `.cursor/`, `.github/` | Tools, not agents | Hooks, Cursor rules, Bugbot, CI |

Progressive disclosure is deliberate: an agent forced to read the whole policy before
starting will skim all of it. It reads the short entry doc, then follows one pointer to the
topic at hand.

### Enforced at five moments

Policy that only exists in prose gets skipped, so each rule is anchored to a mechanism:

| When | Mechanism | Catches |
|------|-----------|---------|
| While coding | The agent reading `docs/agent/`, nudged by `.cursor/rules/*.mdc` | Standards and invariants — **convention, not enforcement**: nothing blocks an agent that ignores them |
| Before "done" | `.claude/skills/independent-verification/` | Gaps the author can't see |
| At publish | `.cursor/hooks/ask-before-git-publish.sh`, wired by `.cursor/hooks.json` | `git push` / `gh pr create` without permission — the one true hard block, and Cursor-only |
| At PR | Cursor Bugbot ← `.cursor/BUGBOT.md` | Regressions, missing tests, scope drift |
| In CI | `.github/workflows/pr-template-check.yml` | PR bodies with no real content |

Be clear-eyed about the strength of each: only the publish hook and CI can actually stop
anything, and the hook only exists in Cursor. Everything above them depends on the agent
following instructions — which is why the instructions are short, owned, and repeated at
the moment they matter rather than dumped up front.

**Cursor Bugbot** is Cursor's server-side PR reviewer: enable it once per repo in the Cursor
dashboard and it comments on every PR, reading `.cursor/BUGBOT.md` for its instructions.
It and independent verification are complementary, not redundant — verification runs at
**session time** against the working tree, Bugbot at **PR time** against the pushed diff.
The cheapest bug to fix is the one caught before the PR exists.

### Five design principles

1. **Progressive disclosure.** Entry doc stays under ~100 lines; detail lives one link away.
2. **One rule, one owner.** Every rule is stated in exactly one file; everywhere else holds
   a pointer — including this README, which explains the shape and links to the rules rather
   than restating them. Duplicated rules drift, and a drifted rule is worse than a missing
   one. The ownership map is in [docs/agent/README.md](docs/agent/README.md).
3. **Agent-agnostic policy, harness-specific enforcement.** `docs/agent/` is readable by any
   agent. `.cursor/` holds only the Cursor-specific enforcement of those same rules.
4. **Degrade gracefully.** The skill packs below are optional. With none installed,
   [docs/agent/tdd.md](docs/agent/tdd.md) still carries the load-bearing discipline, so an
   agent in a bare harness follows the same policy.
5. **Learn over time.** `agent-learning/pr-retro.md` accumulates per-PR gotchas;
   [docs/agent/improvement.md](docs/agent/improvement.md) governs fixing the instructions
   themselves when they fail.

### Where each rule lives

**[docs/agent/README.md](docs/agent/README.md)** is the map: one table keyed by *when you
need it*, and a second naming which file owns each overlapping topic. It is deliberately
the only copy — a fourth index here would be one more thing to drift.

---

## Skill packs

Four sources compose, deliberately overlapping. [docs/agent/skills.md](docs/agent/skills.md)
names one winner per job so agents don't run two skills for the same task.

| Pack | Role |
|------|------|
| [Superpowers](https://github.com/obra/superpowers) | Process spine — brainstorm, plan, TDD, debug, verify |
| [Karpathy guidelines](https://github.com/multica-ai/andrej-karpathy-skills) | Always-on discipline — simplicity, surgical diffs, think before coding |
| [Matt Pocock skills](https://github.com/mattpocock/skills) | Engineering workflow — `codebase-design`, `grill-me`, `code-review` |
| Stack skills | Idiom for your framework (`nextjs`, `shadcn`, …) |

**Install commands live in [docs/agent/skills.md](docs/agent/skills.md)** — per pack, per
harness, including the setup step Matt Pocock's pack needs before first use. They are not
repeated here, because a stale install command is worse than a missing one.

All four are optional. With none installed the process is unchanged; the agent reads the
same docs and follows the same gates.

---

## Quick start

```bash
# From your target repo root
curl -fsSL https://raw.githubusercontent.com/mehmoodz/daysaver-coding-agent-template/main/scripts/bootstrap-from-template.sh | bash
# Or clone this repo and run:
./scripts/bootstrap-from-template.sh /path/to/your-repo
```

### Then let an agent do the customization

The template ships generic — placeholders, Next.js example references, no knowledge of your
stack. Rather than filling that in by hand, open the repo in your coding agent and run:

```
/onboard-repo
```

That skill ([.claude/skills/onboard-repo/](.claude/skills/onboard-repo/SKILL.md)) detects the
stack from manifests and CI workflows, reads enough of the codebase to describe the house
style accurately, fills every placeholder, writes the stack's coding standards and review
references, boots the app to record real env traps, then verifies by running the commands it
just wrote into `AGENTS.md`. It reports what it assumed and what it couldn't verify, and asks
you the one question it can't infer: whether this repo has a hard invariant.

Doing it by hand instead: the checklist and the full placeholder index live in
[REPLICATE.md](REPLICATE.md#per-repo-customization). Note that the template ships
Next.js/React examples in five places — non-React repos have real work there, which is the
main reason to let the skill do it.

Either way, finish by installing the skill packs ([docs/agent/skills.md](docs/agent/skills.md))
and enabling Bugbot: [Cursor dashboard](https://cursor.com/dashboard) → Bugbot → your repo.

The script writes `AGENTS.md` from the template, symlinks `CLAUDE.md` to it, and creates
`specs/`. Next.js/React repos also get the composed review skills:

```bash
./scripts/install-github-review-skills.sh
git add .github/skills/
```

**Re-running is safe.** Bootstrap never overwrites a file that already exists, so
customized policy docs, the retro log, and your `AGENTS.md` survive — it only fills in
what's missing, which is how you pick up new template files later. `FORCE=1` overwrites
instead, discarding local edits.

Manual-copy playbook and the coding-agent bootstrap prompt: [REPLICATE.md](REPLICATE.md).

---

## File map

What a bootstrapped repo ends up with:

```
.
├── AGENTS.md                   ← from AGENTS.md.template; CLAUDE.md symlinks to it
├── specs/                      → design docs, approved before code (created empty)
├── agent-learning/pr-retro.md  → learning log; never overwritten once it has entries
├── docs/agent/                 → the policy, one topic per file (README.md is the map)
├── .claude/skills/             → onboard-repo, independent-verification, adversarial-pr-review
├── .cursor/                    → rules, hooks.json + publish hook, settings.json, BUGBOT.md
├── .github/                    → pull_request_template.md, pr-template-check.yml,
│                                 skills/adversarial-pr-review/ + references
└── scripts/
    ├── bootstrap-from-template.sh
    └── install-github-review-skills.sh
```

This template repo additionally holds `AGENTS.md.template` and `REPLICATE.md`, which are
not copied into adopting repos.

Bootstrap also appends `.agents/` to the target's `.gitignore` — that's the cache
`install-github-review-skills.sh` writes into, and it should never be committed.

Note for work on *this* repo: `agent-learning/pr-retro.md` here is the **seed** copied into
adopting repos, not this repo's own log. Don't append template-repo retros to it — they'd
ship to everyone. Put the learning in the PR's `## Review Notes` instead, which
`.cursor/BUGBOT.md` already accepts in place of an entry.

One caveat when reading *this* repo on GitHub: links from `docs/agent/*.md` to
`../../AGENTS.md` are dead here, because this repo ships `AGENTS.md.template` instead.
Bootstrap creates the real `AGENTS.md`, so they resolve in every adopting repo.

## Org setup (once)

- Enable Cursor Bugbot per repo
- Each developer installs the skill packs above
- Optional branch protection: require `Cursor Bugbot` and `PR Template Check`

## License

MIT — adapt freely across Daysaver repos.
