import { z } from 'zod'

// ────────────────────────────────────────────────────────────────────────────
// AI provider abstraction
// All LLM/vision traffic flows through this module so the underlying provider
// (currently the z-ai-web-dev-sdk) can be swapped without touching routes.
// Swapping is configured via the AI_PROVIDER env var:
//   "zai" (default) | "mock" (deterministic, no key required — dev/tests)
// ────────────────────────────────────────────────────────────────────────────

export interface ChatMessage {
  role: 'user' | 'assistant' | 'system'
  content: string
}

export interface VisionInput {
  text: string
  /** data URL or https URL of the image */
  image: string
}

export interface ProviderOptions {
  temperature?: number
  maxTokens?: number
}

export interface AIProvider {
  readonly name: string
  /** Text completion. Throws AIProviderError on failure. */
  complete(messages: ChatMessage[], opts?: ProviderOptions): Promise<string>
  /** Vision completion (image + text). Throws AIProviderError on failure. */
  vision(input: VisionInput, opts?: ProviderOptions): Promise<string>
}

export class AIProviderError extends Error {
  constructor(
    message: string,
    public readonly cause?: unknown
  ) {
    super(message)
    this.name = 'AIProviderError'
  }
}

const RETRY_DELAYS_MS = [1000, 4000]

/**
 * Retry wrapper: retries transient failures (network errors, 5xx, timeouts)
 * with backoff. Non-retryable errors (4xx auth issues, bad input) throw
 * immediately. `delaysMs` is injectable for tests.
 */
export function withRetry<T>(
  fn: () => Promise<T>,
  attempts = 3,
  delaysMs: number[] = RETRY_DELAYS_MS
): Promise<T> {
  const tryOnce = async (attempt: number): Promise<T> => {
    try {
      return await fn()
    } catch (err: unknown) {
      const isTransient =
        err instanceof AIProviderError
          ? isTransientProviderError(err)
          : isTransientNetworkError(err)
      if (attempt >= attempts || !isTransient) throw err
      await sleep(delaysMs[attempt - 1] ?? delaysMs[delaysMs.length - 1])
      return tryOnce(attempt + 1)
    }
  }
  return tryOnce(1)
}

function isTransientProviderError(err: AIProviderError): boolean {
  const msg = (err.message || '').toLowerCase()
  return /timeout|timed ?out|network|econnreset|econnrefused|5\d\d|rate.?limit|temporar|busy|unavailable|overload/i.test(
    msg
  )
}

function isTransientNetworkError(err: unknown): boolean {
  const msg = err instanceof Error ? err.message : String(err)
  return /timeout|timed ?out|network|econnreset|econnrefused|fetch failed|socket/i.test(msg)
}

function sleep(ms: number): Promise<void> {
  return new Promise((r) => setTimeout(r, ms))
}

// ─── Z.AI (z-ai-web-dev-sdk) implementation ────────────────────────────────

interface ZAICompletion {
  choices?: Array<{ message?: { content?: string } }>
}

// Lazy singleton so the SDK is only loaded when the zai provider is used.
let zaiClientPromise: Promise<unknown> | null = null

async function getZaiClient(): Promise<any> {
  if (!zaiClientPromise) {
    // Dynamic import keeps the SDK out of the mock/test path entirely.
    const ZAI = (await import('z-ai-web-dev-sdk')).default
    zaiClientPromise = ZAI.create()
  }
  return zaiClientPromise
}

class ZAIProvider implements AIProvider {
  readonly name = 'zai'

  async complete(messages: ChatMessage[], opts: ProviderOptions = {}): Promise<string> {
    try {
      const client = await getZaiClient()
      const completion: ZAICompletion = await client.chat.completions.create({
        messages: messages as any,
        thinking: { type: 'disabled' },
        temperature: opts.temperature ?? 0.7,
        ...(opts.maxTokens ? { max_tokens: opts.maxTokens } : {}),
      })
      const content = completion.choices?.[0]?.message?.content
      if (typeof content !== 'string' || content.length === 0) {
        throw new AIProviderError('AI provider returned an empty completion')
      }
      return content
    } catch (err: unknown) {
      if (err instanceof AIProviderError) throw err
      const msg = err instanceof Error ? err.message : String(err)
      if (/^\d{3}/.test(msg) && msg.startsWith('4')) {
        throw new AIProviderError('AI provider rejected the request', err)
      }
      throw new AIProviderError(msg || 'AI provider call failed', err)
    }
  }

