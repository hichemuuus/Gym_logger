'use client'

import { useState, useRef } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { motion, AnimatePresence } from 'framer-motion'
import {
  Apple, Camera, Plus, X, Loader2, Sparkles, Droplets,
  Utensils, Trash2, Check, AlertCircle, Coffee, Sun, Moon, Cookie,
} from 'lucide-react'
import { GlassCard, SectionHeader } from '@/components/forge/card'
import { Counter, RingProgress, BarProgress } from '@/components/forge/motion'
import { useAppStore } from '@/lib/store'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Badge } from '@/components/ui/badge'
import { toast } from 'sonner'

async function fetchJSON<T>(url: string, opts?: RequestInit): Promise<T> {
  const r = await fetch(url, opts)
  if (!r.ok) throw new Error(`fetch ${url} failed`)
  return r.json() as Promise<T>
}

interface User {
  dailyCalorieTarget: number
  dailyProteinTarget: number
  dailyCarbTarget: number
  dailyFatTarget: number
  dailyWaterTargetMl: number
}
interface Meal {
  id: string
  mealType: string
  name: string
  consumedAt: string
  totalCalories: number
  totalProteinG: number
  totalCarbsG: number
  totalFatG: number
  totalFiberG: number
  totalSodiumMg: number
  imageUrl: string | null
  source: string
  confidence: number | null
  items: Array<{
    id: string
    name: string
    quantityG: number
    calories: number
    proteinG: number
    carbsG: number
    fatG: number
  }>
}
interface FoodRecognitionResult {
  items: Array<{
    name: string
    portion: string
    portionGrams: number
    calories: number
    proteinG: number
    carbsG: number
    fatG: number
    fiberG: number
    sodiumMg: number
    confidence: number
  }>
  overallConfidence: number
  needsClarification: boolean
  clarificationQuestions: string[]
  summary: string
}

const MEAL_TYPES = [
  { id: 'breakfast', label: 'Breakfast', icon: Coffee },
  { id: 'lunch', label: 'Lunch', icon: Sun },
  { id: 'dinner', label: 'Dinner', icon: Moon },
  { id: 'snack', label: 'Snack', icon: Cookie },
]

