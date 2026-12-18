#!/usr/bin/env node
// Smoke test: node --env-file=.env scripts/verify-supabase.mjs
import { createClient } from '@supabase/supabase-js'
const url = process.env.VITE_SUPABASE_URL, key = process.env.VITE_SUPABASE_ANON_KEY
if (!url || !key) { console.error('Set VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY in .env'); process.exit(1) }
const sb = createClient(url, key)
const tables = ['staff','roles','members','groups','topics','content','events','rsvps','prayers','prayed','requests','feedback','messages','listings','actions','settings']
let bad = 0
for (const t of tables) {
  const { count, error } = await sb.from(t).select('id', { count: 'exact', head: true })
  console.log((error ? 'FAIL ' : 'ok   ') + t.padEnd(10), error ? error.message : count + ' rows')
  if (error) bad++
}
const probe = { id: '__probe__', data: { id: '__probe__', hello: 'world' } }
const w = await sb.from('settings').upsert(probe)
console.log(w.error ? 'write blocked (expected after secure RLS): ' + w.error.message : 'ok   write to settings (compat mode)')
const st = await sb.storage.from('church-assets').list('', { limit: 1 })
console.log(st.error ? 'FAIL storage: ' + st.error.message : 'ok   storage bucket church-assets reachable')
if (!w.error) console.log("     (remove the test row later with:  delete from public.settings where id = '__probe__';)")
process.exit(bad ? 1 : 0)
