import { z } from 'zod'

// ────────────────────────────────────────────────────────────────────────────
// Shared request validation schemas (zod)
// All API route bodies/params must be validated through these to avoid
// type-confusion, 500s on malformed input, and unbounded resource usage.
// ────────────────────────────────────────────────────────────────────────────

export const RANGE_MAX = 365
export const MAX_MEAL_ITEMS = 50
export const MAX_WORKOUT_SETS = 200
export const MAX_COACH_MESSAGE_LENGTH = 8000
export const MAX_COACH_THREAD_TITLE_LENGTH = 200

export const rangeParam = z
  .string()
  .default('30')
  .transform((v) => {
    const n = Number.parseInt(v, 10)
    if (Number.isNaN(n)) return 30
    return Math.min(Math.max(n, 1), RANGE_MAX)
  })

export const idParam = z.string().min(1).max(64)

// ─── Auth ───────────────────────────────────────────────────────────────────

const emailField = z.string().trim().toLowerCase().email().max(254)
const passwordField = z.string().min(8, 'password must be at least 8 characters').max(128)

export const registerSchema = z
  .object({
    name: z.string().trim().min(1).max(100).optional(),
    email: emailField,
    password: passwordField,
  })
  .strict()

export const loginSchema = z
  .object({
    email: emailField,
    password: z.string().min(1, 'password is required').max(128),
  })
  .strict()

// ─── Meal ───────────────────────────────────────────────────────────────────

const mealItemSchema = z.object({
  name: z.string().trim().min(1).max(200),
  quantityG: z.number().finite().min(0).max(5000).optional(),
  calories: z.number().finite().min(0).max(20000),
  proteinG: z.number().finite().min(0).max(5000),
  carbsG: z.number().finite().min(0).max(5000),
  fatG: z.number().finite().min(0).max(5000),
  fiberG: z.number().finite().min(0).max(5000).optional(),
  sodiumMg: z.number().finite().min(0).max(100000).optional(),
})

export const createMealSchema = z.object({
  mealType: z.enum(['breakfast', 'lunch', 'dinner', 'snack']).default('snack'),
  name: z.string().trim().min(1).max(200),
  consumedAt: z
    .string()
    .datetime({ offset: true })
    .or(z.string().datetime())
    .optional()
    .refine((v) => v === undefined || !Number.isNaN(Date.parse(v)), 'invalid date'),
  items: z.array(mealItemSchema).max(MAX_MEAL_ITEMS).default([]),
  imageUrl: z.string().trim().max(1000).url().nullable().optional(),
  source: z.enum(['manual', 'ai', 'barcode', 'recipe']).default('manual'),
  confidence: z.number().finite().min(0).max(1).nullable().optional(),
  notes: z.string().max(2000).nullable().optional(),
})

// ─── Workout ────────────────────────────────────────────────────────────────

const workoutSetSchema = z.object({
  exerciseId: z.string().min(1).max(64),
  setNumber: z.number().int().min(1).max(1000),
  setType: z.enum(['warmup', 'working', 'drop', 'failure', 'superset']).optional(),
  weightKg: z.number().finite().min(0).max(2000),
  reps: z.number().int().min(0).max(1000),
  rpe: z.number().finite().min(1).max(10).nullable().optional(),
  rir: z.number().int().min(0).max(10).nullable().optional(),
  restSec: z.number().int().min(0).max(3600).nullable().optional(),
  completed: z.boolean().optional(),
})

export const createWorkoutSchema = z.object({
  name: z.string().trim().min(1).max(200).optional(),
  split: z
    .enum(['push', 'pull', 'legs', 'upper', 'lower', 'full_body', 'custom', 'cardio'])
    .optional(),
  notes: z.string().max(2000).nullable().optional(),
  sets: z.array(workoutSetSchema).max(MAX_WORKOUT_SETS).default([]),
})

// ─── User profile ───────────────────────────────────────────────────────────

