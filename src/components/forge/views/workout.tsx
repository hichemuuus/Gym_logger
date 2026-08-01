'use client'

import { useState, useMemo, useEffect } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { motion, AnimatePresence } from 'framer-motion'
import {
  Dumbbell, Search, Plus, X, Flame, Timer, Trophy,
  ChevronRight, Trash2, Check, TrendingUp, Zap, Save, Filter, Info,
} from 'lucide-react'
import { GlassCard, SectionHeader } from '@/components/forge/card'
import { Counter } from '@/components/forge/motion'
import { useAppStore } from '@/lib/store'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Badge } from '@/components/ui/badge'
import { toast } from 'sonner'

async function fetchJSON<T>(url: string, opts?: RequestInit): Promise<T> {
  const r = await fetch(url, opts)
  if (!r.ok) throw new Error(`fetch ${url} failed: ${r.status}`)
  return r.json() as Promise<T>
}

interface Exercise {
  id: string
  name: string
  primaryMuscles: string[]
  secondaryMuscles: string[]
  equipment: string
  category: string
  difficulty: string
  instructions: string | null
  tips: string | null
  commonMistakes: string | null
  isCompound: boolean
  stats: {
    best1RM: number
    totalVolume: number
    sessions: number
    lastSets: Array<{ weight: number; reps: number; rpe: number | null; date: string; e1rm: number | null }>
  }
}
interface WorkoutSession {
  id: string
  name: string
  split: string
  startedAt: string
  endedAt: string | null
  durationSec: number | null
  totalVolumeKg: number
  totalSets: number
  totalReps: number
  perceivedExertion: number | null
  mood: number | null
  sets: Array<{
    id: string
    exerciseId: string
    setNumber: number
    setType: string
    weightKg: number
    reps: number
    rpe: number | null
    rir: number | null
    volumeKg: number
    estimated1RM: number | null
    isPR: boolean
    exercise: { name: string; primaryMuscles: string }
  }>
}

const SPLITS = [
  { id: 'push', name: 'Push Day', color: 'var(--chart-3)' },
  { id: 'pull', name: 'Pull Day', color: 'var(--chart-2)' },
  { id: 'legs', name: 'Leg Day', color: 'var(--primary)' },
  { id: 'upper', name: 'Upper Body', color: 'var(--chart-5)' },
  { id: 'full_body', name: 'Full Body', color: 'var(--chart-4)' },
  { id: 'custom', name: 'Custom', color: 'var(--muted-foreground)' },
]

