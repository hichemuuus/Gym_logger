import bcrypt from 'bcryptjs'

// ────────────────────────────────────────────────────────────────────────────
// Password hashing — bcrypt (cost 12).
// Plaintext passwords never leave the API boundary; only the hash is stored.
// ────────────────────────────────────────────────────────────────────────────

const BCRYPT_COST = 12

/** Hash a plaintext password (bcrypt, cost 12). */
export async function hashPassword(plain: string): Promise<string> {
  return bcrypt.hash(plain, BCRYPT_COST)
}

/** Constant-time comparison of a plaintext password against a stored hash. */
export async function verifyPassword(plain: string, hash: string): Promise<boolean> {
  try {
    return await bcrypt.compare(plain, hash)
  } catch {
    // Malformed hash (e.g. legacy/imported row) → fail closed.
    return false
  }
}
