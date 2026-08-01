'use client'

import { useQuery } from '@tanstack/react-query'
import { motion } from 'framer-motion'
import {
  Trophy, Flame, Medal, Star, Camera, Apple, Dumbbell,
  Lock, Check, Zap,
} from 'lucide-react'
import { GlassCard, SectionHeader } from '@/components/forge/card'
import { Counter, RingProgress, BarProgress } from '@/components/forge/motion'
import { Badge } from '@/components/ui/badge'

async function fetchJSON<T>(url: string): Promise<T> {
  const r = await fetch(url)
  if (!r.ok) throw new Error(`fetch ${url} failed`)
  return r.json() as Promise<T>
}

interface Achievement {
  id: string
  code: string
  name: string
  description: string
  icon: string
  category: string
  xpReward: number
  tier: string
  threshold: number
  unlocked: boolean
  progress: number
  unlockedAt: string | null
}
interface AchievementData {
  achievements: Achievement[]
  level: number
  xp: number
  totalXp: number
  xpToNext: number
  xpInLevel: number
}

const ICONS: Record<string, React.ComponentType<{ className?: string }>> = {
  dumbbell: Dumbbell,
  flame: Flame,
  medal: Medal,
  trophy: Trophy,
  star: Star,
  camera: Camera,
  apple: Apple,
  utensils: Apple,
}

const TIER_COLORS: Record<string, { bg: string; text: string; border: string }> = {
  bronze: { bg: 'rgba(205, 127, 50, 0.15)', text: '#cd7f32', border: 'rgba(205, 127, 50, 0.4)' },
  silver: { bg: 'rgba(192, 192, 192, 0.15)', text: '#c0c0c0', border: 'rgba(192, 192, 192, 0.4)' },
  gold: { bg: 'rgba(255, 215, 0, 0.15)', text: '#ffd700', border: 'rgba(255, 215, 0, 0.4)' },
  platinum: { bg: 'rgba(229, 228, 226, 0.18)', text: '#e5e4e2', border: 'rgba(229, 228, 226, 0.5)' },
}

export function AchievementsView() {
  const { data } = useQuery<AchievementData>({
    queryKey: ['achievements'],
    queryFn: () => fetchJSON('/api/achievements'),
  })

  if (!data) return null

  const unlocked = data.achievements.filter(a => a.unlocked)
  const locked = data.achievements.filter(a => !a.unlocked)
  const categories = Array.from(new Set(data.achievements.map(a => a.category)))

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl sm:text-4xl font-bold tracking-tight">Achievements</h1>
        <p className="text-sm text-muted-foreground mt-1">Level up · earn XP · unlock badges</p>
      </div>

      {/* Level overview */}
      <GlassCard variant="glass-strong" delay={0.05}>
        <div className="flex items-center gap-6 flex-wrap">
          <RingProgress value={data.xpInLevel / 600} size={120} strokeWidth={10}>
            <div className="flex flex-col items-center">
              <span className="text-[10px] uppercase tracking-wider text-muted-foreground">Level</span>
              <Counter value={data.level} className="text-3xl font-bold" />
            </div>
          </RingProgress>
          <div className="flex-1 min-w-[200px]">
            <div className="flex items-center justify-between mb-1">
              <span className="text-sm font-medium">XP Progress</span>
              <span className="text-xs text-muted-foreground tabular-nums">{data.xpInLevel} / 600</span>
            </div>
            <BarProgress value={data.xpInLevel / 600} height={10} />
            <div className="grid grid-cols-3 gap-3 mt-4">
              <Stat label="Total XP" value={data.totalXp} />
              <Stat label="Unlocked" value={unlocked.length} unit={`/ ${data.achievements.length}`} />
              <Stat label="To Next" value={data.xpToNext} unit="XP" />
            </div>
          </div>
        </div>
      </GlassCard>

      {/* Categories */}
      {categories.map(cat => {
        const items = data.achievements.filter(a => a.category === cat)
        const catUnlocked = items.filter(a => a.unlocked).length
        return (
          <div key={cat}>
            <SectionHeader
              title={cat.charAt(0).toUpperCase() + cat.slice(1)}
              subtitle={`${catUnlocked} / ${items.length} unlocked`}
            />
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
              {items.map((a, i) => <AchievementCard key={a.id} achievement={a} delay={i * 0.04} />)}
            </div>
          </div>
        )
      })}
    </div>
  )
}

function Stat({ label, value, unit }: { label: string; value: number; unit?: string }) {
  return (
    <div>
      <div className="text-[10px] uppercase tracking-wider text-muted-foreground font-semibold">{label}</div>
      <div className="text-lg font-bold tabular-nums">
        <Counter value={value} />
        {unit && <span className="text-xs text-muted-foreground ml-1 font-normal">{unit}</span>}
      </div>
    </div>
  )
}

function AchievementCard({ achievement, delay }: { achievement: Achievement; delay: number }) {
  const Icon = ICONS[achievement.icon] ?? Trophy
  const tier = TIER_COLORS[achievement.tier] ?? TIER_COLORS.bronze
  const pct = Math.min(1, achievement.progress / achievement.threshold)

  return (
    <motion.div
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay }}
      className={`rounded-2xl border p-4 relative overflow-hidden ${achievement.unlocked ? 'bg-card' : 'bg-card/50'}`}
      style={achievement.unlocked ? { borderColor: tier.border, background: tier.bg } : undefined}
    >
      {achievement.unlocked && (
        <div className="absolute top-2 right-2">
          <div className="w-5 h-5 rounded-full bg-primary flex items-center justify-center">
            <Check className="w-3 h-3 text-primary-foreground" />
          </div>
        </div>
      )}
      <div className="flex items-start gap-3 mb-2">
        <div
          className={`w-12 h-12 rounded-2xl flex items-center justify-center shrink-0 ${achievement.unlocked ? '' : 'grayscale opacity-50'}`}
          style={achievement.unlocked ? { background: tier.bg, color: tier.text } : { background: 'var(--secondary)', color: 'var(--muted-foreground)' }}
        >
          {achievement.unlocked ? <Icon className="w-6 h-6" /> : <Lock className="w-5 h-5" />}
        </div>
        <div className="flex-1 min-w-0">
          <div className="font-semibold text-sm truncate">{achievement.name}</div>
          <div className="text-xs text-muted-foreground line-clamp-2">{achievement.description}</div>
        </div>
      </div>
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-1.5">
          <Zap className="w-3 h-3 text-primary" />
          <span className="text-xs font-medium">+{achievement.xpReward} XP</span>
        </div>
        <Badge variant="outline" className="text-[9px] capitalize" style={achievement.unlocked ? { color: tier.text, borderColor: tier.border } : undefined}>
          {achievement.tier}
        </Badge>
      </div>
      {!achievement.unlocked && achievement.threshold > 1 && (
        <div className="mt-2">
          <div className="flex justify-between text-[10px] text-muted-foreground mb-1">
            <span>{achievement.progress} / {achievement.threshold}</span>
            <span>{Math.round(pct * 100)}%</span>
          </div>
          <BarProgress value={pct} height={4} />
        </div>
      )}
    </motion.div>
  )
}
