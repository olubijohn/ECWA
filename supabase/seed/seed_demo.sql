-- ECWA portal DEMO seed (sample people, content, events, groups).
-- Run AFTER migrations. Safe to re-run. Do NOT use in production: it creates demo staff accounts
-- with the public demo passcode. Timestamps are epoch-milliseconds relative to the day this file was generated.
begin;

-- settings (1)
insert into public.settings (id, data) values
('main', '{"id": "main", "twoWay": "hybrid", "approveSignups": false, "listingFee": 300, "listingDays": 30, "categories": {"announcement": {"label": "Announcement", "days": 7}, "news": {"label": "News", "days": 14}, "devotional": {"label": "Daily devotional", "days": 3}, "teaching": {"label": "Short teaching", "days": 0}, "sermon": {"label": "Sermon", "days": 0}}, "mediaSupport": "", "followUpAt": null, "address": "ECWA Gospel Church, Mai-Gero", "contactPhone": "", "contactEmail": ""}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- roles (3)
insert into public.roles (id, data) values
('r-admin', '{"id": "r-admin", "name": "Church admin", "desc": "Runs the portal day to day. Publishes content and manages people.", "perms": ["content.write", "content.submit", "content.publish", "content.unpublish", "topics.manage", "members.manage", "groups.manage", "events.manage", "inbox.reply", "inbox.moderate", "business.manage", "reports.view", "plan.edit", "setup.manage", "users.manage"]}'::jsonb),
('r-pastor', '{"id": "r-pastor", "name": "Senior pastor", "desc": "Approves content, answers members and keeps an eye on the flock.", "perms": ["content.approve", "content.unpublish", "inbox.reply", "inbox.moderate", "reports.view", "plan.edit"]}'::jsonb),
('r-media', '{"id": "r-media", "name": "Media team", "desc": "Writes and submits teachings, sermons and notices.", "perms": ["content.write", "content.submit", "topics.manage", "events.manage"]}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- staff (3)
insert into public.staff (id, data) values
('s-admin', '{"id": "s-admin", "demo": true, "name": "Church Administrator", "email": "admin@ecwa.org", "roleId": "r-admin", "perms": ["content.write", "content.submit", "content.publish", "content.unpublish", "topics.manage", "members.manage", "groups.manage", "events.manage", "inbox.reply", "inbox.moderate", "business.manage", "reports.view", "plan.edit", "setup.manage", "users.manage"], "status": "active", "passHash": "ac4ab4ebe6346d700486d004285ba0f285031cdc2c5ca630d28321c04941a964", "createdAt": 1786711924394}'::jsonb),
('s-pastor', '{"id": "s-pastor", "demo": true, "name": "Senior Pastor", "email": "pastor@ecwa.org", "roleId": "r-pastor", "perms": ["content.approve", "content.unpublish", "inbox.reply", "inbox.moderate", "reports.view", "plan.edit"], "status": "active", "passHash": "fcb853cd5a61c23c62115c19680e5d6fbb80391e8621b67dca433b4fe5e02f6e", "createdAt": 1786711924394}'::jsonb),
('s-media', '{"id": "s-media", "demo": true, "name": "Media Coordinator", "email": "media@ecwa.org", "roleId": "r-media", "perms": ["content.write", "content.submit", "topics.manage", "events.manage"], "status": "active", "passHash": "55f36f7a1b7c0767e258f2685bc2eefb623646c7546736ffd7edacef1bf24b0b", "createdAt": 1789303924394}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- topics (6)
insert into public.topics (id, data) values
('t-heresy', '{"id": "t-heresy", "name": "False teachings & heresies", "blurb": "Learn to spot teaching that drifts from the gospel, and how to answer with truth and love."}'::jsonb),
('t-tithing', '{"id": "t-tithing", "name": "Tithing & giving", "blurb": "What the Bible says about giving, where the offering goes, and giving without pressure."}'::jsonb),
('t-marriage', '{"id": "t-marriage", "name": "Marriage & family", "blurb": "Practical, short teaching for couples and parents."}'::jsonb),
('t-singles', '{"id": "t-singles", "name": "Singles & waiting well", "blurb": "Purpose, friendship and preparation for single believers."}'::jsonb),
('t-prayer', '{"id": "t-prayer", "name": "Prayer & fasting", "blurb": "Build a prayer life that lasts past the first week."}'::jsonb),
('t-faith', '{"id": "t-faith", "name": "Faith basics", "blurb": "New here or returning? Start with the foundations."}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- groups (8)
insert into public.groups (id, data) values
('g-youth', '{"id": "g-youth", "name": "Youth Fellowship", "desc": "Fridays 5:00 to 7:00 PM. Teaching, music and mentoring for teens and young adults.", "audience": "Ages 13 to 25", "join": "open", "mode": "conversation", "tags": ["Teens", "Music", "Mentoring"], "meets": "Fridays, 5:00 to 7:00 PM, Youth hall", "activities": ["Friday night teaching and worship", "Monthly mentoring circles", "Games and sports day", "Community clean-up outreach"]}'::jsonb),
('g-women', '{"id": "g-women", "name": "Women''s Fellowship", "desc": "Monthly teaching, prayer and projects led by the women of the church.", "audience": "Women", "join": "open", "mode": "conversation", "tags": ["Prayer", "Projects", "Teaching"], "meets": "First Saturday of the month, Church hall", "activities": ["Monthly teaching and prayer", "Skills and enterprise workshops", "Visits to the sick and elderly"]}'::jsonb),
('g-men', '{"id": "g-men", "name": "Men''s Fellowship", "desc": "Accountability, prayer and practical teaching for men.", "audience": "Men", "join": "open", "mode": "conversation", "tags": ["Accountability", "Prayer"], "meets": "Second Saturday of the month, 7:00 AM", "activities": ["Breakfast and accountability groups", "Practical teaching on fatherhood and work", "Community repair days"]}'::jsonb),
('g-singles', '{"id": "g-singles", "name": "Singles & Young Adults", "desc": "Teaching on purpose, friendship and preparing for marriage.", "audience": "Single adults", "join": "open", "mode": "conversation", "tags": ["Purpose", "Friendship"], "meets": "Alternate Sundays after service", "activities": ["Purpose and calling teaching", "Friendship and social evenings", "Preparing for marriage series"]}'::jsonb),
('g-couples', '{"id": "g-couples", "name": "Marriage & Couples", "desc": "A small, private group for married couples with a monthly evening.", "audience": "Married couples", "join": "approval", "mode": "conversation", "tags": ["Marriage", "Private"], "meets": "One evening a month", "activities": ["Monthly couples evening", "Marriage enrichment teaching", "Mentoring by older couples"]}'::jsonb),
('g-choir', '{"id": "g-choir", "name": "Choir & Worship Team", "desc": "Rehearsal schedules and song lists for the worship team.", "audience": "Singers and musicians", "join": "approval", "mode": "announce", "tags": ["Worship", "Music"], "meets": "Thursdays, 5:30 PM, rehearsal room", "activities": ["Weekly rehearsal", "Song lists for Sunday", "Special programmes and concerts"]}'::jsonb),
('g-prayer', '{"id": "g-prayer", "name": "Midweek Prayer Warriors", "desc": "Wednesdays 5:00 to 6:30 PM. Intercession for church and community.", "audience": "Everyone", "join": "open", "mode": "conversation", "tags": ["Intercession", "Community"], "meets": "Wednesdays, 5:00 to 6:30 PM", "activities": ["Midweek intercession", "Prayer for the community and nation", "Answered prayer testimonies"]}'::jsonb),
('g-new', '{"id": "g-new", "name": "New Believers Class", "desc": "Six short sessions on the basics of the faith.", "audience": "New believers", "join": "open", "mode": "conversation", "tags": ["Foundations", "Six weeks"], "meets": "Sundays after the main service", "activities": ["Six short sessions on the basics", "Friendly small-group discussion", "A mentor to walk with you"]}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- members (14)
insert into public.members (id, data) values
('m1', '{"id": "m1", "demo": true, "name": "Grace Bako", "email": "grace.bako@example.org", "phone": "08010000000", "age": "26–35", "marital": "Single", "gender": "Female", "area": "Mai-Gero", "concerns": ["Marriage & relationships", "Work & jobs"], "groups": {"g-singles": "active", "g-women": "active"}, "joinedAt": 1784119924398, "status": "active"}'::jsonb),
('m2', '{"id": "m2", "demo": true, "name": "Daniel Yusuf", "email": "daniel.yusuf@example.org", "phone": "08011111111", "age": "18–25", "marital": "Single", "gender": "Male", "area": "Kawo", "concerns": ["Youth & purpose", "Work & jobs"], "groups": {"g-youth": "active", "g-singles": "active"}, "joinedAt": 1785847924398, "status": "active"}'::jsonb),
('m3', '{"id": "m3", "demo": true, "name": "Ruth Adamu", "email": "ruth.adamu@example.org", "phone": "08012222222", "age": "36–50", "marital": "Married", "gender": "Female", "area": "Mai-Gero", "concerns": ["Parenting", "Finances & tithing"], "groups": {"g-women": "active", "g-couples": "active"}, "joinedAt": 1786711924398, "status": "active", "family": {"m4": {"rel": "spouse", "s": "ok"}, "m5": {"rel": "child", "s": "ok"}}, "kids": [{"id": "k1", "name": "Daniel", "born": 2016, "note": "Attends Sunday school"}, {"id": "k2", "name": "Esther", "born": 2019, "note": ""}]}'::jsonb),
('m4', '{"id": "m4", "demo": true, "name": "Samuel Danjuma", "email": "samuel.danjuma@example.org", "phone": "08013333333", "age": "36–50", "marital": "Married", "gender": "Male", "area": "Narayi", "concerns": ["Finances & tithing", "Faith & doctrine"], "groups": {"g-men": "active", "g-couples": "active"}, "joinedAt": 1787575924398, "status": "active", "family": {"m3": {"rel": "spouse", "s": "ok"}}, "kids": [{"id": "k1", "name": "Daniel", "born": 2016, "note": "Attends Sunday school"}, {"id": "k2", "name": "Esther", "born": 2019, "note": ""}]}'::jsonb),
('m5', '{"id": "m5", "demo": true, "name": "Esther Musa", "email": "esther.musa@example.org", "phone": "08014444444", "age": "Under 18", "marital": "Single", "gender": "Female", "area": "Mai-Gero", "concerns": ["Youth & purpose", "Faith & doctrine"], "groups": {"g-youth": "active"}, "joinedAt": 1788439924398, "status": "active", "family": {"m3": {"rel": "parent", "s": "ok"}}}'::jsonb),
('m6', '{"id": "m6", "demo": true, "name": "Joshua Ibrahim", "email": "joshua.ibrahim@example.org", "phone": "08015555555", "age": "26–35", "marital": "Single", "gender": "Male", "area": "Rigachikun", "concerns": ["Work & jobs", "Prayer life"], "groups": {"g-singles": "active", "g-prayer": "active"}, "joinedAt": 1788871924398, "status": "active"}'::jsonb),
('m7', '{"id": "m7", "demo": true, "name": "Naomi Audu", "email": "naomi.audu@example.org", "phone": "08016666666", "age": "18–25", "marital": "Single", "gender": "Female", "area": "Kawo", "concerns": ["Youth & purpose", "Marriage & relationships"], "groups": {"g-youth": "active", "g-singles": "active"}, "joinedAt": 1790167924398, "status": "active"}'::jsonb),
('m8', '{"id": "m8", "demo": true, "name": "Peter Gambo", "email": "peter.gambo@example.org", "phone": "08017777777", "age": "51+", "marital": "Married", "gender": "Male", "area": "Mai-Gero", "concerns": ["Health", "Discipleship"], "groups": {"g-men": "active", "g-prayer": "active"}, "joinedAt": 1790599924398, "status": "active"}'::jsonb),
('m9', '{"id": "m9", "demo": true, "name": "Deborah Haruna", "email": "deborah.haruna@example.org", "phone": "08018888888", "age": "26–35", "marital": "Married", "gender": "Female", "area": "Narayi", "concerns": ["Parenting", "Marriage & relationships"], "groups": {"g-women": "active"}, "joinedAt": 1791895924398, "status": "active"}'::jsonb),
('m10', '{"id": "m10", "demo": true, "name": "Isaac Kure", "email": "isaac.kure@example.org", "phone": "08019999999", "age": "18–25", "marital": "Single", "gender": "Male", "area": "Mai-Gero", "concerns": ["Faith & doctrine", "Discipleship"], "groups": {"g-youth": "active", "g-new": "active"}, "joinedAt": 1793191924398, "status": "active"}'::jsonb),
('m11', '{"id": "m11", "demo": true, "name": "Martha Bitrus", "email": "martha.bitrus@example.org", "phone": "08021111110", "age": "51+", "marital": "Widowed", "gender": "Female", "area": "Mai-Gero", "concerns": ["Health", "Prayer life"], "groups": {"g-prayer": "active", "g-women": "active"}, "joinedAt": 1793623924398, "status": "active"}'::jsonb),
('m12', '{"id": "m12", "demo": true, "name": "Emmanuel Sule", "email": "emmanuel.sule@example.org", "phone": "08022222221", "age": "26–35", "marital": "Single", "gender": "Male", "area": "Kawo", "concerns": ["Finances & tithing", "Work & jobs"], "groups": {"g-singles": "active"}, "joinedAt": 1794487924398, "status": "active"}'::jsonb),
('m13', '{"id": "m13", "demo": true, "name": "Lydia Okon", "email": "lydia.okon@example.org", "phone": "08023333332", "age": "36–50", "marital": "Divorced", "gender": "Female", "area": "Rigachikun", "concerns": ["Parenting", "Finances & tithing"], "groups": {"g-women": "active"}, "joinedAt": 1795351924398, "status": "active"}'::jsonb),
('m14', '{"id": "m14", "demo": true, "name": "Timothy Dogo", "email": "timothy.dogo@example.org", "phone": "08024444443", "age": "Under 18", "marital": "Single", "gender": "Male", "area": "Narayi", "concerns": ["Youth & purpose"], "groups": {"g-youth": "active"}, "joinedAt": 1796043124398, "status": "active"}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- content (18)
insert into public.content (id, data) values
('c1', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1794487924399, "id": "c1", "type": "teaching", "topic": "t-heresy", "title": "Three questions to test any teaching", "hook": "A simple test you can use the next time something sounds convincing.", "minutes": 4, "body": "Before you accept a teaching, ask three simple questions.\n\nFirst: does it lift up Jesus Christ as Lord and Saviour, or does it lift up the speaker? Second: does it agree with the whole Bible, not one verse pulled out alone? Third: does it produce the fruit of the Spirit, such as love, patience and self-control, in people who follow it?\n\nThe believers in Berea checked what they heard against the Scriptures every day. You can do the same. Write the teaching down, open your Bible, and ask these three questions slowly. Bring anything unclear to your pastor or your group.", "days": 0}'::jsonb),
('c2', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1795265524399, "id": "c2", "type": "teaching", "topic": "t-heresy", "title": "Why ''another gospel'' is dangerous", "hook": "False teaching rarely looks false. Here is how it hides.", "minutes": 5, "body": "Paul warned the Galatians about ''another gospel''. It sounds close to the truth, which is why it is dangerous.\n\nA false gospel usually adds something to Christ (you must also do this to be saved) or takes something away (sin is not serious, the cross is not needed). Either way, the centre moves from what Christ has done to what we can achieve or avoid.\n\nThe cure is not suspicion of everyone. It is knowing the true gospel well: Christ died for our sins, was buried and rose again. When you know the real thing, the copies are easier to spot.", "days": 0}'::jsonb),
('c3', '{"audience": "all", "history": [{"at": 1795870324399, "by": "Church admin", "act": "publish", "note": ""}, {"at": 1796820724399, "by": "Senior pastor", "act": "unpublish", "note": "Strong reactions in the comments. Paused for 7 days while the pastor reviews."}], "status": "unpublished", "publishedAt": 1795870324399, "id": "c3", "type": "teaching", "topic": "t-heresy", "title": "Miracle claims: how to weigh them", "hook": "Slow down before you share or follow a dramatic story.", "minutes": 3, "body": "Stories of miracles can encourage faith. They can also be used to pressure people.\n\nWhen you hear a dramatic claim, slow down. Is Christ being honoured? Is anyone being asked to pay or promise something in return? Do the leaders welcome questions? A healthy ministry can be questioned without anger.\n\nPray, ask, and look for the fruit over time.", "days": 0, "pausedUntil": 1797252724399}'::jsonb),
('c4', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1795524724399, "id": "c4", "type": "teaching", "topic": "t-tithing", "title": "What tithing means: a 4-minute walk-through", "hook": "What the Bible says and a simple way to start.", "minutes": 4, "body": "Tithe means a tenth. In the Old Testament, God''s people gave a tenth of their increase to support the temple and the Levites, and to care for the poor.\n\nIn the New Testament the emphasis moves to generous, willing, regular giving. Paul tells the Corinthians that each person should decide in their heart, not give out of pressure. Many Christians still use the tenth as a starting point because it is a clear, faithful habit.\n\nThree practical steps: decide your amount before Sunday, give regularly, and ask the church for a report of how giving is used. Honest churches are glad to show it.", "days": 0}'::jsonb),
('c5', '{"audience": "all", "history": [{"at": 1796907124399, "by": "Media team", "act": "submit", "note": ""}, {"at": 1796993524399, "by": "Senior pastor", "act": "approve", "note": ""}], "status": "approved", "publishedAt": null, "id": "c5", "type": "teaching", "topic": "t-tithing", "title": "Giving with joy, not pressure", "hook": "If giving has felt like a burden, start here.", "minutes": 3, "body": "God loves a cheerful giver. Cheerful means free from fear and free from pressure.\n\nIf you are struggling financially, speak to a pastor. Giving is never meant to push a family into hunger or debt. Start small, give consistently, and grow as God provides.\n\nGiving is worship. It says: everything I have is yours.", "days": 0}'::jsonb),
('c6', '{"audience": "all", "history": [{"at": 1796993524399, "by": "Media team", "act": "submit", "note": ""}], "status": "submitted", "publishedAt": null, "id": "c6", "type": "teaching", "topic": "t-tithing", "title": "Where does the offering go?", "hook": "A plain report of how last year''s giving was used.", "minutes": 4, "body": "Every offering supports four things: the ministry of the Word, care for people in need, the building and equipment we use together, and outreach beyond our walls.\n\nThis talk will walk through last year''s giving summary and show where each naira went, so that every member can see how their giving is used.", "days": 0}'::jsonb),
('c7', '{"audience": "g-singles", "history": [], "status": "published", "publishedAt": 1796302324399, "id": "c7", "type": "teaching", "topic": "t-singles", "title": "Waiting well: purpose before partnership", "hook": "Three things to build while you wait.", "minutes": 4, "body": "Waiting is not wasted time. It is preparation time.\n\nUse this season to build three things: a settled walk with God, real friendships with people of both sexes in church, and a clear sense of your work and calling. A person who has these is ready to love someone well, whether or not marriage comes soon.\n\nAsk yourself this week: what one habit will I build before I am asked to share my life with someone?", "days": 0}'::jsonb),
('c8', '{"audience": "g-couples", "history": [], "status": "published", "publishedAt": 1796561524399, "id": "c8", "type": "teaching", "topic": "t-marriage", "title": "A ten-minute weekly check-in for couples", "hook": "A small habit that protects a marriage.", "minutes": 3, "body": "Ten minutes once a week can protect a marriage.\n\nSit down together, phones away. Each person shares one thing they appreciated this week, one thing that was hard, and one way the other can help next week. Then pray for each other out loud, even if briefly.\n\nStart this week. Small habits repeated kindly do more than rare big conversations.", "days": 0}'::jsonb),
('c9', '{"audience": "all", "history": [], "status": "draft", "publishedAt": null, "id": "c9", "type": "teaching", "topic": "t-prayer", "title": "Praying when words run out", "hook": "What to do when prayer feels dry.", "minutes": 3, "body": "There are seasons when you sit down to pray and nothing comes. Do not stop. Romans 8 says the Spirit helps us in our weakness.\n\nTry this: read one psalm slowly, then say its words back to God as your own prayer.", "days": 0}'::jsonb),
('c10', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1796907124399, "id": "c10", "type": "announcement", "title": "New Year Covenant Night", "hook": "31 December from 10:00 PM. Come early.", "minutes": 1, "body": "Join us on 31 December from 10:00 PM for the New Year Covenant Night. Come early, bring a friend, and write down one thing you are trusting God for in the new year.", "days": 7, "expiresAt": 1797511924399}'::jsonb),
('c11', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1795351924399, "id": "c11", "type": "announcement", "title": "Harvest Thanksgiving thank-you", "hook": "Thank you to everyone who gave and served.", "minutes": 1, "body": "Thank you to everyone who gave and served at the Harvest Thanksgiving service.", "days": 7, "expiresAt": 1795956724399}'::jsonb),
('c12', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1796734324399, "id": "c12", "type": "news", "title": "Borehole project reaches phase 2", "hook": "Drilling is complete. Tank stand is next.", "minutes": 1, "body": "The borehole project has reached its second phase. Drilling is complete and the next step is the tank stand and piping. Thank you to all who gave. A full report will be shared at the next church meeting.", "days": 14, "expiresAt": 1797943924399}'::jsonb),
('c13', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1796993524399, "id": "c13", "type": "devotional", "title": "Dressed and ready today", "hook": "One small way to be ready before tonight.", "minutes": 1, "body": "''Be dressed ready for service and keep your lamps burning.'' What is one small way you can be ready today? Pray about it and do it before tonight.", "days": 3, "expiresAt": 1797252724399}'::jsonb),
('s1', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1796475124400, "id": "s1", "type": "sermon", "topic": "t-faith", "series": "Keep Your Lamps Burning (2026)", "speaker": "Senior pastor", "title": "Ready and watching", "hook": "Jesus asks his followers to live as people who expect him.", "minutes": 38, "body": "Jesus asks his followers to live as people who expect him. Readiness is not fear, it is steady faithfulness in ordinary days.", "points": ["Readiness is daily, not occasional", "Watchfulness includes serving others", "The master returns to find servants at work"], "days": 0, "sermonDate": 1796475124400}'::jsonb),
('s2', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1795870324400, "id": "s2", "type": "sermon", "topic": "t-prayer", "series": "Keep Your Lamps Burning (2026)", "speaker": "Senior pastor", "title": "Oil that lasts", "hook": "A lamp needs oil to keep burning.", "minutes": 40, "body": "A lamp needs oil to keep burning. This sermon looks at the habits that keep faith alive over years, not weeks.", "points": ["Prayer and Scripture are the oil", "Do not borrow another person''s faith", "Small habits kept for years"], "days": 0, "sermonDate": 1795870324400}'::jsonb),
('s3', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1795265524400, "id": "s3", "type": "sermon", "topic": "t-tithing", "series": "Keep Your Lamps Burning (2026)", "speaker": "Senior pastor", "title": "Faithful with what is given", "hook": "Everything we have is entrusted to us.", "minutes": 42, "body": "Everything we have is entrusted to us. Faithfulness is measured by how we use it, not how much we have.", "points": ["Stewardship covers time, skill and money", "Faithfulness is small and steady", "Give account joyfully"], "days": 0, "sermonDate": 1795265524400}'::jsonb),
('s4', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1794660724400, "id": "s4", "type": "sermon", "topic": "t-faith", "series": "Keep Your Lamps Burning (2026)", "speaker": "Senior pastor", "title": "A light that is not hidden", "hook": "Light is meant to be seen.", "minutes": 44, "body": "Light is meant to be seen. We look at how our homes, work and neighbourhood can show the gospel without noise.", "points": ["Be known for good works", "Speak with gentleness and clarity", "Light shines in ordinary places"], "days": 0, "sermonDate": 1794660724400}'::jsonb),
('s5', '{"audience": "all", "history": [], "status": "published", "publishedAt": 1794055924400, "id": "s5", "type": "sermon", "topic": "t-faith", "series": "Keep Your Lamps Burning (2026)", "speaker": "Senior pastor", "title": "Dressed for action", "hook": "Preparation means removing what slows us down and putting on what equips us for service.", "minutes": 46, "body": "Preparation means removing what slows us down and putting on what equips us for service.", "points": ["Lay aside every weight", "Put on love and humility", "Serve where you are placed"], "days": 0, "sermonDate": 1794055924400}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- events (5)
insert into public.events (id, data) values
('e1', '{"id": "e1", "title": "Sunday Main Service", "at": 1797148800000, "endH": "12:00", "place": "ECWA Gospel Church, Mai-Gero", "desc": "Worship, the Word and fellowship. Children and youth programmes run alongside.", "groupId": ""}'::jsonb),
('e2', '{"id": "e2", "title": "Midweek Prayer", "at": 1797440400000, "endH": "18:30", "place": "Church main hall", "desc": "Intercession for the church, families and community.", "groupId": "g-prayer"}'::jsonb),
('e3', '{"id": "e3", "title": "Youth Fellowship", "at": 1797613200000, "endH": "19:00", "place": "Youth hall", "desc": "Teaching, music and mentoring.", "groupId": "g-youth"}'::jsonb),
('e4', '{"id": "e4", "title": "New Year Covenant Night", "at": 1798754400000, "endH": "01:00", "place": "Church main hall", "desc": "Prayer, testimony and a covenant moment as the year turns.", "groupId": ""}'::jsonb),
('e5', '{"id": "e5", "title": "Couples evening", "at": 1799153524401, "endH": "20:30", "place": "Fellowship hall", "desc": "A relaxed evening with a short teaching and dinner.", "groupId": "g-couples"}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- prayers (4)
insert into public.prayers (id, data) values
('p1', '{"id": "p1", "memberId": "m3", "text": "Please pray for my son''s exams next week. He is anxious.", "cat": "Family", "anon": false, "createdAt": 1796993524401, "status": "open"}'::jsonb),
('p2', '{"id": "p2", "memberId": "m6", "text": "Praying for a job after two years of searching. Asking for open doors.", "cat": "Work & provision", "anon": true, "createdAt": 1796907124401, "status": "open"}'::jsonb),
('p3', '{"id": "p3", "memberId": "m11", "text": "Thank God for good test results. Please give thanks with me.", "cat": "Thanksgiving", "anon": false, "createdAt": 1796734324401, "status": "answered"}'::jsonb),
('p4', '{"id": "p4", "memberId": "m4", "text": "Wisdom for our family as we plan a move.", "cat": "Guidance", "anon": false, "createdAt": 1796647924401, "status": "open"}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- requests (3)
insert into public.requests (id, data) values
('r1', '{"id": "r1", "memberId": "m7", "type": "counselling", "text": "I would like to talk with someone about a relationship decision.", "status": "new", "createdAt": 1796993524401}'::jsonb),
('r2', '{"id": "r2", "memberId": "m4", "type": "question", "text": "Is it right to give above the tenth when we are repaying a loan?", "status": "replied", "reply": "Thank you for asking. Please come and talk with me after Sunday service. Do not let giving push your family into hardship.", "repliedAt": 1796907124401, "createdAt": 1796820724401}'::jsonb),
('r3', '{"id": "r3", "memberId": "m13", "type": "visit", "text": "Please visit my mother who has been ill at home.", "status": "seen", "createdAt": 1796907124401}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- listings (2)
insert into public.listings (id, data) values
('b1', '{"id": "b1", "memberId": "m3", "biz": "Ruth''s Kitchen", "cat": "Food & catering", "desc": "Home-style catering for events, weddings and church functions.", "contact": "0801 000 0001", "website": "https://example.com/ruths-kitchen", "address": "12 Church Road, Mai-Gero", "offers": ["Wedding and event catering", "Small chops and party packs", "Church function meals", "Delivery within Mai-Gero"], "tags": ["Catering", "Events"], "status": "approved", "paid": true, "fee": 300, "createdAt": 1796043124401, "expiresAt": 1798635124401}'::jsonb),
('b2', '{"id": "b2", "memberId": "m6", "biz": "Joshua Tech Fix", "cat": "Tech & media", "desc": "Phone and laptop repairs, sound system setup.", "contact": "0801 000 0002", "offers": ["Phone and laptop repairs", "Sound system setup"], "tags": ["Repairs"], "status": "pending", "paid": false, "fee": 300, "createdAt": 1796993524401}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- actions (8)
insert into public.actions (id, data) values
('a1', '{"id": "a1", "n": 1, "title": "Topic-based teaching pages", "detail": "Group content by topic (heresies, tithing and so on). Members go straight to what they care about. Feedback on every piece. Keep talks to 3 to 5 minutes. Decide the \"so what?\" that makes people come.", "status": "built", "owner": "Media team", "notes": "Built: Topics page, feedback buttons on each piece, 3 to 5 minute guidance in the content form."}'::jsonb),
('a2', '{"id": "a2", "n": 2, "title": "Keeping people coming back", "detail": "Plan for the first visit (about 5 seconds). WhatsApp is the competitor. Give more reasons to open the app, such as prayer-request posting.", "status": "built", "owner": "Church admin", "notes": "Built: a hook on the home screen, daily word and streak, prayer wall with \"I prayed\" notifications, group chat, pastor replies."}'::jsonb),
('a3', '{"id": "a3", "n": 3, "title": "Content approval workflow", "detail": "Submit, then Senior Pastor approves. Approving does not publish. Publishing is separate. Leaders can unpublish for a while. Items have expiry dates. Categories have their own durations.", "status": "built", "owner": "Senior pastor", "notes": "Built: five-stage board, role gates, history trail, pause with return date, expiry per category."}'::jsonb),
('a4', '{"id": "a4", "n": 4, "title": "Reports and insights", "detail": "Report on how members use the app, what concerns them, and who they are, so leaders can plan ministry around who is actually in the church.", "status": "built", "owner": "Church admin", "notes": "Built: Reports page with demographics, concerns, group sizes and content engagement."}'::jsonb),
('a5', '{"id": "a5", "n": 5, "title": "Support for the church media team", "detail": "Two options: the build team creates content and hands over, or works alongside until the media team can run it alone.", "status": "built", "owner": "Media team", "notes": "Built: Media team page with the two options and a submission checklist."}'::jsonb),
('a6', '{"id": "a6", "n": 6, "title": "Business listings to pay for the app", "detail": "Members advertise their businesses at the church''s discretion for a small fee that covers running costs, so the app stays free for the church.", "status": "built", "owner": "Church admin", "notes": "Built: Business listings with approval, fee tracking and expiry."}'::jsonb),
('a7', '{"id": "a7", "n": 7, "title": "Follow-up with the pastor", "detail": "The pastor raised money pressure after years in full-time ministry and asked about earning through technology. Ideas: a referral or partnership arrangement where he connects clients and is paid for his credibility, and including him in learning-platform (LMS) sessions.", "status": "followup", "owner": "Project lead", "notes": ""}'::jsonb),
('a8', '{"id": "a8", "n": 8, "title": "Open question: two-way or announcements only?", "detail": "Should members be able to talk back, or should the church only announce to members? A decision is needed.", "status": "decision", "owner": "Senior pastor", "notes": "Recommended: hybrid. Private channels to the pastor, moderated group chats, announcement-only groups where needed. Change it in the panel above."}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- feedback (189)
insert into public.feedback (id, data) values
('view_c1_m13', '{"id": "view_c1_m13", "kind": "view", "contentId": "c1", "memberId": "m13", "at": 1796388724402}'::jsonb),
('view_c1_m1', '{"id": "view_c1_m1", "kind": "view", "contentId": "c1", "memberId": "m1", "at": 1795956724402}'::jsonb),
('vote_c1_m1', '{"id": "vote_c1_m1", "kind": "up", "contentId": "c1", "memberId": "m1", "at": 1796820724402}'::jsonb),
('view_c1_m8', '{"id": "view_c1_m8", "kind": "view", "contentId": "c1", "memberId": "m8", "at": 1796561524402}'::jsonb),
('vote_c1_m8', '{"id": "vote_c1_m8", "kind": "up", "contentId": "c1", "memberId": "m8", "at": 1796820724402}'::jsonb),
('view_c1_m11', '{"id": "view_c1_m11", "kind": "view", "contentId": "c1", "memberId": "m11", "at": 1796215924402}'::jsonb),
('vote_c1_m11', '{"id": "vote_c1_m11", "kind": "up", "contentId": "c1", "memberId": "m11", "at": 1796820724402}'::jsonb),
('view_c2_m6', '{"id": "view_c2_m6", "kind": "view", "contentId": "c2", "memberId": "m6", "at": 1796561524402}'::jsonb),
('vote_c2_m6', '{"id": "vote_c2_m6", "kind": "up", "contentId": "c2", "memberId": "m6", "at": 1796820724402}'::jsonb),
('view_c2_m12', '{"id": "view_c2_m12", "kind": "view", "contentId": "c2", "memberId": "m12", "at": 1796647924402}'::jsonb),
('vote_c2_m12', '{"id": "vote_c2_m12", "kind": "down", "contentId": "c2", "memberId": "m12", "at": 1796820724402}'::jsonb),
('view_c2_m2', '{"id": "view_c2_m2", "kind": "view", "contentId": "c2", "memberId": "m2", "at": 1796388724402}'::jsonb),
('vote_c2_m2', '{"id": "vote_c2_m2", "kind": "up", "contentId": "c2", "memberId": "m2", "at": 1796820724402}'::jsonb),
('view_c2_m4', '{"id": "view_c2_m4", "kind": "view", "contentId": "c2", "memberId": "m4", "at": 1796388724402}'::jsonb),
('vote_c2_m4', '{"id": "vote_c2_m4", "kind": "up", "contentId": "c2", "memberId": "m4", "at": 1796820724402}'::jsonb),
('view_c2_m8', '{"id": "view_c2_m8", "kind": "view", "contentId": "c2", "memberId": "m8", "at": 1796302324402}'::jsonb),
('vote_c2_m8', '{"id": "vote_c2_m8", "kind": "up", "contentId": "c2", "memberId": "m8", "at": 1796820724402}'::jsonb),
('view_c2_m13', '{"id": "view_c2_m13", "kind": "view", "contentId": "c2", "memberId": "m13", "at": 1796388724402}'::jsonb),
('vote_c2_m13', '{"id": "vote_c2_m13", "kind": "down", "contentId": "c2", "memberId": "m13", "at": 1796820724402}'::jsonb),
('view_c2_m7', '{"id": "view_c2_m7", "kind": "view", "contentId": "c2", "memberId": "m7", "at": 1796907124402}'::jsonb),
('vote_c2_m7', '{"id": "vote_c2_m7", "kind": "down", "contentId": "c2", "memberId": "m7", "at": 1796820724402}'::jsonb),
('view_c2_m9', '{"id": "view_c2_m9", "kind": "view", "contentId": "c2", "memberId": "m9", "at": 1796561524402}'::jsonb),
('vote_c2_m9', '{"id": "vote_c2_m9", "kind": "up", "contentId": "c2", "memberId": "m9", "at": 1796820724402}'::jsonb),
('view_c2_m3', '{"id": "view_c2_m3", "kind": "view", "contentId": "c2", "memberId": "m3", "at": 1797079924402}'::jsonb),
('view_c2_m11', '{"id": "view_c2_m11", "kind": "view", "contentId": "c2", "memberId": "m11", "at": 1796907124402}'::jsonb),
('vote_c2_m11', '{"id": "vote_c2_m11", "kind": "up", "contentId": "c2", "memberId": "m11", "at": 1796820724402}'::jsonb),
('view_c3_m6', '{"id": "view_c3_m6", "kind": "view", "contentId": "c3", "memberId": "m6", "at": 1796647924402}'::jsonb),
('view_c3_m12', '{"id": "view_c3_m12", "kind": "view", "contentId": "c3", "memberId": "m12", "at": 1796215924402}'::jsonb),
('vote_c3_m12', '{"id": "vote_c3_m12", "kind": "up", "contentId": "c3", "memberId": "m12", "at": 1796820724402}'::jsonb),
('view_c3_m14', '{"id": "view_c3_m14", "kind": "view", "contentId": "c3", "memberId": "m14", "at": 1796734324402}'::jsonb),
('view_c3_m3', '{"id": "view_c3_m3", "kind": "view", "contentId": "c3", "memberId": "m3", "at": 1796043124402}'::jsonb),
('view_c3_m11', '{"id": "view_c3_m11", "kind": "view", "contentId": "c3", "memberId": "m11", "at": 1796043124402}'::jsonb),
('vote_c3_m11', '{"id": "vote_c3_m11", "kind": "up", "contentId": "c3", "memberId": "m11", "at": 1796820724402}'::jsonb),
('vote_c3_m3', '{"id": "vote_c3_m3", "kind": "up", "contentId": "c3", "memberId": "m3", "at": 1796820724402}'::jsonb),
('view_c3_m10', '{"id": "view_c3_m10", "kind": "view", "contentId": "c3", "memberId": "m10", "at": 1796561524402}'::jsonb),
('vote_c3_m10', '{"id": "vote_c3_m10", "kind": "up", "contentId": "c3", "memberId": "m10", "at": 1796820724402}'::jsonb),
('view_c3_m5', '{"id": "view_c3_m5", "kind": "view", "contentId": "c3", "memberId": "m5", "at": 1796993524402}'::jsonb),
('vote_c3_m5', '{"id": "vote_c3_m5", "kind": "up", "contentId": "c3", "memberId": "m5", "at": 1796820724402}'::jsonb),
('view_c3_m4', '{"id": "view_c3_m4", "kind": "view", "contentId": "c3", "memberId": "m4", "at": 1796302324402}'::jsonb),
('vote_c3_m4', '{"id": "vote_c3_m4", "kind": "up", "contentId": "c3", "memberId": "m4", "at": 1796820724402}'::jsonb),
('view_c4_m12', '{"id": "view_c4_m12", "kind": "view", "contentId": "c4", "memberId": "m12", "at": 1795956724402}'::jsonb),
('view_c4_m1', '{"id": "view_c4_m1", "kind": "view", "contentId": "c4", "memberId": "m1", "at": 1797079924402}'::jsonb),
('vote_c4_m1', '{"id": "vote_c4_m1", "kind": "up", "contentId": "c4", "memberId": "m1", "at": 1796820724402}'::jsonb),
('view_c4_m13', '{"id": "view_c4_m13", "kind": "view", "contentId": "c4", "memberId": "m13", "at": 1796907124402}'::jsonb),
('vote_c4_m13', '{"id": "vote_c4_m13", "kind": "up", "contentId": "c4", "memberId": "m13", "at": 1796820724402}'::jsonb),
('view_c4_m4', '{"id": "view_c4_m4", "kind": "view", "contentId": "c4", "memberId": "m4", "at": 1796043124402}'::jsonb),
('view_c4_m10', '{"id": "view_c4_m10", "kind": "view", "contentId": "c4", "memberId": "m10", "at": 1796475124402}'::jsonb),
('vote_c4_m10', '{"id": "vote_c4_m10", "kind": "up", "contentId": "c4", "memberId": "m10", "at": 1796820724402}'::jsonb),
('view_c4_m2', '{"id": "view_c4_m2", "kind": "view", "contentId": "c4", "memberId": "m2", "at": 1796647924402}'::jsonb),
('vote_c4_m2', '{"id": "vote_c4_m2", "kind": "down", "contentId": "c4", "memberId": "m2", "at": 1796820724402}'::jsonb),
('view_c4_m3', '{"id": "view_c4_m3", "kind": "view", "contentId": "c4", "memberId": "m3", "at": 1796475124402}'::jsonb),
('vote_c4_m3', '{"id": "vote_c4_m3", "kind": "up", "contentId": "c4", "memberId": "m3", "at": 1796820724402}'::jsonb),
('view_c4_m8', '{"id": "view_c4_m8", "kind": "view", "contentId": "c4", "memberId": "m8", "at": 1797079924402}'::jsonb),
('view_c7_m7', '{"id": "view_c7_m7", "kind": "view", "contentId": "c7", "memberId": "m7", "at": 1796907124402}'::jsonb),
('view_c7_m11', '{"id": "view_c7_m11", "kind": "view", "contentId": "c7", "memberId": "m11", "at": 1796561524402}'::jsonb),
('vote_c7_m11', '{"id": "vote_c7_m11", "kind": "down", "contentId": "c7", "memberId": "m11", "at": 1796820724402}'::jsonb),
('view_c7_m2', '{"id": "view_c7_m2", "kind": "view", "contentId": "c7", "memberId": "m2", "at": 1796388724402}'::jsonb),
('vote_c7_m2', '{"id": "vote_c7_m2", "kind": "up", "contentId": "c7", "memberId": "m2", "at": 1796820724402}'::jsonb),
('view_c7_m6', '{"id": "view_c7_m6", "kind": "view", "contentId": "c7", "memberId": "m6", "at": 1796388724402}'::jsonb),
('vote_c7_m6', '{"id": "vote_c7_m6", "kind": "up", "contentId": "c7", "memberId": "m6", "at": 1796820724402}'::jsonb),
('view_c7_m5', '{"id": "view_c7_m5", "kind": "view", "contentId": "c7", "memberId": "m5", "at": 1796302324402}'::jsonb),
('vote_c7_m5', '{"id": "vote_c7_m5", "kind": "up", "contentId": "c7", "memberId": "m5", "at": 1796820724402}'::jsonb),
('view_c8_m8', '{"id": "view_c8_m8", "kind": "view", "contentId": "c8", "memberId": "m8", "at": 1796734324402}'::jsonb),
('vote_c8_m8', '{"id": "vote_c8_m8", "kind": "down", "contentId": "c8", "memberId": "m8", "at": 1796820724402}'::jsonb),
('view_c8_m12', '{"id": "view_c8_m12", "kind": "view", "contentId": "c8", "memberId": "m12", "at": 1797079924402}'::jsonb),
('vote_c8_m12', '{"id": "vote_c8_m12", "kind": "up", "contentId": "c8", "memberId": "m12", "at": 1796820724402}'::jsonb),
('view_c8_m1', '{"id": "view_c8_m1", "kind": "view", "contentId": "c8", "memberId": "m1", "at": 1796475124402}'::jsonb),
('view_c8_m6', '{"id": "view_c8_m6", "kind": "view", "contentId": "c8", "memberId": "m6", "at": 1796043124402}'::jsonb),
('vote_c8_m6', '{"id": "vote_c8_m6", "kind": "down", "contentId": "c8", "memberId": "m6", "at": 1796820724402}'::jsonb),
('view_c8_m4', '{"id": "view_c8_m4", "kind": "view", "contentId": "c8", "memberId": "m4", "at": 1796993524402}'::jsonb),
('view_c8_m2', '{"id": "view_c8_m2", "kind": "view", "contentId": "c8", "memberId": "m2", "at": 1796734324402}'::jsonb),
('vote_c8_m2', '{"id": "vote_c8_m2", "kind": "up", "contentId": "c8", "memberId": "m2", "at": 1796820724402}'::jsonb),
('view_c8_m3', '{"id": "view_c8_m3", "kind": "view", "contentId": "c8", "memberId": "m3", "at": 1796302324402}'::jsonb),
('view_c8_m7', '{"id": "view_c8_m7", "kind": "view", "contentId": "c8", "memberId": "m7", "at": 1797079924402}'::jsonb),
('vote_c8_m7', '{"id": "vote_c8_m7", "kind": "up", "contentId": "c8", "memberId": "m7", "at": 1796820724402}'::jsonb),
('view_c10_m6', '{"id": "view_c10_m6", "kind": "view", "contentId": "c10", "memberId": "m6", "at": 1796475124402}'::jsonb),
('view_c10_m14', '{"id": "view_c10_m14", "kind": "view", "contentId": "c10", "memberId": "m14", "at": 1796388724402}'::jsonb),
('vote_c10_m14', '{"id": "vote_c10_m14", "kind": "up", "contentId": "c10", "memberId": "m14", "at": 1796820724402}'::jsonb),
('view_c10_m3', '{"id": "view_c10_m3", "kind": "view", "contentId": "c10", "memberId": "m3", "at": 1795956724402}'::jsonb),
('vote_c10_m3', '{"id": "vote_c10_m3", "kind": "up", "contentId": "c10", "memberId": "m3", "at": 1796820724402}'::jsonb),
('view_c10_m10', '{"id": "view_c10_m10", "kind": "view", "contentId": "c10", "memberId": "m10", "at": 1796215924402}'::jsonb),
('vote_c10_m10', '{"id": "vote_c10_m10", "kind": "up", "contentId": "c10", "memberId": "m10", "at": 1796820724402}'::jsonb),
('view_c10_m4', '{"id": "view_c10_m4", "kind": "view", "contentId": "c10", "memberId": "m4", "at": 1797079924402}'::jsonb),
('view_c10_m8', '{"id": "view_c10_m8", "kind": "view", "contentId": "c10", "memberId": "m8", "at": 1796647924402}'::jsonb),
('view_c11_m8', '{"id": "view_c11_m8", "kind": "view", "contentId": "c11", "memberId": "m8", "at": 1797079924402}'::jsonb),
('vote_c11_m8', '{"id": "vote_c11_m8", "kind": "up", "contentId": "c11", "memberId": "m8", "at": 1796820724402}'::jsonb),
('view_c11_m13', '{"id": "view_c11_m13", "kind": "view", "contentId": "c11", "memberId": "m13", "at": 1796647924402}'::jsonb),
('vote_c11_m13', '{"id": "vote_c11_m13", "kind": "down", "contentId": "c11", "memberId": "m13", "at": 1796820724402}'::jsonb),
('view_c11_m1', '{"id": "view_c11_m1", "kind": "view", "contentId": "c11", "memberId": "m1", "at": 1796129524402}'::jsonb),
('vote_c11_m1', '{"id": "vote_c11_m1", "kind": "up", "contentId": "c11", "memberId": "m1", "at": 1796820724402}'::jsonb),
('view_c11_m11', '{"id": "view_c11_m11", "kind": "view", "contentId": "c11", "memberId": "m11", "at": 1796129524402}'::jsonb),
('vote_c11_m11', '{"id": "vote_c11_m11", "kind": "up", "contentId": "c11", "memberId": "m11", "at": 1796820724402}'::jsonb),
('view_c11_m4', '{"id": "view_c11_m4", "kind": "view", "contentId": "c11", "memberId": "m4", "at": 1796647924402}'::jsonb),
('vote_c11_m4', '{"id": "vote_c11_m4", "kind": "up", "contentId": "c11", "memberId": "m4", "at": 1796820724402}'::jsonb),
('view_c11_m12', '{"id": "view_c11_m12", "kind": "view", "contentId": "c11", "memberId": "m12", "at": 1796647924402}'::jsonb),
('vote_c11_m12', '{"id": "vote_c11_m12", "kind": "up", "contentId": "c11", "memberId": "m12", "at": 1796820724402}'::jsonb),
('view_c11_m6', '{"id": "view_c11_m6", "kind": "view", "contentId": "c11", "memberId": "m6", "at": 1796302324402}'::jsonb),
('view_c11_m3', '{"id": "view_c11_m3", "kind": "view", "contentId": "c11", "memberId": "m3", "at": 1796043124402}'::jsonb),
('view_c11_m7', '{"id": "view_c11_m7", "kind": "view", "contentId": "c11", "memberId": "m7", "at": 1796647924402}'::jsonb),
('vote_c11_m7', '{"id": "vote_c11_m7", "kind": "up", "contentId": "c11", "memberId": "m7", "at": 1796820724402}'::jsonb),
('view_c11_m5', '{"id": "view_c11_m5", "kind": "view", "contentId": "c11", "memberId": "m5", "at": 1796561524402}'::jsonb),
('vote_c11_m5', '{"id": "vote_c11_m5", "kind": "up", "contentId": "c11", "memberId": "m5", "at": 1796820724402}'::jsonb),
('view_c12_m1', '{"id": "view_c12_m1", "kind": "view", "contentId": "c12", "memberId": "m1", "at": 1796388724402}'::jsonb),
('view_c12_m3', '{"id": "view_c12_m3", "kind": "view", "contentId": "c12", "memberId": "m3", "at": 1796129524402}'::jsonb),
('vote_c12_m3', '{"id": "vote_c12_m3", "kind": "up", "contentId": "c12", "memberId": "m3", "at": 1796820724402}'::jsonb),
('view_c12_m6', '{"id": "view_c12_m6", "kind": "view", "contentId": "c12", "memberId": "m6", "at": 1796647924402}'::jsonb),
('vote_c12_m6', '{"id": "vote_c12_m6", "kind": "up", "contentId": "c12", "memberId": "m6", "at": 1796820724402}'::jsonb),
('view_c12_m5', '{"id": "view_c12_m5", "kind": "view", "contentId": "c12", "memberId": "m5", "at": 1796561524402}'::jsonb),
('vote_c12_m5', '{"id": "vote_c12_m5", "kind": "up", "contentId": "c12", "memberId": "m5", "at": 1796820724402}'::jsonb),
('view_c12_m7', '{"id": "view_c12_m7", "kind": "view", "contentId": "c12", "memberId": "m7", "at": 1796043124402}'::jsonb),
('vote_c12_m7', '{"id": "vote_c12_m7", "kind": "up", "contentId": "c12", "memberId": "m7", "at": 1796820724402}'::jsonb),
('view_c12_m10', '{"id": "view_c12_m10", "kind": "view", "contentId": "c12", "memberId": "m10", "at": 1796129524402}'::jsonb),
('view_c12_m11', '{"id": "view_c12_m11", "kind": "view", "contentId": "c12", "memberId": "m11", "at": 1795956724402}'::jsonb),
('vote_c12_m11', '{"id": "vote_c12_m11", "kind": "up", "contentId": "c12", "memberId": "m11", "at": 1796820724402}'::jsonb),
('view_c13_m6', '{"id": "view_c13_m6", "kind": "view", "contentId": "c13", "memberId": "m6", "at": 1797079924402}'::jsonb),
('view_c13_m14', '{"id": "view_c13_m14", "kind": "view", "contentId": "c13", "memberId": "m14", "at": 1797079924402}'::jsonb),
('vote_c13_m14', '{"id": "vote_c13_m14", "kind": "up", "contentId": "c13", "memberId": "m14", "at": 1796820724402}'::jsonb),
('vote_c13_m6', '{"id": "vote_c13_m6", "kind": "up", "contentId": "c13", "memberId": "m6", "at": 1796820724402}'::jsonb),
('view_c13_m7', '{"id": "view_c13_m7", "kind": "view", "contentId": "c13", "memberId": "m7", "at": 1796647924402}'::jsonb),
('vote_c13_m7', '{"id": "vote_c13_m7", "kind": "up", "contentId": "c13", "memberId": "m7", "at": 1796820724402}'::jsonb),
('view_c13_m3', '{"id": "view_c13_m3", "kind": "view", "contentId": "c13", "memberId": "m3", "at": 1796388724402}'::jsonb),
('view_c13_m8', '{"id": "view_c13_m8", "kind": "view", "contentId": "c13", "memberId": "m8", "at": 1797079924402}'::jsonb),
('vote_c13_m8', '{"id": "vote_c13_m8", "kind": "down", "contentId": "c13", "memberId": "m8", "at": 1796820724402}'::jsonb),
('view_c13_m11', '{"id": "view_c13_m11", "kind": "view", "contentId": "c13", "memberId": "m11", "at": 1796993524402}'::jsonb),
('vote_c13_m11', '{"id": "vote_c13_m11", "kind": "up", "contentId": "c13", "memberId": "m11", "at": 1796820724402}'::jsonb),
('view_c13_m12', '{"id": "view_c13_m12", "kind": "view", "contentId": "c13", "memberId": "m12", "at": 1796129524402}'::jsonb),
('vote_c13_m12', '{"id": "vote_c13_m12", "kind": "up", "contentId": "c13", "memberId": "m12", "at": 1796820724402}'::jsonb),
('view_c13_m5', '{"id": "view_c13_m5", "kind": "view", "contentId": "c13", "memberId": "m5", "at": 1795956724402}'::jsonb),
('vote_c13_m5', '{"id": "vote_c13_m5", "kind": "up", "contentId": "c13", "memberId": "m5", "at": 1796820724402}'::jsonb),
('view_s1_m1', '{"id": "view_s1_m1", "kind": "view", "contentId": "s1", "memberId": "m1", "at": 1796388724402}'::jsonb),
('view_s1_m7', '{"id": "view_s1_m7", "kind": "view", "contentId": "s1", "memberId": "m7", "at": 1797079924402}'::jsonb),
('vote_s1_m7', '{"id": "vote_s1_m7", "kind": "up", "contentId": "s1", "memberId": "m7", "at": 1796820724402}'::jsonb),
('view_s1_m13', '{"id": "view_s1_m13", "kind": "view", "contentId": "s1", "memberId": "m13", "at": 1796561524402}'::jsonb),
('vote_s1_m13', '{"id": "vote_s1_m13", "kind": "up", "contentId": "s1", "memberId": "m13", "at": 1796820724402}'::jsonb),
('view_s1_m14', '{"id": "view_s1_m14", "kind": "view", "contentId": "s1", "memberId": "m14", "at": 1796043124402}'::jsonb),
('vote_s1_m14', '{"id": "vote_s1_m14", "kind": "up", "contentId": "s1", "memberId": "m14", "at": 1796820724402}'::jsonb),
('view_s1_m11', '{"id": "view_s1_m11", "kind": "view", "contentId": "s1", "memberId": "m11", "at": 1796734324402}'::jsonb),
('vote_s1_m11', '{"id": "vote_s1_m11", "kind": "up", "contentId": "s1", "memberId": "m11", "at": 1796820724402}'::jsonb),
('view_s1_m8', '{"id": "view_s1_m8", "kind": "view", "contentId": "s1", "memberId": "m8", "at": 1795956724402}'::jsonb),
('vote_s1_m8', '{"id": "vote_s1_m8", "kind": "up", "contentId": "s1", "memberId": "m8", "at": 1796820724402}'::jsonb),
('view_s2_m13', '{"id": "view_s2_m13", "kind": "view", "contentId": "s2", "memberId": "m13", "at": 1796907124402}'::jsonb),
('view_s2_m7', '{"id": "view_s2_m7", "kind": "view", "contentId": "s2", "memberId": "m7", "at": 1796993524403}'::jsonb),
('vote_s2_m7', '{"id": "vote_s2_m7", "kind": "up", "contentId": "s2", "memberId": "m7", "at": 1796820724403}'::jsonb),
('view_s2_m5', '{"id": "view_s2_m5", "kind": "view", "contentId": "s2", "memberId": "m5", "at": 1796907124402}'::jsonb),
('vote_s2_m5', '{"id": "vote_s2_m5", "kind": "up", "contentId": "s2", "memberId": "m5", "at": 1796820724402}'::jsonb),
('view_s2_m8', '{"id": "view_s2_m8", "kind": "view", "contentId": "s2", "memberId": "m8", "at": 1796302324402}'::jsonb),
('view_s2_m6', '{"id": "view_s2_m6", "kind": "view", "contentId": "s2", "memberId": "m6", "at": 1796302324402}'::jsonb),
('vote_s2_m6', '{"id": "vote_s2_m6", "kind": "down", "contentId": "s2", "memberId": "m6", "at": 1796820724403}'::jsonb),
('vote_s2_m8', '{"id": "vote_s2_m8", "kind": "up", "contentId": "s2", "memberId": "m8", "at": 1796820724402}'::jsonb),
('view_s2_m10', '{"id": "view_s2_m10", "kind": "view", "contentId": "s2", "memberId": "m10", "at": 1796820724403}'::jsonb),
('vote_s2_m10', '{"id": "vote_s2_m10", "kind": "up", "contentId": "s2", "memberId": "m10", "at": 1796820724403}'::jsonb),
('view_s3_m10', '{"id": "view_s3_m10", "kind": "view", "contentId": "s3", "memberId": "m10", "at": 1796302324403}'::jsonb),
('vote_s3_m10', '{"id": "vote_s3_m10", "kind": "up", "contentId": "s3", "memberId": "m10", "at": 1796820724403}'::jsonb),
('view_s3_m2', '{"id": "view_s3_m2", "kind": "view", "contentId": "s3", "memberId": "m2", "at": 1796993524403}'::jsonb),
('vote_s3_m2', '{"id": "vote_s3_m2", "kind": "up", "contentId": "s3", "memberId": "m2", "at": 1796820724403}'::jsonb),
('view_s3_m1', '{"id": "view_s3_m1", "kind": "view", "contentId": "s3", "memberId": "m1", "at": 1796993524403}'::jsonb),
('vote_s3_m1', '{"id": "vote_s3_m1", "kind": "down", "contentId": "s3", "memberId": "m1", "at": 1796820724403}'::jsonb),
('view_s3_m11', '{"id": "view_s3_m11", "kind": "view", "contentId": "s3", "memberId": "m11", "at": 1796820724403}'::jsonb),
('vote_s3_m11', '{"id": "vote_s3_m11", "kind": "down", "contentId": "s3", "memberId": "m11", "at": 1796820724403}'::jsonb),
('view_s3_m3', '{"id": "view_s3_m3", "kind": "view", "contentId": "s3", "memberId": "m3", "at": 1796907124403}'::jsonb),
('view_s4_m1', '{"id": "view_s4_m1", "kind": "view", "contentId": "s4", "memberId": "m1", "at": 1795956724403}'::jsonb),
('vote_s4_m1', '{"id": "vote_s4_m1", "kind": "down", "contentId": "s4", "memberId": "m1", "at": 1796820724403}'::jsonb),
('view_s4_m12', '{"id": "view_s4_m12", "kind": "view", "contentId": "s4", "memberId": "m12", "at": 1795956724403}'::jsonb),
('view_s4_m9', '{"id": "view_s4_m9", "kind": "view", "contentId": "s4", "memberId": "m9", "at": 1796302324403}'::jsonb),
('view_s4_m14', '{"id": "view_s4_m14", "kind": "view", "contentId": "s4", "memberId": "m14", "at": 1796302324403}'::jsonb),
('view_s4_m6', '{"id": "view_s4_m6", "kind": "view", "contentId": "s4", "memberId": "m6", "at": 1796993524403}'::jsonb),
('vote_s4_m6', '{"id": "vote_s4_m6", "kind": "up", "contentId": "s4", "memberId": "m6", "at": 1796820724403}'::jsonb),
('view_s4_m13', '{"id": "view_s4_m13", "kind": "view", "contentId": "s4", "memberId": "m13", "at": 1796043124403}'::jsonb),
('view_s4_m7', '{"id": "view_s4_m7", "kind": "view", "contentId": "s4", "memberId": "m7", "at": 1796043124403}'::jsonb),
('vote_s4_m7', '{"id": "vote_s4_m7", "kind": "up", "contentId": "s4", "memberId": "m7", "at": 1796820724403}'::jsonb),
('view_s4_m2', '{"id": "view_s4_m2", "kind": "view", "contentId": "s4", "memberId": "m2", "at": 1796647924403}'::jsonb),
('vote_s4_m2', '{"id": "vote_s4_m2", "kind": "up", "contentId": "s4", "memberId": "m2", "at": 1796820724403}'::jsonb),
('view_s5_m8', '{"id": "view_s5_m8", "kind": "view", "contentId": "s5", "memberId": "m8", "at": 1796647924403}'::jsonb),
('vote_s5_m8', '{"id": "vote_s5_m8", "kind": "up", "contentId": "s5", "memberId": "m8", "at": 1796820724403}'::jsonb),
('view_s5_m2', '{"id": "view_s5_m2", "kind": "view", "contentId": "s5", "memberId": "m2", "at": 1796215924403}'::jsonb),
('vote_s5_m2', '{"id": "vote_s5_m2", "kind": "up", "contentId": "s5", "memberId": "m2", "at": 1796820724403}'::jsonb),
('view_s5_m3', '{"id": "view_s5_m3", "kind": "view", "contentId": "s5", "memberId": "m3", "at": 1796734324403}'::jsonb),
('view_s5_m5', '{"id": "view_s5_m5", "kind": "view", "contentId": "s5", "memberId": "m5", "at": 1797079924403}'::jsonb),
('view_s5_m14', '{"id": "view_s5_m14", "kind": "view", "contentId": "s5", "memberId": "m14", "at": 1796302324403}'::jsonb),
('view_s5_m6', '{"id": "view_s5_m6", "kind": "view", "contentId": "s5", "memberId": "m6", "at": 1796647924403}'::jsonb),
('vote_s5_m3', '{"id": "vote_s5_m3", "kind": "up", "contentId": "s5", "memberId": "m3", "at": 1796820724403}'::jsonb),
('view_s5_m4', '{"id": "view_s5_m4", "kind": "view", "contentId": "s5", "memberId": "m4", "at": 1796647924403}'::jsonb),
('view_s5_m1', '{"id": "view_s5_m1", "kind": "view", "contentId": "s5", "memberId": "m1", "at": 1796475124403}'::jsonb),
('vote_s5_m1', '{"id": "vote_s5_m1", "kind": "down", "contentId": "s5", "memberId": "m1", "at": 1796820724403}'::jsonb),
('view_s5_m11', '{"id": "view_s5_m11", "kind": "view", "contentId": "s5", "memberId": "m11", "at": 1796647924403}'::jsonb),
('vote_s5_m11', '{"id": "vote_s5_m11", "kind": "up", "contentId": "s5", "memberId": "m11", "at": 1796820724403}'::jsonb),
('view_s5_m12', '{"id": "view_s5_m12", "kind": "view", "contentId": "s5", "memberId": "m12", "at": 1795956724403}'::jsonb),
('vote_s5_m12', '{"id": "vote_s5_m12", "kind": "up", "contentId": "s5", "memberId": "m12", "at": 1796820724403}'::jsonb),
('cm1', '{"id": "cm1", "kind": "comment", "contentId": "c1", "memberId": "m2", "text": "This helped me. I will try it with the teaching I heard this week.", "at": 1796647924403}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- prayed (12)
insert into public.prayed (id, data) values
('pr_p1_m5', '{"id": "pr_p1_m5", "prayerId": "p1", "memberId": "m5", "at": 1796993524403}'::jsonb),
('pr_p1_m6', '{"id": "pr_p1_m6", "prayerId": "p1", "memberId": "m6", "at": 1796993524403}'::jsonb),
('pr_p1_m7', '{"id": "pr_p1_m7", "prayerId": "p1", "memberId": "m7", "at": 1796993524403}'::jsonb),
('pr_p2_m5', '{"id": "pr_p2_m5", "prayerId": "p2", "memberId": "m5", "at": 1796993524403}'::jsonb),
('pr_p2_m6', '{"id": "pr_p2_m6", "prayerId": "p2", "memberId": "m6", "at": 1796993524403}'::jsonb),
('pr_p2_m7', '{"id": "pr_p2_m7", "prayerId": "p2", "memberId": "m7", "at": 1796993524403}'::jsonb),
('pr_p2_m8', '{"id": "pr_p2_m8", "prayerId": "p2", "memberId": "m8", "at": 1796993524403}'::jsonb),
('pr_p4_m5', '{"id": "pr_p4_m5", "prayerId": "p4", "memberId": "m5", "at": 1796993524403}'::jsonb),
('pr_p4_m6', '{"id": "pr_p4_m6", "prayerId": "p4", "memberId": "m6", "at": 1796993524403}'::jsonb),
('pr_p4_m7', '{"id": "pr_p4_m7", "prayerId": "p4", "memberId": "m7", "at": 1796993524403}'::jsonb),
('pr_p4_m8', '{"id": "pr_p4_m8", "prayerId": "p4", "memberId": "m8", "at": 1796993524403}'::jsonb),
('pr_p4_m9', '{"id": "pr_p4_m9", "prayerId": "p4", "memberId": "m9", "at": 1796993524403}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- rsvps (3)
insert into public.rsvps (id, data) values
('rsvp_e1_m1', '{"id": "rsvp_e1_m1", "eventId": "e1", "memberId": "m1"}'::jsonb),
('rsvp_e1_m3', '{"id": "rsvp_e1_m3", "eventId": "e1", "memberId": "m3"}'::jsonb),
('rsvp_e4_m2', '{"id": "rsvp_e4_m2", "eventId": "e4", "memberId": "m2"}'::jsonb)
on conflict (id) do update set data = excluded.data;

-- messages (3)
insert into public.messages (id, data) values
('ms1', '{"id": "ms1", "groupId": "g-youth", "memberId": "m2", "text": "Who is bringing the keyboard on Friday?", "createdAt": 1796993524403}'::jsonb),
('ms2', '{"id": "ms2", "groupId": "g-youth", "memberId": null, "lead": true, "author": "Youth leadership", "text": "Friday theme: Keep your lamps burning. Come with one friend.", "createdAt": 1796907124403}'::jsonb),
('ms3', '{"id": "ms3", "groupId": "g-singles", "memberId": "m1", "text": "Anyone joining the Saturday breakfast?", "createdAt": 1796993524403}'::jsonb)
on conflict (id) do update set data = excluded.data;
commit;
