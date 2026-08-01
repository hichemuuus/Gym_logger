import { db } from '@/lib/db'

// Single-user demo app — always returns the seeded user.
// In production this would resolve from the JWT/session.
// NOTE: There is currently NO authentication. Every request is served as the
// first user in the database. Do not deploy this backend publicly as-is;
// see the audit report for the required auth work.
export async function getCurrentUser() {
  const user = await db.user.findFirst({ orderBy: { createdAt: 'asc' } })
  if (!user) throw new Error('No user found. Run `bun run scripts/seed.ts`.')
  return user
}
