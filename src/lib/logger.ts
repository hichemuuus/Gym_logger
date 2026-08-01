// ────────────────────────────────────────────────────────────────────────────
// Minimal structured logger: one JSON line per event, request IDs for
// correlation, and automatic redaction of values that look like secrets.
// Output goes to stdout/stderr so it integrates with any log shipper.
// ────────────────────────────────────────────────────────────────────────────

type LogLevel = 'info' | 'warn' | 'error'

const SECRET_PATTERNS = [
  /api[_-]?key/i,
  /authorization/i,
  /cookie/i,
  /token/i,
  /password/i,
  /secret/i,
  /bearer\s+\S+/i,
  /sk-[A-Za-z0-9_-]{8,}/,
]

function redact(key: string, value: unknown): unknown {
  if (typeof value !== 'string') return value
  if (SECRET_PATTERNS.some((p) => p.test(key)) || SECRET_PATTERNS.some((p) => p.test(value))) {
    return '[REDACTED]'
  }
  return value
}

function write(level: LogLevel, message: string, meta?: Record<string, unknown>, requestId?: string | null): void {
  const entry: Record<string, unknown> = {
    time: new Date().toISOString(),
    level,
    msg: message,
  }
  if (requestId) entry.requestId = requestId
  if (meta) {
    for (const [k, v] of Object.entries(meta)) entry[k] = redact(k, v)
  }
  const line = JSON.stringify(entry)
  if (level === 'error') process.stderr.write(line + '\n')
  else process.stdout.write(line + '\n')
}

export const logger = {
  info: (message: string, meta?: Record<string, unknown>, requestId?: string | null) =>
    write('info', message, meta, requestId),
  warn: (message: string, meta?: Record<string, unknown>, requestId?: string | null) =>
    write('warn', message, meta, requestId),
  error: (message: string, meta?: Record<string, unknown>, requestId?: string | null) =>
    write('error', message, meta, requestId),
}
