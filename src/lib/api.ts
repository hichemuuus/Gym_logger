/**
 * Shared API fetch helper for the FORGE web app.
 * Attaches the stored JWT, surfaces the server's error message, and kicks the
 * user back to the login screen on 401 (expired/invalid session).
 */
import { useAppStore } from '@/lib/store'

export async function fetchJSON<T>(url: string, opts: RequestInit = {}): Promise<T> {
  const token = useAppStore.getState().token
  const headers = new Headers(opts.headers)
  if (token) headers.set('Authorization', `Bearer ${token}`)

  const r = await fetch(url, { ...opts, headers })

  if (r.status === 401) {
    useAppStore.getState().setToken(null)
    throw new Error('Your session has expired — please log in again')
  }

  if (!r.ok) {
    let message = `Request failed (${r.status})`
    try {
      const data = await r.json()
      if (data && typeof data.error === 'string' && data.error) message = data.error
    } catch {
      // Non-JSON error body — keep the generic message.
    }
    throw new Error(message)
  }

  return r.json() as Promise<T>
}
