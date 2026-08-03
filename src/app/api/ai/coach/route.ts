import { NextRequest, NextResponse } from 'next/server'
import { db } from '@/lib/db'
import { getCurrentUser, AuthError } from '@/lib/auth'
import { getAIProvider, withRetry, AIProviderError, type ChatMessage } from '@/lib/ai/provider'
import { coachMessageSchema } from '@/lib/validation'
import { coachInsightsSchema } from '@/lib/gamification'
import { badRequest, notFound, serverError, readJson, ClientError, zodError, unauthorized } from '@/lib/http'
import { logger } from '@/lib/logger'

const SYSTEM_PROMPT = `You are FORGE AI Coach — an elite, science-based fitness coach embedded in a fitness app.

Your style:
- Concise, motivating, specific. No fluff.
- Use markdown for readability (bold key numbers, bullet lists).
- Cite the user's actual numbers when relevant.
- Adapt programming intelligently (progressive overload, deload weeks, exercise swaps).
- Detect plateaus, recovery deficits, and nutrition gaps; recommend actionable next steps.
- When the user asks about specific programming, give concrete sets x reps @ weight.
- If a question is outside fitness/nutrition/recovery, politely redirect.
- Keep responses under 200 words unless asked for detail.

Always end with a single, concrete next-action suggestion (one short sentence prefixed with "→ ").`

interface CoachContext {
  todayCalories?: number
  todayProtein?: number
  targetCalories?: number
  targetProtein?: number
  workoutStreak?: number
  recentWorkouts?: Array<{ name: string; date: string; volume: number }>
}

function buildContextBlock(ctx: CoachContext | undefined, user: any) {
  if (!ctx) return ''
  const lines = [
    `## USER CONTEXT (read-only)`,
    `Name: ${user.name}`,
    `Goal: ${user.goal}`,
    `Level: ${user.level} (XP: ${user.totalXp})`,
    `Workout streak: ${user.workoutStreak} days`,
    `Nutrition streak: ${user.nutritionStreak} days`,
  ]
  if (ctx.todayCalories !== undefined) lines.push(`Today calories: ${ctx.todayCalories} / ${ctx.targetCalories ?? user.dailyCalorieTarget}`)
  if (ctx.todayProtein !== undefined) lines.push(`Today protein: ${ctx.todayProtein}g / ${ctx.targetProtein ?? user.dailyProteinTarget}g`)
  if (ctx.recentWorkouts?.length) {
    lines.push(`Recent workouts:`)
    for (const w of ctx.recentWorkouts.slice(0, 5)) lines.push(`- ${w.name} — ${new Date(w.date).toLocaleDateString()} — ${Math.round(w.volume)}kg volume`)
  }
  return lines.join('\n')
}

export async function POST(req: NextRequest) {
  const requestId = req.headers.get('x-request-id')
  try {
    const user = await getCurrentUser(req)
    const body = await readJson(req)
    const parsed = coachMessageSchema.safeParse(body)
    if (!parsed.success) return zodError(parsed.error)
    const { threadId, message, context } = parsed.data

    // Ownership check — never serve or write to another user's thread.
    const thread = await db.coachThread.findFirst({
      where: { id: threadId, userId: user.id },
      include: { messages: { orderBy: { createdAt: 'asc' }, take: 12 } },
    })
    if (!thread) return notFound('thread')

    // Save user message
    await db.coachMessage.create({ data: { threadId, role: 'user', content: message } })

    // Build conversation
    const ctxBlock = buildContextBlock(context, user)
    const history: ChatMessage[] = thread.messages.map((m) => ({
      role: m.role === 'user' ? 'user' : 'assistant',
      content: m.content,
    }))
    const messages: ChatMessage[] = [
      { role: 'assistant', content: SYSTEM_PROMPT },
      ...(ctxBlock ? [{ role: 'assistant', content: ctxBlock } satisfies ChatMessage] : []),
      ...history,
      { role: 'user', content: message },
    ]

    const provider = getAIProvider()
    const reply = await withRetry(() => provider.complete(messages, { temperature: 0.7 }))

    // Try to extract structured insights from the reply (heuristic)
    const insights = extractInsights(reply)

    await db.coachMessage.create({
      data: {
        threadId,
        role: 'assistant',
        content: reply,
        insights: insights ? JSON.stringify(insights) : null,
      },
    })
    await db.coachThread.update({ where: { id: threadId }, data: { updatedAt: new Date() } })

    return NextResponse.json({ reply, insights })
  } catch (err: any) {
    if (err instanceof AuthError) return unauthorized(err.message)
    if (err instanceof ClientError) return badRequest(err.message)
    if (err instanceof AIProviderError) {
      logger.error('Coach provider error', { error: err.message }, requestId)
      return NextResponse.json({ error: 'The coach is unavailable right now. Please try again.' }, { status: 502 })
    }
    return serverError('Coach', err, requestId)
  }
}

function extractInsights(reply: string) {
  const recommendations: Array<{ type: string; priority: 'high' | 'medium' | 'low'; text: string }> = []
  // Lines starting with → or "→ " get tagged as next-action
  const nextActionMatch = reply.match(/→\s+(.+)/)
  if (nextActionMatch) {
    recommendations.push({ type: 'next_action', priority: 'high', text: nextActionMatch[1].trim().slice(0, 500) })
  }
  // Detect deload suggestion
  if (/deload/i.test(reply)) recommendations.push({ type: 'recovery', priority: 'high', text: 'Deload week suggested' })
  if (/protein/i.test(reply) && /(low|increase|bump|raise)/i.test(reply)) recommendations.push({ type: 'nutrition', priority: 'medium', text: 'Increase protein intake' })
  if (/sleep/i.test(reply)) recommendations.push({ type: 'recovery', priority: 'medium', text: 'Improve sleep' })
  if (/plateau/i.test(reply)) recommendations.push({ type: 'workout', priority: 'high', text: 'Address plateau' })

  const candidate = { recommendations }
  const validated = coachInsightsSchema.safeParse(candidate)
  return validated.success && candidate.recommendations.length ? candidate : null
}
