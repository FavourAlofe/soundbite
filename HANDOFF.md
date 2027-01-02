# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 2.2, open and save an album

Search works (2.1). Start this in a new chat once the `album-search` branch is merged:

```text
Read CLAUDE.md and HANDOFF.md, then help me with task 2.2, open and save an album. First switch to main, pull, and create a branch called album-saving. Start with a short introduction to route parameters, and to running SELECT and INSERT from the API with parameterized queries. Then write your part (D43): the MusicBrainz lookup by ID, its fake data, and clearing test data between tests. Explain the choices that matter. Then guide me through my part: the GET /albums/:id route, its SELECT and INSERT, "not found" handling, and the tests. Let me try before you show a solution, and review my work like a pull request. Finish by checking I can explain it, updating the docs and handoff, and opening the pull request.
```

Notes for 2.2:

- **Lookup address:** `https://musicbrainz.org/ws/2/release-group/ID?inc=artist-credits&fmt=json`. All 6 test lookups worked on 2026-12-31, when only 19 of 58 searches did.
- **Reuse `getJson` in `musicbrainz.ts`:** it already handles the gap, time limit and retries. Any reply below 500 currently becomes a plain error, so a MusicBrainz 404 would reach the visitor as a 500. The lookup must turn it into "not found". The busy message says "Album search", so reword it to suit both.
- **Singles (D53):** opening the ID of a single should return 404. The `ReleaseGroup` type needs `primary-type` for that.
- **Check the ID first:** `albums.id` is a `UUID` column, so Postgres throws an error if the ID isn't a valid UUID.
- **Saving:** two people can save the same album at once, so the insert needs `ON CONFLICT`.
- **Same format as search:** reply with `id`, `title`, `artist`, `releaseYear` and `coverUrl`. The columns are `release_year` and `cover_url`. `toAlbum` in `albums.ts` already converts MusicBrainz results.
- **Test database:** it's created empty, with no tables, so the setup must apply the migrations.

Things to know:

- **Deployment:** settings, secrets and fixes for failed deploys are in `docs/deployment.md`. Render deploys every commit to `main`, including changes that only touch documents.
- **Commands:** `npm run db:start` starts Postgres, `npm run db:migrate` applies new migrations, `npm run dev` starts the API on port 3000, and `npm run check` runs formatting, linting, type checks and tests. The tests need the database running.
- **Settings:** the API and the migration script read `DATABASE_URL`. Locally it comes from `.env`, copied from `.env.example`. Once deployed it must be a real environment variable. `PORT` is read too. `ALBUM_ROUTES=on` turns on the album routes; never set it on Render (D55).
- **Errors:** throw `new HttpError(status, message)` from `errors.ts` and the visitor gets `{ "error": message }`. The two health routes keep their own `{ "status": ... }` replies.
- **Fake MusicBrainz:** `fakeMusicBrainz(...)` lines up one reply per expected request, and a test that forgets it can't reach the network. Never import it outside tests: it loads Vitest, which isn't installed on Render.
- **Starting in production:** `npm start --workspace apps/api` runs the API without reading `.env`. Node runs the `.ts` files directly (D48), so nothing is compiled.
- **Migrations:** `apps/api/src/migrate.ts` records finished files in `schema_migrations`. Each file runs in its own transaction, so a migration can't use commands that refuse to run in one, such as `CREATE INDEX CONCURRENTLY`. Never edit a file that has been applied; add a new one.
- **Migrations on deploy:** they run in Render's build command (D50), and Render runs one deploy at a time. The old version stays live meanwhile, so a migration must not break it. Never run the script against Neon by hand during a deploy, because nothing stops two copies running at once.
- **Health routes:** Render's health check uses `/health`. Never point it at `/health/db`, which would keep Neon awake.
- **Tests** use a separate `soundbite_test` database that's wiped on every run. Its address is fixed in `apps/api/src/test-database.ts`, so tests can't reach a deployed database.
- **Branch protection:** `check` and `api` are both required on `main`. Keep those job names.
- **Teaching:** Favour can explain a search from request to reply, and why a test that never reaches a check proves nothing. Still settling after 2.1: what's fake and what's real in a test, MusicBrainz's reply versus ours, and when our database is used instead of MusicBrainz. Small diagrams and fill-in-the-blank code helped most. Python habits slip in, so point out the JavaScript version.
- Never sign up for a service, add a card or spend money without Favour's explicit yes. Favour creates the accounts and enters the secrets.
- The GitHub CLI (`gh`) is installed and signed in.

Keep these for the later API steps:

- In phase 3, put the album routes behind login, then remove the setting that turns them off (D55). Rate limits matter once they're live, because every member shares our 1 MusicBrainz request per second.
- Never put a personal email in the public repo.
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
