# shadcn/ui + accessibility adversarial reference

Apply when diff touches UI primitives, forms, dialogs, sheets, or interactive components.

## Identify primitive library first

- [ ] Read `package.json` and `components.json` (if present) before reviewing
- [ ] **Radix** (`@radix-ui/react-*`) vs **Base UI** — do not apply wrong assumptions
- [ ] Treat `src/components/ui/*.tsx` as source of truth when vendored

## Labels and names

- [ ] `htmlFor` / `id` paired; errors associated (`aria-invalid`, `aria-describedby`)
- [ ] Icon-only buttons have accessible names

## Dialogs and focus

- [ ] Focus trap, restore on close, Escape works
- [ ] Dialog titles for screen readers

## Keyboard

- [ ] Menus, selects, comboboxes — arrow keys, Enter, Escape
- [ ] No nested interactive elements

## States

- [ ] Loading/disabled/destructive/invalid — visible and announced
- [ ] Semantic design tokens over hard-coded colors

## Severity guide

- P0: keyboard trap on critical flow
- P1: form errors not associated; primary CTA unreachable by keyboard
- P2: minor missing `aria-label` with nearby text alternative
