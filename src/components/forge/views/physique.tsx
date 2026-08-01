'use client'

import { useState, useRef } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { motion, AnimatePresence } from 'framer-motion'
import {
  Camera, Plus, X, Loader2, Sparkles, AlertCircle,
  TrendingDown, Activity, Shield, Upload,
} from 'lucide-react'
import { GlassCard, SectionHeader } from '@/components/forge/card'
import { Counter, BarProgress } from '@/components/forge/motion'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { toast } from 'sonner'

async function fetchJSON<T>(url: string, opts?: RequestInit): Promise<T> {
  const r = await fetch(url, opts)
  if (!r.ok) throw new Error(`fetch ${url} failed`)
  return r.json() as Promise<T>
}

interface PhysiquePhoto {
  id: string
  pose: string
  imageUrl: string
  takenAt: string
  estimatedBodyFatPct: number | null
  estimatedWaistCm: number | null
  shoulderToWaistRatio: number | null
  muscleFullnessScore: number | null
  fatDistributionScore: number | null
  symmetryScore: number | null
  aiConfidence: number | null
  aiAnalysis: string | null
}
interface BodyMeasurement {
  id: string
  measuredAt: string
  weightKg: number | null
  bodyFatPct: number | null
  muscleMassKg: number | null
  waistCm: number | null
  hipCm: number | null
  chestCm: number | null
  armCm: number | null
  thighCm: number | null
  neckCm: number | null
  shouldersCm: number | null
}

interface PhysiqueAnalysis {
  estimatedBodyFatPct: number
  estimatedWaistCm: number
  shoulderToWaistRatio: number
  muscleFullnessScore: number
  fatDistributionScore: number
  symmetryScore: number
  visibleMuscleGroups: string[]
  aiConfidence: number
  analysis: string
  limitations: string[]
}

const POSES = [
  { id: 'front', label: 'Front' },
  { id: 'side', label: 'Side' },
  { id: 'back', label: 'Back' },
]

