'use client'

import { useQuery } from '@tanstack/react-query'
import { motion } from 'framer-motion'
import {
  Flame, Droplets, Dumbbell, Apple, TrendingUp, Trophy,
  Sparkles, ArrowRight, Zap, Target, Award, Activity, Camera,
} from 'lucide-react'
import { GlassCard, SectionHeader, StatChip } from '@/components/forge/card'
import { Counter, RingProgress, BarProgress } from '@/components/forge/motion'
import { useAppStore } from '@/lib/store'

async function fetchJSON<T>(url: string): Promise<T> {
  const r = await fetch(url)
  if (!r.ok) throw new Error(`fetch ${url} failed`)
  return r.json() as Promise<T>
}

interface User {
  id: string
  name: string
  level: number
  xp: number
  totalXp: number
  workoutStreak: number
  nutritionStreak: number
  longestStreak: number
  dailyCalorieTarget: number
  dailyProteinTarget: number
  dailyCarbTarget: number
  dailyFatTarget: number
  dailyWaterTargetMl: number
  goal: string
}
interface ProgressData {
  today: { calories: number; protein: number; carbs: number; fat: number; fiber: number; workouts: number }
  summary: { avgCalories: number; avgProtein: number; totalVolume: number; workoutCount: number; weightChange: number; latestWeight: number; plateaus: string[] }
  dailyNutrition: Array<{ date: string; calories: number; protein: number }>
  workoutVolume: Array<{ date: string; volume: number; sets: number }>
  oneRMProgress: Record<string, Array<{ date: string; e1rm: number }>>
  consistency: { workoutPct: number; nutritionPct: number; workoutDays: number; nutritionDays: number; range: number }
}
interface CoachThread { id: string; title: string; messages: Array<{ role: string; content: string; insights?: string | null }> }

