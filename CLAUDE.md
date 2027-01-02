# CLAUDE.md: SoundBite

A Letterboxd for music albums. Last updated: 2027-01-01.

This file is the source of truth for the project. If code or conversation conflicts with it, stop and ask, then update it.

**Status labels**
- **DECIDED**: Favour chose this. Don't change it without asking.
- **PROPOSED**: Claude recommended this and Favour hasn't confirmed it. Don't build on it until it's confirmed.
- **OPEN**: an unanswered question, listed under "Open questions".

## 1. Working agreement for Claude

1. **Ask before each step.** Say what the step is, why it's next, and which files it touches. Wait for a yes.
2. **Don't assume on things that matter.** If a feature, tool, cost or design decision isn't covered here, add it to "Open questions" and ask.
3. **Split the work by what it teaches (D43).**
   - **Claude writes the setup:** config files, linting, Docker and test boilerplate. Explain the choices that matter, then Favour reviews it.
   - **Favour writes the parts worth explaining in an interview:** API routes, auth logic, SQL joins, React components and taste match. Explain the concept, let Favour attempt it, then review the attempt like a pull request, with hints. Don't hand over a full solution before an attempt unless asked.
   - **Keep teaching short.** Explain only what's new.
4. **Check understanding.** Before moving on, ask one or two questions that Favour answers in their own words. Include setup Claude wrote.
5. **Keep it simple.** Pick the plainest option that works. Settle small details with a sensible default and mention it in one line; ask only when the answer changes what gets built. Each branch delivers one useful piece of work, not a fragment such as a single table.
6. **Match the level.** Favour is a third-year CS student, new to React, TypeScript, writing APIs and automated testing, and a novice at SQL. Define new terms when they first come up.
7. **Be honest.** Point out mistakes, risks and weak design choices, including Claude's own.
8. **Protect the scope.** Check new ideas against section 3 before building them.
9. **Keep this file current.** Update decisions, questions and progress at the end of each step.
10. **Never spend money unasked.** Don't buy anything, start a paid plan or add a card without Favour's explicit yes.

## 2. Purpose

A social web app where members rate and review music albums, show off their favourites, add friends, and compare taste.

**Goals, in priority order**
1. Learn full-stack software engineering best practices.
2. Be able to understand and explain every design choice.
3. Produce a strong portfolio project without it taking too long.
4. Leave room for a mobile app later.

**How it differs:** Musicboard and Record Club already cover similar ground. Taste match is this project's signature feature.

## 3. Features

### In scope (DECIDED)
- Sign up, then log in with email or username.
- A verified account is required to use the app. Everyone else sees only the sign-up, login, verification and password reset pages.
- Reset a forgotten password by email.
- Delete account.
- Find albums.
- Review albums with a star rating (half stars allowed), text, or both. One editable review per album.
- Like or dislike reviews.
- Comment on reviews.
- Show an ordered top 4 albums on the profile. They don't have to be reviewed.
- Follow members instantly (one-way), and see their ratings and reviews.
- Taste match: compare two members' ratings.
- Reviews, ratings and top 4s are visible to every verified, logged-in member.

### Not now (DECIDED)
- Private accounts and visibility rules. Broader authorization may come later.
- Top 5 or top 10 lists.
- App-wide album rankings.
- Mobile app. It comes after the web version.

### Not now (PROPOSED)
- Direct messages, recommendations, custom lists, image uploads, real-time notifications, and microservices.

## 4. Tech stack

DECIDED.

| Part | Choice | Why |
|---|---|---|
| Language | TypeScript | One language for web, API and future mobile |
| Web | React + Vite | Skills carry over to React Native |
| API runtime | Node.js 26, installed with fnm | Runs our TypeScript code on the server; fnm switches Node versions per project |
| API framework | Express | Handles routes and requests; small and widely documented |
| API style | REST | A set of conventions for URLs and HTTP methods; works for web and mobile |
| Database | PostgreSQL | Users, reviews and friends are relational data |
| Data access | Plain parameterized SQL, no ORM at first | Teaches SQL directly |
| Album data | MusicBrainz API | Free for non-commercial use |
| Cover images | Cover Art Archive | Uses the same IDs as MusicBrainz |
| Mobile, later | React Native + Expo | Can reuse types, validation and API client |

