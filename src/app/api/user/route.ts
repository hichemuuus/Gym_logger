import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser } from '@/lib/auth'
import { updateUserSchema } from '@/lib/validation'
import { badRequest, serverError, readJson, ClientError, zodError } from '@/lib/http'

export async function GET(req: NextRequest) {
  try {
    const user = await getCurrentUser()
    return NextResponse.json(user)
  } catch (err) {
    return serverError('GET user', err, req.headers.get('x-request-id'))
  }
}

export async function PATCH(req: NextRequest) {
  try {
    const user = await getCurrentUser()
    const body = await readJson(req)
    const parsed = updateUserSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)

    const updated = await db.user.update({ where: { id: user.id }, data: parsed.data })
    return NextResponse.json(updated)
  } catch (err: any) {
    if (err instanceof ClientError) return badRequest(err.message)
    return serverError('PATCH user', err, req.headers.get('x-request-id'))
  }
}
