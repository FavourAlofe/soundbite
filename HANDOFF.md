# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 0.4, `comments` and `review_reactions` tables

Start this in a new chat once the `ci-checks` pull request is merged:

```text
Read CLAUDE.md and HANDOFF.md. Start task 0.4: the comments and review_reactions tables. First switch to main, pull, and create a branch called comments-and-reactions. Ask me about any undecided rules, explain only what I need to know, briefly, then let me attempt the migration. Review it with hints, not the solution. Once the checks pass, commit, push and open the pull request, then update the checklist and write the next handoff prompt.
```

Things to know:

- Put the tables in a new file, `db/migrations/003_comments_and_reactions.sql`. Don't edit 001 or 002.
- Not decided yet: the longest comment allowed, and whether blank comments are rejected as they are for reviews. Ask Favour first.
- Deleting a user or a review must also delete its comments and reactions (`ON DELETE CASCADE`).
- `db/check.sh` only runs `db/checks/reviews.sql`, so checks for the new tables need adding to it.
- Gap Favour found in 0.3: no check tries a review with no user or no album, so removing `NOT NULL` from either column still passes. Add both to `db/checks/reviews.sql`. Its `try` function reports this kind of error as `error`, so it needs a case for `not_null_violation`.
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

All 19 lines should say PASS.

## After that

Task 0.5: the `follows` and `top_albums` tables, in a new migration file.
