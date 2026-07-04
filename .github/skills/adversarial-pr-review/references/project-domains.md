# Project domain review gates

**Customize this file for each repository.** Copy to `project-domains.md` and replace placeholders.

Apply when diff paths match. Cross-surface changes need explicit **Changes** callout.

## {{DOMAIN_AREA_1}} (`{{PATH_GLOB_1}}`)

- [ ] {{GATE_1}}
- [ ] {{GATE_2}}

## {{DOMAIN_AREA_2}} (`{{PATH_GLOB_2}}`)

- [ ] {{GATE_3}}
- [ ] {{GATE_4}}

## Auth & roles (`{{AUTH_PATHS}}`)

- [ ] New protected routes enforce auth + object-level authorization
- [ ] Role matrix unchanged or intentionally updated

## Database (`{{SCHEMA_PATHS}}`)

- [ ] Migrations present and ordered
- [ ] Data layer changes have test coverage

## Background jobs (`{{JOBS_PATHS}}`)

- [ ] Jobs registered/exported correctly
- [ ] Retries idempotent — no duplicate side effects

## When to run extended QA

List flows that require manual or E2E QA when touched:

- {{CRITICAL_FLOW_1}}
- {{CRITICAL_FLOW_2}}

## Example (Sophie-style — delete when customizing)

```markdown
## Widget & booking (`src/widget/`, ScheduleForm)
- Viewing mode normalized — one active mode
- Communications row created for notify paths

## Multi-tenant auth
- Company/office scope on all mutations
```
