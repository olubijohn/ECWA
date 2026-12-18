# Hardening: real sign-in and strict database rules

> **Status of this guide.** `supabase/migrations/0005_rls_secure.sql` was run and tested against PostgreSQL 16 with simulated visitors, members and admins (results are in section 6). The JavaScript in sections 3-5 is a reference implementation written against the app's current code; it has **not** been run against a live Supabase project, so test it on a staging project first.

## 1. What is wrong with the pilot setup

| Risk | Why it exists | Fixed by |
|---|---|---|
| Anyone can read/write every table with the public key | `0002` policies are `using (true)` | `0005` (policies by role and permission) |
| Member sign-in = email only | The preview sign-in has no proof of identity | Email one-time codes (Supabase Auth) |
| Admin passcode checked in the browser; `staff.passHash` is readable | Original demo design | Supabase Auth passwords for staff; `staff` unreadable to the public |
| Private notes to the pastor are readable by anyone | Same open policy | `requests` readable only by the author and staff with `inbox.reply` |
| Anyone can upload files | Open storage policy | Staff-only uploads |

## 2. Turn on Supabase Auth (dashboard, 10 minutes)

1. **Authentication > Providers > Email**: enabled. Keep *Confirm email* on.
2. **Authentication > Email Templates > Magic Link** (also used for codes): make sure the body contains `{{ .Token }}` so members receive a 6-digit code, for example:
   `Your ECWA Gospel Church sign-in code is {{ .Token }}. It expires in one hour.`
3. **Authentication > URL Configuration**: set *Site URL* to your live address; add `http://localhost:5173` under *Redirect URLs* for testing.
4. **Authentication > SMTP Settings**: the built-in mailer only sends a handful of emails per hour. Connect your own sender (Resend, Brevo, SendGrid, Postmark or your church mail) before launch, otherwise sign-in codes will be throttled.
5. **Authentication > Rate limits**: keep the defaults; they limit code requests per address.

## 3. Add the auth helper

Create `src/platform/auth.js`:

```js
export function createAuth(sb) {
  return {
    sendCode: (email) => sb.auth.signInWithOtp({ email, options: { shouldCreateUser: true } }),
    verify: (email, token) => sb.auth.verifyOtp({ email, token, type: 'email' }),
    staffLogin: (email, password) => sb.auth.signInWithPassword({ email, password }),
    signOut: () => sb.auth.signOut(),
    user: async () => (await sb.auth.getUser()).data.user,
    stats: async () => (await sb.rpc('ecwa_public_stats')).data,
  }
}
```

In `src/platform/supabaseShim.js`, inside `installPlatform()`, after `window.claude = ...` add:

```js
import { createAuth } from './auth.js'          // at the top of the file
window.ecwaAuth = createAuth(sb)
window.ecwaAuth.stats().then((s) => { window.__ecwaStats = s })   // numbers for the landing page
```

## 4. Create staff logins

1. **Authentication > Users > Add user > Create new user**: enter the staff member's email and a strong password, tick *Auto Confirm User*.
2. Copy the user's **UID**.
3. Link it to their staff record in the SQL editor:
   ```sql
   update public.staff
      set data = data || jsonb_build_object('authUid', 'PASTE-UID-HERE')
    where email = 'pastor@yourchurch.org';
   ```
   (Create the staff row first with `make-admin-sql.mjs`, or from Admin > Users while still on pilot rules.)
4. After linking, staff may remove `passHash` from their row; it is no longer used.

## 5. Patch the app code (`src/legacy/app.js`)

**5a. Adopt the signed-in user after data loads.** Add this function near `initDb`, and call `adoptSession()` at the end of the `onSnapshot` callback inside `initDb` (after `sched()`):

```js
let adopted = false
async function adoptSession () {
  if (adopted || !window.ecwaAuth) return
  const u = await ecwaAuth.user(); if (!u) return
  adopted = true
  const st = list('staff').find(x => x.authUid === u.id && x.status === 'active')
  if (st) { S.staff = st.id; LS.set('ecwa.staff', st.id) }
  let m = list('members').find(x => x.authUid === u.id)
  if (!m) {                                    // first login for a pre-existing record: claim it by verified email
    const old = list('members').find(x => (x.email || '').toLowerCase() === (u.email || '').toLowerCase())
    if (old) m = upd('members', old.id, { authUid: u.id })
  }
  if (m) { S.uid = m.id; LS.set('ecwa.uid', m.id) }
  else if (!st) { S.su = { step: 1, email: u.email, groups: {}, concerns: [], fam: [], kids: [] }; openSignUp() }
  sched()
}
```