export function NutritionView() {
  const qc = useQueryClient()
  const { waterMl, waterTargetMl, addWater, bumpData } = useAppStore()
  const [showAdd, setShowAdd] = useState(false)
  const [defaultMealType, setDefaultMealType] = useState('snack')

  const { data: user } = useQuery<User>({ queryKey: ['user'], queryFn: () => fetchJSON('/api/user') })
  const { data: mealsData } = useQuery<{ meals: Meal[] }>({ queryKey: ['meals', 14], queryFn: () => fetchJSON('/api/meals?range=14') })

  const deleteMutation = useMutation({
    mutationFn: (id: string) => fetchJSON(`/api/meals?id=${id}`, { method: 'DELETE' }),
    onSuccess: () => {
      toast.success('Meal deleted')
      qc.invalidateQueries({ queryKey: ['meals'] })
      qc.invalidateQueries({ queryKey: ['progress'] })
      bumpData()
    },
  })

  const today = new Date().toISOString().slice(0, 10)
  const todayMeals = mealsData?.meals.filter(m => m.consumedAt.slice(0, 10) === today) ?? []
  const totals = todayMeals.reduce((acc, m) => ({
    calories: acc.calories + m.totalCalories,
    protein: acc.protein + m.totalProteinG,
    carbs: acc.carbs + m.totalCarbsG,
    fat: acc.fat + m.totalFatG,
    fiber: acc.fiber + m.totalFiberG,
  }), { calories: 0, protein: 0, carbs: 0, fat: 0, fiber: 0 })

  const calPct = user ? totals.calories / user.dailyCalorieTarget : 0

  return (
    <div className="space-y-6">
      <div className="flex items-end justify-between gap-4 flex-wrap">
        <div>
          <h1 className="text-3xl sm:text-4xl font-bold tracking-tight">Nutrition</h1>
          <p className="text-sm text-muted-foreground mt-1">AI food recognition · macros · hydration</p>
        </div>
        <Button onClick={() => setShowAdd(true)}>
          <Plus className="w-4 h-4 mr-1" /> Log Meal
        </Button>
      </div>

      {/* Today's rings */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <GlassCard className="flex flex-col items-center text-center" delay={0.05}>
          <RingProgress value={calPct} size={120} strokeWidth={10}>
            <div>
              <Counter value={totals.calories} className="text-xl font-bold tabular-nums" />
              <div className="text-[10px] text-muted-foreground">/ {user?.dailyCalorieTarget}</div>
            </div>
          </RingProgress>
          <div className="mt-2 text-sm font-medium flex items-center gap-1.5"><Apple className="w-3.5 h-3.5 text-primary" /> Calories</div>
        </GlassCard>
        <MacroRing label="Protein" value={totals.protein} target={user?.dailyProteinTarget ?? 0} unit="g" color="var(--chart-3)" delay={0.1} />
        <MacroRing label="Carbs" value={totals.carbs} target={user?.dailyCarbTarget ?? 0} unit="g" color="var(--chart-2)" delay={0.15} />
        <MacroRing label="Fat" value={totals.fat} target={user?.dailyFatTarget ?? 0} unit="g" color="var(--chart-4)" delay={0.2} />
      </div>

      {/* Water tracker */}
      <GlassCard delay={0.25}>
        <SectionHeader
          title="Hydration"
          subtitle="Tap to log water throughout the day"
        />
        <div className="flex items-center gap-4">
          <RingProgress value={waterMl / (waterTargetMl || 1)} size={88} strokeWidth={8} color="var(--chart-2)">
            <div>
              <Counter value={waterMl} format={(n) => `${(n / 1000).toFixed(1)}`} className="text-lg font-bold tabular-nums" />
              <div className="text-[9px] text-muted-foreground">L / {(waterTargetMl / 1000).toFixed(1)}L</div>
            </div>
          </RingProgress>
          <div className="flex-1">
            <div className="grid grid-cols-4 gap-2">
              {[250, 500, 750, 1000].map(ml => (
                <motion.button
                  key={ml}
                  whileTap={{ scale: 0.92 }}
                  whileHover={{ y: -2 }}
                  onClick={() => {
                    addWater(ml)
                    toast.success(`+${ml}ml`, { duration: 1200 })
                  }}
                  className="rounded-2xl bg-card border py-3 px-2 flex flex-col items-center gap-1 hover:border-chart-2/50 transition-colors"
                >
                  <Droplets className="w-4 h-4 text-chart-2" />
                  <span className="text-xs font-medium">{ml < 1000 ? `${ml}ml` : `${ml / 1000}L`}</span>
                </motion.button>
              ))}
            </div>
          </div>
        </div>
      </GlassCard>

      {/* Today's meals */}
      <div>
        <SectionHeader title="Today's Meals" subtitle={`${todayMeals.length} meals logged`} />
        {todayMeals.length === 0 ? (
          <GlassCard className="text-center py-12">
            <Utensils className="w-10 h-10 mx-auto text-muted-foreground/50 mb-3" />
            <h3 className="font-semibold mb-1">No meals logged today</h3>
            <p className="text-sm text-muted-foreground mb-4">Take a photo or add manually to track your nutrition</p>
            <Button onClick={() => setShowAdd(true)}>
              <Camera className="w-4 h-4 mr-1" /> Log First Meal
            </Button>
          </GlassCard>
        ) : (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-3">
            {MEAL_TYPES.map(mt => {
              const meals = todayMeals.filter(m => m.mealType === mt.id)
              if (meals.length === 0) return null
              return meals.map((meal, i) => (
                <MealCard key={meal.id} meal={meal} icon={mt.icon} delay={i * 0.05} onDelete={() => deleteMutation.mutate(meal.id)} />
              ))
            })}
          </div>
        )}
      </div>

      {/* Recent history */}
      <div>
        <SectionHeader title="Recent Meals" subtitle="Last 14 days" />
        <div className="space-y-2 max-h-96 overflow-y-auto pr-1">
          {mealsData?.meals
            .filter(m => m.consumedAt.slice(0, 10) !== today)
            .slice(0, 15)
            .map((meal, i) => (
              <RecentMealRow key={meal.id} meal={meal} delay={i * 0.03} />
            )) ?? null}
        </div>
      </div>

      <AddMealSheet open={showAdd} onOpenChange={setShowAdd} defaultMealType={defaultMealType} onLogged={() => {
        qc.invalidateQueries({ queryKey: ['meals'] })
        qc.invalidateQueries({ queryKey: ['progress'] })
        bumpData()
      }} />
    </div>
  )
}

function MacroRing({ label, value, target, unit, color, delay }: { label: string; value: number; target: number; unit: string; color: string; delay: number }) {
  return (
    <GlassCard className="flex flex-col items-center text-center" delay={delay}>
      <RingProgress value={target ? value / target : 0} size={120} strokeWidth={10} color={color}>
        <div>
          <Counter value={Math.round(value)} className="text-xl font-bold tabular-nums" />
          <div className="text-[10px] text-muted-foreground">/ {target}{unit}</div>
        </div>
      </RingProgress>
      <div className="mt-2 text-sm font-medium" style={{ color }}>{label}</div>
    </GlassCard>
  )
}

function MealCard({ meal, icon: Icon, delay, onDelete }: { meal: Meal; icon: React.ComponentType<{ className?: string }>; delay: number; onDelete: () => void }) {
  const date = new Date(meal.consumedAt)
  return (
    <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay }}>
      <GlassCard hover>
        <div className="flex items-start justify-between gap-3 mb-2">
          <div className="flex items-center gap-2">
            <div className="w-9 h-9 rounded-xl bg-primary/15 flex items-center justify-center">
              <Icon className="w-4 h-4 text-primary" />
            </div>
            <div>
              <div className="font-semibold capitalize">{meal.mealType}</div>
              <div className="text-xs text-muted-foreground">{date.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' })}</div>
            </div>
          </div>
          <button onClick={onDelete} className="text-muted-foreground hover:text-destructive p-1.5 rounded-lg hover:bg-destructive/10">
            <Trash2 className="w-4 h-4" />
          </button>
        </div>
        <h4 className="font-medium text-sm mb-2 line-clamp-2">{meal.name}</h4>
        <div className="flex items-center gap-3 mb-2">
          <div className="text-2xl font-bold tabular-nums">{meal.totalCalories}</div>
          <div className="text-xs text-muted-foreground">kcal</div>
          {meal.source === 'ai' && (
            <Badge variant="secondary" className="text-[9px] gap-0.5 ml-auto">
              <Sparkles className="w-2.5 h-2.5" /> AI · {Math.round((meal.confidence ?? 0) * 100)}%
            </Badge>
          )}
        </div>
        <div className="grid grid-cols-3 gap-2 text-xs">
          <div>
            <div className="text-muted-foreground">Protein</div>
            <div className="font-semibold tabular-nums">{Math.round(meal.totalProteinG)}g</div>
          </div>
          <div>
            <div className="text-muted-foreground">Carbs</div>
            <div className="font-semibold tabular-nums">{Math.round(meal.totalCarbsG)}g</div>
          </div>
          <div>
            <div className="text-muted-foreground">Fat</div>
            <div className="font-semibold tabular-nums">{Math.round(meal.totalFatG)}g</div>
          </div>
        </div>
      </GlassCard>
    </motion.div>
  )
}