export function WorkoutView() {
  const qc = useQueryClient()
  const { draftWorkoutName, draftSplit, draftSets, draftStartedAt, setDraftMeta, addDraftSet, updateDraftSet, removeDraftSet, clearDraft, startRest, bumpData, setView } = useAppStore()
  const [tab, setTab] = useState<'active' | 'history' | 'library'>('active')
  const [showLibrary, setShowLibrary] = useState(false)

  const { data: exercises } = useQuery<{ exercises: Exercise[] }>({ queryKey: ['exercises'], queryFn: () => fetchJSON('/api/exercises') })
  const { data: workouts } = useQuery<{ sessions: WorkoutSession[] }>({ queryKey: ['workouts', 30], queryFn: () => fetchJSON('/api/workouts?range=30') })

  const saveMutation = useMutation({
    mutationFn: (payload: any) => fetchJSON('/api/workouts', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    }),
    onSuccess: (data: any) => {
      toast.success(`Workout saved! +${data.xpGain} XP${data.newStreak ? ` · ${data.newStreak} day streak` : ''}`)
      clearDraft()
      qc.invalidateQueries({ queryKey: ['workouts'] })
      qc.invalidateQueries({ queryKey: ['progress'] })
      qc.invalidateQueries({ queryKey: ['exercises'] })
      qc.invalidateQueries({ queryKey: ['user'] })
      bumpData()
      setTab('history')
    },
    onError: (err: any) => toast.error(err.message ?? 'Failed to save workout'),
  })

  const draftVolume = draftSets.reduce((s, x) => s + x.weightKg * x.reps, 0)
  const draftByExercise = useMemo(() => {
    const map = new Map<string, { exercise: Exercise; sets: typeof draftSets }>()
    for (const s of draftSets) {
      const ex = exercises?.exercises.find(e => e.id === s.exerciseId)
      if (!ex) continue
      if (!map.has(s.exerciseId)) map.set(s.exerciseId, { exercise: ex, sets: [] })
      map.get(s.exerciseId)!.sets.push(s)
    }
    return Array.from(map.values())
  }, [draftSets, exercises])

  const handleSave = () => {
    if (!draftSets.length) {
      toast.error('Add at least one set first')
      return
    }
    saveMutation.mutate({
      name: draftWorkoutName || `${SPLITS.find(s => s.id === draftSplit)?.name ?? 'Workout'}`,
      split: draftSplit,
      sets: draftSets.map(s => ({
        exerciseId: s.exerciseId,
        setNumber: s.setNumber,
        setType: s.setType,
        weightKg: s.weightKg,
        reps: s.reps,
        rpe: s.rpe,
        rir: s.rir,
        restSec: s.restSec,
        completed: s.completed,
      })),
    })
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-end justify-between gap-4 flex-wrap">
        <div>
          <h1 className="text-3xl sm:text-4xl font-bold tracking-tight">Workout</h1>
          <p className="text-sm text-muted-foreground mt-1">Track sets, detect PRs, build strength</p>
        </div>
        <div className="flex gap-2">
          {['active', 'history', 'library'].map(t => (
            <button
              key={t}
              onClick={() => setTab(t as any)}
              className={`px-3 py-1.5 rounded-full text-xs font-medium transition-colors ${tab === t ? 'bg-primary text-primary-foreground' : 'bg-card border text-muted-foreground hover:text-foreground'}`}
            >
              {t === 'active' ? 'Active' : t === 'history' ? 'History' : 'Library'}
            </button>
          ))}
        </div>
      </div>

      <AnimatePresence mode="wait">
        {tab === 'active' && (
          <motion.div key="active" initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -8 }} className="space-y-4">
            {/* Workout meta */}
            <GlassCard variant="glass-strong">
              <div className="flex items-center justify-between gap-3 flex-wrap">
                <div className="flex-1 min-w-[200px]">
                  <label className="text-xs uppercase tracking-wider text-muted-foreground font-semibold">Workout Name</label>
                  <Input
                    value={draftWorkoutName}
                    onChange={(e) => setDraftMeta(e.target.value, draftSplit)}
                    placeholder={`${SPLITS.find(s => s.id === draftSplit)?.name ?? 'Workout'}`}
                    className="mt-1 h-9 bg-transparent border-none px-0 text-lg font-bold focus-visible:ring-0"
                  />
                </div>
                <div className="flex items-center gap-2">
                  {draftStartedAt && (
                    <div className="text-right">
                      <div className="text-xs uppercase tracking-wider text-muted-foreground font-semibold">Duration</div>
                      <DurationClock startedAt={draftStartedAt} />
                    </div>
                  )}
                  <div className="text-right">
                    <div className="text-xs uppercase tracking-wider text-muted-foreground font-semibold">Volume</div>
                    <div className="text-lg font-bold tabular-nums"><Counter value={Math.round(draftVolume)} /> kg</div>
                  </div>
                </div>
              </div>

              {/* Split picker */}
              <div className="flex gap-1.5 mt-4 overflow-x-auto no-scrollbar">
                {SPLITS.map(s => (
                  <button
                    key={s.id}
                    onClick={() => setDraftMeta(draftWorkoutName || s.name, s.id)}
                    className={`px-3 py-1.5 rounded-full text-xs font-medium whitespace-nowrap transition-all ${
                      draftSplit === s.id
                        ? 'text-primary-foreground'
                        : 'bg-secondary text-secondary-foreground hover:bg-secondary/70'
                    }`}
                    style={draftSplit === s.id ? { background: s.color } : undefined}
                  >
                    {s.name}
                  </button>
                ))}
              </div>
            </GlassCard>

            {/* Drafted exercises + sets */}
            {draftByExercise.length === 0 ? (
              <GlassCard className="text-center py-12">
                <Dumbbell className="w-10 h-10 mx-auto text-muted-foreground/50 mb-3" />
                <h3 className="font-semibold mb-1">No exercises added yet</h3>
                <p className="text-sm text-muted-foreground mb-4">Pick from the exercise library to start logging sets</p>
                <Button onClick={() => setShowLibrary(true)}>
                  <Plus className="w-4 h-4 mr-1" /> Add Exercise
                </Button>
              </GlassCard>
            ) : (
              draftByExercise.map(({ exercise, sets }, exIdx) => (
                <ExerciseSetCard
                  key={exercise.id}
                  exercise={exercise}
                  sets={sets}
                  startIdx={draftSets.findIndex(s => s.exerciseId === exercise.id)}
                  onUpdate={updateDraftSet}
                  onRemove={removeDraftSet}
                  onAddSet={() => {
                    const lastSet = sets[sets.length - 1]
                    addDraftSet({
                      exerciseId: exercise.id,
                      exerciseName: exercise.name,
                      setNumber: sets.length + 1,
                      setType: 'working',
                      weightKg: lastSet?.weightKg ?? 20,
                      reps: lastSet?.reps ?? 8,
                      rpe: undefined,
                      rir: undefined,
                      restSec: 120,
                      completed: false,
                    })
                  }}
                  onStartRest={startRest}
                />
              ))
            )}

            {draftByExercise.length > 0 && (
              <div className="flex gap-2 sticky bottom-24 lg:bottom-4 z-20">
                <Button onClick={() => setShowLibrary(true)} variant="outline" className="flex-1 bg-card">
                  <Plus className="w-4 h-4 mr-1" /> Add Exercise
                </Button>
                <Button onClick={handleSave} disabled={saveMutation.isPending} className="flex-1">
                  <Save className="w-4 h-4 mr-1" /> {saveMutation.isPending ? 'Saving…' : 'Finish Workout'}
                </Button>
              </div>
            )}
          </motion.div>
        )}

        {tab === 'history' && (
          <motion.div key="history" initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -8 }} className="space-y-3">
            {workouts?.sessions.length === 0 && (
              <GlassCard className="text-center py-12">
                <p className="text-muted-foreground">No workouts yet</p>
              </GlassCard>
            )}
            {workouts?.sessions.map((w, i) => <WorkoutHistoryCard key={w.id} workout={w} delay={i * 0.04} />)}
          </motion.div>
        )}

        {tab === 'library' && (
          <motion.div key="library" initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -8 }}>
            <ExerciseLibrary exercises={exercises?.exercises ?? []} onPick={(ex) => {
              addDraftSet({
                exerciseId: ex.id,
                exerciseName: ex.name,
                setNumber: 1,
                setType: 'working',
                weightKg: ex.stats.lastSets[0]?.weight ?? 20,
                reps: ex.stats.lastSets[0]?.reps ?? 8,
                restSec: 120,
                completed: false,
              })
              if (!draftStartedAt) {
                useAppStore.setState({ draftStartedAt: Date.now() })
              }
              if (!draftWorkoutName) {
                setDraftMeta(SPLITS.find(s => s.id === draftSplit)?.name ?? 'Workout', draftSplit)
              }
              toast.success(`Added ${ex.name}`)
              setTab('active')
            }} />
          </motion.div>
        )}
      </AnimatePresence>

      {/* Library modal */}
      <AnimatePresence>
        {showLibrary && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 z-50 bg-background/80 backdrop-blur-sm flex items-end sm:items-center justify-center p-0 sm:p-4"
            onClick={() => setShowLibrary(false)}
          >
            <motion.div
              initial={{ y: '100%' }}
              animate={{ y: 0 }}
              exit={{ y: '100%' }}
              transition={{ type: 'spring', stiffness: 400, damping: 32 }}
              className="bg-card w-full sm:max-w-2xl sm:rounded-3xl rounded-t-3xl max-h-[85vh] overflow-hidden flex flex-col"
              onClick={(e) => e.stopPropagation()}
            >
              <div className="p-4 border-b border-border flex items-center justify-between">
                <h3 className="font-bold text-lg">Exercise Library</h3>
                <button onClick={() => setShowLibrary(false)} className="w-8 h-8 rounded-full bg-secondary flex items-center justify-center"><X className="w-4 h-4" /></button>
              </div>
              <div className="flex-1 overflow-y-auto">
                <ExerciseLibrary
                  exercises={exercises?.exercises ?? []}
                  onPick={(ex) => {
                    addDraftSet({
                      exerciseId: ex.id,
                      exerciseName: ex.name,
                      setNumber: 1,
                      setType: 'working',
                      weightKg: ex.stats.lastSets[0]?.weight ?? 20,
                      reps: ex.stats.lastSets[0]?.reps ?? 8,
                      restSec: 120,
                      completed: false,
                    })
                    if (!draftStartedAt) useAppStore.setState({ draftStartedAt: Date.now() })
                    if (!draftWorkoutName) setDraftMeta(SPLITS.find(s => s.id === draftSplit)?.name ?? 'Workout', draftSplit)
                    toast.success(`Added ${ex.name}`)
                    setShowLibrary(false)
                  }}
                />
              </div>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  )
}

