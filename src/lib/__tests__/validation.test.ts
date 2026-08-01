import { describe, expect, it } from 'vitest'
import {
  createMealSchema,
  createWorkoutSchema,
  updateUserSchema,
  coachMessageSchema,
  createPhysiqueSchema,
  rangeParam,
} from '../validation'

describe('rangeParam', () => {
  it('defaults to 30', () => {
    expect(rangeParam.parse(undefined)).toBe(30)
  })

  it('parses numbers', () => {
    expect(rangeParam.parse('7')).toBe(7)
  })

  it('caps at RANGE_MAX', () => {
    expect(rangeParam.parse('99999')).toBe(365)
  })

  it('handles garbage gracefully', () => {
    expect(rangeParam.parse('abc')).toBe(30)
  })
})

describe('createMealSchema', () => {
  it('accepts a minimal valid meal', () => {
    const r = createMealSchema.safeParse({ name: 'Lunch', items: [{ name: 'Rice', calories: 200, proteinG: 4, carbsG: 44, fatG: 0 }] })
    expect(r.success).toBe(true)
    if (r.success) expect(r.data.mealType).toBe('snack')
  })

  it('rejects negative calories', () => {
    const r = createMealSchema.safeParse({ name: 'X', items: [{ name: 'Bad', calories: -5, proteinG: 0, carbsG: 0, fatG: 0 }] })
    expect(r.success).toBe(false)
  })

  it('rejects non-numeric macros', () => {
    const r = createMealSchema.safeParse({ name: 'X', items: [{ name: 'Bad', calories: 'many', proteinG: 0, carbsG: 0, fatG: 0 }] })
    expect(r.success).toBe(false)
  })

  it('rejects an invalid consumedAt', () => {
    const r = createMealSchema.safeParse({ name: 'X', consumedAt: 'not-a-date', items: [] })
    expect(r.success).toBe(false)
  })

  it('rejects more than MAX_MEAL_ITEMS', () => {
    const items = Array.from({ length: 51 }, (_, i) => ({ name: `i${i}`, calories: 1, proteinG: 0, carbsG: 0, fatG: 0 }))
    const r = createMealSchema.safeParse({ name: 'X', items })
    expect(r.success).toBe(false)
  })

  it('rejects an invalid mealType', () => {
    const r = createMealSchema.safeParse({ name: 'X', mealType: 'brunch', items: [] })
    expect(r.success).toBe(false)
  })
})

describe('createWorkoutSchema', () => {
  const baseSet = { exerciseId: 'ex1', setNumber: 1, weightKg: 100, reps: 5 }

  it('accepts a valid workout', () => {
    const r = createWorkoutSchema.safeParse({ name: 'Push', sets: [baseSet] })
    expect(r.success).toBe(true)
  })

  it('rejects negative weight', () => {
    const r = createWorkoutSchema.safeParse({ sets: [{ ...baseSet, weightKg: -1 }] })
    expect(r.success).toBe(false)
  })

  it('rejects huge rep counts (PR gaming)', () => {
    const r = createWorkoutSchema.safeParse({ sets: [{ ...baseSet, reps: 99999 }] })
    expect(r.success).toBe(false)
  })

  it('rejects fractional reps', () => {
    const r = createWorkoutSchema.safeParse({ sets: [{ ...baseSet, reps: 5.5 }] })
    expect(r.success).toBe(false)
  })

  it('rejects unknown split values', () => {
    const r = createWorkoutSchema.safeParse({ split: 'wod', sets: [] })
    expect(r.success).toBe(false)
  })

  it('rejects a missing exerciseId', () => {
    const { exerciseId, ...noId } = baseSet
    const r = createWorkoutSchema.safeParse({ sets: [noId] })
    expect(r.success).toBe(false)
  })
})

describe('updateUserSchema', () => {
  it('accepts valid profile updates', () => {
    const r = updateUserSchema.safeParse({ name: 'Alex', dailyCalorieTarget: 2400, notifyWorkout: false })
    expect(r.success).toBe(true)
  })

  it('rejects unknown fields (mass-assignment guard)', () => {
    const r = updateUserSchema.safeParse({ xp: 99999, level: 99 })
    expect(r.success).toBe(false)
  })

  it('rejects impossible height', () => {
    const r = updateUserSchema.safeParse({ heightCm: 9999 })
    expect(r.success).toBe(false)
  })
})

describe('coachMessageSchema', () => {
  it('accepts a valid message', () => {
    const r = coachMessageSchema.safeParse({ threadId: 't1', message: 'Hello' })
    expect(r.success).toBe(true)
  })

  it('rejects empty messages', () => {
    expect(coachMessageSchema.safeParse({ threadId: 't1', message: '' }).success).toBe(false)
    expect(coachMessageSchema.safeParse({ threadId: 't1', message: '   ' }).success).toBe(false)
  })

  it('rejects oversized messages', () => {
    const r = coachMessageSchema.safeParse({ threadId: 't1', message: 'x'.repeat(8001) })
    expect(r.success).toBe(false)
  })

  it('rejects malicious context payloads', () => {
    const r = coachMessageSchema.safeParse({
      threadId: 't1',
      message: 'hi',
      context: { todayCalories: Number.MAX_SAFE_INTEGER },
    })
    expect(r.success).toBe(false)
  })
})

describe('createPhysiqueSchema', () => {
  it('accepts a valid physique entry', () => {
    const r = createPhysiqueSchema.safeParse({ pose: 'front', estimatedBodyFatPct: 16.5 })
    expect(r.success).toBe(true)
  })

  it('rejects out-of-range scores', () => {
    expect(createPhysiqueSchema.safeParse({ symmetryScore: 150 }).success).toBe(false)
    expect(createPhysiqueSchema.safeParse({ symmetryScore: -1 }).success).toBe(false)
  })

  it('rejects unknown poses', () => {
    expect(createPhysiqueSchema.safeParse({ pose: 'diagonal' }).success).toBe(false)
  })
})
