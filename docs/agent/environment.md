# Environment and fresh-machine runbook

**Customize this file.** It answers one question: *what does an agent on a clean
machine need in order to actually run this app?* Cloud agents (Cursor Cloud,
Claude Code web, Codex, CI containers) start from a fresh checkout with no
`.env.local`, no seeded database, and no local services — and they waste whole
sessions rediscovering the same boot failures.

Record only the **non-obvious** parts. Standard commands belong in `AGENTS.md`;
this file is for what breaks and why.

## Required environment

There is often no `.env.example` (or it drifts). List the minimum to boot,
with a note on where each value comes from:

```
DATABASE_URL=<...>        # injected as a secret; add locally if the dev process can't see it
SESSION_SECRET=<32+ chars>  # not injected — must be set by hand
APP_ENV=development
```

Never paste real secret values here. Names, shapes, and sources only.

## Boot failures and their real causes

The highest-value section. One line per trap: symptom → actual cause → fix.

| Symptom | Cause | Fix |
|---------|-------|-----|
| Boot fails immediately with a validation error | Env schema (e.g. Zod in `src/lib/env.ts`) hard-fails on a missing var | Set the var; the message names it |
| Build fails but dev works | Modules instantiated at import time during page-data collection; dev compiles lazily | Set the var the client needs (e.g. a cloud region) even if unused locally |
| Auth bypass flag set but requests are still unauthenticated | The flag also needs a **real row** in the DB (a user ID that exists) | Set the ID/email var to an existing row |
| Downstream crash far from the cause | An early return skips hook/setup code and surfaces as an unrelated error | Fix the auth/env cause, not the symptom |

Include the query or command that produces a valid value where one is needed:

```bash
# e.g. find a usable user id for the dev-auth bypass
psql "$DATABASE_URL" -c 'select id, email from users limit 5;'
```

## Services: required vs optional

Say explicitly which integrations are optional so agents stop "fixing" them.

| Service | Required to run? | Behavior when unconfigured |
|---------|------------------|----------------------------|
| Primary database | Yes | Hard fail at boot |
| Email / SMS | No | Short-circuited outside production |
| Object storage | No | Upload paths 500 — **expected**, not an env bug |
| Analytics, queues, AI providers | No | Feature-flagged off |

## Resource limits

Note anything that punishes parallelism — connection caps on serverless
databases, rate-limited sandboxes, single-slot dev servers. Agents fan out by
default and will trip these.

> Example: the serverless Postgres tier limits concurrently-active compute
> endpoints. Several standalone scripts at once return HTTP 402; query through
> the pooled dev server or one short-lived script instead.

## Verified working

What has actually been run end-to-end on a fresh machine, and what has not.
This is the difference between an agent trusting the runbook and re-deriving it.

- ✅ `<test command>`, `<build command>`, dev server + primary flow against the shared DB
- ❌ Anything needing real third-party credentials (uploads, live payments)

## Keep it current

When a fresh-machine session hits a trap not listed here, add the row in the
same PR — and note it in [agent-learning/pr-retro.md](../../agent-learning/pr-retro.md)
if it changed how the work was done.
