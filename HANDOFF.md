# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 2.1, search albums

Phase 2 is planned: 2.1 searches for albums and 2.2 opens and saves them. Start this in a new chat once the `plan-phase-2` branch is merged:

```text
Read CLAUDE.md and HANDOFF.md, then help me with task 2.1, search albums. First switch to main, pull, and create a branch called album-search. Start with a short introduction to calling another API, query parameters and error middleware. Then write your part (D43): the MusicBrainz connection, its fake for tests, JSON errors, and the setting that keeps album routes off the live site. Explain the choices that matter. Then guide me through my part: the search route, input checks, converting MusicBrainz results to our format, and the tests. Let me try before you show a solution, and review my work like a pull request. Finish by checking I can explain it, updating the docs and handoff, and opening the pull request.
```

Notes for 2.1:

- **Measure first:** only 2 of 8 MusicBrainz requests worked on 2026-12-31. At least four returned 503 "currently busy", even 1.5 seconds apart. Try again before building. If two retries (D56) aren't enough, tell Favour and rethink it.
- **Search address:** `https://musicbrainz.org/ws/2/release-group` with `query`, `fmt=json` and `limit=20`. Adding `AND primarytype:album` after the search words in brackets worked. The version that also includes EPs hasn't been confirmed, because that request got a 503.
- **Search words are untrusted:** MusicBrainz queries have their own syntax, so escape special characters in what people type.
- **Results:** `artist-credit` is a list, so join each `name` with its `joinphrase`. `first-release-date` can be a full date or only a year, and can be missing.
- **Covers:** `https://coverartarchive.org/release-group/ID/front-500` redirects to the image, or returns 404 if there isn't one.
- **Off on the live site (D55):** the setting must be off unless it's turned on, so forgetting it on Render is safe. Turn it on in `.env.example` and in tests, and never on Render. Test that the routes return 404 when it's off, and add it to `docs/deployment.md`.
- **User-Agent (D54):** use `https://github.com/FavourAlofe/soundbite` as the contact.

Note for 2.2: two people can save the same album at once, so the insert needs `ON CONFLICT`. Opening the ID of a single should return 404 (D53).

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
