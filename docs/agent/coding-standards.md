# Coding standards

Customize this file for your stack. Agents read it via `AGENTS.md` progressive disclosure and `.cursor/rules/coding-standards.mdc`.

## General

- **Every changed line traces directly to the request** — no drive-by refactors, no speculative features, no abstractions nobody asked for
- Match surrounding patterns (naming, imports, file layout)
- Remove only what your change made obsolete
- Error paths handled explicitly — no empty catch, no silent early return on invalid input
- Comments only for non-obvious business logic
- Reuse existing helpers before adding new ones

## Architecture

Invoke `codebase-design` ([skills.md](skills.md#tier-3--matt-pocock-skills-engineering-workflow)) on every non-trivial change, plus the quality skill for the stack being touched. The discipline in short — **a large amount of behavior behind a small interface**:

- **Accept dependencies, don't create them.** Pass them in; instantiating inside the module kills testability and swapability.
- **Return results, don't produce side effects.** Let the caller decide what to do with the output.
- **Small surface area wins.** Fewer methods, simpler parameters, less to learn and to test.
- **The deletion test.** If deleting the module would scatter its complexity across callers, it earns its keep. If the complexity just vanishes, it was a pass-through — inline it.
- **One adapter is hypothetical; two adapters is real.** Introduce a seam when something actually varies across it, not in anticipation.

A module whose interface is as complicated as its implementation is shallow — it costs a name and a file and buys nothing.

## TypeScript (if applicable)

- Prefer `strict` mode; no unjustified `any` or `as unknown as T`
- Exhaustive `switch` on discriminated unions (`never` default)
- Validate at boundaries: API bodies, env, webhooks, forms (Zod or equivalent)

## React / Next.js (if applicable)

- Server vs client boundaries correct (`"use client"` only when needed)
- No `@/db` or server-only modules in client components
- Forms: consistent library across repo (e.g. RHF + Zod)
- Tailwind over inline styles (if using Tailwind)

## API / backend

- Authz on every mutation — not only at UI
- Responses are minimal DTOs — no full DB rows to clients
- Parameterized queries — no string-concat SQL

## Testing conventions

Discipline lives in [tdd.md](tdd.md); layer choice in [testing.md](testing.md). What belongs
*here* is this repo's convention:

- **Test location:** {{TEST_LOCATION}} (customize: colocated `__tests__/`, sibling `*_test.go`, mirrored `tests/`)
- **Always cover:** validation, user interaction, and prop/argument handling; accessibility assertions for interactive UI

## Logging

- No `console.log` in production paths — use project logger (`info` / `warn` / `error`)

## Customize

Replace or extend sections above for your ORM, framework, and UI library.
