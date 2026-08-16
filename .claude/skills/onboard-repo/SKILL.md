---
name: onboard-repo
description: >-
  Onboard this repository to the agent guardrails — detect the tech stack, fill
  or delete every placeholder, write stack-specific coding standards and review
  references, and record the boot/env traps a fresh agent will hit. Run once per
  repo, right after bootstrapping the template in. User-invoked only.
disable-model-invocation: true
---

# Onboard this repo

The template ships generic. This skill makes it *this repo's* — grounded in the stack that
is actually here, with commands that actually run.

**Two failure modes to avoid.** Do not ask the user what you can read from the repo. And do
not impose conventions the codebase does not follow: your job is to *write down what this
repo already does*, then add the ecosystem's best practice only where the repo has no
opinion yet. An onboarding doc that contradicts the code teaches agents to ignore the docs.

## When to run

Once, after `bootstrap-from-template.sh`, invoked as `/onboard-repo`. It rewrites ten-odd
files, boots the app, and asks a question only a human can answer, so it never runs on its
own — see `disable-model-invocation` above.

**Stop and confirm first** if the repo is already onboarded (no placeholders left, and
`AGENTS.md` names a real stack). Re-running would overwrite tuned instructions. Ask whether
the user wants a refresh of specific files instead.

Run the whole thing before reporting. Make no commits.

---

## Step 1 — Detect the stack

Read, don't ask. Start with manifests:

| File | Stack | Then read for detail |
|------|-------|----------------------|
| `package.json` | Node / TypeScript | deps: `next`, `react`, `vue`, `svelte`, `express`, `nest`; test: `jest`, `vitest`, `playwright`; ORM: `drizzle-orm`, `prisma`, `typeorm` |
| `pyproject.toml`, `requirements.txt`, `setup.py`, `Pipfile` | Python | `django`, `fastapi`, `flask`, `sqlalchemy`, `pytest`, `ruff`, `black`, `mypy` |
| `go.mod` | Go | module path, `testify`, framework imports |
| `Cargo.toml` | Rust | `tokio`, `axum`, `serde`, workspace layout |
| `Gemfile` | Ruby | `rails`, `rspec`, `rubocop` |
| `pom.xml`, `build.gradle*` | Java / Kotlin | Spring, JUnit |
| `composer.json` | PHP | `laravel/framework`, `phpunit` |
| `*.csproj`, `*.sln` | .NET | target framework, xUnit/NUnit |

Then pin down the specifics:

- **Commands** — `package.json` scripts, `Makefile`, `justfile`, `tox.ini`. **CI config is
  the best source of truth**, because those commands demonstrably pass: check
  `.github/workflows/*.yml` and `*.yaml`, and also `.gitlab-ci.yml`, `.circleci/config.yml`,
  `Jenkinsfile` — not every repo is on GitHub Actions.
- **Test layout** — where existing tests live (`__tests__/`, `*_test.go`, `tests/`, `spec/`)
  and the current split across unit / integration / e2e.
- **Strictness already in force** — `tsconfig.json` strict flags, `ruff`/`mypy`/`eslint`
  config, `.editorconfig`, `.golangci.yml`. These are decisions the repo already made;
  record them, don't re-litigate them.
- **Package manager** — the lockfile decides: `package-lock.json`, `pnpm-lock.yaml`,
  `yarn.lock`, `bun.lockb`, `poetry.lock`, `uv.lock`, `Pipfile.lock`, `go.sum`, `Cargo.lock`,
  `Gemfile.lock`, `composer.lock`. `pyproject.toml` alone does not tell you whether this is
  poetry, uv, pdm, or plain pip — check the lockfile and the `[build-system]` table. Getting
  this wrong makes every command in `AGENTS.md` wrong.

## Step 2 — Learn what the repo already does

Before writing standards, read enough code to describe the house style accurately: how
modules are organized, how errors are handled, how data access is layered, how components or
handlers are typically shaped. Sample several files across different areas, preferring
recently-changed ones — they reflect current practice, not the 2019 pattern nobody follows.

Where the repo is inconsistent, say so in the doc rather than silently picking a winner, and
flag it as an open question in your report.

## Step 3 — Fill *or delete* every placeholder

Not every placeholder has an answer, and a wrong answer is worse than a removed row. Go tests
are colocated, so `{{TEST_ROOT}}` has no meaning; a library has no `{{DEV_CMD}}`. **Delete
the row, bullet, or sentence** rather than inventing a value.

Files carrying placeholders: `AGENTS.md` (identity, layout, commands, stack skills),
`docs/agent/testing.md` (test/build commands), `docs/agent/coding-standards.md` (test
location), `docs/agent/skills.md` (Tier 4 stack table), and
`.github/skills/adversarial-pr-review/references/project-domains.md` (review gates,
sensitive paths).

Substituting the token is not always enough — check the surrounding line still makes sense.
`docs/agent/testing.md` writes `{{TEST_CMD}} -- <paths-from-diff>`, where the `--` separator
is an npm-ism; `go test ./pkg/...` and `pytest path/` take paths directly. Rewrite the line
into this stack's real invocation.

## Step 4 — Write the stack's standards

Fill `docs/agent/coding-standards.md` with the idiom of the detected stack, replacing the
example sections wholesale if the stack differs. Prefer the repo's own patterns; use these
canonical sources for anything the repo hasn't settled:

