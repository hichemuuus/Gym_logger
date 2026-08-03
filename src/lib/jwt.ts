import { SignJWT, jwtVerify } from 'jose'

// ────────────────────────────────────────────────────────────────────────────
// Stateless JWT auth (HS256).
//  - JWT_SECRET: required in production; a clearly-warned dev fallback keeps
//    `npm run dev` frictionless without ever shipping a real secret.
//  - JWT_EXPIRES_IN: e.g. "7d", "30d" (default 30d). No refresh tokens —
//    clients log in again after expiry.
// ────────────────────────────────────────────────────────────────────────────

const ALGORITHM = 'HS256'
const DEV_FALLBACK_SECRET = 'forge-dev-secret-do-not-use-in-production'
const MAX_SECRET_BYTES = 64 // jose HS256 limit

let warnedFallback = false

function getSecret(): Uint8Array {
  const raw = process.env.JWT_SECRET
  if (raw && raw.length > 0) {
    const bytes = new TextEncoder().encode(raw)
    return bytes.length <= MAX_SECRET_BYTES
      ? bytes
      : new TextEncoder().encode(raw.slice(0, MAX_SECRET_BYTES))
  }
  if (process.env.NODE_ENV === 'production') {
    throw new Error('JWT_SECRET is required in production — set it in your environment')
  }
  if (!warnedFallback) {
    warnedFallback = true
    console.warn(
      '[auth] JWT_SECRET is not set — using an insecure dev fallback. ' +
        'Set JWT_SECRET in production.'
    )
  }
  return new TextEncoder().encode(DEV_FALLBACK_SECRET)
}

function getExpiry(): string {
  const v = (process.env.JWT_EXPIRES_IN ?? '30d').trim()
  return /^\d+[smhd]$/.test(v) ? v : '30d'
}

/** Sign a JWT for a user. */
export async function signToken(userId: string): Promise<string> {
  const secret = getSecret()
  return new SignJWT({ sub: userId })
    .setProtectedHeader({ alg: ALGORITHM })
    .setIssuedAt()
    .setExpirationTime(getExpiry())
    .sign(secret)
}

/**
 * Verify a JWT. Returns the user id or null when the token is missing,
 * malformed, tampered with, or expired — callers treat that as 401.
 */
export async function verifyToken(token: string): Promise<string | null> {
  try {
    const { payload } = await jwtVerify(token, getSecret(), { algorithms: [ALGORITHM] })
    const sub = payload.sub
    return typeof sub === 'string' && sub.length > 0 ? sub : null
  } catch {
    return null
  }
}
