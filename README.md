# Daysaver coding agent template

Portable agent guardrails for **all coding agents** (Cursor, Codex, Claude Code, Copilot) plus **Cursor Bugbot** adversarial PR review.

Reference implementation: [mehmoodz/sophie](https://github.com/mehmoodz/sophie) (`cursor/agent-guardrails-setup`).

## What this provides

| Layer | Files | Purpose |
|-------|-------|---------|
| Entry | `AGENTS.md` | Under 100 lines; progressive disclosure |
| Deep docs | `docs/agent/` | Git policy, standards, testing, workflow |
| Bugbot | `.cursor/BUGBOT.md` | Default adversarial PR review on every PR |
| Orchestrator | `.github/skills/adversarial-pr-review/` | P0–P3, attack hypothesis, routed references |
| Composed skills | `.github/skills/{vercel,shadcn}/*` | Install via script (Next.js/React repos) |
| Cursor enforcement | `.cursor/rules/`, hooks | Publish gate + thin rule shims |
| CI | `.github/workflows/pr-template-check.yml` | Required PR body sections |

## Quick start (new repo)

```bash
# From your target repo root
curl -fsSL https://raw.githubusercontent.com/mehmoodz/daysaver-coding-agent-template/main/scripts/bootstrap-from-template.sh | bash
# Or clone this repo and run:
./scripts/bootstrap-from-template.sh /path/to/your-repo
```

Then customize:

1. Edit `AGENTS.md` — project name, layout paths, commands
2. Edit `docs/agent/coding-standards.md` — your stack
3. Rename/fill `docs/agent/project-domains.md` (from template) — your business rules
4. Update `.cursor/BUGBOT.md` routing table if not Next.js/React
5. `ln -sf AGENTS.md CLAUDE.md`
6. Enable Bugbot: [Cursor dashboard](https://cursor.com/dashboard) → Bugbot → your repo

### Next.js / React repos

```bash
./scripts/install-github-review-skills.sh
git add .github/skills/ skills-lock.json
```

## Manual copy

See [REPLICATE.md](REPLICATE.md) for the full playbook and coding-agent bootstrap prompt.

## File map

```
.
├── AGENTS.md.template          → copy to AGENTS.md and customize
├── docs/agent/                 → copy directory as-is, customize standards + domains
├── .cursor/                    → copy directory; chmod +x hooks/*.sh
├── .github/                    → workflows + adversarial-pr-review skill
├── .claude/skills/             → on-demand pointers
└── scripts/
    ├── bootstrap-from-template.sh
    └── install-github-review-skills.sh
```

## Org setup (once)

- Cursor Bugbot on each repo (automatic PR review)
- `/add-plugin superpowers` per developer
- Optional branch protection: `Cursor Bugbot`, `PR Template Check`

## License

MIT — adapt freely across Daysaver repos.
