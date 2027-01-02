# Deployment

The API runs on [Render](https://dashboard.render.com) and the database on [Neon](https://console.neon.tech). Both are on free plans in Ohio.

Live API: https://soundbite-api.onrender.com

## From merge to live

1. A pull request passes its checks and is merged into `main`.
2. Render sees the new commit and downloads it.
3. The build command installs the packages, then applies new migrations to Neon.
4. The start command runs the new version next to the old one.
5. Render calls `/health` on the new version. Once it passes, visitors are sent there and the old version stops.

If any step fails, the old version stays live.

## Settings

Render's settings live in its dashboard. Update this table if you change one.

| Render setting | Value |
|---|---|
| Service type | Web Service |
| Branch | `main` |
| Region | Ohio |
| Root directory | Empty, because the build needs the whole repo |
| Build command | `npm ci --omit=dev && npm run db:migrate` |
| Start command | `npm start --workspace apps/api` |
| Instance type | Free |
| Health check path | `/health` |
| Auto-deploy | On commit |

| Neon setting | Value |
|---|---|
| Postgres version | 16, the same as `compose.yaml` |
| Region | AWS US East 2 (Ohio) |

- **Node.js version:** Render reads it from `.node-version`.
- **Health check:** never use `/health/db`. Render checks every few seconds, which would keep Neon awake and use up its free hours.
- **Auto-deploy:** "After CI checks pass" wouldn't work, because our checks run on pull requests and not on `main`. Branch protection already requires them before a merge.

## Secrets

`DATABASE_URL` is the only one. It's stored in Render's environment settings and contains the database password, so never put it in Git, a chat or a screenshot.

Copy it from Neon with **connection pooling off**, because Neon recommends a direct connection for migrations. It should end with `?sslmode=verify-full`, which encrypts the connection and checks that the server really is Neon:

```text
postgresql://USER:PASSWORD@HOST/DATABASE?sslmode=verify-full
```

If it leaks, reset the password in Neon, then update the value in Render.

## Settings to leave off

Don't add `ALBUM_ROUTES` on Render. Album routes work only when it's `on`, and they must stay off the live site until login exists (D55). While it's missing, `/albums/search` returns 404.

## Migrations

They run in the build command because Render's pre-deploy step isn't on the free plan. The start command would be a poor place: it also runs each time the API wakes from sleep.

The old version keeps running for a short time after a migration is applied. So a migration must not break the version that's already live. For example, to remove a column, first deploy code that no longer uses it, then remove it in a later pull request.

## When something goes wrong

- **A deploy failed:** read its log in Render. The old version is still live. Fix the problem in a new pull request.
- **A bad version is live:** revert its pull request on GitHub and merge the revert. This doesn't undo migrations. Fix those with a new migration.
- **`/health` works but `/health/db` returns 503:** the API is fine but can't reach the database. Check Render's logs, `DATABASE_URL`, and Neon's status and usage.
- **The first request takes about a minute:** the API was asleep. This is normal on the free plan.

## Free limits

Checked 2026-12-31 on [Render](https://render.com/docs/free) and [Neon](https://neon.com/docs/introduction/plans). Recheck before launch.

| | Limit | Over the limit |
|---|---|---|
| Render | Sleeps after 15 idle minutes; 750 running hours, 5 GB outbound traffic and 500 build minutes a month | With no card, services or builds pause until next month. With a card, extra traffic and build minutes are billed |
| Neon | Sleeps after 5 idle minutes; 1 GB storage, 100 compute hours and 5 GB traffic a month | Compute or traffic: the database pauses until next month. Storage: new data is refused |
