# FORGE — AI Gym Logger & Nutrition Coach

An AI-powered fitness logger. Log workouts with PR tracking and 1RM estimates,
snap food photos for AI nutrition breakdowns, get personalized coaching, and
monitor physique progress — all with XP, streaks, and achievements.

- **Backend** — Next.js (App Router) + Prisma + SQLite, in `src/`
- **Client** — Flutter (Android-first), in `forge_flutter/`
- **AI** — optional provider for coaching, food recognition, and physique
  analysis (mock provider included for development and tests)

## Repo layout

| Path | Purpose |
| --- | --- |
| `src/` | Next.js backend: API routes, middleware, libs (validation, AI, images, gamification, HTTP, logging) |
| `forge_flutter/` | Flutter app: UI, providers, services |
| `prisma/schema.prisma` | Database schema |
| `scripts/` | Build and seed scripts |
| `public/` | Static assets (logo, robots.txt, physique placeholders) |

## Backend — quick start

Requires Node.js 20+ (developed on Node 24).

```bash
npm install
copy .env.example .env        # then adjust values (JWT_SECRET is required in production)
npx prisma db push            # create the SQLite database
bun run scripts/seed.ts       # or: npx tsx scripts/seed.ts
npm run dev                   # http://localhost:3000
```

> The seed script creates a demo user: `alex@forge.app` / `password` (override
> with `SEED_DEMO_PASSWORD`). All `/api/*` routes except `/api/auth/*` and
> `/api/health` require a `Bearer <token>` from login/register.

### Authentication

- **Endpoints** — `POST /api/auth/register` (201, returns `{token, user}`),
  `POST /api/auth/login` (returns `{token, user}`; generic 401 on bad
  credentials), `GET /api/user` for the current user.
- **Tokens** — HS256 JWTs signed with `JWT_SECRET` (must be set outside
  development; longer than 64 bytes will be truncated). Expiry defaults to
  30 days, configurable via `JWT_EXPIRES_IN` (e.g. `7d`).
- **Rate limits** — auth routes are limited to 30 req/min per IP
  (`AUTH_LIMIT`); login/register use bcrypt cost 12.
- **Clients** — the web app (`src/app/page.tsx`) gates on a persisted token
  with a login/register screen; the Flutter app stores the token in
  flutter_secure_storage and routes through a `/login` screen. A 401 anywhere
  logs the user out.

### AI provider

- `AI_PROVIDER=mock` — deterministic responses, no key required (tests, dev).
- `AI_PROVIDER=zai` — uses the z-ai-web-dev-sdk, which reads its config from a
  plaintext `.z-ai-config` file (project dir, home dir, or `/etc`). See
  `.env.example` for details and the roadmap item below.

### Verification

```bash
npm run typecheck   # tsc --noEmit
npm run lint        # eslint
npm test            # vitest (77 tests: gamification, validation, AI, images, auth, jwt, passwords)
npm run build       # next build + standalone output copy
```

### Deployment

`npm run build` produces a `.next/standalone` output (plus `public/` copied in)
that runs with plain `node server.js`. The middleware enforces rate limits
(30 req/min auth, 20 req/min AI routes, 300 req/min general), security
headers, and `no-store` caching. HTTPS terminates at your reverse proxy;
SQLite lives in `prisma/dev.db` by default — mount it on persistent storage.
The standalone server does not auto-load `.env` — set `JWT_SECRET` (and
`DATABASE_URL`, `AI_PROVIDER`, etc.) in the environment.

The `Dockerfile` packages the standalone server for any container host
(e.g. Render, Railway, Fly.io, a VPS):

```bash
docker build -t forge-backend .
docker run -p 3000:3000 --env DATABASE_URL="file:/app/prisma/dev.db" forge-backend
```

Mount the SQLite file and, once you have a hosted HTTPS URL, set the repo
`API_BASE_URL` variable (Settings → Secrets and variables → Actions →
Variables) so the Android app points at it.

## Flutter client

See `forge_flutter/README.md` for setup. The app expects the backend at
`http://10.0.2.2:3000` by default (Android emulator loopback) and can be
overridden with `--dart-define=API_BASE_URL=https://your-host`. Cleartext HTTP
is permitted **only** for local development hosts via the Android network
security config.

## Roadmap

- **Official Z.AI SDK** — replace the third-party `z-ai-web-dev-sdk` (plaintext
  key file) with the official SDK once available.
- **Remote AI images** — endpoints currently accept base64 only; wire up the
  `IMAGE_URL_ALLOWLIST` SSRF-safe remote image support.

## License

See `LICENSE`.