  async vision(input: VisionInput, opts: ProviderOptions = {}): Promise<string> {
    try {
      const client = await getZaiClient()
      const completion: ZAICompletion = await client.chat.completions.createVision({
        messages: [
          { role: 'user' as const, content: [
            { type: 'text' as const, text: input.text },
            { type: 'image_url' as const, image_url: { url: input.image } },
          ]},
        ],
        thinking: { type: 'disabled' },
        temperature: opts.temperature ?? 0.3,
        ...(opts.maxTokens ? { max_tokens: opts.maxTokens } : {}),
      })
      const content = completion.choices?.[0]?.message?.content
      if (typeof content !== 'string' || content.length === 0) {
        throw new AIProviderError('AI provider returned an empty completion')
      }
      return content
    } catch (err: unknown) {
      if (err instanceof AIProviderError) throw err
      const msg = err instanceof Error ? err.message : String(err)
      throw new AIProviderError(msg || 'AI provider vision call failed', err)
    }
  }
}

// ─── Mock implementation (deterministic; dev + tests only) ─────────────────

interface MockScript {
  [prompt: string]: string
}

const MOCK_SCRIPTS: MockScript = {
  food: JSON.stringify({
    items: [
      { name: 'Grilled chicken breast', portion: '1 breast (150g)', portionGrams: 150, calories: 248, proteinG: 47, carbsG: 0, fatG: 5, fiberG: 0, sodiumMg: 135, confidence: 0.85 },
    ],
    overallConfidence: 0.85,
    needsClarification: false,
    clarificationQuestions: [],
    summary: 'A grilled chicken breast with no visible sides.',
  }),
  physique: JSON.stringify({
    estimatedBodyFatPct: 16.5,
    estimatedWaistCm: 82,
    shoulderToWaistRatio: 1.5,
    muscleFullnessScore: 72,
    fatDistributionScore: 58,
    symmetryScore: 84,
    visibleMuscleGroups: ['shoulders', 'chest', 'arms'],
    aiConfidence: 0.8,
    analysis: 'Mock analysis. Visible definition in shoulders and arms.',
    limitations: ['Mock provider — not a real estimate.'],
  }),
  coach: '## Mock coach reply\n\nThis is a deterministic reply from the mock provider.\n\n→ Drink 500ml of water before your next workout.',
}

class MockProvider implements AIProvider {
  readonly name = 'mock'

  private resolve(prompt: string, text: string): string {
    const key = prompt.toLowerCase()
    if (key.includes('meal photo') || key.includes('food')) return MOCK_SCRIPTS.food
    if (key.includes('physique')) return MOCK_SCRIPTS.physique
    return MOCK_SCRIPTS.coach
  }

  async complete(_messages: ChatMessage[], _opts: ProviderOptions = {}): Promise<string> {
    return MOCK_SCRIPTS.coach
  }

  async vision(input: VisionInput, _opts: ProviderOptions = {}): Promise<string> {
    return this.resolve(input.text, input.image)
  }
}

// ─── Factory ────────────────────────────────────────────────────────────────

let cachedProvider: AIProvider | null = null

export function getAIProvider(): AIProvider {
  if (cachedProvider) return cachedProvider
  const kind = (process.env.AI_PROVIDER ?? 'zai').toLowerCase()
  cachedProvider = kind === 'mock' ? new MockProvider() : new ZAIProvider()
  return cachedProvider
}

export function resetAIProviderForTests(): void {
  cachedProvider = null
  zaiClientPromise = null
}

// ────────────────────────────────────────────────────────────────────────────
// LLM JSON extraction + schema validation
// Shared by the food/physique routes; never trust raw model output.
// ────────────────────────────────────────────────────────────────────────────

/**
 * Extract a JSON object from an LLM reply: strips markdown fences and any
 * prose before/after the first balanced { ... } block.
 */
export function extractJsonObject(raw: string): unknown {
  const stripped = raw
    .replace(/^```(?:json)?\s*/i, '')
    .replace(/\s*```$/i, '')
    .trim()
  if (!stripped) throw new AIProviderError('AI returned an empty response')
  try {
    return JSON.parse(stripped)
  } catch {
    // Fall back to the first balanced { ... } block.
    const start = stripped.indexOf('{')
    if (start === -1) throw new AIProviderError('AI returned non-JSON response')
    let depth = 0
    let inString = false
    let escaped = false
    for (let i = start; i < stripped.length; i++) {
      const ch = stripped[i]
      if (inString) {
        if (escaped) escaped = false
        else if (ch === '\\') escaped = true
        else if (ch === '"') inString = false
        continue
      }
      if (ch === '"') inString = true
      else if (ch === '{') depth++
      else if (ch === '}') {
        depth--
        if (depth === 0) {
          const candidate = stripped.slice(start, i + 1)
          try {
            return JSON.parse(candidate)
          } catch {
            break
          }
        }
      }
    }
    throw new AIProviderError('AI returned invalid JSON')
  }
}

/** Parse and validate AI output against a zod schema. */
export function parseAIOutput<T>(raw: string, schema: z.ZodType<T>): T {
  const parsed = extractJsonObject(raw)
  const result = schema.safeParse(parsed)
  if (!result.success) {
    throw new AIProviderError(`AI returned data that failed validation: ${result.error.issues[0]?.message ?? 'invalid payload'}`)
  }
  return result.data
}
