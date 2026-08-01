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
copy .env.example .env        # then adjust values
npx prisma db push            # create the SQLite database
bun run scripts/seed.ts       # or: npx tsx scripts/seed.ts
npm run dev                   # http://localhost:3000
```

> The seed script creates a demo user. The app is currently a single-user demo:
> "log in" by selecting the user (no auth is implemented yet).

### AI provider

- `AI_PROVIDER=mock` — deterministic responses, no key required (tests, dev).
- `AI_PROVIDER=zai` — uses the z-ai-web-dev-sdk, which reads its config from a
  plaintext `.z-ai-config` file (project dir, home dir, or `/etc`). See
  `.env.example` for details and the roadmap item below.

### Verification

```bash
npm run typecheck   # tsc --noEmit
npm run lint        # eslint
npm test            # vitest (61 tests: gamification, validation, AI, images)
npm run build       # next build + standalone output copy
```

### Deployment

`npm run build` produces a `.next/standalone` output (plus `public/` copied in)
that runs with plain `node server.js`. The middleware enforces rate limits
(20 req/min AI routes, 300 req/min general), security headers, and `no-store`
caching. HTTPS terminates at your reverse proxy; SQLite lives in
`prisma/dev.db` by default — mount it on persistent storage.

## Flutter client

See `forge_flutter/README.md` for setup. The app expects the backend at
`http://10.0.2.2:3000` by default (Android emulator loopback) and can be
overridden with `--dart-define=API_BASE_URL=https://your-host`. Cleartext HTTP
is permitted **only** for local development hosts via the Android network
security config.

## Roadmap

- **Authentication** — the single biggest blocker to public deployment: the
  backend has no auth, everything resolves to the first user in the database.
- **Official Z.AI SDK** — replace the third-party `z-ai-web-dev-sdk` (plaintext
  key file) with the official SDK once available.
- **CI pipeline** — typecheck + lint + test + build on every push.
- **Remote AI images** — endpoints currently accept base64 only; wire up the
  `IMAGE_URL_ALLOWLIST` SSRF-safe remote image support.

## License

See `LICENSE`.