**5b. Member sign-in with a code.** Add a code field to the sign-in modal body (`<div class="field"><label for="siC">6-digit code</label><input id="siC" inputmode="numeric" autocomplete="one-time-code"></div>`) and replace `doSignin`:

```js
doSignin: async () => {
  const e = V('siE').trim().toLowerCase(), c = V('siC').trim()
  if (!window.ecwaAuth) { /* offline demo: keep the original email-only code here */ return }
  if (!e) { toast('Enter your email.'); return }
  if (!c) {
    const { error } = await ecwaAuth.sendCode(e)
    toast(error ? error.message : 'We emailed you a 6-digit code. Type it above and press Sign in.')
    return
  }
  const { error } = await ecwaAuth.verify(e, c)
  if (error) { toast('That code is not right or has expired.'); return }
  location.reload()            // reload so every live feed restarts with the signed-in session
},
```

**5c. Staff sign-in** (replace `adminIn`):
```js
adminIn: async () => {
  const e = V('aE').trim().toLowerCase(), pw = V('aP')
  if (!window.ecwaAuth) { /* offline demo: keep the original passHash code */ return }
  const { error } = await ecwaAuth.staffLogin(e, pw)
  if (error) { toast('Email or password is not right.'); return }
  location.reload()
},
```

**5d. Sign out** (replace `signout`, and the staff sign-out action alongside it):
```js
signout: async () => { S.uid = null; LS.set('ecwa.uid', null); S.staff = null; LS.set('ecwa.staff', null)
  if (window.ecwaAuth) await ecwaAuth.signOut(); location.hash = '#home'; location.reload() },
```

**5e. Sign-up must be verified first.** In `suDone`, before `put('members', ...)`, require a session and store the link:
```js
const au = window.ecwaAuth ? await ecwaAuth.user() : null
if (window.ecwaAuth && !au) { toast('Please confirm your email first: use Sign in to get a code, then finish joining.'); return }
// ... and add  authUid: au ? au.id : undefined  to the object passed to memberRecord({...})
```
(`suDone` becomes `async`.) The simplest member journey is: Join > enter email > receive code > profile questions.

**5f. Landing page numbers.** Anonymous visitors can no longer read `members`/`prayed`. In `vLanding()` replace the computed counts with:
```js
const ST = window.__ecwaStats || {}
const nMem = ST.members ?? list('members').filter(m => m.status === 'active').length
// groups: ST.groups ?? list('groups').length   talks: ST.talks ?? ...   prayed: ST.prayed ?? list('prayed').length
```

## 6. Apply the strict rules

1. Make sure at least one staff row has `authUid` set (section 4) and you can sign in as them.
2. Run `supabase/migrations/0005_rls_secure.sql` in the SQL editor. It is safe to re-run and **removes** the open `compat_*` policies.
3. Run `npm run verify`: writes are now blocked for anonymous users, which is the expected message.

**What was tested (PostgreSQL 16, simulated users):**

| Actor | Action | Result |
|---|---|---|
| Visitor (anon) | read `members`, `staff`, `requests` | 0 rows |
| Visitor | read `content` | only published items for everyone |
| Visitor | `ecwa_public_stats()` | counts only, no personal data |
| Visitor | update `settings` | 0 rows affected |
| Visitor | add a page-view `feedback` row / add a comment | allowed / blocked |
| Member | read someone else's pastor note | 0 rows |
| Member | change own `status` | blocked ("status can only be changed by staff") |
| Member | edit own profile | allowed |
| Member | edit another member's profile / add a family link to them | blocked / allowed |
| Member | publish content / post a prayer as someone else | blocked / blocked |
| Admin | `members.manage` actions, read action plan | allowed |
| New login | claim own old record by matching verified email | allowed once; wrong email or second claimant blocked |

## 7. Known limits that remain after this phase

- **Member directory is visible to every signed-in member** (names, emails, phones) because the family-search and group-chat screens read it. Phase 3: create a `member_directory` view with just `id, name, area, avatar` and point those screens at it, and keep `members` itself private.
- **Group chat and group-only teaching are not restricted per group** in the database (any signed-in member can read all `messages`). Enforce with a policy that checks `members.data->'groups'->>group_id = 'active'` when you need strict privacy.
- **Permission changes** made in `staff.data.perms` apply in the database immediately (the policies read them on every request); the admin screens show the new menu on the member's next page load.
- Because records are whole JSON documents, two people editing the same record at the same moment can overwrite each other (last write wins). The pastoral and approval screens are low-contention, so this is acceptable; the clean fix is Phase 3 normalisation.
- Passwords reset, email changes and account deletion use standard Supabase Auth flows and are not yet wired into the UI.
