'use client'

import { useEffect } from 'react'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { AnimatePresence, motion } from 'framer-motion'
import { useTheme } from 'next-themes'
import { Sidebar, BottomNav, TopBar, RestTimerOverlay } from '@/components/forge/shell'
import { LoginView } from '@/components/forge/login'
import { useAppStore } from '@/lib/store'
import { DashboardView } from '@/components/forge/views/dashboard'
import { WorkoutView } from '@/components/forge/views/workout'
import { NutritionView } from '@/components/forge/views/nutrition'
import { ProgressView } from '@/components/forge/views/progress'
import { PhysiqueView } from '@/components/forge/views/physique'
import { CoachView } from '@/components/forge/views/coach'
import { AchievementsView } from '@/components/forge/views/achievements'
import { SettingsView } from '@/components/forge/views/settings'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 30 * 1000,
      refetchOnWindowFocus: false,
      retry: 1,
    },
  },
})

function AppShell() {
  const { view } = useAppStore()
  const { setTheme } = useTheme()

  // Apply theme from store on mount and whenever it changes
  useEffect(() => {
    const { theme } = useAppStore.getState()
    setTheme(theme)
    const unsub = useAppStore.subscribe((s, prev) => {
      if (s.theme !== prev.theme) setTheme(s.theme)
    })
    return unsub
  }, [setTheme])

  // Scroll to top on view change
  useEffect(() => {
    document.querySelector('main')?.scrollTo({ top: 0, behavior: 'smooth' })
  }, [view])

  return (
    <div className="bg-mesh min-h-screen flex">
      <Sidebar />
      <div className="flex-1 flex flex-col min-w-0">
        <TopBar />
        <main className="flex-1 overflow-y-auto pb-28 lg:pb-8 px-4 sm:px-6 lg:px-8 pt-4 lg:pt-8 max-w-[1400px] w-full mx-auto">
          <AnimatePresence mode="wait">
            <motion.div
              key={view}
              initial={{ opacity: 0, y: 8 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -8 }}
              transition={{ duration: 0.25, ease: [0.22, 1, 0.36, 1] }}
            >
              {view === 'dashboard' && <DashboardView />}
              {view === 'workout' && <WorkoutView />}
              {view === 'nutrition' && <NutritionView />}
              {view === 'progress' && <ProgressView />}
              {view === 'physique' && <PhysiqueView />}
              {view === 'coach' && <CoachView />}
              {view === 'achievements' && <AchievementsView />}
              {view === 'settings' && <SettingsView />}
            </motion.div>
          </AnimatePresence>
        </main>
      </div>
      <BottomNav />
      <RestTimerOverlay />
    </div>
  )
}

export default function Home() {
  const token = useAppStore((s) => s.token)

  if (!token) return <LoginView />

  return (
    <QueryClientProvider client={queryClient}>
      <AppShell />
    </QueryClientProvider>
  )
}
