import { NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { serverError, unauthorized } from '@/lib/http'

// GET /api/achievements — list all + user progress
export async function GET(req: Request) {
  try {
    const user = await getCurrentUser(req)
    const [achievements, userAch] = await Promise.all([
      db.achievement.findMany({ orderBy: { tier: 'asc' } }),
      db.userAchievement.findMany({ where: { userId: user.id }, include: { achievement: true } }),
    ])
    const unlocked = new Map(userAch.map((u) => [u.achievementId, u]))
    return NextResponse.json({
      achievements: achievements.map((a) => ({
        ...a,
        unlocked: unlocked.has(a.id),
        progress: unlocked.get(a.id)?.progress ?? 0,
        unlockedAt: unlocked.get(a.id)?.unlockedAt ?? null,
      })),
      level: user.level,
      xp: user.xp,
      totalXp: user.totalXp,
      xpToNext: 600 - (user.totalXp % 600),
      xpInLevel: user.totalXp % 600,
    })
  } catch (err) {
    if (err instanceof AuthError) return unauthorized(err.message)
    return serverError('GET achievements', err, req.headers.get('x-request-id'))
  }
}
