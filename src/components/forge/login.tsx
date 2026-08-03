'use client'

import { useState } from 'react'
import { motion } from 'framer-motion'
import { Flame, Mail, Lock, User, Loader2, Eye, EyeOff, ArrowRight } from 'lucide-react'
import { useAppStore } from '@/lib/store'
import { fetchJSON } from '@/lib/api'

interface AuthResponse {
  token: string
  user: { name: string | null; email: string }
}

export function LoginView() {
  const setToken = useAppStore((s) => s.setToken)
  const [mode, setMode] = useState<'login' | 'register'>('login')
  const [name, setName] = useState('')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [loading, setLoading] = useState(false)

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    setError(null)
    setLoading(true)
    try {
      const path = mode === 'login' ? '/api/auth/login' : '/api/auth/register'
      const body = mode === 'login' ? { email, password } : { email, password, name: name || undefined }
      const res = await fetchJSON<AuthResponse>(path, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      })
      setToken(res.token)
    } catch (err: any) {
      setError(err.message ?? 'Something went wrong — please try again')
    } finally {
      setLoading(false)
    }
  }

  const switchMode = (m: 'login' | 'register') => {
    setMode(m)
    setError(null)
  }

  return (
    <div className="bg-mesh min-h-screen flex items-center justify-center px-4">
      <motion.div
        initial={{ opacity: 0, y: 16 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5, ease: [0.22, 1, 0.36, 1] }}
        className="w-full max-w-[400px]"
      >
        <div className="glass-strong rounded-3xl p-8 shadow-2xl">
          <div className="flex flex-col items-center mb-8">
            <div className="w-16 h-16 rounded-3xl bg-primary flex items-center justify-center glow-primary mb-4">
              <Flame className="w-8 h-8 text-primary-foreground" fill="currentColor" />
            </div>
            <h1 className="text-3xl font-bold tracking-tight">
              FORGE<span className="text-primary">.</span>
            </h1>
            <p className="text-sm text-muted-foreground mt-1">
              {mode === 'login' ? 'Welcome back — log in to continue' : 'Create your FORGE account'}
            </p>
          </div>

          <form onSubmit={submit} className="flex flex-col gap-4">
            {mode === 'register' && (
              <div className="relative">
                <User className="absolute left-4 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                <input
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="Name (optional)"
                  className="w-full rounded-2xl bg-secondary/60 border border-border/50 pl-11 pr-4 py-3 text-sm outline-none focus:border-primary/60 transition-colors"
                />
              </div>
            )}

            <div className="relative">
              <Mail className="absolute left-4 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="Email"
                autoComplete="email"
                className="w-full rounded-2xl bg-secondary/60 border border-border/50 pl-11 pr-4 py-3 text-sm outline-none focus:border-primary/60 transition-colors"
              />
            </div>

            <div className="relative">
              <Lock className="absolute left-4 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <input
                type={showPassword ? 'text' : 'password'}
                required
                minLength={mode === 'register' ? 8 : undefined}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder={mode === 'register' ? 'Password (min. 8 characters)' : 'Password'}
                autoComplete={mode === 'login' ? 'current-password' : 'new-password'}
                className="w-full rounded-2xl bg-secondary/60 border border-border/50 pl-11 pr-11 py-3 text-sm outline-none focus:border-primary/60 transition-colors"
              />
              <button
                type="button"
                onClick={() => setShowPassword((v) => !v)}
                className="absolute right-4 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground transition-colors"
                aria-label={showPassword ? 'Hide password' : 'Show password'}
              >
                {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
              </button>
            </div>

            {error && (
              <p className="text-sm text-destructive bg-destructive/10 rounded-xl px-3 py-2.5">{error}</p>
            )}

            <button
              type="submit"
              disabled={loading}
              className="group flex items-center justify-center gap-2 rounded-2xl bg-primary text-primary-foreground font-semibold py-3 mt-1 glow-primary transition-opacity disabled:opacity-60 hover:opacity-90"
            >
              {loading ? (
                <Loader2 className="w-4 h-4 animate-spin" />
              ) : (
                <>
                  {mode === 'login' ? 'Log in' : 'Create account'}
                  <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-0.5" />
                </>
              )}
            </button>
          </form>

          <div className="flex items-center justify-center gap-1.5 mt-6 text-sm text-muted-foreground">
            {mode === 'login' ? (
              <>
                <span>No account yet?</span>
                <button onClick={() => switchMode('register')} className="text-primary font-medium hover:underline">
                  Sign up
                </button>
              </>
            ) : (
              <>
                <span>Already have an account?</span>
                <button onClick={() => switchMode('login')} className="text-primary font-medium hover:underline">
                  Log in
                </button>
              </>
            )}
          </div>
        </div>

        <p className="text-center text-xs text-muted-foreground/70 mt-6">
          Demo account: alex@forge.app · password
        </p>
      </motion.div>
    </div>
  )
}
