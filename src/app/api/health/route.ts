import { NextResponse } from 'next/server'
import { db } from '@/lib/db'

// GET /api/health — liveness + DB connectivity probe
export async function GET() {
  try {
    await db.$queryRaw`SELECT 1`
    return NextResponse.json({ status: 'ok' }, { status: 200 })
  } catch {
    return NextResponse.json({ status: 'degraded' }, { status: 503 })
  }
}
