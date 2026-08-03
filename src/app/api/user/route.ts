import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { updateUserSchema } from '@/lib/validation'
import { badRequest, serverError, readJson, ClientError, zodError, unauthorized } from '@/lib/http'

export async function GET(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    return NextResponse.json(user)
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET user', err, req.headers.get('x-request-id'))
  }
}

export async function PATCH(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const body = await readJson(req)
    const parsed = updateUserSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)

    const updated = await db.user.update({ where: { id: user.id }, data: parsed.data })
    return NextResponse.json(updated)
  } catch (err: any) {
    if (err instanceof AuthError) return unauthorized(err.message)
    if (err instanceof ClientError) return badRequest(err.message)
    return serverError('PATCH user', err, req.headers.get('x-request-id'))
  }
}
