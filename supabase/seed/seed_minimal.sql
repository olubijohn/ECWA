-- ECWA portal PRODUCTION starter data: settings + the three standard roles. No demo people.
-- Then create your first admin with:  node scripts/make-admin-sql.mjs "you@church.org" "a-long-passcode" "Your Name"
-- and paste its output into the SQL editor. Safe to re-run.
insert into public.settings (id, data) values
('main', '{"id":"main","twoWay":"hybrid","approveSignups":false,"listingFee":300,"listingDays":30,"mediaSupport":"alongside","address":"ECWA Gospel Church, Mai-Gero","contactEmail":"","contactPhone":"","categories":{"teaching":{"label":"Short teaching","days":0},"sermon":{"label":"Sermon","days":0},"devotional":{"label":"Daily devotional","days":3},"announcement":{"label":"Announcement","days":7},"news":{"label":"News","days":14}}}'::jsonb)
on conflict (id) do nothing;

insert into public.roles (id, data) values
('r-admin',  '{"id":"r-admin","name":"Church admin","desc":"Runs the portal day to day. Publishes content and manages people.","perms":["content.write","content.submit","content.publish","content.unpublish","topics.manage","members.manage","groups.manage","events.manage","inbox.reply","inbox.moderate","business.manage","reports.view","plan.edit","setup.manage","users.manage"]}'::jsonb),
('r-pastor', '{"id":"r-pastor","name":"Senior pastor","desc":"Approves content, answers members and keeps an eye on the flock.","perms":["content.approve","content.unpublish","inbox.reply","inbox.moderate","reports.view","plan.edit"]}'::jsonb),
('r-media',  '{"id":"r-media","name":"Media team","desc":"Writes and submits teachings, sermons and notices.","perms":["content.write","content.submit","topics.manage","events.manage"]}'::jsonb)
on conflict (id) do nothing;
