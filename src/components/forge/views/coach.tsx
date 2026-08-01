'use client'

import { useState, useRef, useEffect } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { motion, AnimatePresence } from 'framer-motion'
import { Sparkles, Send, Plus, MessageSquare, Loader2, Zap, Apple, Dumbbell, Moon, TrendingUp } from 'lucide-react'
import { GlassCard } from '@/components/forge/card'
import { Button } from '@/components/ui/button'
import { toast } from 'sonner'
import ReactMarkdown from 'react-markdown'

async function fetchJSON<T>(url: string, opts?: RequestInit): Promise<T> {
  const r = await fetch(url, opts)
  if (!r.ok) throw new Error(`fetch ${url} failed`)
  return r.json() as Promise<T>
}

interface CoachMessage {
  id: string
  role: 'user' | 'assistant'
  content: string
  insights?: string | null
  createdAt: string
}
interface CoachThread {
  id: string
  title: string
  messages: CoachMessage[]
}

const SUGGESTIONS = [
  { icon: Dumbbell, label: 'Plan my next workout', prompt: 'Plan my next workout based on my recent training. What should I focus on?' },
  { icon: Apple, label: 'Analyze my nutrition', prompt: 'How is my nutrition looking? Any gaps or improvements to make?' },
  { icon: TrendingUp, label: 'Am I plateauing?', prompt: 'Am I plateauing on any lifts? What should I do about it?' },
  { icon: Moon, label: 'Recovery advice', prompt: 'How is my recovery? What can I improve?' },
]

export function CoachView() {
  const qc = useQueryClient()
  const [input, setInput] = useState('')
  const scrollRef = useRef<HTMLDivElement>(null)

  // Fetch first thread
  const { data: threadsData } = useQuery<{ threads: CoachThread[] }>({
    queryKey: ['coach-threads'],
    queryFn: () => fetchJSON('/api/coach'),
  })
  const threadId = threadsData?.threads?.[0]?.id
  const { data: threadData } = useQuery<{ thread: CoachThread }>({
    queryKey: ['coach-thread', threadId],
    queryFn: () => fetchJSON(`/api/coach?threadId=${threadId}`),
    enabled: !!threadId,
  })

  const messages = threadData?.thread?.messages ?? []

  // Optimistic message — show user input immediately
  const [optimisticMsg, setOptimisticMsg] = useState<string | null>(null)
  const sendMutation = useMutation({
    mutationFn: async (payload: { threadId: string; message: string }) => {
      const r = await fetch('/api/ai/coach', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      })
      if (!r.ok) throw new Error('Coach failed')
      return r.json() as Promise<{ reply: string; insights?: any }>
    },
    onMutate: (vars) => {
      setOptimisticMsg(vars.message)
      setInput('')
    },
    onSettled: () => {
      setOptimisticMsg(null)
    },
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['coach-thread', threadId] })
    },
    onError: (err: any) => toast.error(err.message ?? 'Coach failed'),
  })

  useEffect(() => {
    scrollRef.current?.scrollTo({ top: scrollRef.current.scrollHeight, behavior: 'smooth' })
  }, [messages.length, optimisticMsg, sendMutation.isPending])

  const handleSend = (text?: string) => {
    const msg = (text ?? input).trim()
    if (!msg || !threadId) return
    setOptimisticMsg(msg)
    sendMutation.mutate({ threadId, message: msg })
  }

  return (
    <div className="flex flex-col h-[calc(100vh-180px)] lg:h-[calc(100vh-64px)]">
      {/* Header */}
      <div className="flex items-center justify-between gap-4 mb-4">
        <div className="flex items-center gap-3">
          <div className="relative w-10 h-10 rounded-2xl bg-gradient-to-br from-primary to-chart-5 flex items-center justify-center">
            <Sparkles className="w-5 h-5 text-primary-foreground" />
          </div>
          <div>
            <h1 className="text-xl font-bold tracking-tight">AI Coach</h1>
            <div className="text-xs text-muted-foreground flex items-center gap-1.5">
              <span className="w-1.5 h-1.5 rounded-full bg-primary animate-pulse" />
              {threadData?.thread?.title ?? 'Loading…'}
            </div>
          </div>
        </div>
      </div>

      {/* Messages */}
      <div ref={scrollRef} className="flex-1 overflow-y-auto space-y-3 pb-4 no-scrollbar">
        <AnimatePresence>
          {messages.map((m, i) => (
            <MessageBubble key={m.id || i} message={m} delay={i === messages.length - 1 ? 0 : 0} />
          ))}
        </AnimatePresence>

        {optimisticMsg && (
          <MessageBubble
            message={{ id: 'optimistic', role: 'user', content: optimisticMsg, createdAt: new Date().toISOString() }}
            isOptimistic
          />
        )}

        {sendMutation.isPending && (
          <div className="flex gap-2 max-w-[80%]">
            <div className="w-8 h-8 rounded-xl bg-gradient-to-br from-primary to-chart-5 flex items-center justify-center shrink-0">
              <Sparkles className="w-4 h-4 text-primary-foreground" />
            </div>
            <div className="rounded-2xl bg-card border px-4 py-3 flex items-center gap-2">
              <Loader2 className="w-4 h-4 animate-spin text-primary" />
              <span className="text-sm text-muted-foreground">Thinking…</span>
            </div>
          </div>
        )}

        {messages.length <= 1 && !sendMutation.isPending && (
          <div className="pt-4">
            <div className="text-xs uppercase tracking-wider text-muted-foreground font-semibold mb-2">Suggested questions</div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
              {SUGGESTIONS.map(s => (
                <button
                  key={s.label}
                  onClick={() => handleSend(s.prompt)}
                  className="rounded-2xl bg-card border p-3 text-left hover:border-primary/40 transition-colors flex items-center gap-2"
                >
                  <div className="w-8 h-8 rounded-xl bg-primary/15 flex items-center justify-center shrink-0">
                    <s.icon className="w-4 h-4 text-primary" />
                  </div>
                  <span className="text-sm font-medium">{s.label}</span>
                </button>
              ))}
            </div>
          </div>
        )}
      </div>

      {/* Composer */}
      <div className="pt-3 border-t border-border">
        <div className="flex gap-2 items-end">
          <div className="flex-1 relative">
            <textarea
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === 'Enter' && !e.shiftKey) {
                  e.preventDefault()
                  handleSend()
                }
              }}
              placeholder="Ask your coach anything…"
              rows={1}
              className="w-full resize-none rounded-2xl bg-card border px-4 py-3 pr-12 text-sm focus:outline-none focus:ring-1 focus:ring-primary max-h-32"
              style={{ minHeight: '48px' }}
            />
          </div>
          <Button
            onClick={() => handleSend()}
            disabled={!input.trim() || sendMutation.isPending}
            className="rounded-2xl h-12 w-12 p-0"
          >
            <Send className="w-4 h-4" />
          </Button>
        </div>
        <div className="text-[10px] text-muted-foreground mt-1.5 text-center">
          FORGE AI · context-aware · adapts to your training & nutrition
        </div>
      </div>
    </div>
  )
}

