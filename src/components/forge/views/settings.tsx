'use client'

import { useQuery, useMutation } from '@tanstack/react-query'
import { motion } from 'framer-motion'
import {
  Settings as SettingsIcon, Moon, Sun, Bell, User, Download,
  Trash2, Camera, Sparkles, Droplets, Activity, Target,
  Save, Check,
} from 'lucide-react'
import { GlassCard, SectionHeader } from '@/components/forge/card'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Switch } from '@/components/ui/switch'
import { Label } from '@/components/ui/label'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { useAppStore } from '@/lib/store'
import { toast } from 'sonner'
import { useState } from 'react'

async function fetchJSON<T>(url: string, opts?: RequestInit): Promise<T> {
  const r = await fetch(url, opts)
  if (!r.ok) throw new Error(`fetch ${url} failed`)
  return r.json() as Promise<T>
}

interface User {
  id: string
  email: string
  name: string | null
  sex: string
  heightCm: number | null
  unitSystem: string
  activityLevel: string
  goal: string
  dailyCalorieTarget: number | null
  dailyProteinTarget: number | null
  dailyCarbTarget: number | null
  dailyFatTarget: number | null
  dailyWaterTargetMl: number
  theme: string
  notifyWorkout: boolean
  notifyMeal: boolean
  notifyHydration: boolean
  notifySleep: boolean
  notifyRecovery: boolean
}

export function SettingsView() {
  const { theme, setTheme, waterTargetMl } = useAppStore()
  const { data: user } = useQuery<User>({ queryKey: ['user'], queryFn: () => fetchJSON('/api/user') })
  // Local form state, keyed to user id so it re-initializes when user data loads
  const [form, setForm] = useState<User | null>(null)
  const [loadedId, setLoadedId] = useState<string | null>(null)

  if (user && user.id !== loadedId) {
    setLoadedId(user.id)
    setForm(user)
  }

  const updateMutation = useMutation({
    mutationFn: async (payload: Partial<User>) => {
      const r = await fetch('/api/user', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      })
      if (!r.ok) throw new Error('Failed to update')
      return r.json()
    },
    onSuccess: () => toast.success('Settings saved'),
    onError: (err: any) => toast.error(err.message ?? 'Save failed'),
  })

  if (!form) return null

  const update = (patch: Partial<User>) => {
    setForm({ ...form, ...patch })
  }

  const handleSave = () => {
    updateMutation.mutate({
      name: form.name,
      sex: form.sex,
      heightCm: form.heightCm,
      unitSystem: form.unitSystem,
      activityLevel: form.activityLevel,
      goal: form.goal,
      dailyCalorieTarget: form.dailyCalorieTarget,
      dailyProteinTarget: form.dailyProteinTarget,
      dailyCarbTarget: form.dailyCarbTarget,
      dailyFatTarget: form.dailyFatTarget,
      dailyWaterTargetMl: form.dailyWaterTargetMl,
      notifyWorkout: form.notifyWorkout,
      notifyMeal: form.notifyMeal,
      notifyHydration: form.notifyHydration,
      notifySleep: form.notifySleep,
      notifyRecovery: form.notifyRecovery,
    })
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl sm:text-4xl font-bold tracking-tight">Settings</h1>
        <p className="text-sm text-muted-foreground mt-1">Profile · preferences · data</p>
      </div>

      {/* Profile */}
      <GlassCard variant="glass-strong" delay={0.05}>
        <SectionHeader title="Profile" />
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div>
            <Label className="text-xs">Display name</Label>
            <Input value={form.name ?? ''} onChange={(e) => update({ name: e.target.value })} className="mt-1 bg-card" />
          </div>
          <div>
            <Label className="text-xs">Email</Label>
            <Input value={form.email} disabled className="mt-1 bg-card opacity-60" />
          </div>
          <div>
            <Label className="text-xs">Sex</Label>
            <Select value={form.sex} onValueChange={(v) => update({ sex: v })}>
              <SelectTrigger className="mt-1 bg-card"><SelectValue /></SelectTrigger>
              <SelectContent>
                <SelectItem value="male">Male</SelectItem>
                <SelectItem value="female">Female</SelectItem>
                <SelectItem value="other">Other</SelectItem>
              </SelectContent>
            </Select>
          </div>
          <div>
            <Label className="text-xs">Height (cm)</Label>
            <Input type="number" value={form.heightCm ?? ''} onChange={(e) => update({ heightCm: parseFloat(e.target.value) || null })} className="mt-1 bg-card" />
          </div>
        </div>
      </GlassCard>

      {/* Goals & targets */}
      <GlassCard delay={0.1}>
        <SectionHeader title="Goals & Targets" />
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 mb-4">
          <div>
            <Label className="text-xs">Primary goal</Label>
            <Select value={form.goal} onValueChange={(v) => update({ goal: v })}>
              <SelectTrigger className="mt-1 bg-card"><SelectValue /></SelectTrigger>
              <SelectContent>
                <SelectItem value="lose">Lose fat</SelectItem>
                <SelectItem value="gain">Build muscle</SelectItem>
                <SelectItem value="maintain">Maintain</SelectItem>
                <SelectItem value="recomp">Recomp</SelectItem>
              </SelectContent>
            </Select>
          </div>
          <div>
            <Label className="text-xs">Activity level</Label>
            <Select value={form.activityLevel} onValueChange={(v) => update({ activityLevel: v })}>
              <SelectTrigger className="mt-1 bg-card capitalize"><SelectValue /></SelectTrigger>
              <SelectContent>
                <SelectItem value="sedentary">Sedentary</SelectItem>
                <SelectItem value="light">Light</SelectItem>
                <SelectItem value="moderate">Moderate</SelectItem>
                <SelectItem value="active">Active</SelectItem>
                <SelectItem value="very_active">Very active</SelectItem>
              </SelectContent>
            </Select>
          </div>
        </div>
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
          <TargetInput label="Calories" value={form.dailyCalorieTarget} onChange={(v) => update({ dailyCalorieTarget: v })} unit="kcal" icon={Target} />
          <TargetInput label="Protein" value={form.dailyProteinTarget} onChange={(v) => update({ dailyProteinTarget: v })} unit="g" icon={Activity} />
          <TargetInput label="Carbs" value={form.dailyCarbTarget} onChange={(v) => update({ dailyCarbTarget: v })} unit="g" icon={Activity} />
          <TargetInput label="Fat" value={form.dailyFatTarget} onChange={(v) => update({ dailyFatTarget: v })} unit="g" icon={Activity} />
        </div>
        <div className="mt-3">
          <TargetInput label="Water" value={form.dailyWaterTargetMl} onChange={(v) => { update({ dailyWaterTargetMl: v }); useAppStore.setState({ waterTargetMl: v }) }} unit="ml" icon={Droplets} />
        </div>
      </GlassCard>

      {/* Appearance */}
      <GlassCard delay={0.15}>
        <SectionHeader title="Appearance" />
        <div className="grid grid-cols-2 gap-2">
          <button
            onClick={() => { setTheme('dark'); update({ theme: 'dark' }) }}
            className={`rounded-2xl border p-3 flex items-center gap-2 transition-colors ${theme === 'dark' ? 'border-primary bg-primary/10' : 'bg-card'}`}
          >
            <Moon className="w-4 h-4" />
            <span className="text-sm font-medium">Dark</span>
            {theme === 'dark' && <Check className="w-4 h-4 text-primary ml-auto" />}
          </button>
          <button
            onClick={() => { setTheme('light'); update({ theme: 'light' }) }}
            className={`rounded-2xl border p-3 flex items-center gap-2 transition-colors ${theme === 'light' ? 'border-primary bg-primary/10' : 'bg-card'}`}
          >
            <Sun className="w-4 h-4" />
            <span className="text-sm font-medium">Light</span>
            {theme === 'light' && <Check className="w-4 h-4 text-primary ml-auto" />}
          </button>
        </div>
      </GlassCard>

      {/* Notifications */}
      <GlassCard delay={0.2}>
        <SectionHeader title="Notifications" />
        <div className="space-y-3">
          <NotifRow icon={Activity} label="Workout reminders" desc="Daily workout nudge" checked={form.notifyWorkout} onChange={(v) => update({ notifyWorkout: v })} />
          <NotifRow icon={Sparkles} label="Meal reminders" desc="Log your meals" checked={form.notifyMeal} onChange={(v) => update({ notifyMeal: v })} />
          <NotifRow icon={Droplets} label="Hydration reminders" desc="Drink water" checked={form.notifyHydration} onChange={(v) => update({ notifyHydration: v })} />
          <NotifRow icon={Moon} label="Sleep reminders" desc="Wind down for bed" checked={form.notifySleep} onChange={(v) => update({ notifySleep: v })} />
          <NotifRow icon={Activity} label="Recovery reminders" desc="Rest day suggestions" checked={form.notifyRecovery} onChange={(v) => update({ notifyRecovery: v })} />
        </div>
      </GlassCard>

      {/* Data */}
      <GlassCard delay={0.25}>
        <SectionHeader title="Data Management" />
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
          <Button variant="outline" className="justify-start" onClick={() => toast.info('Export queued — check downloads soon')}>
            <Download className="w-4 h-4 mr-2" /> Export My Data
          </Button>
          <Button variant="outline" className="justify-start text-destructive hover:text-destructive" onClick={() => toast.warning('Account deletion requires confirmation')}>
            <Trash2 className="w-4 h-4 mr-2" /> Delete Account
          </Button>
        </div>
      </GlassCard>

      {/* Save bar */}
      <div className="sticky bottom-24 lg:bottom-4 z-20">
        <Button onClick={handleSave} disabled={updateMutation.isPending} className="w-full">
          {updateMutation.isPending ? (
            <><span className="animate-spin">●</span> Saving…</>
          ) : (
            <><Save className="w-4 h-4 mr-2" /> Save Changes</>
          )}
        </Button>
      </div>
    </div>
  )
}

