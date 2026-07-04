# Next.js + Vercel adversarial reference

Apply when diff touches app routes, middleware, framework config, env, background jobs, or deployment files.

## Public surfaces (treat every one as an endpoint)

- [ ] Every **Route Handler** — method allowlist, auth, input validation, error shape
- [ ] Every **Server Action** (`"use server"`) — **externally reachable**; authz **inside** the action
- [ ] **Middleware** — matcher scope minimal; no accidental public bypass
- [ ] **Webhooks** — signature verification, idempotency, replay safety

Trace: `HTTP request → middleware → handler/action → DAL → DB → response/DTO`

## Authentication and authorization

- [ ] Session checked on new protected routes
- [ ] **Object-level** authz — not just "logged in"
- [ ] Server Actions repeat checks even if UI hides the button

## DAL / DTO / server-only

- [ ] No server-only / DB modules imported from client components
- [ ] API responses and Server→Client props are **minimal DTOs**
- [ ] `server-only` boundary respected for secrets

## Cache and revalidation

- [ ] Invalidation ordering — no stale user-specific or tenant data
- [ ] Cache tags include tenant scope where needed
- [ ] Mutations invalidate tags/paths readers use

## Redirects and URLs

- [ ] No open redirects from query params
- [ ] `searchParams` validated at trust boundaries

## Runtime and operations

- [ ] Node vs Edge runtime compatibility for native deps
- [ ] Preview vs production env documented for new env keys
- [ ] Migrations numbered; rollout plan in PR **Changes**
- [ ] Background jobs idempotent on retry

## OWASP pointers

Broken Access Control, Security Misconfiguration, SSRF — [cheatsheetseries.owasp.org](https://cheatsheetseries.owasp.org/)
