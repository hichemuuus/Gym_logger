import { db } from '@/lib/db'
import { verifyToken } from '@/lib/jwt'

// ────────────────────────────────────────────────────────────────────────────
// Request authentication.
// Every protected route calls getCurrentUser(req); it resolves the user from
// the `Authorization: Bearer <JWT>` header and throws AuthError (→ 401) when
// the token is missing, invalid, expired, or belongs to a deleted account.
// ────────────────────────────────────────────────────────────────────────────

export class AuthError extends Error {
  constructor(message = 'Authentication required') {
    super(message)
    this.name = 'AuthError'
  }
}

/** Extract and verify the Bearer token; throws AuthError on any failure. */
export async function getCurrentUser(req: Request) {
  const token = extractBearerToken(req.headers.get('authorization'))
  if (!token) throw new AuthError()

  const userId = await verifyToken(token)
  if (!userId) throw new AuthError('Session expired or invalid — please log in again')

  const user = await db.user.findUnique({ where: { id: userId } })
  if (!user) throw new AuthError()
  return user
}

/** Pure header parser (unit-testable). Returns the token or null. */
export function extractBearerToken(authorization: string | null): string | null {
  if (!authorization) return null
  const match = /^Bearer\s+([A-Za-z0-9\-._~+/]+=*)$/i.exec(authorization.trim())
  return match ? match[1] : null
}