function RecentMealRow({ meal, delay }: { meal: Meal; delay: number }) {
  const date = new Date(meal.consumedAt)
  return (
    <motion.div
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      transition={{ delay }}
      className="flex items-center gap-3 rounded-2xl bg-card border p-3"
    >
      <div className="w-9 h-9 rounded-xl bg-secondary flex items-center justify-center shrink-0">
        <Apple className="w-4 h-4 text-muted-foreground" />
      </div>
      <div className="flex-1 min-w-0">
        <div className="font-medium text-sm truncate">{meal.name}</div>
        <div className="text-xs text-muted-foreground">
          {date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })} · {date.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' })}
        </div>
      </div>
      <div className="text-right">
        <div className="font-bold tabular-nums">{meal.totalCalories}</div>
        <div className="text-[10px] text-muted-foreground">{Math.round(meal.totalProteinG)}g P</div>
      </div>
    </motion.div>
  )
}

function AddMealSheet({ open, onOpenChange, defaultMealType, onLogged }: {
  open: boolean
  onOpenChange: (v: boolean) => void
  defaultMealType: string
  onLogged: () => void
}) {
  const [mode, setMode] = useState<'camera' | 'manual'>('camera')
  const [mealType, setMealType] = useState(defaultMealType)
  const [image, setImage] = useState<string | null>(null)
  const [analyzing, setAnalyzing] = useState(false)
  const [result, setResult] = useState<FoodRecognitionResult | null>(null)
  const [manualName, setManualName] = useState('')
  const [manualItems, setManualItems] = useState<Array<{ name: string; calories: number; proteinG: number; carbsG: number; fatG: number }>>([
    { name: '', calories: 0, proteinG: 0, carbsG: 0, fatG: 0 },
  ])
  const fileRef = useRef<HTMLInputElement>(null)

  const recognizeMutation = useMutation({
    mutationFn: async (base64: string) => {
      const r = await fetch('/api/ai/food', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ imageBase64: base64 }),
      })
      if (!r.ok) throw new Error('AI recognition failed')
      return r.json() as Promise<{ result: FoodRecognitionResult }>
    },
    onSuccess: (data) => {
      setResult(data.result)
      toast.success(`Identified ${data.result.items.length} food item${data.result.items.length === 1 ? '' : 's'}`)
    },
    onError: (err: any) => toast.error(err.message ?? 'Recognition failed'),
  })

  const saveMutation = useMutation({
    mutationFn: async (payload: any) => {
      const r = await fetch('/api/meals', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      })
      if (!r.ok) throw new Error('Failed to save meal')
      return r.json()
    },
    onSuccess: () => {
      toast.success('Meal logged!')
      onLogged()
      handleClose()
    },
    onError: (err: any) => toast.error(err.message ?? 'Save failed'),
  })

  const handleFile = (file: File) => {
    const reader = new FileReader()
    reader.onload = () => {
      const base64 = reader.result as string
      setImage(base64)
      setAnalyzing(true)
      recognizeMutation.mutate(base64)
    }
    reader.readAsDataURL(file)
  }

  const handleClose = () => {
    setMode('camera')
    setImage(null)
    setResult(null)
    setManualName('')
    setManualItems([{ name: '', calories: 0, proteinG: 0, carbsG: 0, fatG: 0 }])
    setAnalyzing(false)
    onOpenChange(false)
  }

  const handleSaveAI = () => {
    if (!result) return
    saveMutation.mutate({
      mealType,
      name: result.summary || result.items.map(i => i.name).join(', '),
      items: result.items.map(i => ({
        name: i.name,
        quantityG: i.portionGrams,
        calories: i.calories,
        proteinG: i.proteinG,
        carbsG: i.carbsG,
        fatG: i.fatG,
        fiberG: i.fiberG,
        sodiumMg: i.sodiumMg,
      })),
      imageUrl: image,
      source: 'ai',
      confidence: result.overallConfidence,
    })
  }

  const handleSaveManual = () => {
    const validItems = manualItems.filter(i => i.name && i.calories > 0)
    if (validItems.length === 0) {
      toast.error('Add at least one food item')
      return
    }
    saveMutation.mutate({
      mealType,
      name: manualName || validItems.map(i => i.name).join(', '),
      items: validItems.map(i => ({
        name: i.name,
        calories: i.calories,
        proteinG: i.proteinG,
        carbsG: i.carbsG,
        fatG: i.fatG,
      })),
      source: 'manual',
    })
  }

  return (
    <AnimatePresence>
      {open && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          className="fixed inset-0 z-50 bg-background/80 backdrop-blur-sm flex items-end sm:items-center justify-center p-0 sm:p-4"
          onClick={handleClose}
        >
          <motion.div
            initial={{ y: '100%' }}
            animate={{ y: 0 }}
            exit={{ y: '100%' }}
            transition={{ type: 'spring', stiffness: 400, damping: 32 }}
            className="bg-card w-full sm:max-w-lg sm:rounded-3xl rounded-t-3xl max-h-[92vh] overflow-hidden flex flex-col"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="p-4 border-b border-border flex items-center justify-between">
              <h3 className="font-bold text-lg">Log Meal</h3>
              <button onClick={handleClose} className="w-8 h-8 rounded-full bg-secondary flex items-center justify-center"><X className="w-4 h-4" /></button>
            </div>

            <div className="flex gap-1 p-3 border-b border-border">
              <button onClick={() => setMode('camera')} className={`flex-1 py-2 rounded-xl text-sm font-medium flex items-center justify-center gap-1.5 transition-colors ${mode === 'camera' ? 'bg-primary text-primary-foreground' : 'bg-secondary text-muted-foreground'}`}>
                <Camera className="w-4 h-4" /> AI Camera
              </button>
              <button onClick={() => setMode('manual')} className={`flex-1 py-2 rounded-xl text-sm font-medium flex items-center justify-center gap-1.5 transition-colors ${mode === 'manual' ? 'bg-primary text-primary-foreground' : 'bg-secondary text-muted-foreground'}`}>
                <Plus className="w-4 h-4" /> Manual
              </button>
            </div>

            <div className="px-3 pt-3">
              <div className="flex gap-1.5">
                {MEAL_TYPES.map(mt => (
                  <button
                    key={mt.id}
                    onClick={() => setMealType(mt.id)}
                    className={`flex-1 py-2 rounded-xl text-xs font-medium capitalize transition-colors ${mealType === mt.id ? 'bg-accent text-accent-foreground' : 'bg-secondary text-muted-foreground'}`}
                  >
                    {mt.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="flex-1 overflow-y-auto p-4">
              {mode === 'camera' ? (
                <div className="space-y-4">
                  {!image && (
                    <button
                      onClick={() => fileRef.current?.click()}
                      className="w-full rounded-3xl border-2 border-dashed border-border py-12 flex flex-col items-center gap-3 hover:border-primary/50 transition-colors"
                    >
                      <div className="w-14 h-14 rounded-2xl bg-primary/15 flex items-center justify-center">
                        <Camera className="w-7 h-7 text-primary" />
                      </div>
                      <div className="text-center">
                        <div className="font-semibold">Take or upload a photo</div>
                        <div className="text-xs text-muted-foreground mt-0.5">AI will identify foods, portions & macros</div>
                      </div>
                    </button>
                  )}
                  <input
                    ref={fileRef}
                    type="file"
                    accept="image/*"
                    capture="environment"
                    className="hidden"
                    onChange={(e) => {
                      const f = e.target.files?.[0]
                      if (f) handleFile(f)
                    }}
                  />

                  {image && (
                    <div className="space-y-3">
                      <div className="rounded-2xl overflow-hidden border">
                        <img src={image} alt="Meal" className="w-full max-h-64 object-cover" />
                      </div>

                      {analyzing && !result && (
                        <div className="flex items-center justify-center py-6 gap-2 text-sm text-muted-foreground">
                          <Loader2 className="w-4 h-4 animate-spin text-primary" />
                          <span>Analyzing image…</span>
                        </div>
                      )}

                      {result && (
                        <div className="space-y-3">
                          {result.needsClarification && (
                            <div className="rounded-2xl bg-amber-500/10 border border-amber-500/30 p-3 flex items-start gap-2">
                              <AlertCircle className="w-4 h-4 text-amber-500 mt-0.5 shrink-0" />
                              <div>
                                <div className="text-sm font-medium text-amber-500">Needs clarification</div>
                                <ul className="text-xs mt-1 space-y-0.5 text-amber-500/90">
                                  {result.clarificationQuestions.map((q, i) => <li key={i}>• {q}</li>)}
                                </ul>
                              </div>
                            </div>
                          )}
                          <div className="flex items-center gap-2">
                            <Sparkles className="w-4 h-4 text-primary" />
                            <span className="text-sm font-medium">{result.summary}</span>
                            <Badge variant="outline" className="ml-auto text-[10px]">{Math.round(result.overallConfidence * 100)}% confidence</Badge>
                          </div>
                          {result.items.map((item, i) => (
                            <div key={i} className="rounded-2xl bg-card border p-3">
                              <div className="flex items-center justify-between mb-1">
                                <div>
                                  <div className="font-medium text-sm">{item.name}</div>
                                  <div className="text-xs text-muted-foreground">{item.portion}</div>
                                </div>
                                <div className="text-right">
                                  <div className="font-bold tabular-nums">{item.calories}</div>
                                  <div className="text-[10px] text-muted-foreground">kcal</div>
                                </div>
                              </div>
                              <div className="grid grid-cols-4 gap-2 text-xs">
                                <Macro label="P" value={item.proteinG} color="var(--primary)" />
                                <Macro label="C" value={item.carbsG} color="var(--chart-3)" />
                                <Macro label="F" value={item.fatG} color="var(--chart-4)" />
                                <Macro label="Fib" value={item.fiberG} color="var(--chart-2)" />
                              </div>
                            </div>
                          ))}
                          <Button onClick={handleSaveAI} disabled={saveMutation.isPending} className="w-full">
                            {saveMutation.isPending ? 'Saving…' : 'Save Meal'}
                          </Button>
                        </div>
                      )}
                    </div>
                  )}
                </div>
              ) : (
                <div className="space-y-3">
                  <div>
                    <label className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">Meal Name</label>
                    <Input value={manualName} onChange={(e) => setManualName(e.target.value)} placeholder="e.g. Chicken & Rice" className="mt-1 bg-card" />
                  </div>
                  {manualItems.map((item, i) => (
                    <div key={i} className="rounded-2xl bg-card border p-3 space-y-2">
                      <div className="flex items-center gap-2">
                        <Input
                          value={item.name}
                          onChange={(e) => setManualItems(s => s.map((x, j) => j === i ? { ...x, name: e.target.value } : x))}
                          placeholder="Food name"
                          className="bg-background h-9"
                        />
                        {manualItems.length > 1 && (
                          <button onClick={() => setManualItems(s => s.filter((_, j) => j !== i))} className="text-muted-foreground hover:text-destructive p-1">
                            <X className="w-4 h-4" />
                          </button>
                        )}
                      </div>
                      <div className="grid grid-cols-4 gap-2">
                        <ManualNumInput label="kcal" value={item.calories} onChange={(v) => setManualItems(s => s.map((x, j) => j === i ? { ...x, calories: v } : x))} />
                        <ManualNumInput label="P (g)" value={item.proteinG} onChange={(v) => setManualItems(s => s.map((x, j) => j === i ? { ...x, proteinG: v } : x))} />
                        <ManualNumInput label="C (g)" value={item.carbsG} onChange={(v) => setManualItems(s => s.map((x, j) => j === i ? { ...x, carbsG: v } : x))} />
                        <ManualNumInput label="F (g)" value={item.fatG} onChange={(v) => setManualItems(s => s.map((x, j) => j === i ? { ...x, fatG: v } : x))} />
                      </div>
                    </div>
                  ))}
                  <button
                    onClick={() => setManualItems(s => [...s, { name: '', calories: 0, proteinG: 0, carbsG: 0, fatG: 0 }])}
                    className="w-full py-2 rounded-xl border border-dashed border-border text-sm text-muted-foreground hover:text-foreground hover:border-primary/50 flex items-center justify-center gap-1.5"
                  >
                    <Plus className="w-4 h-4" /> Add Item
                  </button>
                  <Button onClick={handleSaveManual} disabled={saveMutation.isPending} className="w-full">
                    {saveMutation.isPending ? 'Saving…' : 'Save Meal'}
                  </Button>
                </div>
              )}
            </div>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  )
}

function Macro({ label, value, color }: { label: string; value: number; color: string }) {
  return (
    <div className="text-center">
      <div className="text-[9px] uppercase tracking-wider text-muted-foreground">{label}</div>
      <div className="text-sm font-bold tabular-nums" style={{ color }}>{Math.round(value * 10) / 10}g</div>
    </div>
  )
}

function ManualNumInput({ label, value, onChange }: { label: string; value: number; onChange: (v: number) => void }) {
  return (
    <div>
      <label className="text-[10px] text-muted-foreground block mb-0.5">{label}</label>
      <input
        type="number"
        value={value || ''}
        onChange={(e) => onChange(parseFloat(e.target.value) || 0)}
        className="w-full bg-background rounded-lg px-2 py-1.5 text-sm font-medium tabular-nums focus:outline-none focus:ring-1 focus:ring-primary"
      />
    </div>
  )
}
