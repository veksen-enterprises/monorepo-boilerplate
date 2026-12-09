# monorepo-boilerplate

Turborepo starter for Vite + React apps with a shared Base UI component library.

**Starting a new project from this boilerplate?** Follow `docs/getting-started.md` — the
step-by-step runbook for backfilling every placeholder (repo name, vision, context, design
tokens, database, MCP, skills) and stripping the demo.

**`VISION.md` holds product direction** — the north star, guiding principle,
values, components, non-goals, and open questions. Read it before a product decision,
to judge whether a change serves the product. (It ships as a template; fill it before
building features. The always-on short form is `.claude/vision-digest.md`, injected each
session.)

## Stack

- TypeScript, React 19 (React Compiler), Vite 8 (Rolldown-native), TanStack Router
- Monorepo: Turborepo + npm workspaces (Node 24.x)
- UI: Base UI + `@repo/ui`, Tailwind CSS v4, CVA
- Linter: OxLint | Formatter: OxFmt | Tests: Vitest + Testing Library

## Node Version

This project requires **Node 24.x** (see `.nvmrc` and `engines` in `package.json`). If your shell uses nvm, activate it once at the start of the session:

```bash
. "$NVM_DIR/nvm.sh" && nvm use
```

If `node --version` does not show `v24.x`, do NOT proceed with npm commands.

## Commands

```
npm run lint          # oxlint
npm run lint:fix      # oxlint --fix
npm run format        # oxfmt (write)
npm run format:check  # oxfmt (check only)
npm run check-types   # turbo run check-types (tsc --noEmit)
npm run test          # turbo run test
npm run test:coverage # turbo run test:coverage
npm run build         # turbo run build
```

Don't run `npm run dev` unless asked: it is long-running and noisy.

## Local Database

The two sample backends use Postgres: `apps/api-fastify` through Drizzle (migrations generated
into `apps/api-fastify/drizzle/`) and `apps/api-go` through pgx (goose SQL in
`apps/api-go/internal/store/migrations/`, applied on start). Follow the `database` skill
(`.claude/skills/database/`) and `.claude/rules/migrations.md`: `docker compose up -d`
starts a local Postgres (the house default — swap if
needed), then `cp .env.example .env` and set `DATABASE_URL`. Migrations are
write-once; `.claude/hooks/block-manual-migrations.sh` blocks edits under a `migrations/` or
`drizzle/` directory. Delete these pieces if the project has no DB.

## Architecture

- `apps/app/` — Main Vite + React application (TanStack Router; `routeTree.gen.ts` is generated)
- `apps/api-fastify/` — Sample Connect RPC backend (Fastify, Drizzle, Postgres)
- `apps/api-go/` — The same service in Go (connect-go, pgx, goose)
- `packages/proto/` — The `notes.v1` RPC contract and its generated code (`npm run generate -w @repo/proto`)
- `packages/ui/` — Shared React component library (Base UI + CVA)
- `packages/typescript-config/` — Shared TypeScript configs
- `packages/tailwind-config/` — Shared Tailwind CSS config
- `packages/vitest-config/` — Shared Vitest config

## Workflow

Look up a library or API you don't know before using it; training data goes stale
(`.claude/rules/research.md`). Follow existing patterns (`.claude/rules/code-quality.md`) and
write tests for new code (`testing` skill).

For a new feature or an architectural change, state the files, approach and risks, then
proceed. Ask and wait only when the change can't be cheaply undone (a migration, a deletion,
a push to `main`, a release, anything published), is a product call, or goes outside the ask.
`/plan` is the version that always waits.

Work is done when `/finish` passes: tests, lint, format, check-types and build are green,
`/review` findings are resolved, and the branch is rebased on `main` with the checks re-run.

## Honesty Policy

- Never say something works or is complete without having checked it (ran it, read the
  output). Otherwise say what you did not verify.
- Make routine judgment calls yourself. Ask when different readings of the request would lead
  to materially different work.
- If a fix fails twice for the same issue, stop and find the root cause before a third attempt.

## Git Workflow

- Feature branches only. NEVER commit to `main`.
- Branch: `<type>/<short-description>` (e.g. `feat/user-menu`, `fix/null-search`).
- Commits: `<type>(<scope>): <message>` — one logical change per commit.
- Commit subjects and PR titles say what changed and why. A behavior change puts the effect in
  the subject; never let the mechanism stand in for it. A refactor's subject is the technical
  change.
- Before completing: rebase against `main`, re-run all checks.
- Never force-push shared history or expose secrets.

See `.claude/rules/git-workflow.md` for full conventions.

## Code Comments

- Explain WHY, not WHAT. Only when the WHY is non-obvious.
- No filler. No AI-slop comments.

## Mistakes

- Record mistakes in `.claude/rules/mistakes.md` using `/learn` so they don't repeat.

## Agent Skills

- Matt Pocock's engineering and productivity skills (`to-spec`, `to-tickets`, `triage`, `tdd`, `grill-with-docs` and the rest) come from the `mattpocock-skills` Claude Code plugin (v1.3+), not from this repo. Install it once per machine: add the `mattpocock/skills` marketplace, then `claude plugin install mattpocock-skills@mattpocock`.
- `.claude/skills/` bundles the other third-party skills, vendored via [`npx skills`](https://github.com/vercel-labs/skills): `emilkowalski/skills` (design/motion), `jakubkrehel/skills` (`better-colors`, `better-typography` — wired into `/design-review` alongside Emil's design skills), and a few `mattpocock/skills` the plugin doesn't ship. Sources and hashes are tracked in `skills-lock.json`.
- Update or prune with `npx skills check` / `npx skills add`. The vendored tree is excluded from oxfmt/oxlint — don't hand-edit skills, re-sync from source.
- Repo-owned skills, not in `skills-lock.json` and edited here: `database`, `design`, `testing`, `upgrading-dependencies`, `writing`, and `react-doctor` (wraps `npx react-doctor` to scan React changes for lint/a11y/perf/architecture regressions; `/finish` runs it on React diffs).

### Issue tracker

Issues and PRDs live as GitHub issues in `veksen-enterprises/monorepo-boilerplate`, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical triage roles map 1:1 to identically-named labels. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context — root `GLOSSARY.md` plus `docs/adr/`. See `docs/agents/domain.md`.
