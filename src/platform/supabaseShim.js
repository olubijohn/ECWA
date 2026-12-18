/**
 * Platform adapter: gives the legacy app the tiny `claude.use('db' | 'assets' | 'tts')` surface it was
 * written against, backed by Supabase (Postgres + Realtime + Storage).
 *
 *   db     -> collection(name).onSnapshot(cb) / collection(name).doc(id).set(obj)
 *             Each collection is a table  public.<name>(id text pk, data jsonb)  (see supabase/migrations)
 *   assets -> upload(file) => { url }     (Supabase Storage public bucket)
 *   tts    -> null                        (the app falls back to the browser's built-in voices)
 */
import { createClient } from '@supabase/supabase-js'

const PAGE = 1000 // PostgREST default max rows per request

export function createDbAdapter(sb) {
  return {
    collection(name) {
      return {
        doc(id) {
          return {
            async set(obj) {
              const { error } = await sb.from(name).upsert({ id, data: obj }, { onConflict: 'id' })
              if (error) throw error
            },
          }
        },
        onSnapshot(next, onError) {
          const docs = new Map() // id -> data
          const touched = new Set() // ids changed by realtime before the first load finished
          let loaded = false
          let channel = null
          let stopped = false
          let timer = null

          const emit = () =>
            next({ docs: [...docs.entries()].map(([docId, v]) => ({ id: docId, data: () => v })) })

          async function load() {
            try {
              const fresh = new Map()
              for (let from = 0; ; from += PAGE) {
                const { data, error } = await sb.from(name).select('id,data').order('id').range(from, from + PAGE - 1)
                if (error) throw error
                data.forEach((r) => fresh.set(r.id, r.data))
                if (data.length < PAGE) break
              }
              if (stopped) return
              if (!loaded) touched.forEach((k) => docs.has(k) && fresh.set(k, docs.get(k)))
              docs.clear()
              fresh.forEach((v, k) => docs.set(k, v))
              loaded = true
              emit()
            } catch (e) {
              if (onError) onError(e)
            }
          }

          channel = sb
            .channel('ecwa-' + name + '-' + Math.random().toString(36).slice(2, 8))
            .on('postgres_changes', { event: '*', schema: 'public', table: name }, (p) => {
              if (p.eventType === 'DELETE') docs.delete(p.old.id)
              else docs.set(p.new.id, p.new.data)
              touched.add((p.new && p.new.id) || (p.old && p.old.id))
              if (loaded) emit()
            })
            .subscribe((status) => {
              if (status === 'CHANNEL_ERROR' || status === 'TIMED_OUT') {
                clearTimeout(timer)
                timer = setTimeout(load, 5000) // resync if realtime hiccups
              }
            })

          const onVis = () => document.visibilityState === 'visible' && load()
          document.addEventListener('visibilitychange', onVis)
          load()

          return () => {
            stopped = true
            clearTimeout(timer)
            document.removeEventListener('visibilitychange', onVis)
            if (channel) sb.removeChannel(channel)
          }
        },
      }
    },
  }
}

export function createAssetsAdapter(sb, bucket) {
  return {
    async upload(file) {
      const ext = ((file.name || 'image.png').split('.').pop() || 'png').toLowerCase().replace(/[^a-z0-9]/g, '').slice(0, 5) || 'png'
      const rand = (globalThis.crypto && crypto.randomUUID) ? crypto.randomUUID() : Math.random().toString(36).slice(2)
      const path = `${new Date().getFullYear()}/${rand}.${ext}`
      const { error } = await sb.storage.from(bucket).upload(path, file, {
        cacheControl: '31536000', contentType: file.type || undefined, upsert: false,
      })
      if (error) throw new Error(error.message || 'Upload did not work.')
      const { data } = sb.storage.from(bucket).getPublicUrl(path)
      return { url: data.publicUrl }
    },
  }
}

export function createClaudeLike(sb, bucket) {
  const db = createDbAdapter(sb)
  const assets = createAssetsAdapter(sb, bucket)
  return { use: async (name) => (name === 'db' ? db : name === 'assets' ? assets : null) }
}

/** Returns 'supabase' when configured, otherwise 'offline' (the app then uses localStorage). */
export async function installPlatform() {
  const env = import.meta.env
  const url = env.VITE_SUPABASE_URL
  const key = env.VITE_SUPABASE_ANON_KEY
  const bucket = env.VITE_SUPABASE_BUCKET || 'church-assets'
  if (!url || !key || /YOUR-/.test(url + key)) {
    console.warn('[ecwa] Supabase env vars missing. Running in offline demo mode (data stays in this browser).')
    return 'offline'
  }
  // false = production: do not mix the built-in demo content into the live site
  window.__ECWA_NO_SEED__ = String(env.VITE_USE_DEMO_SEED).toLowerCase() === 'false'
  const sb = createClient(url, key, { realtime: { params: { eventsPerSecond: 10 } } })
  window.claude = createClaudeLike(sb, bucket)
  return 'supabase'
}
