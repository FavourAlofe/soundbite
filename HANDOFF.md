# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 1.1, a running, checked API

Phase 1 is planned (`CLAUDE.md`, section 9). Start this in a new chat once the `plan-phase-1` branch is merged:

```text
Read CLAUDE.md and HANDOFF.md, then help me with task 1.1, a running, checked API. First switch to main, pull, and create a branch called api-foundation. Check that Node 26 works in my terminal. I'm new to writing APIs and tests, so start with a short introduction: what an API is, how REST compares with the other main types, how a request and response work, and what unit and API tests are. Then tell me which files you'll create and wait for my yes. Write the setup (D43) and explain the choices that matter. Leave GET /health and its test for me: explain the pattern with a different example route, give me hints, and review my attempt like a pull request. Finish with one or two questions, tick the box in CLAUDE.md, write the handoff for task 1.2, then commit, push and open the pull request.
```

Things to know:

- **Node:** version 26 is installed through fnm (D47), but on 2026-12-30 fnm wasn't set up in `~/.zshrc`, `~/.zprofile` or `~/.zshenv`, so `node` wasn't found. The fix is to add `eval "$(fnm env --use-on-cd --shell zsh)"` to `~/.zshrc` and open a new terminal. Ask Favour before editing that file.
- Pin Node 26 in the repo (`.node-version` and `engines`) and use the same version in GitHub Actions.
- **Teaching:** Favour is new to APIs and automated testing. Keep the introduction short, use SoundBite examples, and don't write the `/health` route or its test before Favour has tried.
- **`GET /health`** returns a 200 and a small JSON body. It must not query the database; `/health/db` comes in task 1.2.
- Keep the app separate from the code that starts listening on a port, so Supertest can test it without a running server.
- Only `apps/api` is needed now. `apps/web` and `packages/shared` come later (section 4). Docker Compose and the migration script belong to task 1.2.
- Use ESLint and Prettier (D44). Don't let Prettier reformat migrations 001 to 005, and never edit them; schema changes go in a new file.
- GitHub Actions already runs `db/check.sh` on every pull request (`.github/workflows/checks.yml`, job `check`). Keep that job's name, because the protection on `main` may depend on it. Check whether the new checks must also be made required.
- Never sign up for a service, add a card or spend money without Favour's explicit yes.
- The GitHub CLI (`gh`) is installed and signed in.

Keep these for the later API steps:

- No more table-writing exercises. SQL comes back as queries inside real features. Joins are new to Favour, so teach them when they first come up.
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
