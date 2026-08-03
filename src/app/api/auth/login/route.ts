import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { loginSchema } from '@/lib/validation'
import { verifyPassword } from '@/lib/passwords'
import { signToken } from '@/lib/jwt'
import { badRequest, serverError, unauthorized, readJson, zodError, ClientError } from '@/lib/http'

// POST /api/auth/login — verify credentials, return { token, user }.
// Errors are intentionally generic so the endpoint can't be used to probe
// which emails exist. Rate limited in middleware.
export async function POST(req: NextRequest) {
  const requestId = req.headers.get('x-request-id')
  try {
    const body = await readJson(req)
    const parsed = loginSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)

    const { email, password } = parsed.data
    const user = await db.user.findUnique({ where: { email } })

    const valid = user && user.passwordHash
      ? await verifyPassword(password, user.passwordHash)
      : false
    if (!user || !valid) {
      return unauthorized('Invalid email or password')
    }

    const token = await signToken(user.id)
    return NextResponse.json({ token, user })
  } catch (err: any) {
    if (err instanceof ClientError) return badRequest(err.message)
    return serverError('Login', err, requestId)
  }
}
