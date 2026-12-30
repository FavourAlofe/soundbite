# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: plan phase 1, Foundation

Phase 0 is finished: all the tables in the plan exist except login sessions, which are designed in the auth step. Start this in a new chat once the `faster-workflow` branch is merged:

```text
Read CLAUDE.md and HANDOFF.md. Phase 0 is done, so help me plan phase 1 (Foundation). First switch to main, pull, and create a branch called plan-phase-1. Briefly explain what the phase is for, ask me about any undecided choices, then propose two or three tasks, each one branch and one pull request that delivers something useful. For each task, say what you'll write and what I'll write (D43). Once I agree, add the list to section 9 of CLAUDE.md, write the handoff prompt for the first task, then commit, push and open the pull request. Don't start the first task.
```

Things to know:

- Favour wants to move faster (D43): Claude writes the setup and explains the choices that matter, Favour writes the core features. Keep teaching short and end each task with one or two questions. Phase 1 is mostly setup, so Claude will write most of it.
- No more table-writing exercises. SQL comes back as queries inside real features. Joins are new to this project, so teach them when they first come up.
- Phase 1 covers: repo, Docker, linting, more automated checks, first free deployment.
- Already decided: npm workspaces with `apps/api`, `apps/web` added at the React step, and `packages/shared` added when first needed (section 4). TypeScript strict mode, a linter and a formatter (section 6). Render for the API, Neon for the database.
- Not decided yet: which linter and formatter, how migrations get applied to a database that keeps its data (`db/check.sh` rebuilds a throwaway one each time), and what the first deployment contains, since Express only arrives in phase 2. Ask Favour first.
- Never sign up for a service, add a card or spend money without Favour's explicit yes.
- `main` already has the database checks: GitHub Actions runs `db/check.sh` on every pull request (`.github/workflows/checks.yml`). It fails if a check prints FAIL or the SQL has an error.
- Don't edit migrations 001 to 005. Schema changes go in a new file.
- The GitHub CLI (`gh`) is installed and signed in.

Keep these for the later API steps:

- Swapping two top 4 positions with plain updates breaks the `UNIQUE (user_id, position)` rule partway through. The simplest fix is to delete and re-insert the top 4 in one transaction.
- The database can't stop members reacting to their own review (D37), so the API must.
- Email tokens: the API sets `expires_at` (24 hours to verify, 1 hour to reset), rejects expired tokens, replaces the older token when a new link is requested, and deletes a token once it's used (D40-D42).

## Running the checks locally

Start a local database once:

```bash
docker run --name soundbite-db -e POSTGRES_PASSWORD=dev -p 5432:5432 -d postgres:16
```

If it already exists but is stopped, run `docker start soundbite-db`. Then:

```bash
bash db/check.sh
```

All 95 checks should say PASS.