### Hosting, email and costs (DECIDED)

**Rule:** use the tools and workflow a real team would, on free tiers, and pay only when a free option blocks us. Expected cost up to launch: $0.

| Need | While building | Live | Free-tier catch (checked 2026-12-31) |
|---|---|---|---|
| Web app | Local Vite server | Render static site | None significant for this project |
| API | Local Node.js | Render free web service | Sleeps after 15 idle minutes; takes about a minute to wake |
| Database | Postgres in Docker | Neon free Postgres | 1 GB per project; sleeps when idle but wakes quickly |
| Email | Mailpit in Docker (nothing is really sent) | Resend | 100 emails a day; needs a domain we own to email real users |
| Automated checks | GitHub Actions | GitHub Actions | Free for public repositories |
| Domain | Not needed | GitHub Student Developer Pack | Free for the first year only |

- Avoid Render's free Postgres: it expires after 30 days.
- Claim the student domain just before launch, so the free year isn't wasted. Check its renewal price first.
- Without the student offer, a domain usually costs about US$10-20 a year.
- Put web and API on subdomains of that domain so login cookies work reliably.
- Optional later: pay for an always-on API only while job hunting, to avoid the slow wake-up.
- Send email through one small module so the provider can be swapped.
- Recheck free-tier limits before launch, because they change.
- Settings, secrets and what to do when a deploy fails are in `docs/deployment.md`.

### Testing (DECIDED)

| Level | Tool | Covers |
|---|---|---|
| Unit | Vitest | Pure logic, such as taste match |
| API | Vitest + Supertest, with a real test database | Routes, SQL, permissions |
| Components | React Testing Library | Forms and interactive UI |
| End-to-end | Playwright | One or two critical journeys, added near the end |

### Repo layout (DECIDED)

One repository using npm workspaces:

```text
apps/api          Express API
apps/web          React app (added at the React step)
apps/mobile       later
packages/shared   shared types and validation (added when first needed)
```

## 5. High-level design

```text
React web app ----\
                   >--- REST API ---> PostgreSQL
Mobile app, later-/        |
                           +--------> MusicBrainz + Cover Art Archive
```

- Clients talk only to our API. They never access the database directly.
- Business rules and permission checks live in the API, so web and mobile get the same behaviour.
- MusicBrainz code sits in one module, so the source can be replaced without touching the rest of the app.

### Album data flow (DECIDED)
1. A member submits a search. The API queries MusicBrainz.
2. When someone opens an album, the API looks in our `albums` table first.
3. If it's missing, the API fetches it and saves the ID, title, artist, year and cover link.
4. Reviews, profiles and feeds read album details from our database.

Searches always go to MusicBrainz, because our database only holds albums someone has opened. Search shows up to 20 albums and EPs, with no paging. The cover link is built from the album's ID and saved without checking that an image exists, so the web app shows a placeholder when it doesn't.

### MusicBrainz constraints
- About 1 request per second per IP address. Going over returns HTTP 503.
- It can also return 503 "currently busy" when we're within the limit. Only 19 of 58 test searches worked on 2026-12-31, in bursts, so we retry (D56). All 6 lookups by ID worked.
- Every request needs a User-Agent with the app name, version and contact details. Ours links to the public GitHub repo (D54).
- Non-commercial use is free. Commercial use means contacting MusicBrainz about a plan.
- Search on submit, not on every keystroke.
- Year and cover art can be missing, so the interface needs fallbacks.

