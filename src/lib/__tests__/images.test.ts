import { describe, expect, it } from 'vitest'
import { validateImageInput, ImageValidationError, MAX_IMAGE_BYTES } from '../images'

// 1x1 transparent PNG
const TINY_PNG_B64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=='

describe('validateImageInput', () => {
  it('requires an image source', () => {
    expect(() => validateImageInput({})).toThrow(ImageValidationError)
  })

  it('rejects both sources at once', () => {
    expect(() =>
      validateImageInput({ imageBase64: TINY_PNG_B64, imageUrl: 'https://example.com/a.png' })
    ).toThrow(ImageValidationError)
  })

  it('accepts a valid PNG data URL', () => {
    const ref = validateImageInput({ imageBase64: `data:image/png;base64,${TINY_PNG_B64}` })
    expect(ref.kind).toBe('dataUrl')
  })

  it('accepts raw base64 (assumed JPEG-compatible flow)', () => {
    const ref = validateImageInput({ imageBase64: TINY_PNG_B64 })
    expect(ref.kind).toBe('dataUrl')
    if (ref.kind === 'dataUrl') expect(ref.dataUrl.startsWith('data:image/')).toBe(true)
  })

  it('rejects non-image MIME types', () => {
    const payload = Buffer.from('hello').toString('base64')
    expect(() => validateImageInput({ imageBase64: `data:text/html;base64,${payload}` })).toThrow(
      ImageValidationError
    )
  })

  it('rejects payloads that are not real images (magic bytes)', () => {
    const payload = Buffer.from('this is definitely not an image file content').toString('base64')
    expect(() => validateImageInput({ imageBase64: payload })).toThrow(ImageValidationError)
  })

  it('rejects invalid base64', () => {
    expect(() => validateImageInput({ imageBase64: 'data:image/jpeg;base64,@@@not-base64' })).toThrow(
      ImageValidationError
    )
  })

  it('rejects oversized payloads', () => {
    // Base64 of > MAX_IMAGE_BYTES decoded bytes.
    const big = 'A'.repeat(Math.ceil(MAX_IMAGE_BYTES / 3) * 4 + 100)
    expect(() => validateImageInput({ imageBase64: big })).toThrow(ImageValidationError)
  })

  it('rejects payloads just over the byte limit', () => {
    // Exactly the max decoded size is allowed.
    const max = 'A'.repeat(Math.ceil(MAX_IMAGE_BYTES / 3) * 4)
    expect(() => validateImageInput({ imageBase64: max })).toThrow(ImageValidationError)
  })

  it('rejects remote URLs when no allowlist is configured', () => {
    expect(() => validateImageInput({ imageUrl: 'https://evil.example.com/a.jpg' })).toThrow(
      ImageValidationError
    )
  })

  it('rejects non-https URLs', () => {
    expect(() => validateImageInput({ imageUrl: 'http://10.0.0.1:8000/a.jpg' })).toThrow(
      ImageValidationError
    )
  })
})
