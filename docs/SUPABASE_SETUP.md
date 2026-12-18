# Implementing Supabase (PostgreSQL) for the ECWA Gospel Church portal
### A step-by-step guide from an empty account to a live, backed-up site

**Time needed:** about 45 minutes for the pilot setup (Parts 1-8). Allow another 2-3 hours for the security hardening in Part 10 before you let real members in.

**Who this is for:** the person running the portal. You do not need to know SQL: every SQL file is already written and has been run against a real PostgreSQL 16 database. You copy, paste and click Run.

---

## Part 0. How the pieces fit

```
Browser (the portal, static files on Vercel/Netlify/Cloudflare)
   |  supabase-js with the public "anon" key
   v
Supabase project
   |- PostgreSQL  : 16 tables (one per kind of record), row level security
   |- Realtime    : pushes changes to everyone's screen (chat, prayer wall, approvals)
   |- Storage     : bucket "church-assets" for uploaded images
   '- Auth         : (Part 10) one-time email codes for members, passwords for staff
```

**How data is stored.** The app was built around "documents". Each kind of record has its own table with the same shape:

| column | meaning |
|---|---|
| `id` | text primary key, created by the app (for example `m7`, `c3`, `g-youth`) |
| `data` | the whole record as JSONB |
| `created_at`, `updated_at` | maintained by the database |
| generated columns | `status`, `email`, `member_id`, ... copied out of `data` and indexed so SQL can filter fast |

This keeps the app unchanged (it saves a whole record at a time) while still giving you real SQL: indexes, joins, views and reports. A normalised design is described in `DATA_MODEL.md` (Phase 3) for when you want it.

| App collection | Table | What it holds |
|---|---|---|
| members | `members` | profiles, groups joined, family links, children |
| groups | `groups` | group name, audience, age range, tags, activities, media |
| topics | `topics` | teaching topics |
| content | `content` | teachings, sermons, devotionals, announcements, with the approval history |
| events | `events` | services and gatherings |
| rsvps | `rsvps` | "I am coming" |
| prayers / prayed | `prayers`, `prayed` | prayer wall posts and "I prayed" taps |
| requests | `requests` | private notes to the pastor and the replies |
| feedback | `feedback` | views, thumbs up/down, comments, business website clicks |
| messages | `messages` | group chat |
| listings | `listings` | business directory |
| actions | `actions` | the 8-point action plan with tasks |
| staff / roles | `staff`, `roles` | admin users and what each role may do |
| settings | `settings` | one row, `main`: fees, categories, landing images, logo |

---

## Part 1. Create the Supabase project

1. Go to **supabase.com**, sign up, and choose **New project**.
2. Fill in:
   - **Organization:** your church or personal org.
   - **Name:** `ecwa-portal`.
   - **Database password:** click *Generate*, then **save it in your password manager**. You need it for backups (Part 11). It cannot be shown again.
   - **Region:** the nearest to your members. For Nigeria, pick **Europe (London) `eu-west-2`** or Frankfurt; both are usually faster than US regions.
   - **Plan:** Free is fine for a pilot. Note: free projects **pause after about a week with no activity**, and have no automatic backups. Move to Pro before going live (Part 11).
3. Click **Create new project** and wait about 2 minutes until the dashboard says the project is healthy.

## Part 2. Collect the two values the app needs

1. In the dashboard open **Project Settings (gear icon) > API**.
2. Copy:
   - **Project URL**, for example `https://abcdxyz.supabase.co`
   - **anon public key** (a long string starting `eyJ...`)
3. Do **not** copy the `service_role` key into the app or into any file that is uploaded to a host. It bypasses all security. Keep it only in your password manager.

## Part 3. Create the tables

Open **SQL Editor > New query**. For each file below: open it on your computer, copy everything, paste into the editor, click **Run**. You should see "Success. No rows returned". Run them **in this order**:

