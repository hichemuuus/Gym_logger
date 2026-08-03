'use client'

import { motion, AnimatePresence } from 'framer-motion'
import {
  LayoutDashboard, Dumbbell, Apple, TrendingUp, Camera,
  Sparkles, Trophy, Settings, Flame, X, Timer, LogOut,
} from 'lucide-react'
import { useAppStore, type ViewKey } from '@/lib/store'
import { cn } from '@/lib/utils'
import { useEffect, useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import { fetchJSON } from '@/lib/api'

interface NavItem {
  key: ViewKey
  label: string
  icon: React.ComponentType<{ className?: string }>
}

const NAV: NavItem[] = [
  { key: 'dashboard', label: 'Home', icon: LayoutDashboard },
  { key: 'workout', label: 'Workout', icon: Dumbbell },
  { key: 'nutrition', label: 'Nutrition', icon: Apple },
  { key: 'progress', label: 'Progress', icon: TrendingUp },
  { key: 'physique', label: 'Physique', icon: Camera },
  { key: 'coach', label: 'AI Coach', icon: Sparkles },
  { key: 'achievements', label: 'Trophy', icon: Trophy },
  { key: 'settings', label: 'Settings', icon: Settings },
]

const MOBILE_NAV: NavItem[] = [
  { key: 'dashboard', label: 'Home', icon: LayoutDashboard },
  { key: 'workout', label: 'Train', icon: Dumbbell },
  { key: 'nutrition', label: 'Food', icon: Apple },
  { key: 'progress', label: 'Stats', icon: TrendingUp },
  { key: 'coach', label: 'Coach', icon: Sparkles },
]

export function Sidebar() {
  const { view, setView } = useAppStore()
  return (
    <aside className="hidden lg:flex w-[230px] shrink-0 flex-col gap-1 p-4 border-r border-border/50 sticky top-0 h-screen">
      <Logo />
      <nav className="flex-1 mt-6 flex flex-col gap-1">
        {NAV.map((item) => {
          const active = view === item.key
          return (
            <button
              key={item.key}
              onClick={() => setView(item.key)}
              className={cn(
                'relative group flex items-center gap-3 rounded-2xl px-3 py-2.5 text-sm font-medium transition-all',
                active ? 'text-primary-foreground' : 'text-muted-foreground hover:text-foreground hover:bg-accent/50'
              )}
            >
              {active && (
                <motion.div
                  layoutId="sidebar-active"
                  className="absolute inset-0 rounded-2xl bg-primary"
                  transition={{ type: 'spring', stiffness: 400, damping: 32 }}
                />
              )}
              <item.icon className={cn('w-5 h-5 relative z-10', active && 'drop-shadow-[0_0_6px_rgba(0,0,0,0.4)]')} />
              <span className="relative z-10">{item.label}</span>
            </button>
          )
        })}
      </nav>
      <UserBadge />
    </aside>
  )
}

export function BottomNav() {
  const { view, setView } = useAppStore()
  return (
    <nav className="lg:hidden fixed bottom-0 left-0 right-0 z-40 glass-strong border-t border-border/50 safe-bottom">
      <div className="flex items-stretch justify-around px-2 py-1.5">
        {MOBILE_NAV.map((item) => {
          const active = view === item.key
          return (
            <button
              key={item.key}
              onClick={() => setView(item.key)}
              className={cn(
                'relative flex flex-col items-center gap-0.5 py-1.5 px-3 rounded-2xl transition-colors',
                active ? 'text-primary' : 'text-muted-foreground'
              )}
            >
              {active && (
                <motion.div
                  layoutId="bottomnav-active"
                  className="absolute -top-0.5 inset-x-2 h-0.5 rounded-full bg-primary"
                  transition={{ type: 'spring', stiffness: 400, damping: 32 }}
                />
              )}
              <item.icon className="w-5 h-5" />
              <span className="text-[10px] font-medium">{item.label}</span>
            </button>
          )
        })}
      </div>
    </nav>
  )
}

export function TopBar() {
  const { view } = useAppStore()
  const title = NAV.find(n => n.key === view)?.label ?? ''
  return (
    <header className="sticky top-0 z-30 glass border-b border-border/50 lg:hidden">
      <div className="flex items-center justify-between px-4 py-3 safe-top">
        <Logo compact />
        <h1 className="text-base font-semibold">{title}</h1>
        <div className="w-8" />
      </div>
    </header>
  )
}

function Logo({ compact }: { compact?: boolean }) {
  return (
    <div className="flex items-center gap-2.5">
      <div className="relative w-9 h-9 rounded-2xl bg-primary flex items-center justify-center glow-primary">
        <Flame className="w-5 h-5 text-primary-foreground" fill="currentColor" />
      </div>
      {!compact && (
        <div>
          <div className="text-lg font-bold tracking-tight leading-none">
            FORGE<span className="text-primary">.</span>
          </div>
          <div className="text-[10px] text-muted-foreground uppercase tracking-widest">AI Fitness</div>
        </div>
      )}
    </div>
  )
}

function UserBadge() {
  const setToken = useAppStore((s) => s.setToken)
  const { data: user } = useQuery<{ name: string | null; email: string; level: number; totalXp: number }>({
    queryKey: ['user'],
    queryFn: () => fetchJSON('/api/user'),
  })
  const initials = user?.name
    ? user.name.split(' ').map((p) => p[0]).slice(0, 2).join('').toUpperCase()
    : (user?.email?.[0] ?? '?').toUpperCase()
  const displayName = user?.name ?? user?.email ?? 'FORGE User'

  return (
    <div className="rounded-2xl glass p-3 mt-2">
      <div className="flex items-center gap-3">
        <div className="w-10 h-10 rounded-full bg-gradient-to-br from-primary to-chart-2 flex items-center justify-center text-primary-foreground font-bold text-sm">
          {initials}
        </div>
        <div className="flex-1 min-w-0">
          <div className="text-sm font-medium truncate">{displayName}</div>
          <div className="text-xs text-muted-foreground">
            {user ? `Level ${user.level} · ${user.totalXp.toLocaleString()} XP` : '…'}
          </div>
        </div>
        <button
          onClick={() => setToken(null)}
          className="w-8 h-8 rounded-full bg-secondary hover:bg-secondary/70 flex items-center justify-center text-muted-foreground hover:text-foreground transition-colors"
          title="Log out"
          aria-label="Log out"
        >
          <LogOut className="w-4 h-4" />
        </button>
      </div>
    </div>
  )
}

/** Floating rest-timer overlay shown when restEndsAt is set. */
export function RestTimerOverlay() {
  const { restEndsAt, cancelRest } = useAppStore()
  const [remaining, setRemaining] = useState(0)

  useEffect(() => {
    if (!restEndsAt) return
    const tick = () => {
      const r = Math.max(0, Math.ceil((restEndsAt - Date.now()) / 1000))
      setRemaining(r)
      if (r <= 0) {
        cancelRest()
      }
    }
    tick()
    const id = setInterval(tick, 200)
    return () => clearInterval(id)
  }, [restEndsAt, cancelRest])

  return (
    <AnimatePresence>
      {restEndsAt && remaining > 0 && (
        <motion.div
          initial={{ y: 100, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          exit={{ y: 100, opacity: 0 }}
          transition={{ type: 'spring', stiffness: 400, damping: 30 }}
          className="fixed bottom-24 lg:bottom-6 left-1/2 -translate-x-1/2 z-50"
        >
          <div className="glass-strong rounded-3xl p-4 shadow-2xl min-w-[260px] flex items-center gap-4">
            <div className="relative w-14 h-14 flex items-center justify-center">
              <svg className="absolute inset-0 -rotate-90" width="56" height="56">
                <circle cx="28" cy="28" r="24" fill="none" stroke="color-mix(in oklch, var(--foreground) 10%, transparent)" strokeWidth="4" />
                <motion.circle
                  cx="28" cy="28" r="24" fill="none" stroke="var(--primary)" strokeWidth="4" strokeLinecap="round"
                  strokeDasharray={2 * Math.PI * 24}
                  animate={{ strokeDashoffset: 2 * Math.PI * 24 * (1 - remaining / 180) }}
                  transition={{ ease: 'linear' }}
                  style={{ filter: 'drop-shadow(0 0 4px var(--primary))' }}
                />
              </svg>
              <Timer className="w-5 h-5 text-primary" />
            </div>
            <div className="flex-1">
              <div className="text-xs text-muted-foreground uppercase tracking-wider">Rest</div>
              <div className="text-2xl font-bold tabular-nums">{Math.floor(remaining / 60)}:{String(remaining % 60).padStart(2, '0')}</div>
            </div>
            <button
              onClick={cancelRest}
              className="w-9 h-9 rounded-full bg-secondary hover:bg-secondary/70 flex items-center justify-center transition-colors"
              aria-label="Skip rest"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </motion.div>
      )}
    </AnimatePresence>
  )
}
