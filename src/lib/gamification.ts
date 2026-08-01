import { z } from 'zod'

// ────────────────────────────────────────────────────────────────────────────
// Nutrition math & gamification helpers
// Single source of truth for 1RM estimation, XP/level math, and streak logic.
// Previously duplicated across /api/workouts, /api/meals, /api/physique and
// scripts/seed.ts.
// ────────────────────────────────────────────────────────────────────────────

export const XP_PER_LEVEL = 600

/** Epley 1RM estimate. */
export function estimate1RM(weight: number, reps: number): number {
  if (reps <= 1) return weight
  return Math.round(weight * (1 + reps / 30) * 10) / 10
}

/** Level derived from cumulative XP (level 1 at 0 XP). */
export function levelFromXp(totalXp: number): number {
  return Math.floor(totalXp / XP_PER_LEVEL) + 1
}

export interface StreakState {
  streak: number
  longestStreak: number
}

/**
 * Compute the updated workout/nutrition streak given the previous streak and
 * the most recent prior event date (strictly before today).
 *
 * Rules:
 *  - No prior event            → streak 1
 *  - Last event was yesterday  → streak + 1
 *  - Last event was today      → streak unchanged (still ≥ 1)
 *  - Anything older            → streak reset to 1
 */
export function nextStreak(
  prevStreak: number,
  lastEventAt: Date | null | undefined,
  now: Date = new Date()
): number {
  if (!lastEventAt) return 1
  const startOfToday = startOfLocalDay(now)
  const last = startOfLocalDay(lastEventAt)
  const dayDiff = Math.round((startOfToday.getTime() - last.getTime()) / (1000 * 60 * 60 * 24))
  if (dayDiff === 1) return prevStreak + 1
  if (dayDiff === 0) return Math.max(1, prevStreak)
  return 1
}

export function startOfLocalDay(d: Date): Date {
  const x = new Date(d)
  x.setHours(0, 0, 0, 0)
  return x
}

export interface XpGainResult {
  xp: number
  totalXp: number
  level: number
}

/** Compute the new XP totals after gaining `amount` XP. */
export function applyXpGain(user: { xp: number; totalXp: number }, amount: number): XpGainResult {
  const xp = user.xp + amount
  const totalXp = user.totalXp + amount
  return { xp, totalXp, level: levelFromXp(totalXp) }
}

// ────────────────────────────────────────────────────────────────────────────
// AI output schemas (validated before anything is persisted / returned)
// ────────────────────────────────────────────────────────────────────────────

const foodItemSchema = z.object({
  name: z.string().min(1).max(200),
  portion: z.string().max(200).optional().default(''),
  portionGrams: z.number().finite().min(0).max(50000),
  calories: z.number().finite().min(0).max(50000),
  proteinG: z.number().finite().min(0).max(10000),
  carbsG: z.number().finite().min(0).max(10000),
  fatG: z.number().finite().min(0).max(10000),
  fiberG: z.number().finite().min(0).max(10000).optional().default(0),
  sodiumMg: z.number().finite().min(0).max(1000000).optional().default(0),
  confidence: z.number().finite().min(0).max(1),
})

export const foodRecognitionSchema = z.object({
  items: z.array(foodItemSchema).min(1).max(30),
  overallConfidence: z.number().finite().min(0).max(1),
  needsClarification: z.boolean().optional().default(false),
  clarificationQuestions: z.array(z.string().max(300)).max(5).optional().default([]),
  summary: z.string().max(500).optional().default(''),
})

export const physiqueAnalysisSchema = z.object({
  estimatedBodyFatPct: z.number().finite().min(0).max(100),
  estimatedWaistCm: z.number().finite().min(10).max(300),
  shoulderToWaistRatio: z.number().finite().min(0).max(10),
  muscleFullnessScore: z.number().finite().min(0).max(100),
  fatDistributionScore: z.number().finite().min(0).max(100),
  symmetryScore: z.number().finite().min(0).max(100),
  visibleMuscleGroups: z.array(z.string().max(100)).max(50),
  aiConfidence: z.number().finite().min(0).max(1),
  analysis: z.string().max(4000),
  limitations: z.array(z.string().max(300)).max(20),
})

export const coachInsightsSchema = z.object({
  recommendations: z
    .array(
      z.object({
        type: z.string().max(50),
        priority: z.enum(['high', 'medium', 'low']),
        text: z.string().max(500),
      })
    )
    .max(20),
})
