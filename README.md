# SoundBite

A Letterboxd for music albums: rate and review albums, show off your top 4, follow friends and compare taste.

**Status:** early development. The database design is finished and the API is being built. Album search works locally; it stays off the live site until login exists.

**Live API:** https://soundbite-api.onrender.com/health (the first request can take about a minute while it wakes up)

**Built with:** TypeScript, Node.js, Express and PostgreSQL. React comes later.

## Run it locally

You need Docker and Node.js 26. With [fnm](https://github.com/Schniz/fnm), run `fnm install` in this folder.

```bash
npm install
```

Create your local settings file:

```bash
cp .env.example .env
```

Start PostgreSQL, then create the tables:

```bash
npm run db:start
```

```bash
npm run db:migrate
```

Start the API:

```bash
npm run dev
```

The API runs at http://localhost:3000 and restarts when you save a file. Try http://localhost:3000/albums/search?q=ok+computer. MusicBrainz is often busy, so a search can take a few seconds or ask you to try again.

If album search returns 404, your `.env` is missing a newer setting. Compare it with `.env.example`.

Your data is kept when the database stops or its container is removed. To stop it, run `docker compose down`. Adding `-v` also deletes the data.

After pulling a new file in `db/migrations`, run `npm run db:migrate` again. It applies only what's missing.

## Checks

The tests need the database running. They use their own database, so your data is safe.

| Command | What it does |
|---|---|
| `npm run check` | Runs everything below, except `format` |
| `npm run format` | Formats the code with Prettier |
| `npm run format:check` | Checks the formatting without changing files |
| `npm run lint` | Looks for likely mistakes with ESLint |
| `npm run typecheck` | Checks the types with TypeScript |
| `npm test` | Runs the tests with Vitest |

GitHub Actions runs these on every pull request, along with the database checks in `db/check.sh`.

## Deployment

Merging into `main` deploys the API to Render and applies new migrations to the Neon database. See [docs/deployment.md](docs/deployment.md).

## Layout

```text
compose.yaml     local PostgreSQL
apps/api         Express API
db/migrations    database schema, as numbered SQL files
db/checks        checks that the schema enforces its rules
docs             deployment notes
```

The decisions behind the project are in [CLAUDE.md](CLAUDE.md).
