# SoundBite

A Letterboxd for music albums: rate and review albums, show off your top 4, follow friends and compare taste.

**Status:** early development. The database design is finished and the API is being built.

**Built with:** TypeScript, Node.js, Express and PostgreSQL. React comes later.

## Run it locally

You need Node.js 26. With [fnm](https://github.com/Schniz/fnm), run `fnm install` in this folder.

```bash
npm install
```

```bash
npm run dev
```

The API runs at http://localhost:3000 and restarts when you save a file.

## Checks

| Command | What it does |
|---|---|
| `npm run check` | Runs everything below, except `format` |
| `npm run format` | Formats the code with Prettier |
| `npm run format:check` | Checks the formatting without changing files |
| `npm run lint` | Looks for likely mistakes with ESLint |
| `npm run typecheck` | Checks the types with TypeScript |
| `npm test` | Runs the tests with Vitest |

GitHub Actions runs these on every pull request, along with the database checks in `db/check.sh`.

## Layout

```text
apps/api         Express API
db/migrations    database schema, as numbered SQL files
db/checks        checks that the schema enforces its rules
```

The decisions behind the project are in [CLAUDE.md](CLAUDE.md).
