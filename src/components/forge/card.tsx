'use client'

import { motion } from 'framer-motion'
import { cn } from '@/lib/utils'

interface GlassCardProps {
  children: React.ReactNode
  className?: string
  variant?: 'glass' | 'glass-strong' | 'card'
  hover?: boolean
  onClick?: () => void
  delay?: number
}

export function GlassCard({ children, className, variant = 'glass', hover = false, onClick, delay = 0 }: GlassCardProps) {
  const base = variant === 'card' ? 'bg-card border' : variant
  return (
    <motion.div
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.4, delay, ease: [0.22, 1, 0.36, 1] }}
      whileHover={hover ? { y: -2, transition: { duration: 0.15 } } : undefined}
      onClick={onClick}
      className={cn(
        'rounded-3xl p-5',
        base,
        hover && 'cursor-pointer transition-shadow',
        onClick && 'cursor-pointer',
        className
      )}
    >
      {children}
    </motion.div>
  )
}

interface SectionHeaderProps {
  title: string
  subtitle?: string
  action?: React.ReactNode
  className?: string
}

export function SectionHeader({ title, subtitle, action, className }: SectionHeaderProps) {
  return (
    <div className={cn('flex items-end justify-between gap-4 mb-4', className)}>
      <div>
        <h2 className="text-2xl font-bold tracking-tight">{title}</h2>
        {subtitle && <p className="text-sm text-muted-foreground mt-0.5">{subtitle}</p>}
      </div>
      {action}
    </div>
  )
}

interface StatChipProps {
  label: string
  value: string | number
  unit?: string
  icon?: React.ReactNode
  trend?: { value: number; positive?: boolean }
  className?: string
}

export function StatChip({ label, value, unit, icon, trend, className }: StatChipProps) {
  return (
    <div className={cn('rounded-2xl bg-card border p-3', className)}>
      <div className="flex items-center justify-between mb-1">
        <span className="text-[10px] uppercase tracking-wider text-muted-foreground font-semibold">{label}</span>
        {icon}
      </div>
      <div className="flex items-baseline gap-1">
        <span className="text-xl font-bold tabular-nums">{value}</span>
        {unit && <span className="text-xs text-muted-foreground">{unit}</span>}
      </div>
      {trend && (
        <div className={cn('text-[10px] mt-0.5 font-medium', trend.positive !== false ? 'text-primary' : 'text-destructive')}>
          {trend.positive !== false ? '↑' : '↓'} {Math.abs(trend.value)}%
        </div>
      )}
    </div>
  )
}