export function DashboardView() {
  const { setView, waterMl, waterTargetMl } = useAppStore()

  const { data: user } = useQuery<User>({ queryKey: ['user'], queryFn: () => fetchJSON('/api/user') })
  const { data: progress } = useQuery<ProgressData>({
    queryKey: ['progress', 30],
    queryFn: () => fetchJSON('/api/progress?range=30'),
  })
  const { data: coach } = useQuery<{ thread: CoachThread }>({
    queryKey: ['coach-thread'],
    queryFn: () => fetchJSON('/api/coach?threadId=first'),
  })

  if (!user || !progress) {
    return <DashboardSkeleton />
  }

  const todayCal = progress.today.calories
  const todayProt = progress.today.protein
  const calPct = todayCal / (user.dailyCalorieTarget || 1)
  const protPct = todayProt / (user.dailyProteinTarget || 1)
  const carbPct = progress.today.carbs / (user.dailyCarbTarget || 1)
  const fatPct = progress.today.fat / (user.dailyFatTarget || 1)
  const waterPct = waterMl / (waterTargetMl || 1)
  const xpInLevel = user.totalXp % 600
  const xpPct = xpInLevel / 600

  const hour = new Date().getHours()
  const greeting = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening'

  return (
    <div className="space-y-6">
      {/* Greeting */}
      <motion.div
        initial={{ opacity: 0, y: -8 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.4 }}
      >
        <div className="flex items-center justify-between flex-wrap gap-4">
          <div>
            <div className="text-sm text-muted-foreground">{greeting},</div>
            <h1 className="text-3xl sm:text-4xl font-bold tracking-tight">{user.name.split(' ')[0]} <span className="text-primary">·</span></h1>
            <div className="flex items-center gap-2 mt-1.5 text-sm text-muted-foreground">
              <Flame className="w-4 h-4 text-primary" fill="currentColor" />
              <span><b className="text-foreground">{user.workoutStreak}</b> day workout streak</span>
              <span className="text-border">·</span>
              <Trophy className="w-4 h-4 text-primary" />
              <span>Level <b className="text-foreground">{user.level}</b></span>
            </div>
          </div>
          <GlassCard variant="glass-strong" className="!p-4 min-w-[200px]">
            <div className="flex items-center gap-3">
              <RingProgress value={xpPct} size={56} strokeWidth={6} showGlow={false}>
                <span className="text-xs font-bold">{user.level}</span>
              </RingProgress>
              <div>
                <div className="text-xs text-muted-foreground uppercase tracking-wider">XP Progress</div>
                <div className="text-lg font-bold tabular-nums">{xpInLevel} / 600</div>
                <div className="text-xs text-muted-foreground">{600 - xpInLevel} XP to level {user.level + 1}</div>
              </div>
            </div>
          </GlassCard>
        </div>
      </motion.div>

      {/* Hero rings row */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {/* Calories ring */}
        <GlassCard hover onClick={() => setView('nutrition')} delay={0.05}>
          <div className="flex flex-col items-center text-center">
            <RingProgress value={calPct} size={132} strokeWidth={11}>
              <div className="flex flex-col items-center">
                <Counter value={todayCal} className="text-2xl font-bold tabular-nums" />
                <span className="text-[10px] text-muted-foreground">/ {user.dailyCalorieTarget} kcal</span>
              </div>
            </RingProgress>
            <div className="mt-3 flex items-center gap-1.5">
              <Apple className="w-3.5 h-3.5 text-primary" />
              <span className="text-sm font-medium">Calories</span>
            </div>
            <div className="text-xs text-muted-foreground mt-0.5">
              {calPct > 1 ? `${Math.round((calPct - 1) * 100)}% over` : `${Math.round((1 - calPct) * 100)}% left`}
            </div>
          </div>
        </GlassCard>

        {/* Protein ring */}
        <GlassCard hover onClick={() => setView('nutrition')} delay={0.1}>
          <div className="flex flex-col items-center text-center">
            <RingProgress value={protPct} size={132} strokeWidth={11} color="var(--chart-3)">
              <div className="flex flex-col items-center">
                <Counter value={todayProt} className="text-2xl font-bold tabular-nums" />
                <span className="text-[10px] text-muted-foreground">/ {user.dailyProteinTarget}g</span>
              </div>
            </RingProgress>
            <div className="mt-3 flex items-center gap-1.5">
              <Zap className="w-3.5 h-3.5 text-chart-3" />
              <span className="text-sm font-medium">Protein</span>
            </div>
            <div className="text-xs text-muted-foreground mt-0.5">
              {protPct >= 1 ? 'Target hit' : `${Math.round(todayProt - user.dailyProteinTarget)}g to go`}
            </div>
          </div>
        </GlassCard>

        {/* Water ring */}
        <GlassCard hover delay={0.15}>
          <div className="flex flex-col items-center text-center">
            <RingProgress value={waterPct} size={132} strokeWidth={11} color="var(--chart-2)">
              <div className="flex flex-col items-center">
                <Counter value={waterMl} format={(n) => `${(n / 1000).toFixed(1)}L`} className="text-2xl font-bold tabular-nums" />
                <span className="text-[10px] text-muted-foreground">/ {(waterTargetMl / 1000).toFixed(1)}L</span>
              </div>
            </RingProgress>
            <div className="mt-3 flex items-center gap-1.5">
              <Droplets className="w-3.5 h-3.5 text-chart-2" />
              <span className="text-sm font-medium">Hydration</span>
            </div>
            <div className="text-xs text-muted-foreground mt-0.5">{Math.round(waterPct * 100)}% of goal</div>
          </div>
        </GlassCard>

        {/* Weight / volume today */}
        <GlassCard hover onClick={() => setView('progress')} delay={0.2}>
          <div className="flex flex-col items-center text-center">
            <RingProgress value={Math.min(1, progress.summary.totalVolume / 10000)} size={132} strokeWidth={11} color="var(--chart-5)" showGlow={false}>
              <div className="flex flex-col items-center">
                <Counter value={Math.round(progress.summary.totalVolume)} className="text-2xl font-bold tabular-nums" />
                <span className="text-[10px] text-muted-foreground">kg vol · 30d</span>
              </div>
            </RingProgress>
            <div className="mt-3 flex items-center gap-1.5">
              <Activity className="w-3.5 h-3.5 text-chart-5" />
              <span className="text-sm font-medium">Training</span>
            </div>
            <div className="text-xs text-muted-foreground mt-0.5">{progress.summary.workoutCount} sessions</div>
          </div>
        </GlassCard>
      </div>

      {/* Macro split + quick actions */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <GlassCard className="lg:col-span-2" delay={0.25}>
          <SectionHeader title="Today's Macros" subtitle="Carbs · Protein · Fat distribution" />
          <div className="grid grid-cols-3 gap-3 mb-4">
            <MacroStat label="Carbs" value={progress.today.carbs} target={user.dailyCarbTarget} unit="g" color="var(--chart-3)" pct={carbPct} />
            <MacroStat label="Protein" value={progress.today.protein} target={user.dailyProteinTarget} unit="g" color="var(--primary)" pct={protPct} />
            <MacroStat label="Fat" value={progress.today.fat} target={user.dailyFatTarget} unit="g" color="var(--chart-4)" pct={fatPct} />
          </div>
          <div className="flex gap-2 h-2 rounded-full overflow-hidden bg-muted">
            <motion.div
              className="h-full bg-chart-3"
              initial={{ width: 0 }}
              animate={{ width: `${(progress.today.carbs * 4 / Math.max(1, todayCal)) * 100}%` }}
              transition={{ duration: 0.8 }}
            />
            <motion.div
              className="h-full bg-primary"
              initial={{ width: 0 }}
              animate={{ width: `${(progress.today.protein * 4 / Math.max(1, todayCal)) * 100}%` }}
              transition={{ duration: 0.8, delay: 0.1 }}
            />
            <motion.div
              className="h-full bg-chart-4"
              initial={{ width: 0 }}
              animate={{ width: `${(progress.today.fat * 9 / Math.max(1, todayCal)) * 100}%` }}
              transition={{ duration: 0.8, delay: 0.2 }}
            />
          </div>
          <div className="flex justify-between mt-2 text-xs text-muted-foreground">
            <span>Carbs {Math.round(progress.today.carbs * 4)} kcal</span>
            <span>Protein {Math.round(progress.today.protein * 4)} kcal</span>
            <span>Fat {Math.round(progress.today.fat * 9)} kcal</span>
          </div>
        </GlassCard>

        <GlassCard delay={0.3}>
          <SectionHeader title="Quick Actions" />
          <div className="grid grid-cols-2 gap-3">
            <QuickAction icon={Dumbbell} label="Start Workout" accent="primary" onClick={() => setView('workout')} />
            <QuickAction icon={Apple} label="Log Meal" accent="chart-3" onClick={() => setView('nutrition')} />
            <QuickAction icon={Sparkles} label="Ask Coach" accent="chart-5" onClick={() => setView('coach')} />
            <QuickAction icon={Camera} label="Physique" accent="chart-2" onClick={() => setView('physique')} />
          </div>
        </GlassCard>
      </div>

      {/* Coach insight + weekly consistency */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <GlassCard className="lg:col-span-2" delay={0.35}>
          <SectionHeader
            title="AI Coach Insight"
            subtitle="Personalized based on your last 30 days"
            action={<button onClick={() => setView('coach')} className="text-xs text-primary flex items-center gap-1 hover:underline">Open <ArrowRight className="w-3 h-3" /></button>}
          />
          <div className="rounded-2xl bg-accent/40 border border-accent p-4">
            <div className="flex items-start gap-3">
              <div className="w-9 h-9 rounded-xl bg-primary/20 flex items-center justify-center shrink-0">
                <Sparkles className="w-5 h-5 text-primary" />
              </div>
              <div className="text-sm leading-relaxed text-foreground/90">
                {coach?.thread?.messages?.[0]?.content
                  ?.split('\n')
                  .slice(0, 6)
                  .map((line, i) => <p key={i} className="mb-1">{line}</p>) ?? 'Loading insight…'}
              </div>
            </div>
          </div>
        </GlassCard>

        <GlassCard delay={0.4}>
          <SectionHeader title="Consistency" subtitle={`Last ${progress.consistency.range} days`} />
          <div className="space-y-3">
            <ConsistencyRow label="Workouts" pct={progress.consistency.workoutPct} days={progress.consistency.workoutDays} total={progress.consistency.range} icon={Dumbbell} color="var(--primary)" />
            <ConsistencyRow label="Nutrition" pct={progress.consistency.nutritionPct} days={progress.consistency.nutritionDays} total={progress.consistency.range} icon={Apple} color="var(--chart-3)" />
            <ConsistencyRow label="Hydration" pct={Math.round(waterPct * 100)} days={Math.round(waterPct * progress.consistency.range)} total={progress.consistency.range} icon={Droplets} color="var(--chart-2)" />
          </div>
          <div className="mt-4 pt-3 border-t border-border/50 flex items-center justify-between">
            <div className="flex items-center gap-2 text-sm">
              <Trophy className="w-4 h-4 text-primary" />
              <span className="text-muted-foreground">Longest streak</span>
            </div>
            <span className="font-bold tabular-nums">{user.longestStreak} days</span>
          </div>
        </GlassCard>
      </div>

      {/* Volume trend mini chart */}
      <GlassCard delay={0.45}>
        <SectionHeader
          title="Training Volume"
          subtitle="Daily volume (kg) over last 30 days"
          action={<button onClick={() => setView('progress')} className="text-xs text-primary flex items-center gap-1 hover:underline">All stats <ArrowRight className="w-3 h-3" /></button>}
        />
        <div className="flex items-end gap-1 h-32">
          {progress.workoutVolume.slice(-30).map((d, i) => {
            const max = Math.max(...progress.workoutVolume.map(v => v.volume), 1)
            const h = (d.volume / max) * 100
            return (
              <motion.div
                key={i}
                className="flex-1 rounded-t-md bg-primary/80 hover:bg-primary transition-colors"
                initial={{ height: 0 }}
                animate={{ height: `${h}%` }}
                transition={{ delay: i * 0.015, type: 'spring', stiffness: 100, damping: 12 }}
                title={`${d.date}: ${Math.round(d.volume)}kg`}
              />
            )
          })}
        </div>
        <div className="flex justify-between mt-2 text-xs text-muted-foreground">
          <span>30 days ago</span>
          <span>Today</span>
        </div>
      </GlassCard>
    </div>
  )
}

function MacroStat({ label, value, target, unit, color, pct }: { label: string; value: number; target: number; unit: string; color: string; pct: number }) {
  return (
    <div className="rounded-2xl bg-card border p-3">
      <div className="flex items-center justify-between mb-2">
        <span className="text-xs font-medium text-muted-foreground">{label}</span>
        <div className="w-2 h-2 rounded-full" style={{ background: color }} />
      </div>
      <div className="text-lg font-bold tabular-nums">
        <Counter value={Math.round(value)} />
        <span className="text-xs text-muted-foreground font-normal">/{target}{unit}</span>
      </div>
      <BarProgress value={pct} color={color} height={4} className="mt-2" />
    </div>
  )
}

function QuickAction({ icon: Icon, label, accent, onClick }: { icon: React.ComponentType<{ className?: string; style?: React.CSSProperties }>; label: string; accent: string; onClick: () => void }) {
  return (
    <motion.button
      whileTap={{ scale: 0.95 }}
      whileHover={{ y: -2 }}
      onClick={onClick}
      className="rounded-2xl bg-card border p-3 flex flex-col items-center gap-2 transition-colors hover:border-primary/40"
    >
      <div className="w-10 h-10 rounded-xl flex items-center justify-center" style={{ background: `color-mix(in oklch, var(--${accent}) 18%, transparent)` }}>
        <Icon className="w-5 h-5" style={{ color: `var(--${accent})` }} />
      </div>
      <span className="text-xs font-medium text-center">{label}</span>
    </motion.button>
  )
}

function ConsistencyRow({ label, pct, days, total, icon: Icon, color }: { label: string; pct: number; days: number; total: number; icon: React.ComponentType<{ className?: string; style?: React.CSSProperties }>; color: string }) {
  return (
    <div>
      <div className="flex items-center justify-between text-sm mb-1.5">
        <div className="flex items-center gap-2">
          <Icon className="w-3.5 h-3.5" style={{ color }} />
          <span>{label}</span>
        </div>
        <span className="text-muted-foreground text-xs">
          <b className="text-foreground">{days}</b> / {total} days · <b className="text-foreground">{pct}%</b>
        </span>
      </div>
      <BarProgress value={pct / 100} color={color} height={6} />
    </div>
  )
}

function DashboardSkeleton() {
  return (
    <div className="space-y-6 animate-pulse">
      <div className="h-20 bg-card rounded-3xl" />
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {[0, 1, 2, 3].map(i => <div key={i} className="h-48 bg-card rounded-3xl" />)}
      </div>
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <div className="lg:col-span-2 h-64 bg-card rounded-3xl" />
        <div className="h-64 bg-card rounded-3xl" />
      </div>
    </div>
  )
}
