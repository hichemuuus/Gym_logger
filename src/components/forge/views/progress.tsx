'use client'

import { useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import { motion } from 'framer-motion'
import {
  ResponsiveContainer, LineChart, Line, XAxis, YAxis, Tooltip, CartesianGrid,
  AreaChart, Area, BarChart, Bar, RadialBarChart, RadialBar, PolarAngleAxis,
  Radar, RadarChart, PolarGrid, PolarRadiusAxis, Legend,
} from 'recharts'
import {
  TrendingUp, Activity, Dumbbell, Flame, Scale, Trophy, Target,
  Calendar, Zap, AlertCircle,
} from 'lucide-react'
import { GlassCard, SectionHeader } from '@/components/forge/card'
import { Counter } from '@/components/forge/motion'

async function fetchJSON<T>(url: string): Promise<T> {
  const r = await fetch(url)
  if (!r.ok) throw new Error(`fetch ${url} failed`)
  return r.json() as Promise<T>
}

interface ProgressData {
  range: number
  dailyNutrition: Array<{ date: string; calories: number; protein: number; carbs: number; fat: number; fiber: number }>
  weightTrend: Array<{ date: string; weight: number | null; bodyFat: number | null; muscleMass: number | null; waist: number | null; shoulders: number | null }>
  workoutVolume: Array<{ date: string; volume: number; sets: number }>
  oneRMProgress: Record<string, Array<{ date: string; e1rm: number }>>
  muscleDistribution: Array<{ muscle: string; volume: number }>
  consistency: { workoutPct: number; nutritionPct: number; workoutDays: number; nutritionDays: number; range: number }
  summary: { avgCalories: number; avgProtein: number; totalVolume: number; workoutCount: number; weightChange: number; latestWeight: number | null; plateaus: string[] }
  today: { calories: number; protein: number; carbs: number; fat: number; fiber: number; workouts: number }
}

const RANGES = [
  { label: '7D', value: 7 },
  { label: '30D', value: 30 },
  { label: '90D', value: 90 },
]

export function ProgressView() {
  const [range, setRange] = useState(30)
  const { data } = useQuery<ProgressData>({
    queryKey: ['progress', range],
    queryFn: () => fetchJSON(`/api/progress?range=${range}`),
  })

  if (!data) return <ProgressSkeleton />

  return (
    <div className="space-y-6">
      <div className="flex items-end justify-between gap-4 flex-wrap">
        <div>
          <h1 className="text-3xl sm:text-4xl font-bold tracking-tight">Progress</h1>
          <p className="text-sm text-muted-foreground mt-1">Analytics · trends · plateaus</p>
        </div>
        <div className="flex gap-1 p-1 rounded-full bg-card border">
          {RANGES.map(r => (
            <button
              key={r.value}
              onClick={() => setRange(r.value)}
              className={`px-3 py-1.5 rounded-full text-xs font-medium transition-colors ${range === r.value ? 'bg-primary text-primary-foreground' : 'text-muted-foreground hover:text-foreground'}`}
            >
              {r.label}
            </button>
          ))}
        </div>
      </div>

      {/* Summary tiles */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        <SummaryTile icon={Scale} label="Weight Change" value={data.summary.weightChange > 0 ? `+${data.summary.weightChange}` : `${data.summary.weightChange}`} unit="kg" delay={0.05} />
        <SummaryTile icon={Flame} label="Avg Calories" value={data.summary.avgCalories} unit="kcal/d" delay={0.1} />
        <SummaryTile icon={Zap} label="Avg Protein" value={data.summary.avgProtein} unit="g/d" delay={0.15} />
        <SummaryTile icon={Activity} label="Total Volume" value={Math.round(data.summary.totalVolume)} unit="kg" delay={0.2} />
      </div>

      {/* Weight & body fat */}
      <GlassCard delay={0.25}>
        <SectionHeader
          title="Body Composition"
          subtitle="Weight, body fat %, waist over time"
          action={
            <div className="flex items-center gap-2">
              <LegendDot color="var(--primary)" label="Weight" />
              <LegendDot color="var(--chart-3)" label="Body fat %" />
              <LegendDot color="var(--chart-2)" label="Waist" />
            </div>
          }
        />
        <ResponsiveContainer width="100%" height={280}>
          <LineChart data={data.weightTrend}>
            <CartesianGrid strokeDasharray="3 3" stroke="color-mix(in oklch, var(--foreground) 8%, transparent)" vertical={false} />
            <XAxis dataKey="date" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} tickFormatter={d => new Date(d).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })} />
            <YAxis yAxisId="left" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} domain={['dataMin - 1', 'dataMax + 1']} />
            <YAxis yAxisId="right" orientation="right" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} />
            <Tooltip
              contentStyle={{
                background: 'var(--card)',
                border: '1px solid var(--border)',
                borderRadius: '12px',
                fontSize: '12px',
              }}
            />
            <Line yAxisId="left" type="monotone" dataKey="weight" stroke="var(--primary)" strokeWidth={2.5} dot={false} />
            <Line yAxisId="right" type="monotone" dataKey="bodyFat" stroke="var(--chart-3)" strokeWidth={2.5} dot={false} />
            <Line yAxisId="left" type="monotone" dataKey="waist" stroke="var(--chart-2)" strokeWidth={2} dot={false} strokeDasharray="4 4" />
          </LineChart>
        </ResponsiveContainer>
      </GlassCard>

      {/* Calories + Protein trends */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <GlassCard delay={0.3}>
          <SectionHeader title="Calories" subtitle="Daily intake vs target" />
          <ResponsiveContainer width="100%" height={220}>
            <AreaChart data={data.dailyNutrition}>
              <defs>
                <linearGradient id="calFill" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="var(--primary)" stopOpacity={0.4} />
                  <stop offset="100%" stopColor="var(--primary)" stopOpacity={0} />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="color-mix(in oklch, var(--foreground) 8%, transparent)" vertical={false} />
              <XAxis dataKey="date" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} tickFormatter={d => new Date(d).toLocaleDateString('en-US', { month: 'numeric', day: 'numeric' })} />
              <YAxis tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} />
              <Tooltip contentStyle={{ background: 'var(--card)', border: '1px solid var(--border)', borderRadius: '12px', fontSize: '12px' }} />
              <Area type="monotone" dataKey="calories" stroke="var(--primary)" strokeWidth={2} fill="url(#calFill)" />
            </AreaChart>
          </ResponsiveContainer>
        </GlassCard>

        <GlassCard delay={0.35}>
          <SectionHeader title="Protein" subtitle="Daily intake vs target" />
          <ResponsiveContainer width="100%" height={220}>
            <AreaChart data={data.dailyNutrition}>
              <defs>
                <linearGradient id="protFill" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="var(--chart-3)" stopOpacity={0.4} />
                  <stop offset="100%" stopColor="var(--chart-3)" stopOpacity={0} />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="color-mix(in oklch, var(--foreground) 8%, transparent)" vertical={false} />
              <XAxis dataKey="date" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} tickFormatter={d => new Date(d).toLocaleDateString('en-US', { month: 'numeric', day: 'numeric' })} />
              <YAxis tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} />
              <Tooltip contentStyle={{ background: 'var(--card)', border: '1px solid var(--border)', borderRadius: '12px', fontSize: '12px' }} />
              <Area type="monotone" dataKey="protein" stroke="var(--chart-3)" strokeWidth={2} fill="url(#protFill)" />
            </AreaChart>
          </ResponsiveContainer>
        </GlassCard>
      </div>

      {/* 1RM progression */}
      <GlassCard delay={0.4}>
        <SectionHeader title="Strength Progression" subtitle="Estimated 1RM for top lifts" />
        {Object.keys(data.oneRMProgress).length === 0 ? (
          <div className="py-8 text-center text-sm text-muted-foreground">No strength data yet</div>
        ) : (
          <ResponsiveContainer width="100%" height={280}>
            <LineChart data={merge1RMData(data.oneRMProgress)}>
              <CartesianGrid strokeDasharray="3 3" stroke="color-mix(in oklch, var(--foreground) 8%, transparent)" vertical={false} />
              <XAxis dataKey="date" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} tickFormatter={d => new Date(d).toLocaleDateString('en-US', { month: 'numeric', day: 'numeric' })} />
              <YAxis tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} unit="kg" />
              <Tooltip contentStyle={{ background: 'var(--card)', border: '1px solid var(--border)', borderRadius: '12px', fontSize: '12px' }} />
              <Legend wrapperStyle={{ fontSize: '11px' }} />
              {Object.keys(data.oneRMProgress).map((name, i) => {
                const colors = ['var(--primary)', 'var(--chart-2)', 'var(--chart-3)', 'var(--chart-4)', 'var(--chart-5)', 'var(--muted-foreground)']
                return <Line key={name} type="monotone" dataKey={name} stroke={colors[i % colors.length]} strokeWidth={2} dot={{ r: 3 }} />
              })}
            </LineChart>
          </ResponsiveContainer>
        )}
      </GlassCard>

      {/* Volume + Muscle distribution */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <GlassCard delay={0.45}>
          <SectionHeader title="Workout Volume" subtitle="Daily training volume (kg)" />
          <ResponsiveContainer width="100%" height={220}>
            <BarChart data={data.workoutVolume}>
              <CartesianGrid strokeDasharray="3 3" stroke="color-mix(in oklch, var(--foreground) 8%, transparent)" vertical={false} />
              <XAxis dataKey="date" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} tickFormatter={d => new Date(d).toLocaleDateString('en-US', { month: 'numeric', day: 'numeric' })} />
              <YAxis tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} />
              <Tooltip contentStyle={{ background: 'var(--card)', border: '1px solid var(--border)', borderRadius: '12px', fontSize: '12px' }} />
              <Bar dataKey="volume" fill="var(--primary)" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </GlassCard>

        <GlassCard delay={0.5}>
          <SectionHeader title="Muscle Group Volume" subtitle="Where you're training most" />
          <ResponsiveContainer width="100%" height={220}>
            <RadarChart data={data.muscleDistribution}>
              <PolarGrid stroke="color-mix(in oklch, var(--foreground) 12%, transparent)" />
              <PolarAngleAxis dataKey="muscle" tick={{ fontSize: 10, fill: 'var(--muted-foreground)' }} />
              <PolarRadiusAxis tick={{ fontSize: 9, fill: 'var(--muted-foreground)' }} />
              <Radar dataKey="volume" stroke="var(--primary)" fill="var(--primary)" fillOpacity={0.4} strokeWidth={2} />
              <Tooltip contentStyle={{ background: 'var(--card)', border: '1px solid var(--border)', borderRadius: '12px', fontSize: '12px' }} />
            </RadarChart>
          </ResponsiveContainer>
        </GlassCard>
      </div>

      {/* Consistency + Plateaus */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <GlassCard delay={0.55}>
          <SectionHeader title="Consistency" subtitle={`${data.consistency.range}-day window`} />
          <div className="space-y-4">
            <ConsistencyRow icon={Dumbbell} label="Workouts" days={data.consistency.workoutDays} total={data.consistency.range} pct={data.consistency.workoutPct} color="var(--primary)" />
            <ConsistencyRow icon={Flame} label="Nutrition" days={data.consistency.nutritionDays} total={data.consistency.range} pct={data.consistency.nutritionPct} color="var(--chart-3)" />
          </div>
          <div className="grid grid-cols-3 gap-3 mt-4 pt-3 border-t border-border/50">
            <Metric label="Workouts" value={data.summary.workoutCount} />
            <Metric label="Avg Vol/Session" value={data.summary.workoutCount ? Math.round(data.summary.totalVolume / data.summary.workoutCount) : 0} unit="kg" />
            <Metric label="Days Trained" value={data.consistency.workoutDays} />
          </div>
        </GlassCard>

        <GlassCard delay={0.6}>
          <SectionHeader title="Plateau Detection" subtitle="Lifts showing <0.5% progression" />
          {data.summary.plateaus.length === 0 ? (
            <div className="py-8 text-center">
              <Trophy className="w-10 h-10 mx-auto text-primary mb-3" />
              <div className="font-semibold">No plateaus detected</div>
              <div className="text-sm text-muted-foreground mt-1">Your lifts are progressing well</div>
            </div>
          ) : (
            <div className="space-y-2">
              {data.summary.plateaus.map(p => (
                <div key={p} className="rounded-2xl bg-amber-500/10 border border-amber-500/30 p-3 flex items-start gap-2">
                  <AlertCircle className="w-4 h-4 text-amber-500 mt-0.5 shrink-0" />
                  <div>
                    <div className="font-medium text-sm text-amber-500">{p}</div>
                    <div className="text-xs text-amber-500/80 mt-0.5">Consider a deload week or exercise variation</div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </GlassCard>
      </div>
    </div>
  )
}

function merge1RMData(oneRM: Record<string, Array<{ date: string; e1rm: number }>>) {
  const dates = new Set<string>()
  Object.values(oneRM).forEach(arr => arr.forEach(p => dates.add(p.date)))
  return Array.from(dates).sort().map(date => {
    const row: any = { date }
    for (const [name, series] of Object.entries(oneRM)) {
      const pt = series.find(p => p.date === date)
      if (pt) row[name] = pt.e1rm
    }
    return row
  })
}

function SummaryTile({ icon: Icon, label, value, unit, delay }: {
  icon: React.ComponentType<{ className?: string }>
  label: string
  value: string | number
  unit?: string
  delay: number
}) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay }}
      className="rounded-2xl bg-card border p-3"
    >
      <Icon className="w-4 h-4 text-primary mb-2" />
      <div className="text-xs text-muted-foreground uppercase tracking-wider font-semibold">{label}</div>
      <div className="text-xl font-bold tabular-nums">
        {typeof value === 'number' ? <Counter value={value} /> : value}
        {unit && <span className="text-xs text-muted-foreground ml-1 font-normal">{unit}</span>}
      </div>
    </motion.div>
  )
}

