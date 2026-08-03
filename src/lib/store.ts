/**
 * Global app store — view router, theme, water tracking, active workout draft.
 * Persisted to localStorage for offline-first feel.
 */
import { create } from 'zustand'
import { persist } from 'zustand/middleware'

export type ViewKey =
  | 'dashboard'
  | 'workout'
  | 'nutrition'
  | 'progress'
  | 'physique'
  | 'coach'
  | 'achievements'
  | 'settings'

interface DraftSet {
  exerciseId: string
  exerciseName: string
  setNumber: number
  setType: string
  weightKg: number
  reps: number
  rpe?: number
  rir?: number
  restSec?: number
  completed: boolean
}

interface AppState {
  // Authentication — JWT returned by POST /api/auth/login|register.
  token: string | null
  setToken: (t: string | null) => void

  // View routing
  view: ViewKey
  setView: (v: ViewKey) => void

  // Theme
  theme: 'dark' | 'light'
  setTheme: (t: 'dark' | 'light') => void

  // Water tracking (today)
  waterMl: number
  waterTargetMl: number
  addWater: (ml: number) => void
  setWater: (ml: number) => void

  // Active workout draft
  draftWorkoutName: string
  draftSplit: string
  draftSets: DraftSet[]
  draftStartedAt: number | null
  restEndsAt: number | null
  setDraftMeta: (name: string, split: string) => void
  addDraftSet: (s: DraftSet) => void
  updateDraftSet: (idx: number, patch: Partial<DraftSet>) => void
  removeDraftSet: (idx: number) => void
  clearDraft: () => void
  startRest: (seconds: number) => void
  cancelRest: () => void

  // Bump version when mutations happen so views refetch
  dataVersion: number
  bumpData: () => void
}

export const useAppStore = create<AppState>()(
  persist(
    (set) => ({
      token: null,
      setToken: (t) => set({ token: t }),

      view: 'dashboard',
      setView: (v) => set({ view: v }),

      theme: 'dark',
      setTheme: (t) => set({ theme: t }),

      waterMl: 0,
      waterTargetMl: 3500,
      addWater: (ml) => set((s) => ({ waterMl: Math.max(0, s.waterMl + ml) })),
      setWater: (ml) => set({ waterMl: ml }),

      draftWorkoutName: '',
      draftSplit: 'custom',
      draftSets: [],
      draftStartedAt: null,
      restEndsAt: null,
      setDraftMeta: (name, split) => set({ draftWorkoutName: name, draftSplit: split }),
      addDraftSet: (s) => set((st) => ({ draftSets: [...st.draftSets, s] })),
      updateDraftSet: (idx, patch) =>
        set((st) => ({
          draftSets: st.draftSets.map((x, i) => (i === idx ? { ...x, ...patch } : x)),
        })),
      removeDraftSet: (idx) =>
        set((st) => ({ draftSets: st.draftSets.filter((_, i) => i !== idx) })),
      clearDraft: () => set({ draftWorkoutName: '', draftSplit: 'custom', draftSets: [], draftStartedAt: null }),
      startRest: (seconds) => set({ restEndsAt: Date.now() + seconds * 1000 }),
      cancelRest: () => set({ restEndsAt: null }),

      dataVersion: 0,
      bumpData: () => set((s) => ({ dataVersion: s.dataVersion + 1 })),
    }),
    {
      name: 'forge-app',
      partialize: (s) => ({
        token: s.token,
        theme: s.theme,
        waterMl: s.waterMl,
        waterTargetMl: s.waterTargetMl,
        draftWorkoutName: s.draftWorkoutName,
        draftSplit: s.draftSplit,
        draftSets: s.draftSets,
        draftStartedAt: s.draftStartedAt,
      }),
    }
  )
)
