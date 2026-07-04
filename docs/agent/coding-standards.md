# Coding standards

Customize this file for your stack. Agents read it via `AGENTS.md` progressive disclosure and `.cursor/rules/coding-standards.mdc`.

## General

- Minimal diff — solve the task, no drive-by refactors
- Match surrounding patterns (naming, imports, file layout)
- Error paths handled explicitly — no empty catch, no silent early return on invalid input
- Comments only for non-obvious business logic
- Reuse existing helpers before adding new ones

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

## Logging

- No `console.log` in production paths — use project logger (`info` / `warn` / `error`)

## Customize

Replace or extend sections above for your ORM, framework, and UI library.
