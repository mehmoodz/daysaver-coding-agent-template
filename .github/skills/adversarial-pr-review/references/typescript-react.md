# TypeScript + React adversarial reference

Apply when diff touches `*.ts`, `*.tsx` logic, hooks, or component behavior.

## Type safety

- [ ] No unjustified `any` or unsafe narrowing
- [ ] No `!` on values that can be undefined at runtime
- [ ] Discriminated unions: exhaustive `switch` with `never` default
- [ ] Dynamic indexed access guarded

## Runtime validation at boundaries

- [ ] API bodies, Server Action args, env, webhooks, forms

## React hooks and state

- [ ] Effect deps complete; cleanup on subscriptions/timers
- [ ] No duplicated derived state; no prop mutation
- [ ] Controlled vs uncontrolled inputs stable

## Render purity and hydration

- [ ] No browser APIs in Server Components
- [ ] No nondeterministic SSR (`Date.now()`, `Math.random()`) without strategy

## Security in JSX

- [ ] `dangerouslySetInnerHTML` sanitized or rejected

## Tests

- [ ] Bugfix: test fails on main without the fix

## Do not flag (P3)

Import order, renames outside diff, speculative pattern preferences
