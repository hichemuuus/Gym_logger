import { describe, expect, it } from 'vitest'
import { hashPassword, verifyPassword } from '../passwords'

describe('passwords', () => {
  it('hashes and verifies a password', async () => {
    const hash = await hashPassword('correct horse battery staple')
    expect(hash).not.toContain('correct horse')
    expect(await verifyPassword('correct horse battery staple', hash)).toBe(true)
  })

  it('rejects a wrong password', async () => {
    const hash = await hashPassword('correct horse battery staple')
    expect(await verifyPassword('wrong password', hash)).toBe(false)
  })

  it('produces unique hashes for the same password (bcrypt salt)', async () => {
    const a = await hashPassword('same-pass')
    const b = await hashPassword('same-pass')
    expect(a).not.toBe(b)
    expect(await verifyPassword('same-pass', a)).toBe(true)
    expect(await verifyPassword('same-pass', b)).toBe(true)
  })

  it('fails closed on a malformed hash', async () => {
    expect(await verifyPassword('anything', 'not-a-bcrypt-hash')).toBe(false)
    expect(await verifyPassword('anything', '')).toBe(false)
  })
})
