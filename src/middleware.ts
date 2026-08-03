import { NextRequest, NextResponse } from 'next/server'
import { randomUUID } from 'crypto'

// ────────────────────────────────────────────────────────────────────────────
// Global middleware:
//  - in-memory rate limiting (per IP; AI endpoints get a stricter budget to
//    protect provider spend)
//  - request IDs for error correlation
//  - security headers (CSP, X-Frame-Options, Referrer-Policy, nosniff)
//  - no-store cache policy for API responses (sensitive user data)
// NOTE: limits are per-process. In a multi-instance deployment this must be
// moved to a shared store (Redis) — see audit report.
// ────────────────────────────────────────────────────────────────────────────

export const config = {
  matcher: '/api/:path*',
  runtime: 'nodejs',
}

interface Bucket {
  count: number
  resetAt: number
}

const WINDOW_MS = 60_000
const AI_LIMIT = 20 // requests per minute per IP (cost protection)
const GENERAL_LIMIT = 300 // requests per minute per IP
const AUTH_LIMIT = 30 // login/register attempts per minute per IP (brute-force protection)
const buckets = new Map<string, Bucket>()
const MAX_BUCKETS = 10_000

const AI_PATHS = ['/api/ai/', '/api/coach']
const AUTH_PATHS = ['/api/auth/']

function isAIPath(pathname: string): boolean {
  return AI_PATHS.some((p) => pathname.startsWith(p))
}

function isAuthPath(pathname: string): boolean {
  return AUTH_PATHS.some((p) => pathname.startsWith(p))
}

function sweep(): void {
  if (buckets.size < MAX_BUCKETS) return
  const now = Date.now()
  for (const [key, b] of buckets) {
    if (b.resetAt <= now) buckets.delete(key)
  }
  // If still over budget, drop oldest by resetAt.
  if (buckets.size >= MAX_BUCKETS) {
    const sorted = [...buckets.entries()].sort((a, b) => a[1].resetAt - b[1].resetAt)
    for (const [key] of sorted.slice(0, Math.floor(buckets.size / 2))) buckets.delete(key)
  }
}

function checkRateLimit(key: string, limit: number): boolean {
  const now = Date.now()
  const bucket = buckets.get(key)
  if (!bucket || bucket.resetAt <= now) {
    buckets.set(key, { count: 1, resetAt: now + WINDOW_MS })
    return true
  }
  bucket.count++
  return bucket.count <= limit
}

function clientIp(req: NextRequest): string {
  const fwd = req.headers.get('x-forwarded-for')
  if (fwd) return fwd.split(',')[0].trim()
  return req.headers.get('x-real-ip') ?? 'unknown'
}

export function middleware(req: NextRequest) {
  const { pathname } = req.nextUrl
  const requestId = req.headers.get('x-request-id') ?? randomUUID()
  const ip = clientIp(req)
  const limit = isAuthPath(pathname) ? AUTH_LIMIT : isAIPath(pathname) ? AI_LIMIT : GENERAL_LIMIT

  sweep()
  if (!checkRateLimit(`${ip}:${limit}:${pathname.split('/')[2] ?? ''}`, limit)) {
    const res = NextResponse.json(
      { error: 'Too many requests, please slow down' },
      { status: 429 }
    )
    res.headers.set('x-request-id', requestId)
    res.headers.set('Retry-After', '60')
    return res
  }

  const res = NextResponse.next()
  res.headers.set('x-request-id', requestId)

  // Security headers
  res.headers.set('X-Content-Type-Options', 'nosniff')
  res.headers.set('X-Frame-Options', 'DENY')
  res.headers.set('Referrer-Policy', 'no-referrer')
  res.headers.set('Permissions-Policy', 'camera=(), microphone=(), geolocation=()')
  res.headers.set(
    'Content-Security-Policy',
    "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self' data:; connect-src 'self' https:"
  )

  // API responses return user data → never cache.
  res.headers.set('Cache-Control', 'no-store, max-age=0')

  return res
}
