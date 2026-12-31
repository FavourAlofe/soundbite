# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 1.3, first free deployment

Task 1.2 is done: Postgres runs in Docker Compose and keeps its data, `npm run db:migrate` applies new migrations, and `GET /health/db` reports whether the database answers. Start this in a new chat once the `database-setup` branch is merged:

```text
Read CLAUDE.md and HANDOFF.md, then help me with task 1.3, the first free deployment. First switch to main, pull, and create a branch called first-deployment. Start with a short introduction: what happens between merging a pull request and the new version being live, what Render and Neon each do for us, and how secrets reach a deployed app. Recheck the free limits of both services on their own websites and tell me about anything that changed. Then tell me which files you'll create, how migrations will run on each deploy, and wait for my yes. Write the setup (D43) and explain the choices that matter. Guide me through creating the Render and Neon accounts and entering the secrets myself, and stop if either one asks for a card. When it's live, check /health and /health/db with me. Finish by asking me to explain the path from merge to live, tick the box in CLAUDE.md, write the handoff for the next task, then commit, push and open the pull request.
```

Things to know:

- **Commands:** `npm run db:start` starts Postgres, `npm run db:migrate` applies new migrations, `npm run dev` starts the API on port 3000, and `npm run check` runs formatting, linting, type checks and tests. The tests need the database running.
- **Settings:** the API and the migration script read `DATABASE_URL`. Locally it comes from `.env`, copied from `.env.example`. Once deployed it must be a real environment variable. `PORT` is read too.
- **Starting in production:** `npm start --workspace apps/api` runs the API without reading `.env`. Node runs the `.ts` files directly (D48), so there's no build step, only an install.
- **Migrations:** `apps/api/src/migrate.ts` records finished files in `schema_migrations`. Each file runs in its own transaction, so a migration can't use commands that refuse to run in one, such as `CREATE INDEX CONCURRENTLY`. Never edit a file that has been applied; add a new one.
- **Migrations on deploy:** check whether Render's free plan offers a step that runs before a deploy. If not, one option is to run the migrations in the start command, before the API starts. Nothing stops two copies of the script running at once, so make sure only one can.
- **Health routes:** point Render's health check at `/health`, never `/health/db`, which would keep Neon awake.
- **Tests** use a separate `soundbite_test` database that's wiped on every run. Its address is fixed in `apps/api/src/test-database.ts`, so tests can't reach a deployed database.
- **Branch protection:** `check` and `api` are both required on `main`. Keep those job names.
- **Teaching:** Favour wrote `/health/db` and its tests, and can explain why migrations are all or nothing and what a test proves. `async`/`await` and `vi.spyOn` are still new, so recap them briefly when they next come up.
- Never sign up for a service, add a card or spend money without Favour's explicit yes. Favour creates the accounts and enters the secrets.
- The GitHub CLI (`gh`) is installed and signed in.

Keep these for the later API steps:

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
