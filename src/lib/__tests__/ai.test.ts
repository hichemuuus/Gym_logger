import { describe, expect, it, vi, afterEach } from 'vitest'
import {
  AIProviderError,
  extractJsonObject,
  getAIProvider,
  parseAIOutput,
  resetAIProviderForTests,
  withRetry,
} from '../ai/provider'
import { foodRecognitionSchema, physiqueAnalysisSchema } from '../gamification'

afterEach(() => {
  resetAIProviderForTests()
})

describe('extractJsonObject', () => {
  it('parses raw JSON', () => {
    expect(extractJsonObject('{"a":1}')).toEqual({ a: 1 })
  })

  it('strips markdown code fences', () => {
    const raw = '```json\n{"a": 1}\n```'
    expect(extractJsonObject(raw)).toEqual({ a: 1 })
  })

  it('extracts JSON from prose', () => {
    const raw = 'Here is the result: {"a": 1} thanks!'
    expect(extractJsonObject(raw)).toEqual({ a: 1 })
  })

  it('handles strings with braces inside values', () => {
    const raw = '{"note": "use {curly} braces", "n": 2}'
    expect(extractJsonObject(raw)).toEqual({ note: 'use {curly} braces', n: 2 })
  })

  it('throws on non-JSON output', () => {
    expect(() => extractJsonObject('no json here')).toThrow(AIProviderError)
  })

  it('throws on empty output', () => {
    expect(() => extractJsonObject('')).toThrow(AIProviderError)
  })
})

describe('parseAIOutput', () => {
  it('validates food output', () => {
    const raw = JSON.stringify({
      items: [{ name: 'Rice', portionGrams: 100, calories: 130, proteinG: 2.7, carbsG: 28, fatG: 0.3, confidence: 0.9 }],
      overallConfidence: 0.9,
    })
    const out = parseAIOutput(raw, foodRecognitionSchema)
    expect(out.items).toHaveLength(1)
    expect(out.items[0].name).toBe('Rice')
  })

  it('rejects invalid food output (missing fields)', () => {
    const raw = JSON.stringify({ items: [{ name: 'Rice' }] })
    expect(() => parseAIOutput(raw, foodRecognitionSchema)).toThrow(AIProviderError)
  })

  it('rejects out-of-range confidence', () => {
    const raw = JSON.stringify({
      items: [{ name: 'Rice', portionGrams: 100, calories: 130, proteinG: 2.7, carbsG: 28, fatG: 0.3, confidence: 5 }],
      overallConfidence: 0.9,
    })
    expect(() => parseAIOutput(raw, foodRecognitionSchema)).toThrow(AIProviderError)
  })

  it('validates physique output', () => {
    const raw = JSON.stringify({
      estimatedBodyFatPct: 16,
      estimatedWaistCm: 80,
      shoulderToWaistRatio: 1.5,
      muscleFullnessScore: 70,
      fatDistributionScore: 55,
      symmetryScore: 80,
      visibleMuscleGroups: ['chest'],
      aiConfidence: 0.8,
      analysis: 'ok',
      limitations: ['x'],
    })
    const out = parseAIOutput(raw, physiqueAnalysisSchema)
    expect(out.estimatedBodyFatPct).toBe(16)
  })
})

describe('withRetry', () => {
  it('returns the result on success', async () => {
    const fn = vi.fn(async () => 'ok')
    await expect(withRetry(fn)).resolves.toBe('ok')
    expect(fn).toHaveBeenCalledTimes(1)
  })

  it('retries transient errors', async () => {
    let calls = 0
    const fn = vi.fn(async () => {
      calls++
      if (calls < 3) throw new AIProviderError('connection timed out')
      return 'recovered'
    })
    await expect(withRetry(fn, 3, [5, 5])).resolves.toBe('recovered')
    expect(calls).toBe(3)
  })

  it('does not retry non-transient errors', async () => {
    const fn = vi.fn(async () => {
      throw new AIProviderError('401 unauthorized')
    })
    await expect(withRetry(fn)).rejects.toThrow(AIProviderError)
    expect(fn).toHaveBeenCalledTimes(1)
  })
})

describe('mock provider', () => {
  it('is selectable via AI_PROVIDER=mock and returns deterministic food JSON', async () => {
    vi.stubEnv('AI_PROVIDER', 'mock')
    const p = getAIProvider()
    expect(p.name).toBe('mock')
    const out = await p.vision({ text: 'Analyze this meal photo and return the JSON per the schema.', image: 'data:image/jpeg;base64,xxx' })
    expect(() => parseAIOutput(out, foodRecognitionSchema)).not.toThrow()
    vi.unstubAllEnvs()
  })
})
