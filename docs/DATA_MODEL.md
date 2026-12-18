# Data model

All times are **epoch milliseconds** (`Date.now()`), stored inside `data`. Ids are short text created by the app. "Soft delete" = `data._deleted = true`.

```mermaid
erDiagram
  roles ||--o{ staff : "roleId"
  members ||--o{ members : "family[otherId]"
  members }o--o{ groups : "data.groups{groupId: active|pending}"
  topics ||--o{ content : "topic"
  groups ||--o{ events : "groupId"
  groups ||--o{ messages : "groupId"
  content ||--o{ feedback : "contentId"
  members ||--o{ feedback : "memberId"
  events ||--o{ rsvps : "eventId"
  members ||--o{ rsvps : "memberId"
  prayers ||--o{ prayed : "prayerId"
  members ||--o{ prayers : "memberId"
  members ||--o{ requests : "memberId"
  members ||--o{ listings : "memberId"
  listings ||--o{ feedback : "bizId (kind=bizclick)"
```

## Tables and key fields

| Table | Generated columns | Fields inside `data` |
|---|---|---|
| `members` | `email, status` (+`auth_uid` after 0005) | name, phone, gender, age, marital, area, concerns[], joinedAt, groups{gid:'active'/'pending'}, family{otherId:{rel,s:'ok'/'sent'/'asked'}}, kids[{id,name,born,note}], demo |
| `staff` | `email, status, role_id` (+`auth_uid`) | name, roleId, perms[], passHash (pilot only), lastLogin, createdAt, demo |
| `roles` | | name, desc, perms[] |
| `groups` | | name, audience (text such as "Ages 13 to 25"), desc, meets, join (open / approval), mode (conversation / announcements), tags[], activities[], media[] (image URLs), image |
| `topics` | | name, blurb, image |
| `content` | `status, type, topic_id` | type (teaching/sermon/devotional/announcement/news), title, hook, body, minutes, audience ('all' or a group id), topic, status, publishedAt, expiresAt, days, pausedUntil, series, speaker, sermonDate, points[], video (https URL), image, tagGroup, author, history[{act,at,by,note}] |
| `events` | `group_id` | title, at, endH, place, desc, groupId |
| `rsvps` | `event_id, member_id` | eventId, memberId |
| `prayers` | `status, member_id` | text, cat, anon, status (open/answered/hidden), createdAt |
| `prayed` | `prayer_id, member_id` | prayerId, memberId, at |
| `requests` | `status, member_id` | type (prayer / question / counselling / visit / feedback), text, status (new/seen/replied), reply, repliedAt, createdAt |
| `feedback` | `kind, content_id, member_id` | kind (view/up/down/comment/bizclick), contentId, bizId, memberId, text, hidden, at |
| `messages` | `group_id, member_id` | groupId, memberId, text, author, lead, createdAt |
| `listings` | `status, member_id` | biz, cat, desc, contact, website, address, offers[], tags[], image, groupId, status (pending / approved / rejected / expired), paid, fee, createdAt, expiresAt |
| `actions` | `status` | n, title, detail, status (built/followup/decision/planned), owner, notes, dueAt, tasks[{id,t,done}] |
| `settings` | | single row `main`: twoWay, approveSignups, listingFee, listingDays, categories{}, address, contactEmail/contactPhone, followUpAt, mediaSupport, and once edited in Setup: landImgs{}, heroImage, logo, motion |

Content status flow: `draft > submitted > approved > published > unpublished` (a returned item shows as `rejected`; expiry and scheduling add `expired` and `scheduled`), with `history[]` recording each step and who did it.

Feedback ids are deterministic (`view_<contentId>_<memberId|visitorId>`, `vote_<contentId>_<memberId>`), so repeat views by the same person overwrite rather than pile up.

## Phase 3 (optional): a fully relational schema
When you outgrow documents, migrate table by table without downtime:
1. Add real columns/tables alongside (`member_groups(member_id, group_id, status)`, `family_links`, `kids`, `content_history`).
2. Backfill with `insert ... select` from the JSON (examples are in `0004_reporting_views.sql`, e.g. the `jsonb_each_text(data->'groups')` expansion in `v_members`).
3. Add foreign keys with `not valid` then `validate constraint`.
4. Switch the screens that read/write that collection to the new table (one at a time) and drop the JSON field.
Recommended first targets: `feedback` (largest, append-only), `messages`, `member_groups`.
