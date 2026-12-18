# Architecture and porting notes

## 1. What the app is
A single-page application. UI and logic live in `src/legacy/app.js` (about 1,600 lines) with its stylesheet `app.css`. State is kept in memory, rendered as HTML strings into `#app`, and routed by the URL hash. A tiny data layer (`list/get/put/upd/del`) merges built-in demo data with live records and saves every change as a whole document.

## 2. What was specific to Claude, and its replacement

| On Claude | In this package |
|---|---|
| `claude.use('db')`: document database with live updates | `createDbAdapter` in `supabaseShim.js` (Postgres tables + Realtime), same method names so app code is unchanged |
| `claude.use('assets')`: image upload returning a URL | `createAssetsAdapter` (Supabase Storage public bucket) |
| `claude.use('tts')`: cloud text-to-speech | Not replaced. The app falls back to the browser's built-in voices. To add a cloud voice later, supply an object with `speak(text,{rate,language})` and `stop()` for `claude.use('tts')` (Azure Neural voices such as `en-NG-AbeoNeural` / `en-NG-EzinneNeural`, Google Cloud TTS, or ElevenLabs), called through a small serverless function so no key reaches the browser. |
| Artifact hosting and capability declarations | Static hosting (Vercel/Netlify/Cloudflare) and the SQL migrations |
| One edit to the app code | `list()` skips built-in demo data when `window.__ECWA_NO_SEED__` is true (`VITE_USE_DEMO_SEED=false`) |

Everything else (routing, fonts, localStorage, `speechSynthesis`, hashing with `crypto.subtle`) is standard browser API.

## 3. How the React shell works
`App.jsx` renders `#app`, `#modalbg/#modal`, `#toast`, installs the adapter, then runs `app.js` once as a classic script (imported with Vite's `?raw`). This is a **lift-and-shift**: identical behaviour, zero rewrite risk, hosted by React so you can add React components (a router, an admin screen) around or beside it. A module-level guard stops React StrictMode from booting it twice in development.

## 4. Browser support
Current Chrome, Edge, Safari 15+, Firefox. Needs: `fetch`, `crypto.subtle` (HTTPS or localhost), CSS `:has()` and `color-mix()` (all 2023+ browsers). Text-to-speech uses the Web Speech API (available on Android Chrome, iOS Safari, desktop).

## 5. Evolving to native React (recommended order)
1. **Extract the data layer** (`list/get/put/upd/del`, `initDb`) into `src/data/store.js` with `useSyncExternalStore`, keeping the same function names.
2. **Move pure helpers** (`esc`, `fmtD`, `hashPass`...) to `src/lib/`.
3. **Port one screen at a time**, starting with leaf screens (Prayer wall, Events, Business) as React components reading from the store. The legacy renderer and React can coexist: mount a React root inside a placeholder element returned by the legacy view.
4. **Replace string templates** by JSX and `data-a` click delegation by `onClick`.
5. **Replace hash routing** with React Router when the last legacy screen is gone.
6. Add TypeScript types generated from `DATA_MODEL.md`, and tests (Vitest + Testing Library; Playwright for flows).
Because every screen already goes through `list/get/put`, each step is independently shippable.

## 6. Running without Supabase
If `.env` has no Supabase values the app runs in **offline demo mode**: demo data plus changes stored in the browser's `localStorage` (key `ecwa.overlay.v1`). Useful for design reviews and demos; not shared between devices.

## 7. Other backends
Only `createDbAdapter` and `createAssetsAdapter` need replacing. Any backend that can (a) return all documents of a collection, (b) upsert one document by id, and (c) push change events can sit behind the same three methods: Firebase Firestore (its API is almost identical), PocketBase, Appwrite, or your own Express + Postgres server using `LISTEN/NOTIFY`.
