/**
 * Seed script — populates exercise library, demo user, achievements,
 * and ~30 days of historical workouts / meals / measurements.
 *
 * Run: bun run scripts/seed.ts
 */
import { PrismaClient } from '@prisma/client'
import bcrypt from 'bcryptjs'
import { estimate1RM } from '../src/lib/gamification'

const db = new PrismaClient()

const EXERCISES = [
  { name: 'Barbell Bench Press', primary: 'chest', secondary: 'triceps,shoulders', equipment: 'barbell', category: 'compound', difficulty: 'intermediate', isCompound: true,
    instructions: 'Lie on a flat bench, grip the bar slightly wider than shoulder-width, lower to mid-chest, press up explosively.',
    tips: 'Retract scapula, keep feet planted, control the eccentric.',
    commonMistakes: 'Bouncing the bar, flaring elbows, lifting hips.' },
  { name: 'Barbell Back Squat', primary: 'quads', secondary: 'glutes,hamstrings,core', equipment: 'barbell', category: 'compound', difficulty: 'intermediate', isCompound: true,
    instructions: 'Bar on upper traps, brace core, descend until hips below knees, drive through heels.',
    tips: 'Knees track over toes, chest up, maintain neutral spine.',
    commonMistakes: 'Knee valgus, buttwink, forward lean.' },
  { name: 'Conventional Deadlift', primary: 'hamstrings', secondary: 'back,glutes,traps,forearms', equipment: 'barbell', category: 'compound', difficulty: 'advanced', isCompound: true,
    instructions: 'Feet hip-width, grip just outside knees, brace, push floor away, lock out hips and knees together.',
    tips: 'Keep bar close to body, neutral spine, long arms.',
    commonMistakes: 'Rounded back, hips shooting up first, jerking the bar.' },
  { name: 'Overhead Press', primary: 'shoulders', secondary: 'triceps,traps', equipment: 'barbell', category: 'compound', difficulty: 'intermediate', isCompound: true,
    instructions: 'Bar at clavicle, brace, press straight up, lock out overhead.',
    tips: 'Squeeze glutes, no leg drive (strict press), chin tuck at lockout.' },
  { name: 'Bent-Over Barbell Row', primary: 'back', secondary: 'biceps,forearms', equipment: 'barbell', category: 'compound', difficulty: 'intermediate', isCompound: true,
    instructions: 'Hinge to ~45°, bar to lower ribs, squeeze scapula, control eccentric.',
    tips: 'Neutral spine, no jerking.' },
  { name: 'Romanian Deadlift', primary: 'hamstrings', secondary: 'glutes,back', equipment: 'barbell', category: 'compound', difficulty: 'intermediate', isCompound: true,
    instructions: 'Soft knees, hinge at hips, lower bar along thighs until stretch, drive hips through.' },
  { name: 'Dumbbell Bench Press', primary: 'chest', secondary: 'triceps,shoulders', equipment: 'dumbbell', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Incline Dumbbell Press', primary: 'chest', secondary: 'shoulders,triceps', equipment: 'dumbbell', category: 'compound', difficulty: 'intermediate', isCompound: true },
  { name: 'Dumbbell Shoulder Press', primary: 'shoulders', secondary: 'triceps', equipment: 'dumbbell', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Dumbbell Curl', primary: 'biceps', secondary: 'forearms', equipment: 'dumbbell', category: 'isolation', difficulty: 'beginner' },
  { name: 'Dumbbell Hammer Curl', primary: 'biceps', secondary: 'forearms', equipment: 'dumbbell', category: 'isolation', difficulty: 'beginner' },
  { name: 'Dumbbell Triceps Extension', primary: 'triceps', secondary: '', equipment: 'dumbbell', category: 'isolation', difficulty: 'beginner' },
  { name: 'Dumbbell Lateral Raise', primary: 'shoulders', secondary: '', equipment: 'dumbbell', category: 'isolation', difficulty: 'beginner' },
  { name: 'Dumbbell Row', primary: 'back', secondary: 'biceps', equipment: 'dumbbell', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Goblet Squat', primary: 'quads', secondary: 'glutes,core', equipment: 'dumbbell', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Dumbbell Walking Lunge', primary: 'quads', secondary: 'glutes,hamstrings', equipment: 'dumbbell', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Lat Pulldown', primary: 'back', secondary: 'biceps', equipment: 'cable', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Cable Seated Row', primary: 'back', secondary: 'biceps', equipment: 'cable', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Cable Triceps Pushdown', primary: 'triceps', secondary: '', equipment: 'cable', category: 'isolation', difficulty: 'beginner' },
  { name: 'Cable Biceps Curl', primary: 'biceps', secondary: '', equipment: 'cable', category: 'isolation', difficulty: 'beginner' },
  { name: 'Cable Fly', primary: 'chest', secondary: 'shoulders', equipment: 'cable', category: 'isolation', difficulty: 'intermediate' },
  { name: 'Leg Press', primary: 'quads', secondary: 'glutes,hamstrings', equipment: 'machine', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Leg Curl', primary: 'hamstrings', secondary: '', equipment: 'machine', category: 'isolation', difficulty: 'beginner' },
  { name: 'Leg Extension', primary: 'quads', secondary: '', equipment: 'machine', category: 'isolation', difficulty: 'beginner' },
  { name: 'Calf Raise', primary: 'calves', secondary: '', equipment: 'machine', category: 'isolation', difficulty: 'beginner' },
  { name: 'Chest Press Machine', primary: 'chest', secondary: 'triceps,shoulders', equipment: 'machine', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Shoulder Press Machine', primary: 'shoulders', secondary: 'triceps', equipment: 'machine', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Hip Thrust', primary: 'glutes', secondary: 'hamstrings', equipment: 'barbell', category: 'compound', difficulty: 'intermediate', isCompound: true },
  { name: 'Cable Face Pull', primary: 'shoulders', secondary: 'traps', equipment: 'cable', category: 'isolation', difficulty: 'beginner' },
  { name: 'Pull-Up', primary: 'back', secondary: 'biceps', equipment: 'bodyweight', category: 'compound', difficulty: 'intermediate', isCompound: true },
  { name: 'Chin-Up', primary: 'back', secondary: 'biceps', equipment: 'bodyweight', category: 'compound', difficulty: 'intermediate', isCompound: true },
  { name: 'Push-Up', primary: 'chest', secondary: 'triceps,shoulders', equipment: 'bodyweight', category: 'compound', difficulty: 'beginner', isCompound: true },
  { name: 'Dip', primary: 'chest', secondary: 'triceps,shoulders', equipment: 'bodyweight', category: 'compound', difficulty: 'intermediate', isCompound: true },
  { name: 'Hanging Leg Raise', primary: 'core', secondary: '', equipment: 'bodyweight', category: 'isolation', difficulty: 'intermediate' },
  { name: 'Plank', primary: 'core', secondary: '', equipment: 'bodyweight', category: 'isolation', difficulty: 'beginner' },
  { name: 'Hanging Knee Raise', primary: 'core', secondary: '', equipment: 'bodyweight', category: 'isolation', difficulty: 'beginner' },
  { name: 'Treadmill Run', primary: 'quads', secondary: 'core', equipment: 'machine', category: 'cardio', difficulty: 'beginner' },
  { name: 'Rowing Machine', primary: 'back', secondary: 'quads,hamstrings', equipment: 'machine', category: 'cardio', difficulty: 'beginner' },
  { name: 'Assault Bike', primary: 'quads', secondary: '', equipment: 'machine', category: 'cardio', difficulty: 'beginner' },
  { name: 'Jump Rope', primary: 'calves', secondary: '', equipment: 'bodyweight', category: 'cardio', difficulty: 'beginner' },
]

const ACHIEVEMENTS = [
  { code: 'first_workout', name: 'First Rep', description: 'Complete your first workout', icon: 'dumbbell', category: 'workout', xpReward: 50, tier: 'bronze', threshold: 1 },
  { code: 'workouts_10', name: 'Getting Started', description: 'Complete 10 workouts', icon: 'flame', category: 'workout', xpReward: 100, tier: 'bronze', threshold: 10 },
  { code: 'workouts_50', name: 'Dedicated', description: 'Complete 50 workouts', icon: 'medal', category: 'workout', xpReward: 250, tier: 'silver', threshold: 50 },
  { code: 'workouts_100', name: 'Centurion', description: 'Complete 100 workouts', icon: 'trophy', category: 'workout', xpReward: 500, tier: 'gold', threshold: 100 },
  { code: 'streak_7', name: 'Week Warrior', description: 'Maintain a 7-day streak', icon: 'flame', category: 'streak', xpReward: 100, tier: 'bronze', threshold: 7 },
  { code: 'streak_30', name: 'Unstoppable', description: 'Maintain a 30-day streak', icon: 'flame', category: 'streak', xpReward: 300, tier: 'silver', threshold: 30 },
  { code: 'streak_100', name: 'Iron Will', description: 'Maintain a 100-day streak', icon: 'flame', category: 'streak', xpReward: 1000, tier: 'gold', threshold: 100 },
  { code: 'first_meal', name: 'First Bite', description: 'Log your first meal', icon: 'utensils', category: 'nutrition', xpReward: 50, tier: 'bronze', threshold: 1 },
  { code: 'meals_50', name: 'Mindful Eater', description: 'Log 50 meals', icon: 'apple', category: 'nutrition', xpReward: 200, tier: 'silver', threshold: 50 },
  { code: 'first_pr', name: 'Personal Best', description: 'Set your first PR', icon: 'trophy', category: 'workout', xpReward: 100, tier: 'bronze', threshold: 1 },
  { code: 'pr_10', name: 'Record Breaker', description: 'Set 10 PRs', icon: 'trophy', category: 'workout', xpReward: 250, tier: 'silver', threshold: 10 },
  { code: 'physique_first', name: 'Mirror Mirror', description: 'Take your first physique photo', icon: 'camera', category: 'physique', xpReward: 50, tier: 'bronze', threshold: 1 },
  { code: 'physique_4', name: 'Progress Pics', description: 'Take 4 physique photos', icon: 'camera', category: 'physique', xpReward: 150, tier: 'silver', threshold: 4 },
  { code: 'level_5', name: 'Rising Star', description: 'Reach level 5', icon: 'star', category: 'coach', xpReward: 200, tier: 'silver', threshold: 5 },
  { code: 'level_10', name: 'Elite', description: 'Reach level 10', icon: 'star', category: 'coach', xpReward: 500, tier: 'gold', threshold: 10 },
]

function daysAgo(days: number, hour = 9, minute = 0): Date {
  const d = new Date()
  d.setDate(d.getDate() - days)
  d.setHours(hour, minute, 0, 0)
  return d
}

async function main() {
  console.log('🌱 Seeding database…')

  const demoPassword = process.env.SEED_DEMO_PASSWORD || 'password'
  const passwordHash = await bcrypt.hash(demoPassword, 10)

  await db.userAchievement.deleteMany()
  await db.coachMessage.deleteMany()
  await db.coachThread.deleteMany()
  await db.physiquePhoto.deleteMany()
  await db.bodyMeasurement.deleteMany()
  await db.mealItem.deleteMany()
  await db.meal.deleteMany()
  await db.workoutSet.deleteMany()
  await db.workoutSession.deleteMany()
  await db.exercise.deleteMany()
  await db.achievement.deleteMany()
  await db.user.deleteMany()

  const user = await db.user.create({
    data: {
      email: 'alex@forge.app',
      name: 'Alex Carter',
      passwordHash,
      sex: 'male',
      birthDate: new Date('1995-04-12'),
      heightCm: 180,
      unitSystem: 'metric',
      activityLevel: 'active',
      goal: 'recomp',
      dailyCalorieTarget: 2400,
      dailyProteinTarget: 180,
      dailyCarbTarget: 260,
      dailyFatTarget: 75,
      dailyWaterTargetMl: 3500,
      level: 7,
      xp: 1240,
      totalXp: 4240,
      workoutStreak: 12,
      nutritionStreak: 18,
      longestStreak: 24,
      theme: 'dark',
      accentColor: 'lime',
    },
  })
  console.log(`  ✓ Created user ${user.name} (login: ${user.email} / ${demoPassword})`)

  for (const ex of EXERCISES) {
    await db.exercise.create({
      data: {
        name: ex.name,
        primaryMuscles: ex.primary,
        secondaryMuscles: ex.secondary || null,
        equipment: ex.equipment,
        category: ex.category,
        difficulty: ex.difficulty,
        isCompound: ex.isCompound ?? false,
        instructions: ex.instructions ?? null,
        tips: ex.tips ?? null,
        commonMistakes: ex.commonMistakes ?? null,
      },
    })
  }
  console.log(`  ✓ Created ${EXERCISES.length} exercises`)

  for (const a of ACHIEVEMENTS) {
    await db.achievement.create({ data: a })
  }
  console.log(`  ✓ Created ${ACHIEVEMENTS.length} achievements`)

  const firstWorkoutAch = await db.achievement.findUnique({ where: { code: 'first_workout' } })
  const workouts10Ach = await db.achievement.findUnique({ where: { code: 'workouts_10' } })
  const streak7Ach = await db.achievement.findUnique({ where: { code: 'streak_7' } })
  const firstPrAch = await db.achievement.findUnique({ where: { code: 'first_pr' } })
  const firstMealAch = await db.achievement.findUnique({ where: { code: 'first_meal' } })

  if (firstWorkoutAch) await db.userAchievement.create({ data: { userId: user.id, achievementId: firstWorkoutAch.id, progress: 1 } })
  if (workouts10Ach) await db.userAchievement.create({ data: { userId: user.id, achievementId: workouts10Ach.id, progress: 14 } })
  if (streak7Ach) await db.userAchievement.create({ data: { userId: user.id, achievementId: streak7Ach.id, progress: 7 } })
  if (firstPrAch) await db.userAchievement.create({ data: { userId: user.id, achievementId: firstPrAch.id, progress: 1 } })
  if (firstMealAch) await db.userAchievement.create({ data: { userId: user.id, achievementId: firstMealAch.id, progress: 1 } })

  const splits: Array<{ split: string; name: string; exercises: Array<{ name: string; sets: Array<{ weight: number; reps: number; rpe?: number }> }> }> = [
    {
      split: 'push', name: 'Push Day',
      exercises: [
        { name: 'Barbell Bench Press', sets: [
          { weight: 60, reps: 8, rpe: 7 },
          { weight: 70, reps: 6, rpe: 8 },
          { weight: 75, reps: 5, rpe: 9 },
          { weight: 70, reps: 6, rpe: 8 },
        ]},
        { name: 'Overhead Press', sets: [
          { weight: 35, reps: 8, rpe: 7 },
          { weight: 40, reps: 6, rpe: 8 },
          { weight: 42.5, reps: 5, rpe: 9 },
        ]},
        { name: 'Incline Dumbbell Press', sets: [
          { weight: 22, reps: 10, rpe: 7 },
          { weight: 24, reps: 8, rpe: 8 },
          { weight: 26, reps: 7, rpe: 9 },
        ]},
        { name: 'Cable Triceps Pushdown', sets: [
          { weight: 25, reps: 12, rpe: 7 },
          { weight: 30, reps: 10, rpe: 8 },
          { weight: 30, reps: 10, rpe: 9 },
        ]},
      ],
    },
    {
      split: 'pull', name: 'Pull Day',
      exercises: [
        { name: 'Conventional Deadlift', sets: [
          { weight: 100, reps: 5, rpe: 7 },
          { weight: 120, reps: 3, rpe: 8 },
          { weight: 130, reps: 3, rpe: 9 },
        ]},
        { name: 'Bent-Over Barbell Row', sets: [
          { weight: 60, reps: 8, rpe: 7 },
          { weight: 65, reps: 6, rpe: 8 },
          { weight: 65, reps: 6, rpe: 9 },
        ]},
        { name: 'Lat Pulldown', sets: [
          { weight: 60, reps: 10, rpe: 7 },
          { weight: 65, reps: 8, rpe: 8 },
          { weight: 70, reps: 7, rpe: 9 },
        ]},
        { name: 'Dumbbell Curl', sets: [
          { weight: 14, reps: 10, rpe: 7 },
          { weight: 16, reps: 8, rpe: 8 },
          { weight: 16, reps: 7, rpe: 9 },
        ]},
      ],
    },
    {
      split: 'legs', name: 'Leg Day',
      exercises: [
        { name: 'Barbell Back Squat', sets: [
          { weight: 80, reps: 6, rpe: 7 },
          { weight: 90, reps: 5, rpe: 8 },
          { weight: 100, reps: 4, rpe: 9 },
          { weight: 90, reps: 5, rpe: 8 },
        ]},
        { name: 'Romanian Deadlift', sets: [
          { weight: 70, reps: 8, rpe: 7 },
          { weight: 80, reps: 6, rpe: 8 },
          { weight: 85, reps: 5, rpe: 9 },
        ]},
        { name: 'Leg Press', sets: [
          { weight: 150, reps: 12, rpe: 7 },
          { weight: 180, reps: 10, rpe: 8 },
          { weight: 200, reps: 8, rpe: 9 },
        ]},
        { name: 'Leg Curl', sets: [
          { weight: 40, reps: 12, rpe: 7 },
          { weight: 45, reps: 10, rpe: 8 },
          { weight: 45, reps: 10, rpe: 9 },
        ]},
        { name: 'Calf Raise', sets: [
          { weight: 80, reps: 15, rpe: 7 },
          { weight: 90, reps: 12, rpe: 8 },
          { weight: 90, reps: 12, rpe: 9 },
        ]},
      ],
    },
    {
      split: 'upper', name: 'Upper Body',
      exercises: [
        { name: 'Barbell Bench Press', sets: [
          { weight: 65, reps: 8, rpe: 7 },
          { weight: 72.5, reps: 6, rpe: 8 },
          { weight: 72.5, reps: 6, rpe: 9 },
        ]},
        { name: 'Bent-Over Barbell Row', sets: [
          { weight: 55, reps: 8, rpe: 7 },
          { weight: 60, reps: 7, rpe: 8 },
          { weight: 62.5, reps: 6, rpe: 9 },
        ]},
        { name: 'Overhead Press', sets: [
          { weight: 35, reps: 8, rpe: 7 },
          { weight: 37.5, reps: 6, rpe: 8 },
          { weight: 40, reps: 5, rpe: 9 },
        ]},
        { name: 'Pull-Up', sets: [
          { weight: 0, reps: 8, rpe: 7 },
          { weight: 0, reps: 7, rpe: 8 },
          { weight: 0, reps: 5, rpe: 9 },
        ]},
      ],
    },
    {
      split: 'full_body', name: 'Full Body',
      exercises: [
        { name: 'Barbell Back Squat', sets: [
          { weight: 85, reps: 5, rpe: 7 },
          { weight: 92.5, reps: 5, rpe: 8 },
          { weight: 95, reps: 5, rpe: 9 },
        ]},
        { name: 'Barbell Bench Press', sets: [
          { weight: 67.5, reps: 6, rpe: 7 },
          { weight: 72.5, reps: 5, rpe: 8 },
          { weight: 75, reps: 4, rpe: 9 },
        ]},
        { name: 'Bent-Over Barbell Row', sets: [
          { weight: 60, reps: 8, rpe: 7 },
          { weight: 65, reps: 6, rpe: 8 },
        ]},
      ],
    },
  ]

  const workoutDays: number[] = []
  for (let d = 30; d >= 0; d--) {
    const date = new Date()
    date.setDate(date.getDate() - d)
    const dow = date.getDay()
    if (dow === 1 || dow === 3 || dow === 5 || (dow === 6 && Math.random() > 0.5)) {
      workoutDays.push(d)
    }
  }

  let sessionCount = 0
  for (const d of workoutDays) {
    const split = splits[sessionCount % splits.length]
    const session = await db.workoutSession.create({
      data: {
        userId: user.id,
        name: split.name,
        split: split.split,
        startedAt: daysAgo(d, 17, 30),
        endedAt: daysAgo(d, 18, 45),
        durationSec: 75 * 60,
        completed: true,
        perceivedExertion: 7 + Math.floor(Math.random() * 3),
        mood: 4 + Math.floor(Math.random() * 2),
        notes: '',
      },
    })

    let totalVolume = 0
    let totalSets = 0
    let totalReps = 0
    const progression = (30 - d) / 30

    for (const exDef of split.exercises) {
      const ex = await db.exercise.findFirst({ where: { name: exDef.name } })
      if (!ex) continue
      let setNum = 1
      for (const s of exDef.sets) {
        const w = Math.max(0, Math.round((s.weight * (0.9 + 0.1 * progression)) * 4) / 4)
        const reps = s.reps
        const vol = w * reps
        totalVolume += vol
        totalSets += 1
        totalReps += reps
        const e1rm = estimate1RM(w, reps)
        const currentSet = setNum++
        await db.workoutSet.create({
          data: {
            sessionId: session.id,
            exerciseId: ex.id,
            setNumber: currentSet,
            setType: currentSet === 1 ? 'warmup' : 'working',
            weightKg: w,
            reps,
            rpe: s.rpe ?? null,
            rir: s.rpe ? Math.max(0, 10 - Math.round(s.rpe)) : null,
            restSec: exDef.name.includes('Deadlift') ? 180 : 120,
            volumeKg: vol,
            estimated1RM: e1rm,
            completed: true,
          },
        })
      }
    }

    await db.workoutSession.update({
      where: { id: session.id },
      data: { totalVolumeKg: Math.round(totalVolume), totalSets, totalReps },
    })
    sessionCount++
  }
  console.log(`  ✓ Created ${sessionCount} workouts`)

  const mealTemplates = [
    { type: 'breakfast', items: [
      { name: 'Oatmeal with berries', cals: 380, p: 14, c: 62, f: 8, fib: 9, na: 120 },
      { name: 'Greek yogurt', cals: 130, p: 17, c: 8, f: 4, fib: 0, na: 60 },
      { name: 'Black coffee', cals: 5, p: 0, c: 1, f: 0, fib: 0, na: 5 },
    ]},
    { type: 'lunch', items: [
      { name: 'Grilled chicken breast (200g)', cals: 330, p: 62, c: 0, f: 7, fib: 0, na: 180 },
      { name: 'Brown rice (150g cooked)', cals: 165, p: 4, c: 35, f: 1, fib: 2, na: 10 },
      { name: 'Mixed vegetables', cals: 80, p: 3, c: 16, f: 0, fib: 5, na: 40 },
    ]},
    { type: 'dinner', items: [
      { name: 'Salmon fillet (180g)', cals: 360, p: 38, c: 0, f: 22, fib: 0, na: 90 },
      { name: 'Sweet potato (200g)', cals: 170, p: 3, c: 40, f: 0, fib: 6, na: 70 },
      { name: 'Steamed broccoli', cals: 55, p: 4, c: 11, f: 0, fib: 5, na: 60 },
    ]},
    { type: 'snack', items: [
      { name: 'Whey protein shake', cals: 140, p: 28, c: 3, f: 2, fib: 0, na: 90 },
      { name: 'Banana', cals: 105, p: 1, c: 27, f: 0, fib: 3, na: 1 },
    ]},
    { type: 'breakfast', items: [
      { name: 'Scrambled eggs (3 large)', cals: 240, p: 18, c: 2, f: 18, fib: 0, na: 240 },
      { name: 'Whole-grain toast', cals: 120, p: 5, c: 22, f: 2, fib: 3, na: 180 },
      { name: 'Avocado (1/2)', cals: 120, p: 1, c: 6, f: 11, fib: 5, na: 5 },
    ]},
    { type: 'lunch', items: [
      { name: 'Turkey sandwich', cals: 420, p: 32, c: 40, f: 14, fib: 4, na: 720 },
      { name: 'Apple', cals: 95, p: 0, c: 25, f: 0, fib: 4, na: 2 },
    ]},
    { type: 'dinner', items: [
      { name: 'Lean beef steak (200g)', cals: 400, p: 50, c: 0, f: 22, fib: 0, na: 110 },
      { name: 'Quinoa (150g cooked)', cals: 180, p: 7, c: 32, f: 3, fib: 3, na: 8 },
      { name: 'Garden salad', cals: 90, p: 3, c: 12, f: 4, fib: 4, na: 30 },
    ]},
  ]

  let mealCount = 0
  for (let d = 14; d >= 0; d--) {
    const mealsToday = 3 + (Math.random() > 0.6 ? 1 : 0)
    const picked = new Set<number>()
    for (let m = 0; m < mealsToday; m++) {
      let idx = Math.floor(Math.random() * mealTemplates.length)
      let attempts = 0
      while (picked.has(idx) && attempts < 5) { idx = Math.floor(Math.random() * mealTemplates.length); attempts++ }
      picked.add(idx)
      const tmpl = mealTemplates[idx]
      const hour = tmpl.type === 'breakfast' ? 8 : tmpl.type === 'lunch' ? 13 : tmpl.type === 'dinner' ? 19 : 16
      const meal = await db.meal.create({
        data: {
          userId: user.id,
          mealType: tmpl.type,
          name: tmpl.items.map(i => i.name.split(' (')[0]).join(', '),
          consumedAt: daysAgo(d, hour, Math.floor(Math.random() * 30)),
          source: 'manual',
        },
      })
      let totC = 0, totP = 0, totCb = 0, totF = 0, totFib = 0, totNa = 0
      for (const item of tmpl.items) {
        await db.mealItem.create({
          data: {
            mealId: meal.id,
            name: item.name,
            quantityG: 100,
            calories: item.cals,
            proteinG: item.p,
            carbsG: item.c,
            fatG: item.f,
            fiberG: item.fib,
            sodiumMg: item.na,
          },
        })
        totC += item.cals; totP += item.p; totCb += item.c; totF += item.f; totFib += item.fib; totNa += item.na
      }
      await db.meal.update({
        where: { id: meal.id },
        data: { totalCalories: totC, totalProteinG: totP, totalCarbsG: totCb, totalFatG: totF, totalFiberG: totFib, totalSodiumMg: totNa },
      })
      mealCount++
    }
  }
  console.log(`  ✓ Created ${mealCount} meals`)

  let weight = 82.5
  let bodyFat = 18.5
  for (let d = 30; d >= 0; d -= 3) {
    weight -= 0.15 + Math.random() * 0.1
    bodyFat -= 0.08 + Math.random() * 0.05
    await db.bodyMeasurement.create({
      data: {
        userId: user.id,
        measuredAt: daysAgo(d, 7, 30),
        weightKg: Math.round(weight * 10) / 10,
        bodyFatPct: Math.round(bodyFat * 10) / 10,
        muscleMassKg: Math.round((weight * (1 - bodyFat / 100)) * 10) / 10,
        waistCm: Math.round((84 - (30 - d) * 0.1) * 10) / 10,
        chestCm: Math.round((103 + (30 - d) * 0.05) * 10) / 10,
        armCm: Math.round((38 + (30 - d) * 0.04) * 10) / 10,
        thighCm: Math.round((58 + (30 - d) * 0.05) * 10) / 10,
        neckCm: 39,
        shouldersCm: Math.round((118 + (30 - d) * 0.06) * 10) / 10,
        hipCm: 98,
      },
    })
  }
  console.log(`  ✓ Created body measurements`)

  for (const d of [28, 21, 14, 7]) {
    for (const pose of ['front', 'side', 'back']) {
      await db.physiquePhoto.create({
        data: {
          userId: user.id,
          pose,
          imageUrl: `/physique/placeholder-${pose}.svg`,
          takenAt: daysAgo(d, 8, 0),
          estimatedBodyFatPct: Math.round((18.5 - (30 - d) * 0.08) * 10) / 10,
          estimatedWaistCm: Math.round((84 - (30 - d) * 0.1) * 10) / 10,
          shoulderToWaistRatio: Math.round((1.4 + (30 - d) * 0.003) * 100) / 100,
          muscleFullnessScore: Math.round(65 + (30 - d) * 0.4),
          fatDistributionScore: Math.round(55 + (30 - d) * 0.5),
          symmetryScore: Math.round(82 + Math.random() * 6),
          aiConfidence: 0.78,
          aiAnalysis: 'Visible definition in shoulders and arms. Abdominal region showing gradual fat reduction. Continue current training and nutrition plan.',
        },
      })
    }
  }
  console.log(`  ✓ Created physique photos`)

  const thread = await db.coachThread.create({
    data: {
      userId: user.id,
      title: 'Welcome to FORGE AI',
    },
  })
  await db.coachMessage.create({
    data: {
      threadId: thread.id,
      role: 'assistant',
      content: `Hey Alex 👋 I'm your AI Coach. I've analysed your last 30 days of training and nutrition — here's the snapshot:

• **Workout streak**: 12 days
• **Volume trend**: +8.2% over baseline
• **Squat e1RM**: 122.5 kg (up from 118 kg)
• **Protein avg**: 178g / day (98% of target)
• **Sleep**: avg 7.2h (slightly under your 8h target)

**Today's recommendation**: Push session — aim for 4×5 @ 77.5 kg on bench. Your last session showed RPE 9 at 75 kg, so we have headroom for a small jump. Drink 500ml water pre-workout and consider 200mg caffeine.

What would you like to focus on today?`,
      insights: JSON.stringify({
        recommendations: [
          { type: 'workout', priority: 'high', text: 'Push session — 4×5 @ 77.5 kg bench' },
          { type: 'nutrition', priority: 'medium', text: 'Protein on track, maintain 180g target' },
          { type: 'recovery', priority: 'medium', text: 'Sleep slightly low, aim for 8h tonight' },
        ],
      }),
    },
  })
  console.log(`  ✓ Created coach thread`)

  console.log('✅ Seed complete')
}

main()
  .catch((e) => {
    console.error('Seed failed:', e)
    process.exit(1)
  })
  .finally(async () => {
    await db.$disconnect()
  })