function DurationClock({ startedAt }: { startedAt: number }) {
  const [seconds, setSeconds] = useState(0)
  useEffect(() => {
    const update = () => setSeconds(Math.floor((Date.now() - startedAt) / 1000))
    update()
    const id = setInterval(update, 1000)
    return () => clearInterval(id)
  }, [startedAt])
  const mm = Math.floor(seconds / 60)
  const ss = seconds % 60
  return <div className="text-lg font-bold tabular-nums">{mm}:{String(ss).padStart(2, '0')}</div>
}

function ExerciseSetCard({ exercise, sets, startIdx, onUpdate, onRemove, onAddSet, onStartRest }: {
  exercise: Exercise
  sets: Array<any>
  startIdx: number
  onUpdate: (idx: number, patch: any) => void
  onRemove: (idx: number) => void
  onAddSet: () => void
  onStartRest: (sec: number) => void
}) {
  const [showDetails, setShowDetails] = useState(false)
  const bestE1RM = exercise.stats.best1RM
  return (
    <GlassCard>
      <div className="flex items-start justify-between gap-3 mb-3">
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-2 flex-wrap">
            <h3 className="font-bold text-lg truncate">{exercise.name}</h3>
            {exercise.isCompound && <Badge variant="secondary" className="text-[10px]">Compound</Badge>}
            {bestE1RM > 0 && (
              <Badge variant="outline" className="text-[10px] gap-1">
                <Trophy className="w-3 h-3 text-primary" /> PR: {bestE1RM}kg e1RM
              </Badge>
            )}
          </div>
          <div className="flex items-center gap-2 mt-1 text-xs text-muted-foreground flex-wrap">
            <span>{exercise.primaryMuscles.join(', ')}</span>
            <span>·</span>
            <span className="capitalize">{exercise.equipment}</span>
            <span>·</span>
            <span>{exercise.stats.sessions} sessions</span>
          </div>
        </div>
        <button onClick={() => setShowDetails(!showDetails)} className="text-muted-foreground hover:text-foreground p-1.5 rounded-lg hover:bg-accent">
          <Info className="w-4 h-4" />
        </button>
      </div>

      <AnimatePresence>
        {showDetails && (
          <motion.div
            initial={{ height: 0, opacity: 0 }}
            animate={{ height: 'auto', opacity: 1 }}
            exit={{ height: 0, opacity: 0 }}
            className="overflow-hidden"
          >
            <div className="rounded-2xl bg-card border p-3 mb-3 text-sm space-y-2">
              {exercise.instructions && <p><span className="font-semibold">How to:</span> {exercise.instructions}</p>}
              {exercise.tips && <p><span className="font-semibold text-primary">Tip:</span> {exercise.tips}</p>}
              {exercise.commonMistakes && <p><span className="font-semibold text-destructive">Avoid:</span> {exercise.commonMistakes}</p>}
              {exercise.stats.lastSets.length > 0 && (
                <div>
                  <span className="font-semibold">Last session:</span>
                  <div className="flex gap-2 mt-1 flex-wrap">
                    {exercise.stats.lastSets.map((s, i) => (
                      <Badge key={i} variant="outline" className="text-[10px]">{s.weight}kg × {s.reps}{s.rpe ? ` @ RPE ${s.rpe}` : ''}</Badge>
                    ))}
                  </div>
                </div>
              )}
            </div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Set rows */}
      <div className="space-y-1.5">
        <div className="grid grid-cols-12 gap-2 text-[10px] uppercase tracking-wider text-muted-foreground font-semibold px-1">
          <div className="col-span-1">#</div>
          <div className="col-span-3">Weight (kg)</div>
          <div className="col-span-2">Reps</div>
          <div className="col-span-2">RPE</div>
          <div className="col-span-3">Volume</div>
          <div className="col-span-1"></div>
        </div>
        {sets.map((s, i) => {
          const idx = startIdx + i
          const vol = s.weightKg * s.reps
          const e1rm = s.weightKg > 0 ? Math.round(s.weightKg * (1 + s.reps / 30) * 10) / 10 : 0
          const isPR = bestE1RM > 0 && e1rm > bestE1RM
          return (
            <motion.div
              key={i}
              layout
              initial={{ opacity: 0, x: -8 }}
              animate={{ opacity: 1, x: 0 }}
              className={`grid grid-cols-12 gap-2 items-center rounded-xl p-1.5 ${s.completed ? 'bg-primary/5' : 'bg-card'}`}
            >
              <div className="col-span-1 text-sm font-bold text-center">{i + 1}</div>
              <div className="col-span-3">
                <input
                  type="number"
                  value={s.weightKg || ''}
                  onChange={(e) => onUpdate(idx, { weightKg: parseFloat(e.target.value) || 0 })}
                  className="w-full bg-background rounded-lg px-2 py-1.5 text-sm font-medium tabular-nums focus:outline-none focus:ring-1 focus:ring-primary"
                  step="2.5"
                />
              </div>
              <div className="col-span-2">
                <input
                  type="number"
                  value={s.reps || ''}
                  onChange={(e) => onUpdate(idx, { reps: parseInt(e.target.value) || 0 })}
                  className="w-full bg-background rounded-lg px-2 py-1.5 text-sm font-medium tabular-nums focus:outline-none focus:ring-1 focus:ring-primary"
                />
              </div>
              <div className="col-span-2">
                <input
                  type="number"
                  value={s.rpe ?? ''}
                  placeholder="—"
                  onChange={(e) => onUpdate(idx, { rpe: e.target.value ? parseFloat(e.target.value) : undefined })}
                  className="w-full bg-background rounded-lg px-2 py-1.5 text-sm font-medium tabular-nums focus:outline-none focus:ring-1 focus:ring-primary"
                  min="1" max="10" step="0.5"
                />
              </div>
              <div className="col-span-3 flex items-center gap-1.5">
                <span className="text-sm font-medium tabular-nums">{Math.round(vol)}kg</span>
                {isPR && (
                  <Badge variant="default" className="text-[9px] gap-0.5 pulse-ring">
                    <Trophy className="w-2.5 h-2.5" /> PR
                  </Badge>
                )}
              </div>
              <div className="col-span-1 flex items-center justify-end gap-0.5">
                <button
                  onClick={() => {
                    onUpdate(idx, { completed: !s.completed })
                    if (!s.completed) onStartRest(s.restSec ?? 120)
                  }}
                  className={`w-7 h-7 rounded-lg flex items-center justify-center transition-colors ${s.completed ? 'bg-primary text-primary-foreground' : 'bg-secondary text-muted-foreground'}`}
                >
                  <Check className="w-3.5 h-3.5" />
                </button>
                <button onClick={() => onRemove(idx)} className="w-7 h-7 rounded-lg text-muted-foreground hover:text-destructive hover:bg-destructive/10 flex items-center justify-center">
                  <Trash2 className="w-3.5 h-3.5" />
                </button>
              </div>
            </motion.div>
          )
        })}
      </div>

      <button
        onClick={onAddSet}
        className="mt-2 w-full py-2 rounded-xl border border-dashed border-border text-sm text-muted-foreground hover:text-foreground hover:border-primary/50 transition-colors flex items-center justify-center gap-1.5"
      >
        <Plus className="w-4 h-4" /> Add Set
      </button>
    </GlassCard>
  )
}

function WorkoutHistoryCard({ workout, delay }: { workout: WorkoutSession; delay: number }) {
  const [expanded, setExpanded] = useState(false)
  const date = new Date(workout.startedAt)
  const durationMin = workout.durationSec ? Math.round(workout.durationSec / 60) : 0
  return (
    <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay }}>
      <GlassCard hover onClick={() => setExpanded(!expanded)}>
        <div className="flex items-center justify-between gap-3">
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-2 flex-wrap">
              <h3 className="font-bold">{workout.name}</h3>
              <Badge variant="outline" className="text-[10px] capitalize">{workout.split}</Badge>
              {workout.sets.some(s => s.isPR) && (
                <Badge variant="default" className="text-[10px] gap-0.5">
                  <Trophy className="w-2.5 h-2.5" /> PR
                </Badge>
              )}
            </div>
            <div className="text-xs text-muted-foreground mt-1 flex items-center gap-2 flex-wrap">
              <span>{date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}</span>
              <span>·</span>
              <span>{date.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' })}</span>
              {durationMin > 0 && <>
                <span>·</span>
                <span className="flex items-center gap-1"><Timer className="w-3 h-3" /> {durationMin}m</span>
              </>}
            </div>
          </div>
          <div className="text-right">
            <div className="text-xl font-bold tabular-nums"><Counter value={Math.round(workout.totalVolumeKg)} /></div>
            <div className="text-[10px] text-muted-foreground">kg volume</div>
          </div>
          <ChevronRight className={`w-4 h-4 text-muted-foreground transition-transform ${expanded ? 'rotate-90' : ''}`} />
        </div>
        <AnimatePresence>
          {expanded && (
            <motion.div
              initial={{ height: 0, opacity: 0 }}
              animate={{ height: 'auto', opacity: 1 }}
              exit={{ height: 0, opacity: 0 }}
              className="overflow-hidden"
            >
              <div className="mt-3 pt-3 border-t border-border/50 space-y-2">
                {Object.entries(
                  workout.sets.reduce((acc, s) => {
                    if (!acc[s.exercise.name]) acc[s.exercise.name] = []
                    acc[s.exercise.name].push(s)
                    return acc
                  }, {} as Record<string, typeof workout.sets>)
                ).map(([name, sets]) => (
                  <div key={name} className="rounded-xl bg-card border p-2.5">
                    <div className="flex items-center justify-between mb-1.5">
                      <span className="font-medium text-sm">{name}</span>
                      <span className="text-xs text-muted-foreground">{sets.length} sets</span>
                    </div>
                    <div className="flex gap-1 flex-wrap">
                      {sets.map((s, i) => (
                        <Badge key={i} variant="outline" className="text-[10px] gap-1">
                          {s.weightKg}×{s.reps}
                          {s.isPR && <Trophy className="w-2.5 h-2.5 text-primary" />}
                          {s.rpe && <span className="text-muted-foreground">@{s.rpe}</span>}
                        </Badge>
                      ))}
                    </div>
                  </div>
                ))}
              </div>
            </motion.div>
          )}
        </AnimatePresence>
      </GlassCard>
    </motion.div>
  )
}