function TargetInput({ label, value, onChange, unit, icon: Icon }: {
  label: string
  value: number | null
  onChange: (v: number) => void
  unit: string
  icon: React.ComponentType<{ className?: string }>
}) {
  return (
    <div>
      <Label className="text-xs flex items-center gap-1"><Icon className="w-3 h-3" /> {label}</Label>
      <div className="relative mt-1">
        <Input
          type="number"
          value={value ?? ''}
          onChange={(e) => onChange(parseInt(e.target.value) || 0)}
          className="bg-card pr-12"
        />
        <span className="absolute right-3 top-1/2 -translate-y-1/2 text-xs text-muted-foreground">{unit}</span>
      </div>
    </div>
  )
}

function NotifRow({ icon: Icon, label, desc, checked, onChange }: {
  icon: React.ComponentType<{ className?: string }>
  label: string
  desc: string
  checked: boolean
  onChange: (v: boolean) => void
}) {
  return (
    <div className="flex items-center justify-between rounded-2xl bg-card border p-3">
      <div className="flex items-center gap-3">
        <div className="w-9 h-9 rounded-xl bg-primary/15 flex items-center justify-center">
          <Icon className="w-4 h-4 text-primary" />
        </div>
        <div>
          <div className="text-sm font-medium">{label}</div>
          <div className="text-xs text-muted-foreground">{desc}</div>
        </div>
      </div>
      <Switch checked={checked} onCheckedChange={onChange} />
    </div>
  )
}