function MessageBubble({ message, delay = 0, isOptimistic }: { message: CoachMessage; delay?: number; isOptimistic?: boolean }) {
  const isUser = message.role === 'user'
  const insights = message.insights ? (() => { try { return JSON.parse(message.insights) } catch { return null } })() : null

  return (
    <motion.div
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay }}
      className={`flex gap-2 ${isUser ? 'justify-end' : 'justify-start'}`}
    >
      {!isUser && (
        <div className="w-8 h-8 rounded-xl bg-gradient-to-br from-primary to-chart-5 flex items-center justify-center shrink-0">
          <Sparkles className="w-4 h-4 text-primary-foreground" />
        </div>
      )}
      <div className={`max-w-[80%] ${isUser ? 'order-first' : ''}`}>
        <div
          className={`rounded-2xl px-4 py-3 text-sm leading-relaxed ${
            isUser
              ? 'bg-primary text-primary-foreground'
              : 'bg-card border'
          } ${isOptimistic ? 'opacity-70' : ''}`}
        >
          {isUser ? (
            message.content
          ) : (
            <div className="prose prose-sm dark:prose-invert max-w-none [&>*]:my-0 [&_p]:my-1.5 [&_ul]:my-1.5 [&_li]:my-0.5 [&_b]:font-semibold [&_strong]:font-semibold">
              <ReactMarkdown>{message.content}</ReactMarkdown>
            </div>
          )}
        </div>
        {insights?.recommendations?.length > 0 && (
          <div className="mt-2 space-y-1">
            {insights.recommendations.map((r: any, i: number) => (
              <div key={i} className="flex items-center gap-1.5 text-xs">
                <Zap className="w-3 h-3 text-primary" />
                <span className="text-muted-foreground">{r.text}</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </motion.div>
  )
}