| # | File | What it does |
|---|---|---|
| 1 | `supabase/migrations/0001_schema.sql` | Creates the 16 tables, indexes and the `updated_at` trigger |
| 2 | `supabase/migrations/0002_realtime_and_rls_compat.sql` | Turns on Row Level Security (open "pilot" rules) and adds the tables to Realtime |
| 3 | `supabase/migrations/0003_storage.sql` | Creates the public image bucket `church-assets` (5 MB, images only) |
| 4 | `supabase/migrations/0004_reporting_views.sql` | Creates reporting views such as `v_members`, `v_content_engagement` |

All four are **safe to run again**; nothing is lost if you run one twice.

**Prefer the command line?** Install the [Supabase CLI](https://supabase.com/docs/guides/cli), then:
```bash
supabase login
supabase link --project-ref YOUR-PROJECT-REF      # the part of the URL before .supabase.co
supabase db push                                  # applies supabase/migrations in order
```
(`db push` will also apply `0005`; skip that file for now by moving it out of the folder until Part 10.)

## Part 4. Check that it worked

In the dashboard:
- **Table Editor:** you should see `actions, content, events, feedback, groups, listings, members, messages, prayed, prayers, requests, roles, rsvps, settings, staff, topics`.
- **Database > Publications > supabase_realtime:** every one of those tables should be listed. If one is missing, open it in the Table Editor, then *Realtime* and switch it on.
- **Storage:** a bucket called `church-assets` marked *Public*.
- **Authentication > Policies:** each table shows 3 policies starting `compat_`.

## Part 5. Add starting data

Choose **one** path.

### Path A. Pilot or demo (people, sermons, events, groups pre-filled)
Run `supabase/seed/seed_demo.sql`. This creates 14 sample members, 18 teachings/sermons, 8 groups, events, prayers, a business listing and three demo admin accounts (passcode `lamp2026`).
**Never use Path A for the live site.**

### Path B. Production (clean)
1. Run `supabase/seed/seed_minimal.sql`. It creates the `main` settings row and the three standard roles (Church admin, Senior pastor, Media team).
2. Create your first admin (Part 6).

*(Optional)* The 14 test records from the Claude-hosted version (a test member and one draft teaching) are kept out of this public repo. Most teams start clean.

## Part 6. Create your first admin

On your own computer, in the project folder (the passcode never goes online, only its fingerprint):

```bash
npm install
node scripts/make-admin-sql.mjs "pastor@yourchurch.org" "a long passcode you will remember" "Pastor Name"
```
It prints one `insert into public.staff ...` statement. Paste it into the SQL Editor and Run. Repeat with the role argument for others:

```bash
node scripts/make-admin-sql.mjs "media@yourchurch.org" "another long passcode" "Media Lead" r-media
node scripts/make-admin-sql.mjs "senior@yourchurch.org" "yet another passcode" "Senior Pastor" r-pastor
```
After the first admin signs in, further staff can be added from **Admin > Users** inside the portal.

> If you used Path A, change the demo accounts' passcodes or delete them before going live (Part 9, step 4).

## Part 7. Connect the app and run it locally

```bash
cp .env.example .env
```
Edit `.env`:
```
VITE_SUPABASE_URL=https://abcdxyz.supabase.co
VITE_SUPABASE_ANON_KEY=eyJ...your anon key...
VITE_SUPABASE_BUCKET=church-assets
VITE_USE_DEMO_SEED=true        # use false for the live site
```
Then:
```bash
npm run verify     # every table should print "ok" and storage should be reachable
npm run dev        # open http://localhost:5173
```

## Part 8. Test checklist (do all of these)

| # | Do this | Expect |
|---|---|---|
| 1 | Open the site; the little "Offline demo mode" tag is **not** shown | Supabase is connected |
| 2 | Click **Join**, complete sign-up | New row appears in **Table Editor > members** |
| 3 | Sign out, then **Sign in** with that email | You are back in your space |
| 4 | Admin sign-in with the admin you created | Admin area opens |
| 5 | Admin > Content > New content, save, submit, approve, publish | Row in `content`; the `history` array in `data` grows |
| 6 | Add a header image to that content | A file appears in **Storage > church-assets**; the image displays |
| 7 | Open the site in two browsers; post a prayer in one | It appears in the other within a second or two (Realtime) |
| 8 | Group chat message from member A | Member B sees it without refreshing |
| 9 | Business listing: submit as a member, approve as admin, click "Visit website" | `listings.status = approved`; a `feedback` row with `kind = bizclick` |
| 10 | In the SQL editor: `select * from v_content_engagement;` | Views, thumbs and helpful % per item |

If something fails, see Part 12.

## Part 9. Deploy

The build output is a static site in `dist/`. Any static host works. Hash routes (`#/groups`) mean you need **no** rewrite rules.

**Vercel**
1. Push the project to a private GitHub repository (`.env` is git-ignored, do not commit it).
2. On vercel.com choose **Add New > Project**, import the repository. Framework preset: *Vite*.
3. Under **Environment Variables** add `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_SUPABASE_BUCKET`, and `VITE_USE_DEMO_SEED=false`.
4. Deploy.

**Netlify:** same idea; `netlify.toml` is included. Set the same four variables in *Site settings > Environment variables*, build command `npm run build`, publish `dist`.

**Cloudflare Pages:** build command `npm run build`, output `dist`, same variables.

Environment variables are read **at build time**; after changing one, redeploy.

**Go-live checklist (production)**
1. `VITE_USE_DEMO_SEED=false` so the site shows only your real data.
2. Used Path B (clean) or deleted demo rows: `delete from public.staff where data->>'demo' = 'true'; delete from public.members where data->>'demo' = 'true';`
3. Apply the security hardening in **Part 10**.
4. In the SQL editor confirm no demo staff remain: `select email from public.staff;`
5. Upgrade to **Pro** and confirm backups (Part 11).
6. In **Authentication > URL Configuration** set *Site URL* to your real address.
7. Add a custom domain on your host and test on a real phone.

## Part 10. Security: from pilot to production (required before real members)

The pilot rules (`0002`) are deliberately open so the app behaves as it did on Claude. That means:
- anyone who has the public key can read every table (including `requests`, the private notes to the pastor, and staff passcode fingerprints) and can write to any table;
- member sign-in is by email alone, so someone who knows a member's email can sign in as them;
- admin passcodes are checked in the browser.

The fix is **Supabase Auth plus strict Row Level Security**, described step by step in **`docs/HARDENING.md`**: members sign in with a 6-digit email code, staff with email + password, and `0005_rls_secure.sql` then enforces who can read and write what in the database itself, using the same permission names the admin area already uses (`content.publish`, `members.manage`, ...). `0005` has been tested on PostgreSQL with simulated visitors, members and admins.

Until Part 10 is done, treat the site as a **demo with fake people only**.

## Part 11. Backups, monitoring and operations

**Backups**
- **Pro plan:** daily backups are automatic (see *Database > Backups*). Add the Point-in-Time Recovery add-on if you want to restore to any minute.
- **Any plan, do this monthly (or weekly):** a manual dump from your computer:
  ```bash
  pg_dump "postgresql://postgres:YOUR-DB-PASSWORD@db.YOUR-REF.supabase.co:5432/postgres" \
    --schema=public --no-owner -Fc -f ecwa-$(date +%F).dump
  ```
  (If your network is IPv4 only, use the "Session pooler" connection string from *Project Settings > Database*.)
  Restore with `pg_restore --no-owner -d "<connection string>" ecwa-2026-12-12.dump`.
- Uploaded images live in Storage and are **not** inside the database dump. Download them from *Storage* occasionally, or keep the originals.
- Quick spreadsheet export of any table: *Table Editor > table > Export to CSV*, or `select * from v_members;` then *Download CSV*.

**Health and limits**
- *Reports* shows database size, API requests and Realtime connections. The free tier has modest limits (database ~500 MB, storage ~1 GB, limited monthly active users and Realtime connections). Check the current numbers on supabase.com/pricing. A church of a few thousand members is comfortably inside Pro.
- Each member's browser keeps 16 live subscriptions open. If you ever approach the Realtime connection limit, tell your developer: the fix is to subscribe only to the tables the visible page needs.

**Housekeeping**
- The app "deletes" by marking a record `{"_deleted": true}` so nothing is lost by accident. Occasionally purge old ones, for example:
  `delete from public.messages where data->>'_deleted' = 'true';`
- Change the database in small, versioned steps: add new files `0006_...sql`, `0007_...sql` and keep them in git, never edit an old migration after it has run in production.

## Part 12. Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| "Offline demo mode" badge shows | `.env` missing or still has `YOUR-...`. Fill it in, restart `npm run dev`; on a host, set variables and **redeploy**. |
| `npm run verify` says `relation "public.members" does not exist` | Part 3 was not run, or was run in a different project. |
| Verify says `permission denied` / `new row violates row-level security` | `0002` not run, or `0005` already applied (writes are expected to be blocked for anonymous users after hardening). |
| Saves work but other browsers do not update live | Table not in the Realtime publication (Part 4), or `0002` was skipped. |
| "Could not save. Check your connection." | Browser console shows the PostgREST error: usually RLS (policy missing) or a typo in the URL/key. |
| Image upload says *new row violates row-level security policy* or *mime type not allowed* | Storage policy missing (run `0003`), file is not an image, or it is over 5 MB. |
| Admin sign-in says "Email or passcode is not right" | The `staff` row is missing, `status` is not `active`, or the passcode was hashed with a different email. Re-run `make-admin-sql.mjs`; the email is lower-cased. |
| Site was fine, then everything fails after a week | Free project was paused. Dashboard > *Restore project*. Upgrade to Pro to avoid this. |
| Only 1000 records show for a table | You are on a customised client that does not page. The bundled adapter pages automatically; do not remove it. |
| Build works locally but production shows demo data | `VITE_USE_DEMO_SEED` still `true` on the host; set `false` and redeploy. |
| Voices: no African English voice | Voices come from the member's phone or browser. The app picks the best English voice it finds; Chrome on Android usually offers Nigerian English. There is no cloud voice in this version (see `ARCHITECTURE_AND_PORTING.md`). |

## Appendix A. Handy SQL

```sql
-- How many members, by status
select status, count(*) from public.members group by 1;

-- Newest 20 sign-ups
select name, email, joined_at from public.v_members order by joined_at desc nulls last limit 20;

-- Which teachings help people most
select title, views, thumbs_up, thumbs_down, helpful_pct
from public.v_content_engagement order by views desc limit 10;

-- Prayer requests nobody has prayed for yet
select * from public.v_prayer_wall where people_prayed = 0 and status = 'open';

-- Business listings with website clicks
select business, status, website_clicks, expires_at from public.v_business_listings order by website_clicks desc;

-- Pastor inbox waiting for a reply
select * from public.v_pastor_inbox where status in ('new','seen') order by created_at;

-- Make someone an admin by hand (find their staff row first)
update public.staff set data = data || '{"roleId":"r-admin"}'::jsonb where email = 'someone@church.org';

-- Reset the demo data (pilot only!)
truncate public.members, public.content, public.events, public.groups, public.feedback, public.prayers,
         public.prayed, public.requests, public.messages, public.listings, public.rsvps;
```

## Appendix B. Files you will touch, in order

`0001` > `0002` > `0003` > `0004` > seed > `make-admin-sql.mjs` > `.env` > `npm run verify` > deploy > `HARDENING.md` > `0005`.
