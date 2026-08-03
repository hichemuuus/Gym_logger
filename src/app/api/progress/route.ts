import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { rangeParam, RANGE_MAX } from '@/lib/validation'
import { serverError, unauthorized } from '@/lib/http'

function startOfDay(d: Date) {
  const x = new Date(d); x.setHours(0, 0, 0, 0); return x
}

// GET /api/progress?range=30
// Returns aggregated analytics: weight trend, calories, macros, volume, 1RMs, consistency
export async function GET(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const raw = req.nextUrl.searchParams.get('range') ?? '30'
    const range = rangeParam.safeParse(raw).success ? rangeParam.parse(raw) : 30
    const since = new Date()
    since.setDate(since.getDate() - range)

    const [meals, measurements, workouts, allSets] = await Promise.all([
      db.meal.findMany({ where: { userId: user.id, consumedAt: { gte: since } }, orderBy: { consumedAt: 'asc' } }),
      db.bodyMeasurement.findMany({ where: { userId: user.id, measuredAt: { gte: since } }, orderBy: { measuredAt: 'asc' } }),
      db.workoutSession.findMany({ where: { userId: user.id, startedAt: { gte: since } }, orderBy: { startedAt: 'asc' }, include: { sets: true } }),
      // Scoped to the range window (previously loaded the entire history — unbounded growth).
      db.workoutSet.findMany({
        where: { session: { userId: user.id, startedAt: { gte: since } } },
        include: { exercise: true, session: true },
      }),
    ])

    // ─── Daily calorie / macro aggregation ───
    const dayMap = new Map<string, { date: string; calories: number; protein: number; carbs: number; fat: number; fiber: number }>()
    for (let i = range - 1; i >= 0; i--) {
      const d = new Date(); d.setDate(d.getDate() - i)
      const key = d.toISOString().slice(0, 10)
      dayMap.set(key, { date: key, calories: 0, protein: 0, carbs: 0, fat: 0, fiber: 0 })
    }
    for (const m of meals) {
      const key = m.consumedAt.toISOString().slice(0, 10)
      const entry = dayMap.get(key)
      if (entry) {
        entry.calories += m.totalCalories
        entry.protein += m.totalProteinG
        entry.carbs += m.totalCarbsG
        entry.fat += m.totalFatG
        entry.fiber += m.totalFiberG
      }
    }
    const dailyNutrition = Array.from(dayMap.values())

    // ─── Weight & body fat trend ───
    const weightTrend = measurements.map((m) => ({
      date: m.measuredAt.toISOString().slice(0, 10),
      weight: m.weightKg,
      bodyFat: m.bodyFatPct,
      muscleMass: m.muscleMassKg,
      waist: m.waistCm,
      shoulders: m.shouldersCm,
    }))

    // ─── Workout volume per day ───
    const volumeByDay = new Map<string, { date: string; volume: number; sets: number; duration: number }>()
    for (const w of workouts) {
      const key = w.startedAt.toISOString().slice(0, 10)
      const entry = volumeByDay.get(key) ?? { date: key, volume: 0, sets: 0, duration: 0 }
      entry.volume += w.totalVolumeKg
      entry.sets += w.totalSets
      entry.duration += w.durationSec ?? 0
      volumeByDay.set(key, entry)
    }
    const workoutVolume = Array.from(volumeByDay.values()).sort((a, b) => a.date.localeCompare(b.date))

    // ─── 1RM progression per exercise (top 5 by volume) ───
    const exerciseVolume = new Map<string, number>()
    for (const s of allSets) {
      exerciseVolume.set(s.exercise.name, (exerciseVolume.get(s.exercise.name) ?? 0) + s.volumeKg)
    }
    const topExercises = Array.from(exerciseVolume.entries())
      .sort((a, b) => b[1] - a[1])
      .slice(0, 6)
      .map(([name]) => name)

    const oneRMProgress: Record<string, Array<{ date: string; e1rm: number; weight: number; reps: number }>> = {}
    for (const name of topExercises) {
      const sets = allSets.filter((s) => s.exercise.name === name).sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime())
      // Group by date, take max e1rm
      const byDate = new Map<string, number>()
      for (const s of sets) {
        const key = s.session.startedAt.toISOString().slice(0, 10)
        byDate.set(key, Math.max(byDate.get(key) ?? 0, s.estimated1RM ?? 0))
      }
      oneRMProgress[name] = Array.from(byDate.entries())
        .map(([date, e1rm]) => ({ date, e1rm, weight: 0, reps: 0 }))
        .sort((a, b) => a.date.localeCompare(b.date))
    }

    // ─── Muscle group distribution ───
    const muscleVolume = new Map<string, number>()
    for (const s of allSets) {
      const groups = s.exercise.primaryMuscles.split(',').filter(Boolean)
      for (const g of groups) {
        muscleVolume.set(g, (muscleVolume.get(g) ?? 0) + s.volumeKg)
      }
    }
    const muscleDistribution = Array.from(muscleVolume.entries())
      .map(([muscle, volume]) => ({ muscle, volume: Math.round(volume) }))
      .sort((a, b) => b.volume - a.volume)

    // ─── Consistency ───
    const today = new Date()
    const workoutDates = new Set(workouts.map((w) => w.startedAt.toISOString().slice(0, 10)))
    const mealDates = new Set(meals.map((m) => m.consumedAt.toISOString().slice(0, 10)))
    let workoutDays = 0
    let nutritionDays = 0
    for (let i = 0; i < range; i++) {
      const d = new Date(); d.setDate(d.getDate() - i)
      const key = d.toISOString().slice(0, 10)
      if (workoutDates.has(key)) workoutDays++
      if (mealDates.has(key)) nutritionDays++
    }
    const consistency = {
      workoutDays,
      nutritionDays,
      workoutPct: Math.round((workoutDays / range) * 100),
      nutritionPct: Math.round((nutritionDays / range) * 100),
      range,
    }

    // ─── Summary ───
    const avgCalories = dailyNutrition.reduce((s, x) => s + x.calories, 0) / Math.max(1, dailyNutrition.filter((x) => x.calories > 0).length || 1)
    const avgProtein = dailyNutrition.reduce((s, x) => s + x.protein, 0) / Math.max(1, dailyNutrition.filter((x) => x.calories > 0).length || 1)
    const totalVolume = workouts.reduce((s, w) => s + w.totalVolumeKg, 0)
    const latestWeight = measurements[measurements.length - 1]?.weightKg ?? null
    const firstWeight = measurements[0]?.weightKg ?? null
    const weightChange = latestWeight && firstWeight ? Math.round((latestWeight - firstWeight) * 10) / 10 : 0

    // ─── Today's snapshot ───
    const todayKey = today.toISOString().slice(0, 10)
    const todayNutrition = dailyNutrition.find((d) => d.date === todayKey) ?? { calories: 0, protein: 0, carbs: 0, fat: 0, fiber: 0 }
    const todayWorkouts = workouts.filter((w) => w.startedAt.toISOString().slice(0, 10) === todayKey)

    // ─── Plateau detection (simple: 1RM slope over last 14 days < 0.5%) ───
    const plateaus: string[] = []
    for (const [name, series] of Object.entries(oneRMProgress)) {
      if (series.length < 2) continue
      const last = series[series.length - 1].e1rm
      const prev = series[Math.max(0, series.length - 4)].e1rm
      if (prev > 0 && (last - prev) / prev < 0.005) {
        plateaus.push(name)
      }
    }

    return NextResponse.json({
      range,
      dailyNutrition,
      weightTrend,
      workoutVolume,
      oneRMProgress,
      muscleDistribution,
      consistency,
      summary: {
        avgCalories: Math.round(avgCalories),
        avgProtein: Math.round(avgProtein),
        totalVolume: Math.round(totalVolume),
        workoutCount: workouts.length,
        weightChange,
        latestWeight,
        plateaus,
      },
      today: {
        calories: todayNutrition.calories,
        protein: todayNutrition.protein,
        carbs: todayNutrition.carbs,
        fat: todayNutrition.fat,
        fiber: todayNutrition.fiber,
        workouts: todayWorkouts.length,
      },
    })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET progress', err, req.headers.get('x-request-id'))
  }
}
