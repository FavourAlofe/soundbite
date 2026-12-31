# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 1.2, a database that keeps its data

Task 1.1 is done: the API starts, `GET /health` works, and linting, type checks and tests run on every pull request. Start this in a new chat once the `api-foundation` branch is merged:

```text
Read CLAUDE.md and HANDOFF.md, then help me with task 1.2, a database that keeps its data. First switch to main, pull, and create a branch called database-setup. Start with a short introduction: what Docker Compose adds to the docker run command I already use, what a migration script does, and how an API connects to a database. Then tell me which files you'll create and wait for my yes. Write the setup (D43) and explain the choices that matter. Leave GET /health/db and its tests for me, including what happens when the database is down: explain the pattern with a different example, give me hints, and review my attempt like a pull request. Finish with one or two questions, tick the box in CLAUDE.md, write the handoff for task 1.3, then commit, push and open the pull request.
```

Things to know:

- **Commands:** `npm run dev` starts the API on port 3000. `npm run check` runs formatting, linting, type checks and tests.
- **How the API is split:** `apps/api/src/app.ts` builds the app and holds the routes; `server.ts` only opens the port. Tests import `app.ts`.
- **TypeScript:** Node runs the `.ts` files directly (D48), so relative imports end in `.ts`. Stay on 6.0 until typescript-eslint supports 7 (D49).
- **`GET /health`** returns 200 and `{ "status": "ok" }`. It must never query the database; that's the job of `/health/db`.
- **Teaching:** Favour has written one route and one API test, and has covered 404 versus 500 and why the app and server are separate. New in this task: `async` handlers, database connections and handling a failure on purpose.
- **Database container:** `db/check.sh` and the `check` job both expect a container named `soundbite-db` running `postgres:16`. Favour may already have one from `docker run`, which would clash with a Compose container of the same name or port. Look at what it holds and ask before removing it.
- **Migrations:** the script is our own (D45). Never edit 001 to 005. Prettier skips everything in `db/`, `.github/` and Markdown files.
- **GitHub Actions:** the `api` job has no database yet, so it needs one before database tests can run there. Keep the job names `check` and `api`.
- **Branch protection:** when the pull request for 1.1 was opened, only `check` was required on `main`. Confirm whether `api` has been made required too.
- `.env` is already ignored by Git; `.env.example` is allowed.
- Never sign up for a service, add a card or spend money without Favour's explicit yes.
- The GitHub CLI (`gh`) is installed and signed in.

Keep these for the later API steps:

- No more table-writing exercises. SQL comes back as queries inside real features. Joins are new to Favour, so teach them when they first come up.
- Swapping two top 4 positions with plain updates breaks the `UNIQUE (user_id, position)` rule partway through. The simplest fix is to delete and re-insert the top 4 in one transaction.
- The database can't stop members reacting to their own review (D37), so the API must.
- Email tokens: the API sets `expires_at` (24 hours to verify, 1 hour to reset), rejects expired tokens, replaces the older token when a new link is requested, and deletes a token once it's used (D40-D42).

## Running the database checks locally

Start a local database once:

```bash
docker run --name soundbite-db -e POSTGRES_PASSWORD=dev -p 5432:5432 -d postgres:16
```

If it already exists but is stopped, run `docker start soundbite-db`. Then:

```bash
bash db/check.sh
```

All 95 checks should say PASS.
