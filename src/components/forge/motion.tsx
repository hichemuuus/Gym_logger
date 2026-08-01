'use client'

import { useEffect, useState } from 'react'
import { motion, useMotionValue, useSpring } from 'framer-motion'

interface CounterProps {
  value: number
  decimals?: number
  duration?: number
  className?: string
  format?: (n: number) => string
}

/** Smoothly animated number counter (spring physics). */
export function Counter({ value, decimals = 0, duration, className, format }: CounterProps) {
  const motionValue = useMotionValue(0)
  const spring = useSpring(motionValue, { stiffness: 60, damping: 18, duration })
  const [display, setDisplay] = useState('0')

  useEffect(() => {
    motionValue.set(value)
  }, [value, motionValue])

  useEffect(() => {
    const unsub = spring.on('change', (v) => {
      const n = Number(v.toFixed(decimals))
      setDisplay(format ? format(n) : n.toLocaleString(undefined, { minimumFractionDigits: decimals, maximumFractionDigits: decimals }))
    })
    return () => unsub()
  }, [spring, decimals, format])

  return <span className={className}>{display}</span>
}

interface RingProgressProps {
  value: number  // 0-1
  size?: number
  strokeWidth?: number
  className?: string
  color?: string
  trackColor?: string
  showGlow?: boolean
  children?: React.ReactNode
}

/** Animated SVG ring with spring-eased stroke-dashoffset. */
export function RingProgress({
  value,
  size = 120,
  strokeWidth = 10,
  className,
  color = 'var(--primary)',
  trackColor = 'color-mix(in oklch, var(--foreground) 8%, transparent)',
  showGlow = true,
  children,
}: RingProgressProps) {
  const radius = (size - strokeWidth) / 2
  const circumference = 2 * Math.PI * radius
  const clamped = Math.max(0, Math.min(1, value))
  const offset = circumference * (1 - clamped)

  return (
    <div className={`relative inline-flex items-center justify-center ${className ?? ''}`} style={{ width: size, height: size }}>
      <svg width={size} height={size} className="-rotate-90">
        <circle
          cx={size / 2}
          cy={size / 2}
          r={radius}
          fill="none"
          stroke={trackColor}
          strokeWidth={strokeWidth}
        />
        <motion.circle
          cx={size / 2}
          cy={size / 2}
          r={radius}
          fill="none"
          stroke={color}
          strokeWidth={strokeWidth}
          strokeLinecap="round"
          strokeDasharray={circumference}
          initial={{ strokeDashoffset: circumference }}
          animate={{ strokeDashoffset: offset }}
          transition={{ type: 'spring', stiffness: 50, damping: 18 }}
          style={showGlow ? { filter: `drop-shadow(0 0 6px ${color})` } : undefined}
        />
      </svg>
      <div className="absolute inset-0 flex items-center justify-center">{children}</div>
    </div>
  )
}

interface BarProgressProps {
  value: number  // 0-1
  className?: string
  color?: string
  height?: number
  animate?: boolean
}

export function BarProgress({ value, className, color = 'var(--primary)', height = 8, animate = true }: BarProgressProps) {
  const clamped = Math.max(0, Math.min(1, value))
  return (
    <div
      className={`w-full rounded-full overflow-hidden ${className ?? ''}`}
      style={{ height, background: 'color-mix(in oklch, var(--foreground) 8%, transparent)' }}
    >
      <motion.div
        className="h-full rounded-full"
        style={{ background: color }}
        initial={animate ? { width: 0 } : false}
        animate={{ width: `${clamped * 100}%` }}
        transition={{ type: 'spring', stiffness: 60, damping: 18 }}
      />
    </div>
  )
}
