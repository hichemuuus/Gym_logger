import { NextRequest, NextResponse } from 'next/server'
import { getAIProvider, parseAIOutput, withRetry, AIProviderError } from '@/lib/ai/provider'
import { physiqueAnalysisSchema } from '@/lib/gamification'
import { validateImageInput, ImageValidationError } from '@/lib/images'
import { badRequest, serverError, readJson, ClientError } from '@/lib/http'
import { logger } from '@/lib/logger'

const POSES = ['front', 'side', 'back'] as const

export async function POST(req: NextRequest) {
  const requestId = req.headers.get('x-request-id')
  try {
    const body = (await readJson(req)) as Record<string, unknown>

    let image: string
    try {
      const ref = validateImageInput(body)
      image = ref.kind === 'dataUrl' ? ref.dataUrl : ref.url
    } catch (err) {
      if (err instanceof ImageValidationError) return badRequest(err.message)
      throw err
    }

    const pose = POSES.includes(body.pose as (typeof POSES)[number]) ? (body.pose as string) : 'front'

    const provider = getAIProvider()
    const raw = await withRetry(() =>
      provider.vision({
        text: `Analyze this ${pose} physique photo and return the JSON per the schema. Be conservative with estimates.`,
        image,
      }, { temperature: 0.3 })
    )

    const result = parseAIOutput(raw, physiqueAnalysisSchema)
    return NextResponse.json({ result })
  } catch (err: any) {
    if (err instanceof ClientError) return badRequest(err.message)
    if (err instanceof AIProviderError) {
      logger.error('Physique analysis provider error', { error: err.message }, requestId)
      return NextResponse.json(
        { error: 'Physique analysis failed. Please try again.' },
        { status: 502 }
      )
    }
    return serverError('Physique analysis', err, requestId)
  }
}
