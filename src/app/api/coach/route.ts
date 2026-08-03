import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { createThreadSchema } from '@/lib/validation'
import { badRequest, serverError, readJson, ClientError, zodError, unauthorized } from '@/lib/http'

// GET /api/coach?threadId=xxx  (use "first" to get the user's most recent thread)
// If no threadId provided, returns the list of all threads.
export async function GET(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    let threadId = req.nextUrl.searchParams.get('threadId')

    if (threadId === 'first') {
      const first = await db.coachThread.findFirst({
        where: { userId: user.id },
        orderBy: { updatedAt: 'desc' },
      })
      threadId = first?.id ?? null
    }

    if (threadId) {
      // Ownership-scoped lookup — prevents reading other users' threads.
      const thread = await db.coachThread.findFirst({
        where: { id: threadId, userId: user.id },
        include: { messages: { orderBy: { createdAt: 'asc' }, take: 200 } },
      })
      return NextResponse.json({ thread })
    }

    const threads = await db.coachThread.findMany({
      where: { userId: user.id },
      orderBy: { updatedAt: 'desc' },
      include: { messages: { orderBy: { createdAt: 'desc' }, take: 1 } },
    })
    return NextResponse.json({ threads })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET coach', err, req.headers.get('x-request-id'))
  }
}

// POST /api/coach — create a new thread
export async function POST(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const body = await readJson(req)
    const parsed = createThreadSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)

    const thread = await db.coachThread.create({
      data: { userId: user.id, title: parsed.data.title ?? 'New conversation' },
    })
    return NextResponse.json({ thread })
  } catch (err: any) {
    if (err instanceof AuthError) return unauthorized(err.message)
    if (err instanceof ClientError) return badRequest(err.message)
    return serverError('POST coach', err, req.headers.get('x-request-id'))
  }
}
