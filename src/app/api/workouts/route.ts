import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { createWorkoutSchema, rangeParam } from '@/lib/validation'
import { estimate1RM, nextStreak, applyXpGain } from '@/lib/gamification'
import { badRequest, serverError, readJson, ClientError, zodError, unauthorized } from '@/lib/http'

const WORKOUT_XP = 50
const PR_XP = 100

// GET /api/workouts?range=30 | today | all
export async function GET(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const raw = req.nextUrl.searchParams.get('range') ?? '30'
    const range = raw === 'all' ? 99999 : raw === 'today' ? 1 : rangeParam.safeParse(raw).success ? rangeParam.parse(raw) : 30
    const since = new Date()
    since.setDate(since.getDate() - range)

    const sessions = await db.workoutSession.findMany({
      where: { userId: user.id, startedAt: { gte: since } },
      orderBy: { startedAt: 'desc' },
      include: { sets: { include: { exercise: true } } },
    })

    return NextResponse.json({ sessions })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET workouts', err, req.headers.get('x-request-id'))
  }
}

// POST /api/workouts — create a new session (optionally with sets)
export async function POST(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const body = await readJson(req)
    const parsed = createWorkoutSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)
    const { name, split, sets, notes } = parsed.data

    // Batch-validate exercise references (single query, avoids FK 500s).
    const exerciseIds = [...new Set(sets.map((s) => s.exerciseId))]
    if (exerciseIds.length > 0) {
      const found = await db.exercise.findMany({
        where: { id: { in: exerciseIds } },
        select: { id: true },
      })
      if (found.length !== exerciseIds.length) return badRequest('one or more exerciseId values do not exist')
    }

    // PR detection — single batched query for previous bests.
    const prevBests = new Map<string, number>()
    if (exerciseIds.length > 0) {
      const bests = await db.workoutSet.groupBy({
        by: ['exerciseId'],
        where: { exerciseId: { in: exerciseIds } },
        _max: { estimated1RM: true },
      })
      for (const b of bests) prevBests.set(b.exerciseId, b._max.estimated1RM ?? 0)
    }

    const enrichedSets = sets.map((s) => {
      const e1rm = estimate1RM(s.weightKg, s.reps)
      const isPR = e1rm > (prevBests.get(s.exerciseId) ?? 0) && e1rm > 0
      return {
        ...s,
        setType: s.setType ?? 'working',
        estimated1RM: e1rm,
        volumeKg: s.weightKg * s.reps,
        isPR,
      }
    })

    const totalVolume = enrichedSets.reduce((sum, x) => sum + x.volumeKg, 0)
    const totalSets = enrichedSets.length
    const totalReps = enrichedSets.reduce((sum, x) => sum + x.reps, 0)

    // Session creation + streak/XP update, atomic.
    const result = await db.$transaction(async (tx) => {
      const session = await tx.workoutSession.create({
        data: {
          userId: user.id,
          name: name || 'Workout',
          split: split ?? 'custom',
          startedAt: new Date(),
          endedAt: new Date(),
          durationSec: 0,
          totalVolumeKg: Math.round(totalVolume),
          totalSets,
          totalReps,
          notes: notes ?? null,
          completed: true,
          sets: { create: enrichedSets },
        },
        include: { sets: true },
      })

      const today = new Date()
      today.setHours(0, 0, 0, 0)
      const lastWorkout = await tx.workoutSession.findFirst({
        where: { userId: user.id, startedAt: { lt: today }, completed: true },
        orderBy: { startedAt: 'desc' },
      })
      const newStreak = nextStreak(user.workoutStreak, lastWorkout?.startedAt)
      const xpGain = WORKOUT_XP + (enrichedSets.some((s) => s.isPR) ? PR_XP : 0) + Math.min(50, totalSets * 5)
      const xp = applyXpGain(user, xpGain)
      await tx.user.update({
        where: { id: user.id },
        data: {
          workoutStreak: newStreak,
          longestStreak: Math.max(user.longestStreak, newStreak),
          xp: xp.xp,
          totalXp: xp.totalXp,
          level: xp.level,
        },
      })
      return { session, newStreak, xpGain, level: xp.level }
    })

    return NextResponse.json({
      session: result.session,
      xpGain: result.xpGain,
      newStreak: result.newStreak,
      level: result.level,
    })
  } catch (err: any) {
    if (err instanceof AuthError) return unauthorized(err.message)
    if (err instanceof ClientError) return badRequest(err.message)
    return serverError('POST workout', err, req.headers.get('x-request-id'))
  }
}
