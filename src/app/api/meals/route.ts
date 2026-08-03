import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { createMealSchema, rangeParam, idParam } from '@/lib/validation'
import { nextStreak, applyXpGain } from '@/lib/gamification'
import { badRequest, notFound, serverError, readJson, ClientError, zodError, unauthorized } from '@/lib/http'

const MEAL_XP = 25

// GET /api/meals?range=30 | today | all
export async function GET(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const raw = req.nextUrl.searchParams.get('range') ?? '30'
    const range = raw === 'all' ? 99999 : raw === 'today' ? 1 : rangeParam.safeParse(raw).success ? rangeParam.parse(raw) : 30
    const since = new Date()
    since.setDate(since.getDate() - range)

    const meals = await db.meal.findMany({
      where: { userId: user.id, consumedAt: { gte: since } },
      orderBy: { consumedAt: 'desc' },
      include: { items: true },
    })
    return NextResponse.json({ meals })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET meals', err, req.headers.get('x-request-id'))
  }
}

// POST /api/meals — create a meal (optionally with items)
export async function POST(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const body = await readJson(req)
    const parsed = createMealSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)
    const { mealType, name, consumedAt, items, imageUrl, source, confidence, notes } = parsed.data

    let totC = 0, totP = 0, totCb = 0, totF = 0, totFib = 0, totNa = 0
    for (const item of items) {
      totC += item.calories
      totP += item.proteinG
      totCb += item.carbsG
      totF += item.fatG
      totFib += item.fiberG ?? 0
      totNa += item.sodiumMg ?? 0
    }

    const meal = await db.meal.create({
      data: {
        userId: user.id,
        mealType,
        name,
        consumedAt: consumedAt ? new Date(consumedAt) : new Date(),
        totalCalories: totC,
        totalProteinG: totP,
        totalCarbsG: totCb,
        totalFatG: totF,
        totalFiberG: totFib,
        totalSodiumMg: totNa,
        imageUrl: imageUrl ?? null,
        source,
        confidence: confidence ?? null,
        notes: notes ?? null,
        items: {
          create: items.map((i) => ({
            name: i.name,
            quantityG: i.quantityG ?? 100,
            calories: i.calories,
            proteinG: i.proteinG,
            carbsG: i.carbsG,
            fatG: i.fatG,
            fiberG: i.fiberG ?? 0,
            sodiumMg: i.sodiumMg ?? 0,
          })),
        },
      },
      include: { items: true },
    })

    // Streak + XP, atomically with the meal write.
    const result = await db.$transaction(async (tx) => {
      const today = new Date()
      today.setHours(0, 0, 0, 0)
      const lastMeal = await tx.meal.findFirst({
        where: { userId: user.id, consumedAt: { lt: today } },
        orderBy: { consumedAt: 'desc' },
      })
      const newStreak = nextStreak(user.nutritionStreak, lastMeal?.consumedAt)
      const xp = applyXpGain(user, MEAL_XP)
      await tx.user.update({
        where: { id: user.id },
        data: { nutritionStreak: newStreak, xp: xp.xp, totalXp: xp.totalXp, level: xp.level },
      })
      return { newStreak, xpGain: MEAL_XP }
    })

    return NextResponse.json({ meal, xpGain: result.xpGain, newStreak: result.newStreak })
  } catch (err: any) {
    if (err instanceof AuthError) return unauthorized(err.message)
    if (err instanceof ClientError) return badRequest(err.message)
    return serverError('POST meal', err, req.headers.get('x-request-id'))
  }
}

// DELETE /api/meals?id=xxx
export async function DELETE(req: NextRequest) {
  try {
    const user = await getCurrentUser(req)
    const id = req.nextUrl.searchParams.get('id')
    const parsedId = idParam.safeParse(id ?? '')
    if (!parsedId.success) return badRequest('id required')

    // Ownership check — cascades remove meal items.
    const deleted = await db.meal.deleteMany({ where: { id: parsedId.data, userId: user.id } })
    if (deleted.count === 0) return notFound('meal')
    return NextResponse.json({ ok: true })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('DELETE meal', err, req.headers.get('x-request-id'))
  }
}
