import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { registerSchema } from '@/lib/validation'
import { hashPassword } from '@/lib/passwords'
import { signToken } from '@/lib/jwt'
import { badRequest, serverError, conflict, readJson, zodError } from '@/lib/http'

// POST /api/auth/register — create an account, return { token, user }.
export async function POST(req: NextRequest) {
  const requestId = req.headers.get('x-request-id')
  try {
    const body = await readJson(req)
    const parsed = registerSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)

    const { email, password, name } = parsed.data

    const existing = await db.user.findUnique({ where: { email } })
    if (existing) return conflict('An account with this email already exists')

    const passwordHash = await hashPassword(password)
    const user = await db.user.create({
      data: { email, name: name ?? null, passwordHash },
    })

    const token = await signToken(user.id)
    return NextResponse.json({ token, user }, { status: 201 })
  } catch (err: any) {
    if (err?.code === 'P2002') return conflict('An account with this email already exists')
    return serverError('Register', err, requestId)
  }
}
