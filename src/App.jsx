/**
 * ECWA Gospel Church portal - React host component.
 *
 * The portal UI is the original, fully working vanilla-JS application (src/legacy/app.js + app.css).
 * This component does three things:
 *   1. renders the four DOM nodes the app expects (#app, #modalbg/#modal, #toast),
 *   2. installs the Supabase platform adapter (database, image upload) BEFORE the app boots,
 *   3. runs the legacy script exactly once (guarded against React StrictMode double-mount).
 *
 * Behaviour is identical to the version published on Claude. To migrate screens to real React
 * components over time, follow docs/ARCHITECTURE_AND_PORTING.md.
 */
import { useEffect, useState } from 'react'
import legacySource from './legacy/app.js?raw'
import { installPlatform } from './platform/supabaseShim.js'

let booted = false

export default function App() {
  const [mode, setMode] = useState('starting') // starting | supabase | offline | error

  useEffect(() => {
    if (booted) return
    booted = true
    ;(async () => {
      let m = 'offline'
      try {
        m = await installPlatform()
      } catch (e) {
        console.error('[ecwa] platform adapter failed, continuing offline', e)
        m = 'error'
      }
      const el = document.createElement('script')
      el.id = 'ecwa-legacy-app'
      el.text = legacySource // classic script: same global scope the app was written for
      document.body.appendChild(el)
      setMode(m)
    })()
  }, [])

  return (
    <>
      {/* Do not give these nodes React children: the legacy app owns their contents. */}
      <div id="app" />
      <div id="modalbg"><div id="modal" role="dialog" aria-modal="true" /></div>
      <div id="toast" role="status" />
      {mode === 'offline' && (
        <div
          style={{ position: 'fixed', left: 8, bottom: 78, zIndex: 9999, fontSize: 11, padding: '4px 8px',
                   borderRadius: 8, background: '#fff8e1', color: '#6b4e00', border: '1px solid #f0d58a' }}
          title="Supabase is not configured. Data is kept in this browser only. See README."
        >
          Offline demo mode
        </div>
      )}
    </>
  )
}
