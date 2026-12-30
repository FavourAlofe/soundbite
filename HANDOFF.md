# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 0.6, `email_tokens` table

Start this in a new chat once the `follows-and-top-albums` pull request is merged:

```text
Read CLAUDE.md and HANDOFF.md. Start task 0.6: the email_tokens table. First switch to main, pull, and create a branch called email-tokens. Ask me about any undecided rules, explain only what I need to know, briefly, then let me attempt the migration. Review it with hints, not the solution. Once the checks pass, commit, push and open the pull request, then update the checklist and write the next handoff prompt.
```

Things to know:

- Put the table in a new file, `db/migrations/005_email_tokens.sql`. Don't edit 001 to 004.
- Already decided: a token records its purpose (email verification or password reset), is stored only as a hash, expires, and works once.
- Not decided yet: how long each kind of link lasts, and whether asking for a new link cancels the older one. Ask Favour first.
- Deleting a user must also delete their tokens (`ON DELETE CASCADE`).
- Add checks in a new file, `db/checks/email_tokens.sql`. `db/check.sh` runs every file in `db/checks/` by itself. `helpers.sql` provides the shared functions `try`, `full_id` and `fail_if`.
- Index names, including primary key names, must be unique across the whole schema. Give constraints table-specific names.
- Worth a quick recap: which rule a primary key covers compared with `UNIQUE`, and that a `CHECK` lets `NULL` through.
- For the later API steps: swapping two top 4 positions with plain updates breaks the `UNIQUE (user_id, position)` rule partway through. The simplest fix is to delete and re-insert the top 4 in one transaction.
- For the later API steps: the database can't stop members reacting to their own review (D37), so the API must.
- GitHub Actions runs `db/check.sh` on every pull request (`.github/workflows/checks.yml`). It fails if a check prints FAIL or the SQL has an error.
- The GitHub CLI (`gh`) is installed and signed in.

## Running the checks locally

Start a local database once:

```bash
docker run --name soundbite-db -e POSTGRES_PASSWORD=dev -p 5432:5432 -d postgres:16
```

If it already exists but is stopped, run `docker start soundbite-db`. Then:

```bash
bash db/check.sh
```

All 77 checks should say PASS.

## After that

Task 0.6 is the last task in phase 0. When it's merged, tick phase 0 in the roadmap and break phase 1 (Foundation) into tasks with Favour.
