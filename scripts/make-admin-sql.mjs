#!/usr/bin/env node
// Usage: node scripts/make-admin-sql.mjs "admin@church.org" "your passcode" "Full Name" [roleId]
// Prints an INSERT you paste into the Supabase SQL editor. The passcode never leaves your machine;
// only sha256(lowercase(email) + ":" + passcode) is stored (same algorithm as the app).
import { createHash, randomBytes } from 'node:crypto'
const [email, pass, name = 'Church Administrator', roleId = 'r-admin'] = process.argv.slice(2)
if (!email || !pass) { console.error('Usage: node scripts/make-admin-sql.mjs <email> <passcode> [name] [roleId]'); process.exit(1) }
if (pass.length < 8) { console.error('Use a passcode of at least 8 characters.'); process.exit(1) }
const passHash = createHash('sha256').update(email.toLowerCase() + ':' + pass).digest('hex')
const perms = {
  'r-admin': ['content.write','content.submit','content.publish','content.unpublish','topics.manage','members.manage','groups.manage','events.manage','inbox.reply','inbox.moderate','business.manage','reports.view','plan.edit','setup.manage','users.manage'],
  'r-pastor': ['content.approve','content.unpublish','inbox.reply','inbox.moderate','reports.view','plan.edit'],
  'r-media': ['content.write','content.submit','topics.manage','events.manage'],
}[roleId]
if (!perms) { console.error('roleId must be r-admin, r-pastor or r-media'); process.exit(1) }
const id = 's-' + randomBytes(4).toString('hex')
const doc = { id, name, email: email.toLowerCase(), passHash, roleId, perms, status: 'active', createdAt: Date.now() }
console.log(`insert into public.staff (id, data) values ('${id}', '${JSON.stringify(doc).replace(/'/g, "''")}'::jsonb)\non conflict (id) do update set data = excluded.data;`)