function LegendDot({ color, label }: { color: string; label: string }) {
  return (
    <div className="flex items-center gap-1 text-xs">
      <div className="w-2 h-2 rounded-full" style={{ background: color }} />
      <span className="text-muted-foreground">{label}</span>
    </div>
  )
}

function ConsistencyRow({ icon: Icon, label, days, total, pct, color }: {
  icon: React.ComponentType<{ className?: string; style?: React.CSSProperties }>
  label: string
  days: number
  total: number
  pct: number
  color: string
}) {
  return (
    <div>
      <div className="flex items-center justify-between text-sm mb-1.5">
        <div className="flex items-center gap-2">
          <Icon className="w-3.5 h-3.5" style={{ color }} />
          <span>{label}</span>
        </div>
        <span className="text-xs text-muted-foreground">
          <b className="text-foreground">{days}</b>/{total} · <b className="text-foreground">{pct}%</b>
        </span>
      </div>
      <div className="h-2 rounded-full bg-muted overflow-hidden">
        <motion.div
          className="h-full rounded-full"
          style={{ background: color }}
          initial={{ width: 0 }}
          animate={{ width: `${pct}%` }}
          transition={{ type: 'spring', stiffness: 60, damping: 18 }}
        />
      </div>
    </div>
  )
}

function Metric({ label, value, unit }: { label: string; value: number; unit?: string }) {
  return (
    <div>
      <div className="text-[10px] uppercase tracking-wider text-muted-foreground font-semibold">{label}</div>
      <div className="text-lg font-bold tabular-nums">
        <Counter value={value} />
        {unit && <span className="text-xs text-muted-foreground ml-1">{unit}</span>}
      </div>
    </div>
  )
}

function ProgressSkeleton() {
  return (
    <div className="space-y-6 animate-pulse">
      <div className="h-12 bg-card rounded-3xl" />
      <div className="grid grid-cols-4 gap-3">
        {[0, 1, 2, 3].map(i => <div key={i} className="h-20 bg-card rounded-2xl" />)}
      </div>
      <div className="h-80 bg-card rounded-3xl" />
      <div className="grid grid-cols-2 gap-4">
        <div className="h-64 bg-card rounded-3xl" />
        <div className="h-64 bg-card rounded-3xl" />
      </div>
    </div>
  )
}
