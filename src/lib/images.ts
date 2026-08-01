// ────────────────────────────────────────────────────────────────────────────
// Image input validation for the AI vision endpoints.
//  - SSRF guard: remote image URLs are rejected unless the host is on an
//    explicit allowlist (IMAGE_URL_ALLOWLIST, comma-separated hosts).
//  - Payload guard: base64 images are size-capped and magic-byte checked so a
//    client cannot upload arbitrary binaries or unbounded payloads.
// ────────────────────────────────────────────────────────────────────────────

export const MAX_IMAGE_BYTES = 10 * 1024 * 1024 // 10 MB decoded
const MAX_BASE64_LENGTH = Math.ceil(MAX_IMAGE_BYTES / 3) * 4 + 64

const ALLOWED_MIME_PREFIX = /^data:image\/(jpeg|png|webp|gif|avif|heic|heif);base64,/i

// Magic bytes for common raster formats (permissive superset).
const MAGIC_BYTES: Array<[number[], string]> = [
  [[0xff, 0xd8, 0xff], 'JPEG'],
  [[0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a], 'PNG'],
  [[0x47, 0x49, 0x46, 0x38], 'GIF'],
  [[0x52, 0x49, 0x46, 0x46], 'WEBP/RIFF'],
  [[0x00, 0x00, 0x00], 'HEIC/HEIF (ISO BMFF)'],
  [[0x1a, 0x45, 0xdf, 0xa3], 'WEBM'],
]

export type ImageRef =
  | { kind: 'dataUrl'; dataUrl: string }
  | { kind: 'url'; url: string }

export class ImageValidationError extends Error {}

/**
 * Normalize + validate an image reference from a request body.
 * Returns a data URL string guaranteed safe to forward to a vision provider,
 * or throws ImageValidationError.
 */
export function validateImageInput(body: {
  imageBase64?: unknown
  imageUrl?: unknown
}): ImageRef {
  const hasBase64 = typeof body.imageBase64 === 'string' && body.imageBase64.length > 0
  const hasUrl = typeof body.imageUrl === 'string' && body.imageUrl.length > 0

  if (!hasBase64 && !hasUrl) {
    throw new ImageValidationError('imageBase64 or imageUrl required')
  }
  if (hasBase64 && hasUrl) {
    throw new ImageValidationError('provide only one of imageBase64 or imageUrl')
  }

  if (hasBase64) {
    return { kind: 'dataUrl', dataUrl: normalizeBase64Image(body.imageBase64 as string) }
  }
  return { kind: 'url', url: validateImageUrl(body.imageUrl as string) }
}

/** Validate a remote image URL against the allowlist (SSRF guard). */
function validateImageUrl(url: string): string {
  let parsed: URL
  try {
    parsed = new URL(url)
  } catch {
    throw new ImageValidationError('imageUrl is not a valid URL')
  }
  if (parsed.protocol !== 'https:') {
    throw new ImageValidationError('imageUrl must use https')
  }
  if (parsed.username || parsed.password) {
    throw new ImageValidationError('imageUrl must not contain credentials')
  }
  const allowlist = (process.env.IMAGE_URL_ALLOWLIST ?? '')
    .split(',')
    .map((h) => h.trim().toLowerCase())
    .filter(Boolean)
  if (allowlist.length === 0) {
    throw new ImageValidationError(
      'remote image URLs are disabled; upload base64 images instead'
    )
  }
  const host = parsed.hostname.toLowerCase()
  const isAllowed = allowlist.some((a) => host === a || host.endsWith('.' + a))
  if (!isAllowed) {
    throw new ImageValidationError('imageUrl host is not allowlisted')
  }
  return parsed.toString()
}

/** Normalize, size-check, and magic-byte-check a base64 image payload. */
function normalizeBase64Image(input: string): string {
  let dataUrl = input
  if (dataUrl.startsWith('data:')) {
    if (!ALLOWED_MIME_PREFIX.test(dataUrl)) {
      throw new ImageValidationError('imageBase64 must be a JPEG/PNG/WebP/GIF/HEIC data URL')
    }
  } else {
    // Raw base64 (no header) — assume JPEG to keep the wire format simple.
    dataUrl = `data:image/jpeg;base64,${dataUrl}`
  }

  const headerLen = dataUrl.indexOf(',') + 1
  const b64 = dataUrl.slice(headerLen).trim()
  if (b64.length === 0) throw new ImageValidationError('imageBase64 is empty')
  if (b64.length > MAX_BASE64_LENGTH) {
    throw new ImageValidationError(`imageBase64 exceeds the ${MAX_IMAGE_BYTES / 1024 / 1024} MB limit`)
  }

  const bytes = base64ToBytes(b64)
  if (bytes.length > MAX_IMAGE_BYTES) {
    throw new ImageValidationError(`imageBase64 exceeds the ${MAX_IMAGE_BYTES / 1024 / 1024} MB limit`)
  }
  if (!matchesAnyMagicBytes(bytes)) {
    throw new ImageValidationError('imageBase64 is not a valid image file')
  }
  return dataUrl
}

function base64ToBytes(b64: string): Uint8Array {
  // Strip whitespace, re-pad, and decode with atob (validated alphabet first).
  const clean = b64.replace(/\s+/g, '')
  if (!/^[A-Za-z0-9+/]*={0,2}$/.test(clean)) {
    throw new ImageValidationError('imageBase64 contains invalid base64 characters')
  }
  let binary: string
  try {
    binary = atob(clean)
  } catch {
    throw new ImageValidationError('imageBase64 is not valid base64')
  }
  const out = new Uint8Array(binary.length)
  for (let i = 0; i < binary.length; i++) out[i] = binary.charCodeAt(i)
  return out
}

function matchesAnyMagicBytes(bytes: Uint8Array): boolean {
  const probe = Math.min(bytes.length, 12)
  for (const [magic] of MAGIC_BYTES) {
    if (probe < magic.length) continue
    let ok = true
    for (let i = 0; i < magic.length; i++) {
      if (bytes[i] !== magic[i]) {
        ok = false
        break
      }
    }
    if (ok) return true
  }
  return false
}