| Stack | Agent skills to route to (Tier 4) | Canonical practice |
|-------|-----------------------------------|--------------------|
| Next.js / React | Vercel `nextjs`, `react-best-practices`, `shadcn`, `auth`, `deployments-cicd` | React docs; server/client boundaries; Vercel composition patterns |
| Other TS / Node | — usually none; write them down | `typescript-eslint` recommended set; the repo's `tsconfig` strictness |
| Python | — | PEP 8, PEP 484 typing; the repo's `ruff`/`mypy` config as the real rulebook |
| Go | — | Effective Go; Go Code Review Comments; `golangci-lint` config |
| Rust | — | Rust API Guidelines; `clippy` lints already enabled |
| Ruby / Rails | — | Rails Doctrine; the repo's `.rubocop.yml` |
| Java / Kotlin | — | Effective Java; the project's Checkstyle/ktlint config |

**Check before claiming a skill exists.** Only list a Tier 4 skill you have confirmed is
installable for this harness. A routing table pointing at a skill that doesn't exist is worse
than an empty one — delete the row and write the conventions into `coding-standards.md`.

Keep the architecture section as-is: deep modules, dependency injection, the deletion test
are stack-independent.

## Step 5 — De-Next.js the review layer

The shipped review layer assumes Next.js/React in **five** places. On any other stack, all
five need editing or deleting — leaving them makes Bugbot route diffs to references about a
framework you don't use:

1. `.cursor/BUGBOT.md` — the routing table: map changed paths in *this* repo to references
   that exist; delete rows for stacks not present.
2. `.github/skills/adversarial-pr-review/SKILL.md` — the same routing, in the orchestrator.
3. `.github/skills/adversarial-pr-review/references/` — `nextjs-vercel.md`,
   `typescript-react.md`, `shadcn-accessibility.md` are examples. Replace with equivalents
   covering this ecosystem's real failure modes (concurrency and error wrapping for Go;
   lifetimes and `unwrap` for Rust; N+1 queries and mass assignment for Rails). Delete the
   rest.
4. `docs/agent/pr-review.md` — its References list and the composed-skills section.
5. `docs/agent/skills.md` — the Next.js example row in the Tier 4 table, and the composed
   skills list at the bottom.

Non-React repos should also delete `scripts/install-github-review-skills.sh` and every
reference to it, rather than leaving an installer that fetches React skills.

Finally, fill `project-domains.md` with the repo's business-specific review gates.

## Step 6 — Write `environment.md` by actually booting the app

Do not write this from the README. Follow the repo's setup on the machine you're on and
record what really happens: which env vars hard-fail at boot, which are needed only for the
build, which services are optional and what their absence looks like, and any resource limit
that punishes parallel agents. Names and sources only — never real secret values.

If you cannot boot it (missing credentials), say so in that file and in your report rather
than writing a runbook you did not verify.

## Step 7 — Settle the invariants question

Ask the user whether this repo has a rule whose violation is an incident — tenant isolation,
authorization, PII exposure, money and idempotency, audit immutability. This is the one thing
you genuinely cannot infer, and the one most worth having.

If there is none, delete `docs/agent/domain-invariants.md` **and every link to it**: two
places in `AGENTS.md` (the doc table and the Security section), `docs/agent/README.md`,
`docs/agent/git-policy.md`, and `.cursor/BUGBOT.md`. A half-deletion leaves dangling links.

## Step 8 — Tidy the scaffolding

- Delete the seeded example entry from `agent-learning/pr-retro.md`.
- Delete any leftover `AGENTS.md.template` in the repo root (bootstrap leaves one when
  `AGENTS.md` already existed).
- Confirm `CLAUDE.md` symlinks to `AGENTS.md`.
- If this harness is Cursor, confirm it can see `.claude/skills/` — otherwise mirror the
  skills into `.cursor/skills/` (a symlink per skill works) so `/onboard-repo` and
  `/independent-verification` resolve.

## Step 9 — Verify

Evidence, not assumption ([the verification gate](../../../docs/agent/tdd.md#the-verification-gate)).

```bash
# Skill files and the template contain {{ }} legitimately — exclude them
grep -rn '{{' . --exclude-dir=.git --exclude-dir=node_modules \
  --exclude-dir=.claude --exclude='AGENTS.md.template'
```

That must come back empty. Then:

- **Run every command you wrote into `AGENTS.md`** — install, test, build. A guide whose
  commands fail is worse than no guide, and it is the most common onboarding defect.
- Confirm every doc you edited still links to files that exist.
- Confirm every Tier 4 skill you listed is real.

Then invoke [`independent-verification`](../independent-verification/SKILL.md) over the diff.
Onboarding touches many files at once, which is exactly when a fresh reader finds the
placeholder you missed and the command you never ran.

## Step 10 — Report

- **Verified** — commands run, with their output
- **Not verified** — what you couldn't check, and why
- **Assumed** — every judgment call, so the user can correct it cheaply
- **Deleted** — placeholders and sections you removed rather than filled, so nobody wonders
  where they went
- **Open questions** — repo inconsistencies found, and the invariants question if unanswered

Seed `agent-learning/pr-retro.md` with anything non-obvious you hit while onboarding — a boot
trap, a misleading script name, a convention that contradicts the README. That is the first
entry the next agent will grep, and you are the only one who will ever see this repo with
fresh eyes.