export function PhysiqueView() {
  const qc = useQueryClient()
  const [showAdd, setShowAdd] = useState(false)
  const [selectedPhoto, setSelectedPhoto] = useState<PhysiquePhoto | null>(null)

  const { data } = useQuery<{ photos: PhysiquePhoto[]; measurements: BodyMeasurement[] }>({
    queryKey: ['physique'],
    queryFn: () => fetchJSON('/api/physique'),
  })

  const photos = data?.photos ?? []
  const measurements = data?.measurements ?? []

  // Group by date
  const grouped = photos.reduce((acc, p) => {
    const date = p.takenAt.slice(0, 10)
    if (!acc[date]) acc[date] = []
    acc[date].push(p)
    return acc
  }, {} as Record<string, PhysiquePhoto[]>)
  const dates = Object.keys(grouped).sort((a, b) => b.localeCompare(a))

  // Latest measurements
  const latest = measurements[0]
  const first = measurements[measurements.length - 1]

  return (
    <div className="space-y-6">
      <div className="flex items-end justify-between gap-4 flex-wrap">
        <div>
          <h1 className="text-3xl sm:text-4xl font-bold tracking-tight">Physique</h1>
          <p className="text-sm text-muted-foreground mt-1">Mirror photos · AI body analysis · measurements</p>
        </div>
        <Button onClick={() => setShowAdd(true)}>
          <Camera className="w-4 h-4 mr-1" /> New Photo
        </Button>
      </div>

      {/* Latest stats */}
      {latest && (
        <GlassCard variant="glass-strong" delay={0.05}>
          <SectionHeader title="Latest Body Stats" subtitle={new Date(latest.measuredAt).toLocaleDateString('en-US', { month: 'long', day: 'numeric', year: 'numeric' })} />
          <div className="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-6 gap-3">
            <StatBox label="Weight" value={latest.weightKg} unit="kg" prev={first?.weightKg} icon={TrendingDown} color="var(--primary)" />
            <StatBox label="Body Fat" value={latest.bodyFatPct} unit="%" prev={first?.bodyFatPct} icon={Activity} color="var(--chart-3)" />
            <StatBox label="Muscle Mass" value={latest.muscleMassKg} unit="kg" prev={first?.muscleMassKg} icon={Activity} color="var(--chart-2)" />
            <StatBox label="Waist" value={latest.waistCm} unit="cm" prev={first?.waistCm} icon={TrendingDown} color="var(--chart-4)" />
            <StatBox label="Chest" value={latest.chestCm} unit="cm" prev={first?.chestCm} icon={Activity} color="var(--chart-5)" />
            <StatBox label="Arm" value={latest.armCm} unit="cm" prev={first?.armCm} icon={Activity} color="var(--primary)" />
          </div>
        </GlassCard>
      )}

      {/* Photo timeline */}
      <div>
        <SectionHeader title="Photo Timeline" subtitle={`${photos.length} photos across ${dates.length} sessions`} />
        {photos.length === 0 ? (
          <GlassCard className="text-center py-12">
            <Camera className="w-10 h-10 mx-auto text-muted-foreground/50 mb-3" />
            <h3 className="font-semibold mb-1">No physique photos yet</h3>
            <p className="text-sm text-muted-foreground mb-4">Take your first photo to start tracking visual progress</p>
            <Button onClick={() => setShowAdd(true)}>
              <Plus className="w-4 h-4 mr-1" /> Add First Photo
            </Button>
          </GlassCard>
        ) : (
          <div className="space-y-4">
            {dates.map((date, di) => (
              <motion.div
                key={date}
                initial={{ opacity: 0, y: 8 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: di * 0.05 }}
              >
                <div className="text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">
                  {new Date(date).toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' })}
                </div>
                <div className="grid grid-cols-3 gap-3">
                  {POSES.map(pose => {
                    const photo = grouped[date].find(p => p.pose === pose.id)
                    return (
                      <GlassCard key={pose.id} className="!p-2" hover={!!photo} onClick={() => photo && setSelectedPhoto(photo)}>
                        <div className="aspect-[3/4] rounded-2xl overflow-hidden bg-card border flex items-center justify-center">
                          {photo ? (
                            <img src={photo.imageUrl} alt={`${pose.label} pose`} className="w-full h-full object-cover" />
                          ) : (
                            <div className="text-center">
                              <div className="text-[10px] uppercase tracking-wider text-muted-foreground/60">{pose.label}</div>
                              <div className="text-[10px] text-muted-foreground/40 mt-1">—</div>
                            </div>
                          )}
                        </div>
                        <div className="mt-1.5 flex items-center justify-between px-1">
                          <span className="text-[10px] uppercase tracking-wider text-muted-foreground">{pose.label}</span>
                          {photo?.aiConfidence !== null && photo?.aiConfidence !== undefined && (
                            <Badge variant="outline" className="text-[9px]">{Math.round(photo.aiConfidence * 100)}%</Badge>
                          )}
                        </div>
                      </GlassCard>
                    )
                  })}
                </div>
              </motion.div>
            ))}
          </div>
        )}
      </div>

      <AddPhysiqueSheet open={showAdd} onOpenChange={setShowAdd} onLogged={() => qc.invalidateQueries({ queryKey: ['physique'] })} />

      <PhotoDetailSheet photo={selectedPhoto} onClose={() => setSelectedPhoto(null)} />
    </div>
  )
}

function StatBox({ label, value, unit, prev, icon: Icon, color }: {
  label: string
  value: number | null
  unit: string
  prev?: number | null
  icon: React.ComponentType<{ className?: string; style?: React.CSSProperties }>
  color: string
}) {
  const diff = value !== null && prev !== null && prev !== undefined ? value - prev : null
  const positive = diff !== null ? diff < 0 : false  // For body metrics, decrease is generally positive
  return (
    <div className="rounded-2xl bg-card border p-3">
      <div className="flex items-center justify-between mb-1.5">
        <span className="text-[10px] uppercase tracking-wider text-muted-foreground font-semibold">{label}</span>
        <Icon className="w-3.5 h-3.5" style={{ color }} />
      </div>
      <div className="text-lg font-bold tabular-nums">
        {value !== null ? <Counter value={value} decimals={1} /> : '—'}
        {value !== null && <span className="text-xs text-muted-foreground ml-1 font-normal">{unit}</span>}
      </div>
      {diff !== null && diff !== 0 && (
        <div className={`text-[10px] font-medium ${positive ? 'text-primary' : 'text-destructive'}`}>
          {diff > 0 ? '+' : ''}{diff.toFixed(1)}{unit}
        </div>
      )}
    </div>
  )
}

function AddPhysiqueSheet({ open, onOpenChange, onLogged }: {
  open: boolean
  onOpenChange: (v: boolean) => void
  onLogged: () => void
}) {
  const [pose, setPose] = useState('front')
  const [image, setImage] = useState<string | null>(null)
  const [analyzing, setAnalyzing] = useState(false)
  const [result, setResult] = useState<PhysiqueAnalysis | null>(null)
  const fileRef = useRef<HTMLInputElement>(null)

  const analyzeMutation = useMutation({
    mutationFn: async (base64: string) => {
      const r = await fetch('/api/ai/physique', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ imageBase64: base64, pose }),
      })
      if (!r.ok) throw new Error('AI analysis failed')
      return r.json() as Promise<{ result: PhysiqueAnalysis }>
    },
    onSuccess: (data) => {
      setResult(data.result)
      toast.success('Analysis complete')
    },
    onError: (err: any) => toast.error(err.message ?? 'Analysis failed'),
  })

  const saveMutation = useMutation({
    mutationFn: async (payload: any) => {
      const r = await fetch('/api/physique', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      })
      if (!r.ok) throw new Error('Failed to save')
      return r.json()
    },
    onSuccess: () => {
      toast.success('Physique photo saved! +50 XP')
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
      analyzeMutation.mutate(base64)
    }
    reader.readAsDataURL(file)
  }

  const handleClose = () => {
    setImage(null)
    setResult(null)
    setAnalyzing(false)
    onOpenChange(false)
  }

  const handleSave = () => {
    if (!result) return
    saveMutation.mutate({
      pose,
      imageUrl: image,
      estimatedBodyFatPct: result.estimatedBodyFatPct,
      estimatedWaistCm: result.estimatedWaistCm,
      shoulderToWaistRatio: result.shoulderToWaistRatio,
      muscleFullnessScore: result.muscleFullnessScore,
      fatDistributionScore: result.fatDistributionScore,
      symmetryScore: result.symmetryScore,
      aiConfidence: result.aiConfidence,
      aiAnalysis: result.analysis,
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
              <h3 className="font-bold text-lg">New Physique Photo</h3>
              <button onClick={handleClose} className="w-8 h-8 rounded-full bg-secondary flex items-center justify-center"><X className="w-4 h-4" /></button>
            </div>

            <div className="px-4 pt-4">
              <div className="flex gap-1.5">
                {POSES.map(p => (
                  <button
                    key={p.id}
                    onClick={() => setPose(p.id)}
                    className={`flex-1 py-2 rounded-xl text-sm font-medium transition-colors ${pose === p.id ? 'bg-primary text-primary-foreground' : 'bg-secondary text-muted-foreground'}`}
                  >
                    {p.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="flex-1 overflow-y-auto p-4">
              {!image && (
                <button
                  onClick={() => fileRef.current?.click()}
                  className="w-full rounded-3xl border-2 border-dashed border-border py-12 flex flex-col items-center gap-3 hover:border-primary/50 transition-colors"
                >
                  <div className="w-14 h-14 rounded-2xl bg-primary/15 flex items-center justify-center">
                    <Camera className="w-7 h-7 text-primary" />
                  </div>
                  <div className="text-center">
                    <div className="font-semibold">Take or upload photo</div>
                    <div className="text-xs text-muted-foreground mt-0.5">AI will estimate body fat, waist, symmetry</div>
                  </div>
                </button>
              )}
              <input
                ref={fileRef}
                type="file"
                accept="image/*"
                capture="user"
                className="hidden"
                onChange={(e) => {
                  const f = e.target.files?.[0]
                  if (f) handleFile(f)
                }}
              />

              {image && (
                <div className="space-y-3">
                  <div className="rounded-2xl overflow-hidden border">
                    <img src={image} alt="Physique" className="w-full max-h-80 object-contain bg-black" />
                  </div>

                  {analyzing && !result && (
                    <div className="flex items-center justify-center py-6 gap-2 text-sm text-muted-foreground">
                      <Loader2 className="w-4 h-4 animate-spin text-primary" />
                      <span>Analyzing physique…</span>
                    </div>
                  )}

                  {result && (
                    <div className="space-y-3">
                      <div className="flex items-center gap-2">
                        <Sparkles className="w-4 h-4 text-primary" />
                        <span className="text-sm font-medium">AI Analysis</span>
                        <Badge variant="outline" className="ml-auto text-[10px]">{Math.round(result.aiConfidence * 100)}% confidence</Badge>
                      </div>

                      <div className="rounded-2xl bg-card border p-3">
                        <p className="text-sm leading-relaxed">{result.analysis}</p>
                      </div>

                      <div className="grid grid-cols-2 gap-2">
                        <ScoreBox label="Body Fat" value={result.estimatedBodyFatPct} unit="%" color="var(--chart-3)" />
                        <ScoreBox label="Waist" value={result.estimatedWaistCm} unit="cm" color="var(--chart-4)" />
                        <ScoreBox label="Shoulder:Waist" value={result.shoulderToWaistRatio} color="var(--chart-5)" decimals={2} />
                        <ScoreBox label="Symmetry" value={result.symmetryScore} unit="/100" color="var(--primary)" />
                      </div>

                      <div className="space-y-2">
                        <ScoreBar label="Muscle Fullness" value={result.muscleFullnessScore} color="var(--primary)" />
                        <ScoreBar label="Fat Distribution" value={result.fatDistributionScore} color="var(--chart-3)" />
                      </div>

                      {result.visibleMuscleGroups.length > 0 && (
                        <div>
                          <div className="text-xs uppercase tracking-wider text-muted-foreground font-semibold mb-1.5">Visible muscle groups</div>
                          <div className="flex gap-1 flex-wrap">
                            {result.visibleMuscleGroups.map((m, i) => (
                              <Badge key={i} variant="secondary" className="text-[10px]">{m}</Badge>
                            ))}
                          </div>
                        </div>
                      )}

                      <div className="rounded-2xl bg-amber-500/10 border border-amber-500/30 p-3 flex items-start gap-2">
                        <AlertCircle className="w-4 h-4 text-amber-500 mt-0.5 shrink-0" />
                        <div>
                          <div className="text-xs font-medium text-amber-500">Limitations</div>
                          <ul className="text-[11px] mt-1 space-y-0.5 text-amber-500/80">
                            {result.limitations.map((l, i) => <li key={i}>• {l}</li>)}
                          </ul>
                        </div>
                      </div>

                      <Button onClick={handleSave} disabled={saveMutation.isPending} className="w-full">
                        {saveMutation.isPending ? 'Saving…' : 'Save Photo'}
                      </Button>
                    </div>
                  )}
                </div>
              )}
            </div>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  )
}

function ScoreBox({ label, value, unit, color, decimals = 1 }: { label: string; value: number; unit?: string; color: string; decimals?: number }) {
  return (
    <div className="rounded-2xl bg-card border p-3">
      <div className="text-[10px] uppercase tracking-wider text-muted-foreground font-semibold mb-1">{label}</div>
      <div className="text-lg font-bold tabular-nums" style={{ color }}>
        <Counter value={value} decimals={decimals} />
        {unit && <span className="text-xs text-muted-foreground ml-1 font-normal">{unit}</span>}
      </div>
    </div>
  )
}

function ScoreBar({ label, value, color }: { label: string; value: number; color: string }) {
  return (
    <div>
      <div className="flex items-center justify-between text-xs mb-1">
        <span className="text-muted-foreground">{label}</span>
        <span className="font-bold tabular-nums">{Math.round(value)}/100</span>
      </div>
      <BarProgress value={value / 100} color={color} height={6} />
    </div>
  )
}

function PhotoDetailSheet({ photo, onClose }: { photo: PhysiquePhoto | null; onClose: () => void }) {
  return (
    <AnimatePresence>
      {photo && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          className="fixed inset-0 z-50 bg-background/95 backdrop-blur-sm flex items-end sm:items-center justify-center p-0 sm:p-4"
          onClick={onClose}
        >
          <motion.div
            initial={{ y: '100%' }}
            animate={{ y: 0 }}
            exit={{ y: '100%' }}
            transition={{ type: 'spring', stiffness: 400, damping: 32 }}
            className="bg-card w-full sm:max-w-md sm:rounded-3xl rounded-t-3xl max-h-[92vh] overflow-hidden flex flex-col"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="p-4 border-b border-border flex items-center justify-between">
              <div>
                <h3 className="font-bold text-lg capitalize">{photo.pose} View</h3>
                <div className="text-xs text-muted-foreground">{new Date(photo.takenAt).toLocaleDateString('en-US', { month: 'long', day: 'numeric', year: 'numeric' })}</div>
              </div>
              <button onClick={onClose} className="w-8 h-8 rounded-full bg-secondary flex items-center justify-center"><X className="w-4 h-4" /></button>
            </div>
            <div className="flex-1 overflow-y-auto">
              <img src={photo.imageUrl} alt={photo.pose} className="w-full" />
              <div className="p-4 space-y-3">
                {photo.aiAnalysis && (
                  <div className="rounded-2xl bg-accent/40 border border-accent p-3">
                    <div className="flex items-center gap-2 mb-1.5">
                      <Sparkles className="w-4 h-4 text-primary" />
                      <span className="text-sm font-medium">AI Analysis</span>
                      {photo.aiConfidence !== null && (
                        <Badge variant="outline" className="ml-auto text-[10px]">{Math.round(photo.aiConfidence * 100)}%</Badge>
                      )}
                    </div>
                    <p className="text-sm">{photo.aiAnalysis}</p>
                  </div>
                )}
                <div className="grid grid-cols-2 gap-2">
                  {photo.estimatedBodyFatPct !== null && <ScoreBox label="Body Fat" value={photo.estimatedBodyFatPct} unit="%" color="var(--chart-3)" />}
                  {photo.estimatedWaistCm !== null && <ScoreBox label="Waist" value={photo.estimatedWaistCm} unit="cm" color="var(--chart-4)" />}
                  {photo.shoulderToWaistRatio !== null && <ScoreBox label="S:W Ratio" value={photo.shoulderToWaistRatio} color="var(--chart-5)" decimals={2} />}
                  {photo.symmetryScore !== null && <ScoreBox label="Symmetry" value={photo.symmetryScore} unit="/100" color="var(--primary)" />}
                </div>
                {photo.muscleFullnessScore !== null && (
                  <ScoreBar label="Muscle Fullness" value={photo.muscleFullnessScore} color="var(--primary)" />
                )}
                {photo.fatDistributionScore !== null && (
                  <ScoreBar label="Fat Distribution" value={photo.fatDistributionScore} color="var(--chart-3)" />
                )}
              </div>
            </div>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  )
}
