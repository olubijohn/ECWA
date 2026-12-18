# ECWA Gospel Church portal (React + Vite + Supabase)

Membership portal for ECWA Gospel Church, Mai-Gero: short teachings, sermons, events, groups with chat,
prayer wall, "write to your pastor", business listings, family linking, and a full admin area
(roles, approvals, media team, reports, action plan).

This package moves the app off the Claude Artifact platform onto your own hosting and a **Supabase
(Postgres)** database. The UI and behaviour are identical to the published version.

## What is in the box

| Path | What it is |
|---|---|
| `src/App.jsx` | React host component (the downloadable JSX entry point). Boots the app once. |
| `src/legacy/app.js`, `app.css` | The complete portal UI and logic (unchanged, plus one production switch). |
| `src/platform/supabaseShim.js` | Adapter: database (tables + realtime), image upload (Storage). |
| `supabase/migrations/0001-0005` | Schema, realtime + open RLS, storage bucket, reporting views, secure RLS. |
| `supabase/seed/` | `seed_minimal.sql` (production), `seed_demo.sql` (demo people/content), optional live snapshot. |
| `scripts/` | `make-admin-sql.mjs` (first admin), `verify-supabase.mjs` (smoke test), `test-shim.mjs`. |
| `docs/SUPABASE_SETUP.md` | **Step-by-step Supabase implementation guide (start here).** |
| `docs/HARDENING.md` | Move from pilot security to real sign-in (Supabase Auth + strict RLS). |
| `docs/DATA_MODEL.md` | Every table, field, status value and relationship. |
| `docs/ARCHITECTURE_AND_PORTING.md` | How it works, what was Claude-specific, how to evolve it into native React. |

## 6-command quick start

```bash
npm install
cp .env.example .env          # fill in your Supabase URL + anon key
# run supabase/migrations/0001..0004 and a seed in the Supabase SQL editor (see docs/SUPABASE_SETUP.md)
npm run verify                # checks tables + storage
npm run dev                   # http://localhost:5173
npm run build                 # static site in dist/ -> deploy to Vercel / Netlify / Cloudflare Pages
```

No `.env`? It still runs in **offline demo mode** (data saved in the browser only).

## Important before real members use it
The pilot configuration (`0002`) lets anyone with the public key read and write all tables, and member
sign-in is email-only. That is fine for a demo, not for real data. Read `docs/HARDENING.md` first.

## Requirements
Node 20+, a Supabase project (free tier works for a pilot), a static host. No server code to maintain.
