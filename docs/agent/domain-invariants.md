# Domain invariants

**Customize this file.** It holds the small set of rules in this repo that must
never be broken — the ones where a violation is a security incident, a data
leak, or a money/compliance bug, not a code-review nit. If your repo has none,
delete the file and its links; do not leave it as filler.

Coding standards say how to write code. This file says what the code must never
do. Agents read it **before** writing code in the affected area — it is not only
a review-time checklist.

Good candidates (pick the ones that apply):

- **Multi-tenant isolation** — every read/write/notification scoped to the tenant
- **Authorization** — who may act on whose data, and where that is enforced
- **PII / data exposure** — what may cross the backend → client boundary
- **Money and idempotency** — charges, refunds, retries, double-submit
- **Audit and immutability** — records that may never be edited or deleted
- **Regulated content** — consent, retention, and deletion obligations

---

## How to write an invariant section

Each invariant gets its own section with all six parts. The example below shows
the shape; replace it with your own.

1. **Impact line** — one line, worst realistic outcome.
2. **Incident reference** — the ticket/postmortem that motivated it. Real
   incidents make agents take the rule seriously; abstract rules get optimized away.
3. **Non-negotiable rules** — numbered, imperative, each independently checkable.
4. **Resolution table** — for each context, the one correct source of truth. Most
   violations come from an agent inventing a plausible-looking second source.
5. **❌ / ✅ code pair** — the wrong version must be the *tempting* version, not a
   strawman.
6. **Pre-ship checklist** — copyable into the PR body.

Name real helpers, tables, columns, and routes. An invariant an agent cannot
`grep` for will not be applied.

---

## Example — tenant isolation (replace or delete)

**Impact: CRITICAL (cross-tenant data leak)**

Incident reference: `<TICKET-123>` — notification emails looked up records by
phone number only and attached another tenant's dashboard link.

### Rules (non-negotiable)

1. **Never look up a record by a user-identifying value alone** (phone, email,
   external ID). Always include the tenant key, and the sub-scope key when the
   flow is sub-scoped.
2. **Never persist a mapping/join/fallback row that can drive notifications or
   deep links without the tenant key.** Missing at write time → reject (400) or
   skip the write. Do not invent scope.
3. **Never build a user-facing URL from an unscoped lookup.** If scope cannot be
   resolved, send without the link (or fail closed) rather than guessing.
4. **Verify the resolved row belongs to the actor's tenant** before returning,
   emailing, or linking it.
5. **On authenticated routes, tenant scope comes from the session, never from
   caller input.** A mismatched tenant ID in a query, body, or path segment is a
   **403**. "The filter already scopes by tenant" is not sufficient — fail closed,
   don't fail quiet.

### Source of truth by context

| Context | Preferred source |
|---------|------------------|
| Authenticated session | Session claim (`session.tenantId`) |
| Inbound webhook | Provider-verified field on the payload, mapped to a tenant |
| Background job / queue | Tenant ID passed in the payload — never re-derived downstream |
| Public / embedded surface | Explicit tenant param, validated against an allowlist |
| Legacy rows with NULL scope | Documented fallback chain, then fail closed |

### Code

```ts
// ❌ Wrong — first global match wins; cross-tenant leak
const record = await findRecord({ phone });

// ❌ Wrong — caller-supplied tenant wins over the session
const tenantId = body.tenant_id || session.tenantId;

// ✅ Correct — session is the only source of scope, mismatch is a 403
const tenantId = session.tenantId;
if (body.tenant_id && body.tenant_id !== tenantId) {
  return NextResponse.json({ error: "Forbidden" }, { status: 403 });
}
const record = await findRecord({ phone, tenant_id: tenantId });
```

### Pre-ship checklist

```
Tenant isolation:
- [ ] Lookups include the tenant key (and sub-scope when applicable)
- [ ] New mapping tables/rows persist the tenant key
- [ ] Missing scope → reject or skip (no unscoped fallback lookup)
- [ ] Outbound links/CTAs only use tenant-verified IDs
- [ ] Authenticated routes derive scope from the session, not caller input
- [ ] Test: same identifier in two tenants → correct tenant only
- [ ] Test: unresolvable scope → no cross-tenant link
```

---

## Review

Invariant violations introduced by a diff are **P0** in adversarial PR review.
Mirror each invariant as a short entry in
[.github/skills/adversarial-pr-review/references/project-domains.md](../../.github/skills/adversarial-pr-review/references/project-domains.md)
so [Bugbot](pr-review.md) applies it at review time, and link this file from
[AGENTS.md](../../AGENTS.md) so agents read it at build time.
