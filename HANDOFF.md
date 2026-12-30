# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 0.5, `follows` and `top_albums` tables

Start this in a new chat once the `comments-and-reactions` pull request is merged:

```text
Read CLAUDE.md and HANDOFF.md. Start task 0.5: the follows and top_albums tables. First switch to main, pull, and create a branch called follows-and-top-albums. Ask me about any undecided rules, explain only what I need to know, briefly, then let me attempt the migration. Review it with hints, not the solution. Once the checks pass, commit, push and open the pull request, then update the checklist and write the next handoff prompt.
```

Things to know:

- Put the tables in a new file, `db/migrations/004_follows_and_top_albums.sql`. Don't edit 001, 002 or 003.
- Not decided yet: whether an album in someone's top 4 can be deleted (D33 blocks deleting albums with reviews), and whether a top 4 can have gaps, such as positions 1 and 3 only. Ask Favour first.
- Deleting a user must also delete their follows, in both directions, and their top 4 (`ON DELETE CASCADE`).
- Add checks in a new file, `db/checks/follows_and_top_albums.sql`. `db/check.sh` runs every file in `db/checks/` by itself, and `helpers.sql` provides the shared `try` function.
- Favour met composite primary keys in 0.4, and why their columns are automatically `NOT NULL`. Both new tables can build on that.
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

All 49 checks should say PASS.

## After that

Task 0.6: the `email_tokens` table, in a new migration file.
