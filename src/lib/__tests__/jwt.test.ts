import { describe, expect, it } from 'vitest'
import { SignJWT } from 'jose'
import { signToken, verifyToken } from '../jwt'

describe('jwt', () => {
  it('signs and verifies a token round-trip', async () => {
    const token = await signToken('user_123')
    expect(await verifyToken(token)).toBe('user_123')
  })

  it('rejects a token signed with a different secret', async () => {
    const forged = await new SignJWT({ sub: 'user_999' })
      .setProtectedHeader({ alg: 'HS256' })
      .setExpirationTime('1h')
      .sign(new TextEncoder().encode('a-completely-different-secret'))
    expect(await verifyToken(forged)).toBeNull()
  })

  it('rejects a tampered token', async () => {
    const token = await signToken('user_123')
    const tampered = token.slice(0, -2) + (token.endsWith('ab') ? 'zz' : 'ab')
    expect(await verifyToken(tampered)).toBeNull()
  })

  it('rejects garbage input', async () => {
    expect(await verifyToken('not-a-jwt')).toBeNull()
    expect(await verifyToken('')).toBeNull()
  })

  it('rejects an expired token', async () => {
    const expired = await new SignJWT({ sub: 'user_123' })
      .setProtectedHeader({ alg: 'HS256' })
      .setIssuedAt(Math.floor(Date.now() / 1000) - 7200)
      .setExpirationTime(Math.floor(Date.now() / 1000) - 3600)
      .sign(new TextEncoder().encode(process.env.JWT_SECRET ?? 'forge-dev-secret-do-not-use-in-production'))
    expect(await verifyToken(expired)).toBeNull()
  })

  it('requires a sub claim', async () => {
    const noSub = await new SignJWT({})
      .setProtectedHeader({ alg: 'HS256' })
      .setExpirationTime('1h')
      .sign(new TextEncoder().encode(process.env.JWT_SECRET ?? 'forge-dev-secret-do-not-use-in-production'))
    expect(await verifyToken(noSub)).toBeNull()
  })
})
