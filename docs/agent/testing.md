# Testing

## Pyramid

1. **Unit** — pure logic, validators, utilities
2. **Integration / API** — route handlers, service layer with DB mocks
3. **Component** — UI behavior for changed components
4. **E2E** — only for load-bearing user flows (expensive; justify in PR)

## Rules

- Bugfix PRs include a test that **fails without the fix**
- New/changed components → colocated `__tests__/` (unless trivial re-export)
- API route changes → route tests or explicit justification in **Review Notes**
- Run narrowest verification before claiming done:

```bash
{{TEST_CMD}} -- <paths-from-diff>
{{BUILD_CMD}}   # when app/router/schema/config touched
```

## Verification before completion

Separate **Verified** (command + result) from **Not verified** (blocked by env/secrets/deploy). Superpowers `verification-before-completion` applies.

## Customize

Replace `{{TEST_CMD}}` / `{{BUILD_CMD}}` with your repo commands (e.g. `npm test`, `pytest`, `go test ./...`).