References: [rate limits](https://musicbrainz.org/doc/MusicBrainz_API/Rate_Limiting), [API overview](https://musicbrainz.org/doc/MusicBrainz_API)

### Taste match (DECIDED)

1. Take the albums both members have rated. Ignore text-only reviews.
2. Score each one: `closeness = max(0, 1 - difference / 3)`.
3. Average the scores and show a percentage.
4. Under 5 shared albums, show "Not enough albums in common yet".
5. Always show the count: "77% match, based on 12 shared albums".

| Difference in stars | 0 | 0.5 | 1 | 1.5 | 2 | 2.5 | 3+ |
|---|---|---|---|---|---|---|---|
| Closeness | 100% | 83% | 67% | 50% | 33% | 17% | 0% |

Example: 5/5, 4/3, 3.5/3, 5/3 and 2/2 average to 77%.

Agreeing that an album is bad counts as shared taste. Albums only one person rated don't lower the score. Possible later upgrade: give albums both people loved extra weight.

### Account deletion (DECIDED)

One "are you sure?" step, then the account and everything tied to it is deleted: ratings, reviews, comments, likes, dislikes, follows, top 4 and sessions, plus other people's comments on its reviews. Use `ON DELETE CASCADE`.

### Data model (draft)

| Table | Purpose | Key rules |
|---|---|---|
| `users` | Accounts and profiles | Stores a password hash, never the password; email and username unique, ignoring case; usernames are 3-30 letters, numbers or underscores; records when email was verified |
| `albums` | Albums saved on first use | ID is the MusicBrainz release group ID |
| `reviews` | Rating plus optional text | Belongs to one user and one album; one per user per album; must have a rating, text, or both; ratings run from 0.5 to 5 in half steps; text is at most 5,000 characters and can't be blank |
| `comments` | Comments on reviews | Belongs to one user and one review; flat, no replies to comments; text is at most 1,000 characters and can't be blank |
| `review_reactions` | Likes and dislikes | One reaction per user per review; the API rejects reactions to your own review |
| `follows` | Who follows whom | One-way; no duplicates or following yourself |
| `top_albums` | A member's top 4 | Positions 1-4, one album per position, no repeats; gaps are allowed |
| `email_tokens` | Email verification and password reset links | Records its purpose; stores a hash of the token, never the token; verification lasts 24 hours, reset 1 hour; one per user per purpose, so a new link replaces the old one; deleted once used |

Taste match uses only reviews that have a rating.

Login session storage will be designed in the auth step.

## 6. Engineering practices

**Security**
- Hash passwords with a trusted library. Never write custom cryptography.
- Verification and reset links expire and work once. A password reset ends existing sessions. The response never reveals whether an email is registered.
- Rate-limit login, sign-up and email requests.
- Members can edit or delete only their own content. The server enforces this from day one, even without private accounts.
- Validate all input on the server.
- Use parameterized SQL queries to prevent SQL injection.
- Keep secrets in environment variables and out of Git.

**Data integrity**
- Enforce important rules with database constraints, not only application code.
- Change the schema through versioned migrations.

**Code quality**
- Use TypeScript strict mode, a linter and a formatter.
- Prefer simple, readable code. Add an abstraction only when there's a real need.
- Handle errors deliberately, with consistent API error responses.

**Testing**
- Write tests with each feature. Start with auth, ownership checks and taste match.
- Use a fake MusicBrainz in tests so they don't depend on the network.

**Workflow**
- One task = one chat = one branch = one pull request. Never commit straight to `main` after the first commit.
- Break only the current phase into tasks. Plan the next phase when it starts.
- Before each commit, check the staged files for secrets and unrelated changes. Stage files by name.
- End every task the same way: checks pass, Favour explains it, the box in section 9 is ticked and `HANDOFF.md` has the next prompt (both in the same pull request), then merge.
- Run linting and tests automatically on every pull request.
- Keep the README and this file up to date.

**Definition of done:** it works, it's tested, errors are handled, docs are updated, and Favour can explain it.

## 7. Decision log

| # | Decision | Status | Why | Trade-off |
|---|---|---|---|---|
| D1 | Build a Letterboxd for music albums | DECIDED | More specific than a generic social clone | Similar apps exist |
| D2 | Web first, mobile later | DECIDED | Keeps the first version manageable | No mobile app at launch |
| D3 | Reviews attach to release groups, not releases | DECIDED | Editions of one album share one set of reviews | Can't review a specific edition |
| D4 | Top 4 only | DECIDED | Simple and focused | Less customization |
| D5 | Account required, content visible to all members | DECIDED | Avoids complex visibility rules | Visitors can't browse, so recruiters need a demo account |
| D6 | Include taste match | DECIDED | Sets the app apart; good SQL practice | Needs overlapping ratings to be useful |
| D7 | Separate REST API (Node.js + Express) | DECIDED | Shared by web and mobile | More setup than an all-in-one framework |
| D8 | Save albums on first use | DECIDED | Faster pages, fewer API calls, survives MusicBrainz outages | Details can go stale |
| D9 | Plain SQL before an ORM | DECIDED | Builds SQL skills | More code to write by hand |
| D10 | Adding a friend is an instant, one-way follow | DECIDED | No request or approval flow | Not a mutual friendship |
| D11 | One editable review per album | DECIDED | Simple; one rating per person per album | No history of relistens |
| D12 | Half stars | DECIDED | More detail for ratings and taste match | Slightly fiddlier input |
| D13 | A review can be a rating, text, or both | DECIDED | Low effort to take part | Text-only reviews don't count towards averages or taste match |
| D14 | Top 4 is ordered; reviews not required | DECIDED | Quick to set up a profile | Must store positions |
| D15 | Forgotten-password reset by email | DECIDED | Expected in a real app; teaches token security | Needs an email service |
| D16 | Log in with email or username | DECIDED | Convenient, small extra cost | Usernames can't contain "@"; both must be unique, ignoring case |
| D17 | One repo with npm workspaces | DECIDED | Shared types; web and API change together | A little setup |
| D18 | Vitest, Supertest, React Testing Library, Playwright | DECIDED | One main test runner; realistic API tests | Several tools, introduced one at a time |
| D19 | Name: SoundBite | DECIDED | Favour's choice; memorable and music-related | Common phrase, so the ideal domain may be taken |
| D20 | Likes and dislikes on reviews | DECIDED | Lets members react either way | Dislikes may discourage some reviewers |
| D21 | Lowest rating is half a star | DECIDED | Ten even steps | None significant |
| D22 | Email verification required | DECIDED | Confirms reset emails will arrive; makes fake accounts harder | Extra sign-up step; doesn't stop someone with several emails |
| D23 | Deleting an account deletes everything tied to it | DECIDED | Respects the member; leftover ratings can't inflate scores | Some discussions disappear |
| D24 | Leave out album rankings for now | DECIDED | Protects the 10-12 week target | No app-wide chart at launch |
| D25 | Taste match by average closeness on shared albums | DECIDED | Easy to explain and always 0-100% | Doesn't adjust for harsh or generous raters |
| D26 | Render, Neon and Resend | DECIDED | Chosen by Claude to fit the cost rule | API is slow to wake |
| D27 | Unverified accounts can't use the app | DECIDED | One simple rule | Members must open their email before trying it |
| D28 | Local development in Docker, domain only at launch | DECIDED | Close to a real team workflow at no cost | Docker is one more tool to learn |
| D29 | Usernames: 3-30 letters, numbers or underscores | DECIDED | Simple, and never confused with an email | No spaces or symbols |
| D30 | One task per chat, branch and pull request | DECIDED | Focused reviews; progress lives in the repo, not in chats | A little admin for each task |
| D31 | Set up automated checks right after the `reviews` table | DECIDED | Every later pull request gets checked | Some setup before there's an app |
| D32 | Review text is at most 5,000 characters | DECIDED | Room for a proper review; blocks huge pastes | Very long reviews don't fit |
| D33 | An album with reviews can't be deleted | DECIDED | Removing an album can't silently wipe members' reviews | Its reviews must be dealt with first |
| D34 | Review text can't be blank (empty or only whitespace) | DECIDED | Stops empty reviews | A rating-only review must leave the text out, not send `''` |
| D35 | Comments are at most 1,000 characters and can't be blank | DECIDED | Keeps comments shorter than reviews; stops empty ones | Long replies don't fit |
| D36 | Comments are a flat list under a review, with no replies to comments | DECIDED | Simple table, queries and interface | Harder to follow a back-and-forth |
| D37 | Members can't like or dislike their own review | DECIDED | Stops people boosting their own reviews | The API must enforce it, because a `CHECK` can't look at another table |
| D38 | An album in someone's top 4 can't be deleted | DECIDED | Same rule as D33; members never silently lose a pick | A faulty album must be corrected, or its picks moved, first |
| D39 | A top 4 can have gaps | DECIDED | Four independent slots; the database can enforce every rule | The profile page must handle empty slots |
| D40 | Verification links last 24 hours, reset links 1 hour | DECIDED | A reset link can take over an account, so it gets less time | Slow emails can mean expired links |
| D41 | Asking for a new link cancels the older one of the same kind | DECIDED | At most one working link per member per purpose; the database can enforce it | If two emails arrive, only the newest works |
| D42 | A token's row is deleted once it's used | DECIDED | Simplest way to make links single use | Can't tell "already used" from "never existed" |
| D43 | Claude writes the setup; Favour writes the core features; tasks are bigger and teaching is shorter | DECIDED | Moves faster while keeping practice on the skills that matter most | Less hands-on practice with tooling |
| D44 | ESLint for linting, Prettier for formatting | DECIDED | Widely used, with strong TypeScript and React support | Two tools to set up instead of one |
| D45 | Apply migrations with a small script of our own | DECIDED | Works with files 001-005 unchanged; Favour can explain every line | We maintain it, and it's less proven than a library |
| D46 | First deployment is a tiny Express API with `/health` and `/health/db` | DECIDED | Proves hosting and the database work while there's little to debug | Brings a little Express forward from phase 2 |
| D47 | Node.js 26, managed with fnm | DECIDED | Long-term support until April 2029 | Everyone working on the project must install it |
| D48 | Node runs our TypeScript files directly, with no build step; `tsc` only checks types | DECIDED | Fewer tools and less to go wrong | Imports must end in `.ts`, and a few TypeScript-only features, such as enums, aren't allowed |
| D49 | Stay on TypeScript 6.0 for now | DECIDED | typescript-eslint doesn't support version 7 yet (checked 2026-12-30) | We upgrade later |
| D50 | Migrations run in Render's build command | DECIDED | Runs once per deploy, and a failure keeps the old version live; the pre-deploy step isn't free | The old version briefly runs against the new tables, so migrations mustn't break it |
| D51 | Render's settings live in its dashboard, recorded in `docs/deployment.md` | DECIDED | Simplest for one service | The notes can drift from the real settings; reconsider `render.yaml` when the web app is added |
| D52 | Render and Neon both run in Ohio, with Postgres 16 | DECIDED | Close to Favour and to each other; same Postgres version as local and tests | Region can't be changed later; a newer Postgres needs a new Neon project |
| D53 | "Album" means MusicBrainz albums and EPs, including live albums, compilations and soundtracks, but not singles | DECIDED | Covers what people review as an album | Some remixes and fan-made results appear |
| D54 | The MusicBrainz User-Agent uses the public GitHub repo link as its contact | DECIDED | Gives them a way to reach us and keeps personal emails private | They'd have to contact us through GitHub |
| D55 | Album routes stay off the live site until login exists | DECIDED | Keeps the rule that only verified members use the app (D27) | Phase 2 can only be tried locally until phase 3 |
| D56 | When MusicBrainz is busy, retry up to five times, then return a clear "try again" error | DECIDED | Two retries weren't enough: 3 of 6 real searches gave up | A failed search usually takes about 7 seconds, or up to 30 if MusicBrainz stops responding |
| D57 | Save the cover link without checking that the image exists | DECIDED | Claude's default; one less outside request, and covers added later just work | The web app must handle missing images |

## 8. Open questions

None right now. Add new ones here as `- [ ] question`. When one is answered, record it in the decision log and remove it from this list.

## 9. Roadmap

Target: 10-12 weeks at 8-10 hours a week. Each step needs Favour's go-ahead before it starts.

| Done | Step | Weeks |
|---|---|---|
| [x] | **0. Design:** finish the tables, first automated checks | 0.5 |
| [x] | **1. Foundation:** repo, Docker, linting, more automated checks, first free deployment | 1 |
| [ ] | **2. API basics:** TypeScript, Express, album search and saving **(current)** | 1.5 |
| [ ] | **3. Auth:** sign up, log in, sessions, email verification, password reset | 2.5 |
| [ ] | **4. Reviews API:** create, edit and delete, with ownership checks | 1 |
| [ ] | **5. React:** auth, search, album and profile pages | 2 |
| [ ] | **6. Social:** follows, feed, reactions, comments, top 4 | 1.5 |
| [ ] | **7. Taste match** | 0.5 |
| [ ] | **8. Launch:** domain, real email, demo account, README, diagram | 1 |
| | **Total** | **11.5** |
| [ ] | **Later:** mobile app | |

**If we fall behind (PROPOSED), cut in this order:** Playwright tests, dislikes, comments. Never cut security, API tests or taste match.

### Current phase: 2. API basics

Each box is one task, ticked in that task's pull request.

- [x] **2.1 Search albums** (branch `album-search`)
  - Delivers: `GET /albums/search?q=...`, and errors as JSON on every route.
  - Claude: MusicBrainz connection (User-Agent, time limit, 1 request per second, retries), its fake for tests, error handling, and the setting that keeps album routes off the live site.
  - Favour: the search route, input checks, converting MusicBrainz results to our format, and their tests.
- [ ] **2.2 Open and save an album** (branch `album-saving`)
  - Delivers: `GET /albums/:id`, which reads our database first and saves albums it doesn't have.
  - Claude: MusicBrainz lookup by ID, its fake data, and clearing test data between tests.
  - Favour: the route, its `SELECT` and `INSERT`, "not found" handling, and their tests.

In phase 3, put the album routes behind login, then remove the setting that turns them off (D55).

### Finished phase: 1. Foundation

- [x] **1.1 A running, checked API** (branch `api-foundation`)
  - Delivers: an API that starts locally, with linting, type checks and tests on every pull request.
  - Claude: npm workspaces, strict TypeScript, ESLint, Prettier, Vitest and Supertest setup, GitHub Actions changes, starter README.
  - Favour: `GET /health` and its test, after a short introduction to APIs and testing.
- [x] **1.2 A database that keeps its data** (branch `database-setup`)
  - Delivers: one command to start Postgres, one to apply new migrations, and an API that can query the database.
  - Claude: Docker Compose file, migration script and its tests, connection setup, `.env.example`.
  - Favour: `GET /health/db`, including what happens when the database is down.
- [x] **1.3 First free deployment** (branch `first-deployment`)
  - Delivers: a public URL that updates when `main` changes.
  - Claude: recheck free limits, Render configuration, applying migrations on deploy, deployment notes.
  - Favour: create the Render and Neon accounts, enter the secrets, explain the path from merge to live. Stop if either service asks for a card.

Render checks `/health` repeatedly, so that route must not query the database: it could keep Neon awake and use up its free allowance.

### Finished phase: 0. Design

- [x] 0.1 `users` and `albums` tables
- [x] 0.2 `reviews` table
- [x] 0.3 Automated checks: GitHub Actions runs `db/check.sh` on every pull request, then protect `main`
- [x] 0.4 `comments` and `review_reactions` tables
- [x] 0.5 `follows` and `top_albums` tables
- [x] 0.6 `email_tokens` table
