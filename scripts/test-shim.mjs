// Offline unit test of the Supabase adapter using a fake client (no network).  npm run test:shim
import assert from 'node:assert/strict'
import { createDbAdapter, createAssetsAdapter } from '../src/platform/supabaseShim.js'

const rows = Array.from({ length: 2300 }, (_, i) => ({ id: 'r' + String(i).padStart(5, '0'), data: { id: 'r' + i, n: i } }))
const upserts = []
let handler = null
const fake = {
  from: () => ({
    select: () => ({ order: () => ({ range: async (a, b) => ({ data: rows.slice(a, b + 1), error: null }) }) }),
    upsert: async (r) => { upserts.push(r); return { error: null } },
  }),
  channel: () => { const c = { on: (_e, _f, cb) => { handler = cb; return c }, subscribe: () => c }; return c },
  removeChannel: () => {},
  storage: { from: () => ({
    upload: async (p, f) => ({ error: f.bad ? { message: 'nope' } : null }),
    getPublicUrl: (p) => ({ data: { publicUrl: 'https://x.supabase.co/storage/v1/object/public/church-assets/' + p } }) }) },
}
globalThis.document = { addEventListener() {}, removeEventListener() {}, visibilityState: 'visible' }

const db = createDbAdapter(fake)
await db.collection('members').doc('m1').set({ id: 'm1', name: 'A' })
assert.deepEqual(upserts[0], { id: 'm1', data: { id: 'm1', name: 'A' } })

const snaps = []
const stop = db.collection('feedback').onSnapshot((s) => snaps.push(s))
await new Promise((r) => setTimeout(r, 20))
assert.equal(snaps.at(-1).docs.length, 2300, 'paginates past 1000 rows')
handler({ eventType: 'INSERT', new: { id: 'zz', data: { id: 'zz' } } })
assert.equal(snaps.at(-1).docs.length, 2301, 'realtime insert applied')
handler({ eventType: 'DELETE', old: { id: 'zz' } })
assert.equal(snaps.at(-1).docs.length, 2300, 'realtime delete applied')
assert.equal(snaps.at(-1).docs[0].data().n, 0)
stop()

const a = createAssetsAdapter(fake, 'church-assets')
const r = await a.upload({ name: 'Hero Photo.JPG', type: 'image/jpeg' })
assert.match(r.url, /church-assets\/\d{4}\/.+\.jpg$/)
await assert.rejects(a.upload({ name: 'x.png', bad: true }), /nope/)
console.log('shim tests passed')
