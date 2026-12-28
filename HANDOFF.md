# Handoff

The prompt and notes for the next chat. `CLAUDE.md` holds the full plan, rules and task checklist (section 9). Update this page at the end of every task.

## Now: task 0.2, the `reviews` table

Branch: `reviews-table`. Favour writes `db/migrations/002_reviews.sql`; Claude gives hints, not the solution.

To continue in a new chat, paste:

```text
Read CLAUDE.md and HANDOFF.md. We're on task 0.2, on the reviews-table branch. Run db/check.sh, then review my attempt at db/migrations/002_reviews.sql like a pull request. Give me hints, not the solution.
```

## Checking the reviews table

Start a local database once:

```bash
docker run --name soundbite-db -e POSTGRES_PASSWORD=dev -p 5432:5432 -d postgres:16
```

Then run this after each attempt (on Windows, use Git Bash), or ask Claude Code to:

```bash
bash db/check.sh
```

You're done when all 15 lines say PASS.

## Next: task 0.3, automated checks

Start this in a new chat once the `reviews-table` pull request is merged:

```text
Read CLAUDE.md and HANDOFF.md. Start task 0.3: run db/check.sh in GitHub Actions on every pull request. Explain what I need to know first, then let me attempt the workflow file and review it.
```

`db/check.sh` currently expects a local container called `soundbite-db`, and it exits successfully even when a line says FAIL. Task 0.3 needs to handle both.
