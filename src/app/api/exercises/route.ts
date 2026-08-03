import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { serverError, unauthorized } from '@/lib/http'

export async function GET(req: NextRequest) {
  try {
    await getCurrentUser(req)
    // Batch all set statistics with 3 queries instead of N+1 per exercise.
    const exercises = await db.exercise.findMany({ orderBy: { name: 'asc' } })
    const exerciseIds = exercises.map((e) => e.id)

    const setGroups = await db.workoutSet.groupBy({
      by: ['exerciseId'],
      where: { exerciseId: { in: exerciseIds } },
      _max: { estimated1RM: true },
      _sum: { volumeKg: true },
      _count: { sessionId: true },
    })
    const byExercise = new Map(setGroups.map((g) => [g.exerciseId, g]))

    const recentSets = await db.workoutSet.findMany({
      where: { exerciseId: { in: exerciseIds } },
      orderBy: { createdAt: 'desc' },
      take: exerciseIds.length * 5,
      include: { session: { select: { startedAt: true } } },
    })
    const recentByExercise = new Map<string, typeof recentSets>()
    for (const s of recentSets) {
      const list = recentByExercise.get(s.exerciseId) ?? []
      if (list.length < 5) list.push(s)
      recentByExercise.set(s.exerciseId, list)
    }

    const enriched = exercises.map((ex) => {
      const agg = byExercise.get(ex.id)
      return {
        ...ex,
        primaryMuscles: ex.primaryMuscles.split(',').filter(Boolean),
        secondaryMuscles: ex.secondaryMuscles ? ex.secondaryMuscles.split(',').filter(Boolean) : [],
        stats: {
          best1RM: Math.round((agg?._max.estimated1RM ?? 0) * 10) / 10,
          totalVolume: Math.round(agg?._sum.volumeKg ?? 0),
          sessions: agg?._count.sessionId ?? 0,
          lastSets: (recentByExercise.get(ex.id) ?? []).map((s) => ({
            weight: s.weightKg,
            reps: s.reps,
            rpe: s.rpe,
            date: s.session.startedAt,
            e1rm: s.estimated1RM,
          })),
        },
      }
    })
    return NextResponse.json({ exercises: enriched })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET exercises', err, req.headers.get('x-request-id'))
  }
}