export const updateUserSchema = z
  .object({
    name: z.string().trim().min(1).max(200).nullable().optional(),
    sex: z.enum(['male', 'female', 'other']).optional(),
    heightCm: z.number().finite().min(50).max(300).nullable().optional(),
    unitSystem: z.enum(['metric', 'imperial']).optional(),
    activityLevel: z
      .enum(['sedentary', 'light', 'moderate', 'active', 'very_active'])
      .optional(),
    goal: z.enum(['lose', 'gain', 'maintain', 'recomp']).optional(),
    dailyCalorieTarget: z.number().int().min(500).max(10000).nullable().optional(),
    dailyProteinTarget: z.number().int().min(0).max(1000).nullable().optional(),
    dailyCarbTarget: z.number().int().min(0).max(2000).nullable().optional(),
    dailyFatTarget: z.number().int().min(0).max(1000).nullable().optional(),
    dailyWaterTargetMl: z.number().int().min(0).max(20000).optional(),
    theme: z.enum(['dark', 'light', 'system']).optional(),
    accentColor: z.string().trim().max(50).optional(),
    notifyWorkout: z.boolean().optional(),
    notifyMeal: z.boolean().optional(),
    notifyHydration: z.boolean().optional(),
    notifySleep: z.boolean().optional(),
    notifyRecovery: z.boolean().optional(),
  })
  .strict()

// ─── Coach ─────────────────────────────────────────────────────────────────

export const createThreadSchema = z.object({
  title: z.string().trim().min(1).max(MAX_COACH_THREAD_TITLE_LENGTH).optional(),
})

export const coachMessageSchema = z.object({
  threadId: z.string().min(1).max(64),
  message: z.string().trim().min(1).max(MAX_COACH_MESSAGE_LENGTH),
  context: z
    .object({
      todayCalories: z.number().finite().min(0).max(100000).optional(),
      todayProtein: z.number().finite().min(0).max(10000).optional(),
      targetCalories: z.number().finite().min(0).max(100000).optional(),
      targetProtein: z.number().finite().min(0).max(10000).optional(),
      workoutStreak: z.number().int().min(0).max(10000).optional(),
      recentWorkouts: z
        .array(
          z.object({
            name: z.string().max(200),
            date: z.string().max(64),
            volume: z.number().finite().min(0).max(1e9),
          })
        )
        .max(10)
        .optional(),
    })
    .optional(),
})

// ─── Physique ───────────────────────────────────────────────────────────────

const physiqueMetricsSchema = z.object({
  pose: z.enum(['front', 'side', 'back']).optional(),
  imageUrl: z.string().trim().max(1000).url().nullable().optional(),
  takenAt: z
    .string()
    .datetime({ offset: true })
    .or(z.string().datetime())
    .optional()
    .refine((v) => v === undefined || !Number.isNaN(Date.parse(v)), 'invalid date'),
  estimatedBodyFatPct: z.number().finite().min(0).max(100).nullable().optional(),
  estimatedWaistCm: z.number().finite().min(10).max(300).nullable().optional(),
  shoulderToWaistRatio: z.number().finite().min(0).max(10).nullable().optional(),
  muscleFullnessScore: z.number().finite().min(0).max(100).nullable().optional(),
  fatDistributionScore: z.number().finite().min(0).max(100).nullable().optional(),
  symmetryScore: z.number().finite().min(0).max(100).nullable().optional(),
  aiConfidence: z.number().finite().min(0).max(1).nullable().optional(),
  aiAnalysis: z.string().max(10000).nullable().optional(),
  measurement: z
    .object({
      weightKg: z.number().finite().min(10).max(500).nullable().optional(),
      bodyFatPct: z.number().finite().min(0).max(100).nullable().optional(),
      waistCm: z.number().finite().min(10).max(300).nullable().optional(),
    })
    .optional(),
})

export const createPhysiqueSchema = physiqueMetricsSchema
