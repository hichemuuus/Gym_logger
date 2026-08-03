import { NextResponse } from 'next/server'
import { z } from 'zod'
import { logger } from '@/lib/logger'

// ────────────────────────────────────────────────────────────────────────────
// HTTP helpers: consistent error responses without internal detail leakage.
// Full error detail goes to the server log only; clients receive a generic
// message (optionally a safe, user-facing one).
// ────────────────────────────────────────────────────────────────────────────

export function ok<T>(data: T, init?: { headers?: Record<string, string> }): NextResponse {
  return NextResponse.json(data, init)
}

export function fail(status: number, message: string): NextResponse {
  return NextResponse.json({ error: message }, { status })
}

export function badRequest(message = 'Invalid request'): NextResponse {
  return fail(400, message)
}

export function unauthorized(message = 'Authentication required'): NextResponse {
  return fail(401, message)
}

export function conflict(message: string): NextResponse {
  return fail(409, message)
}

export function notFound(resource = 'resource'): NextResponse {
  return fail(404, `${resource} not found`)
}

/** Zod-validation failure → 400 with the first issue only. */
export function zodError(error: z.ZodError): NextResponse {
  const first = error.issues[0]
  const message = first
    ? `${first.path.length ? `${first.path.join('.')}: ` : ''}${first.message}`
    : 'Invalid request'
  return badRequest(message)
}

/**
 * Wrap a route handler's error path: log full detail server-side (redacted,
 * with requestId for correlation), return a sanitized 500 to the client.
 */
export function serverError(context: string, err: unknown, requestId?: string | null): NextResponse {
  const detail = err instanceof Error ? err.stack ?? err.message : String(err)
  logger.error(`${context} failed`, { error: detail }, requestId)
  return fail(500, 'Internal server error')
}

/**
 * Safe HTTP response for the request body, throwing a client-safe error on
 * invalid JSON (instead of an unhandled TypeError → 500).
 */
export async function readJson(req: Request): Promise<unknown> {
  try {
    return await req.json()
  } catch {
    throw new ClientError('Request body must be valid JSON')
  }
}

export class ClientError extends Error {
  constructor(message: string, public readonly status = 400) {
    super(message)
    this.name = 'ClientError'
  }
}
