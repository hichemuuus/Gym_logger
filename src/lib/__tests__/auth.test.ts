import { describe, expect, it, vi } from 'vitest'
import { extractBearerToken } from '../auth'

// auth.ts imports the Prisma client via the @/ alias, which vitest cannot
// resolve here (no config) — this suite only exercises the pure parser.
vi.mock('@/lib/db', () => ({ db: {} }))

describe('extractBearerToken', () => {
  it('extracts a plain bearer token', () => {
    expect(extractBearerToken('Bearer abc.def.ghi')).toBe('abc.def.ghi')
  })

  it('is case-insensitive on the scheme', () => {
    expect(extractBearerToken('bearer abc')).toBe('abc')
    expect(extractBearerToken('BEARER abc')).toBe('abc')
  })

  it('tolerates surrounding whitespace', () => {
    expect(extractBearerToken('  Bearer abc  ')).toBe('abc')
  })

  it('returns null without an Authorization header', () => {
    expect(extractBearerToken(null)).toBeNull()
    expect(extractBearerToken('')).toBeNull()
  })

  it('returns null for non-Bearer schemes', () => {
    expect(extractBearerToken('Basic dXNlcjpwYXNz')).toBeNull()
    expect(extractBearerToken('Token abc')).toBeNull()
  })

  it('returns null for empty or malformed tokens', () => {
    expect(extractBearerToken('Bearer')).toBeNull()
    expect(extractBearerToken('Bearer ')).toBeNull()
    expect(extractBearerToken('Bearer !!bad!!')).toBeNull()
  })
})
