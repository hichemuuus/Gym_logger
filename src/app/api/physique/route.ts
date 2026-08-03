import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { createPhysiqueSchema } from '@/lib/validation'
import { applyXpGain } from '@/lib/gamification'
import { badRequest, serverError, readJson, ClientError, zodError, unauthorized } from '@/lib/http'

const PHYSIQUE_XP = 50

// GET /api/physique  → list all photos
export async function GET(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const photos = await db.physiquePhoto.findMany({
      where: { userId: user.id },
      orderBy: { takenAt: 'desc' },
    })
    const measurements = await db.bodyMeasurement.findMany({
      where: { userId: user.id },
      orderBy: { measuredAt: 'desc' },
      take: 30,
    })
    return NextResponse.json({ photos, measurements })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET physique', err, req.headers.get('x-request-id'))
  }
}

// POST /api/physique — create a physique entry (with optional AI analysis)
export async function POST(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const body = await readJson(req)
    const parsed = createPhysiqueSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)

    // Photo + optional measurement + XP, atomic.
    const result = await db.$transaction(async (tx) => {
      const photo = await tx.physiquePhoto.create({
        data: {
          userId: user.id,
          pose: parsed.data.pose ?? 'front',
          imageUrl: parsed.data.imageUrl ?? '/physique/placeholder-front.svg',
          takenAt: parsed.data.takenAt ? new Date(parsed.data.takenAt) : new Date(),
          estimatedBodyFatPct: parsed.data.estimatedBodyFatPct ?? null,
          estimatedWaistCm: parsed.data.estimatedWaistCm ?? null,
          shoulderToWaistRatio: parsed.data.shoulderToWaistRatio ?? null,
          muscleFullnessScore: parsed.data.muscleFullnessScore ?? null,
          fatDistributionScore: parsed.data.fatDistributionScore ?? null,
          symmetryScore: parsed.data.symmetryScore ?? null,
          aiConfidence: parsed.data.aiConfidence ?? null,
          aiAnalysis: parsed.data.aiAnalysis ?? null,
        },
      })

      if (parsed.data.measurement) {
        await tx.bodyMeasurement.create({
          data: {
            userId: user.id,
            measuredAt: new Date(),
            weightKg: parsed.data.measurement.weightKg ?? null,
            bodyFatPct: parsed.data.measurement.bodyFatPct ?? parsed.data.estimatedBodyFatPct ?? null,
            waistCm: parsed.data.measurement.waistCm ?? parsed.data.estimatedWaistCm ?? null,
            notes: 'Auto from physique photo',
          },
        })
      }

      const xp = applyXpGain(user, PHYSIQUE_XP)
      await tx.user.update({
        where: { id: user.id },
        data: { xp: xp.xp, totalXp: xp.totalXp, level: xp.level },
      })
      return { photo, xpGain: PHYSIQUE_XP }
    })

    return NextResponse.json({ photo: result.photo, xpGain: result.xpGain })
  } catch (err: any) {
    if (err instanceof AuthError) return unauthorized(err.message)
    if (err instanceof ClientError) return badRequest(err.message)
    return serverError('POST physique', err, req.headers.get('x-request-id'))
  }
}