function ExerciseLibrary({ exercises, onPick }: { exercises: Exercise[]; onPick: (ex: Exercise) => void }) {
  const [q, setQ] = useState('')
  const [muscleFilter, setMuscleFilter] = useState<string>('all')

  const muscles = useMemo(() => {
    const set = new Set<string>()
    exercises.forEach(e => e.primaryMuscles.forEach(m => set.add(m)))
    return ['all', ...Array.from(set).sort()]
  }, [exercises])

  const filtered = exercises.filter(e => {
    if (muscleFilter !== 'all' && !e.primaryMuscles.includes(muscleFilter)) return false
    if (q && !e.name.toLowerCase().includes(q.toLowerCase())) return false
    return true
  })

  return (
    <div className="p-4 space-y-3">
      <div className="relative">
        <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
        <Input
          value={q}
          onChange={(e) => setQ(e.target.value)}
          placeholder="Search exercises…"
          className="pl-9 bg-card"
        />
      </div>
      <div className="flex gap-1.5 overflow-x-auto no-scrollbar">
        {muscles.map(m => (
          <button
            key={m}
            onClick={() => setMuscleFilter(m)}
            className={`px-2.5 py-1 rounded-full text-xs font-medium whitespace-nowrap capitalize transition-colors ${muscleFilter === m ? 'bg-primary text-primary-foreground' : 'bg-secondary text-secondary-foreground'}`}
          >
            {m}
          </button>
        ))}
      </div>
      <div className="space-y-2">
        {filtered.map(ex => (
          <button
            key={ex.id}
            onClick={() => onPick(ex)}
            className="w-full text-left rounded-2xl bg-card border p-3 hover:border-primary/40 transition-colors flex items-center justify-between gap-3"
          >
            <div className="flex-1 min-w-0">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="font-medium text-sm">{ex.name}</span>
                {ex.isCompound && <Badge variant="secondary" className="text-[9px]">Compound</Badge>}
              </div>
              <div className="text-xs text-muted-foreground mt-0.5 capitalize">
                {ex.primaryMuscles.join(', ')} · {ex.equipment} · {ex.difficulty}
              </div>
            </div>
            <div className="text-right">
              {ex.stats.best1RM > 0 && (
                <>
                  <div className="text-sm font-bold tabular-nums">{ex.stats.best1RM}kg</div>
                  <div className="text-[10px] text-muted-foreground">best e1RM</div>
                </>
              )}
            </div>
            <Plus className="w-4 h-4 text-primary shrink-0" />
          </button>
        ))}
      </div>
    </div>
  )
}
