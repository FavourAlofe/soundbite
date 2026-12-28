# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 0.3, automated checks

Start this in a new chat once the `reviews-table` pull request is merged:

```text
Read CLAUDE.md and HANDOFF.md. Start task 0.3: make GitHub Actions run db/check.sh on every pull request. First switch to main, pull, and create a branch called ci-checks. Explain only what I need to know, briefly, then let me attempt the workflow file. Review it with hints, not the solution. Once it passes, commit, push and open the pull request, then update the checklist and write the next handoff prompt.
```

Things to know:

- `db/check.sh` runs its commands inside a container called `soundbite-db`, which GitHub's machine won't have unless the workflow starts it.
- `db/check.sh` exits successfully even when a line says FAIL, so GitHub would show a green tick for a broken table. Fix this as part of the task.
- Prove it works: break a rule on purpose, see the check go red, then undo it.
- Protect `main` last, so failing pull requests can't merge.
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

All 15 lines should say PASS.

## After that

Task 0.4: the `comments` and `review_reactions` tables, in a new migration file.
