# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: plan phase 2, API basics

Phase 1 is done: the API is live at https://soundbite-api.onrender.com, and merging into `main` deploys it. Start this in a new chat once the `first-deployment` branch is merged:

```text
Read CLAUDE.md, HANDOFF.md and docs/deployment.md, then help me plan phase 2, API basics (album search and saving). First switch to main, pull, and create a branch called plan-phase-2. Start by checking that the last merge deployed: /health and /health/db should both return ok. Then give me a short introduction to what phase 2 builds and which ideas will be new to me. Break the phase into a few tasks, each one useful piece of work with its own branch, and say what you'll write and what I'll write (D43). Ask me about any decision that changes what gets built, and wait for my yes. Then add the tasks and decisions to CLAUDE.md, write the handoff for the first task, and commit, push and open the pull request. Don't build any features in this chat.
```

Things to know:

- **Deployment:** settings, secrets and fixes for failed deploys are in `docs/deployment.md`. Render deploys every commit to `main`, including changes that only touch documents.
- **Commands:** `npm run db:start` starts Postgres, `npm run db:migrate` applies new migrations, `npm run dev` starts the API on port 3000, and `npm run check` runs formatting, linting, type checks and tests. The tests need the database running.
- **Settings:** the API and the migration script read `DATABASE_URL`. Locally it comes from `.env`, copied from `.env.example`. Once deployed it must be a real environment variable. `PORT` is read too.
- **Starting in production:** `npm start --workspace apps/api` runs the API without reading `.env`. Node runs the `.ts` files directly (D48), so nothing is compiled.
- **Migrations:** `apps/api/src/migrate.ts` records finished files in `schema_migrations`. Each file runs in its own transaction, so a migration can't use commands that refuse to run in one, such as `CREATE INDEX CONCURRENTLY`. Never edit a file that has been applied; add a new one.
- **Migrations on deploy:** they run in Render's build command (D50), and Render runs one deploy at a time. The old version stays live meanwhile, so a migration must not break it. Never run the script against Neon by hand during a deploy, because nothing stops two copies running at once.
- **Health routes:** Render's health check uses `/health`. Never point it at `/health/db`, which would keep Neon awake.
- **Tests** use a separate `soundbite_test` database that's wiped on every run. Its address is fixed in `apps/api/src/test-database.ts`, so tests can't reach a deployed database.
- **Branch protection:** `check` and `api` are both required on `main`. Keep those job names.
- **Teaching:** Favour can explain the path from merge to live and why a failed migration leaves the old version up. Still settling after 1.3, so reinforce in passing: migrations run during the build, and how commit, push and merge differ. `async`/`await` and `vi.spyOn` are still new, so recap them briefly when they next come up.
- Never sign up for a service, add a card or spend money without Favour's explicit yes. Favour creates the accounts and enters the secrets.
- The GitHub CLI (`gh`) is installed and signed in.

Keep these for the later API steps:

- Unknown URLs currently return Express's default HTML page. Consistent JSON errors (section 6) are still to be built.
- MusicBrainz asks for contact details in the User-Agent. Ask Favour which to use, and never put a personal email in the public repo.
- No more table-writing exercises. SQL comes back as queries inside real features. Joins are new to Favour, so teach them when they first come up.
- Swapping two top 4 positions with plain updates breaks the `UNIQUE (user_id, position)` rule partway through. The simplest fix is to delete and re-insert the top 4 in one transaction.
- The database can't stop members reacting to their own review (D37), so the API must.
- Email tokens: the API sets `expires_at` (24 hours to verify, 1 hour to reset), rejects expired tokens, replaces the older token when a new link is requested, and deletes a token once it's used (D40-D42).

## Running the database checks locally

With the database running (`npm run db:start`):

```bash
bash db/check.sh
```

All 95 checks should say PASS.
