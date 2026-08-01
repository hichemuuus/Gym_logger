import { describe, expect, it } from 'vitest'
import {
  estimate1RM,
  levelFromXp,
  nextStreak,
  applyXpGain,
  XP_PER_LEVEL,
} from '../gamification'

describe('estimate1RM', () => {
  it('returns weight for 0 or 1 rep', () => {
    expect(estimate1RM(100, 1)).toBe(100)
    expect(estimate1RM(100, 0)).toBe(100)
  })

  it('applies Epley formula for multiple reps', () => {
    expect(estimate1RM(100, 5)).toBe(116.7)
    expect(estimate1RM(80, 10)).toBe(106.7)
  })

  it('rounds to one decimal', () => {
    const result = estimate1RM(67.5, 6)
    expect(Number.isInteger(result * 10)).toBe(true)
  })
})

describe('levelFromXp', () => {
  it('starts at level 1 with 0 XP', () => {
    expect(levelFromXp(0)).toBe(1)
  })

  it('levels up every XP_PER_LEVEL', () => {
    expect(levelFromXp(XP_PER_LEVEL - 1)).toBe(1)
    expect(levelFromXp(XP_PER_LEVEL)).toBe(2)
    expect(levelFromXp(XP_PER_LEVEL * 3 + 50)).toBe(4)
  })
})

describe('applyXpGain', () => {
  it('adds XP and recomputes level', () => {
    const user = { xp: 100, totalXp: 500 }
    const r = applyXpGain(user, 150)
    expect(r).toEqual({ xp: 250, totalXp: 650, level: 2 })
  })
})

describe('nextStreak', () => {
  const now = new Date('2026-08-01T12:00:00')

  it('starts a streak at 1 with no prior event', () => {
    expect(nextStreak(0, null, now)).toBe(1)
  })

  it('increments when last event was yesterday', () => {
    const yesterday = new Date('2026-07-31T18:00:00')
    expect(nextStreak(12, yesterday, now)).toBe(13)
  })

  it('keeps streak when last event was today', () => {
    const today = new Date('2026-08-01T08:00:00')
    expect(nextStreak(12, today, now)).toBe(12)
  })

  it('resets when last event is older than a day', () => {
    const old = new Date('2026-07-29T18:00:00')
    expect(nextStreak(12, old, now)).toBe(1)
  })
})
