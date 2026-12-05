-- The admin Chat tab's full transcripts (5 Dec 2026): lists and opens chats for the service role only, hides chats
-- older than ask_config.transcripts_from, filters by readers / guests and searches the words.
-- Run after ask_guests.sql. Expected errors: the two "permission denied" lines.
\set ON_ERROR_STOP 0
update ask_config set transcripts_from = now() - interval '1 hour';
insert into auth.users (id, email) values ('77777777-7777-7777-7777-777777777777', 'seven@example.com') on conflict do nothing;
insert into chats (id, user_id, title, book_id, created_at, updated_at) values
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '77777777-7777-7777-7777-777777777777', 'Who is Ahab?', 'moby-dick', now() - interval '10 minutes', now() - interval '5 minutes'),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', '77777777-7777-7777-7777-777777777777', 'Before the notice', '', now() - interval '2 days', now() - interval '1 minute');
insert into chats (id, title, guest_key, created_at, updated_at) values
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'Recommend a sea story', repeat('e', 64), now() - interval '20 minutes', now() - interval '2 minutes');
insert into chat_messages (chat_id, user_id, role, content) values
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '77777777-7777-7777-7777-777777777777', 'user', 'Who is Ahab?'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '77777777-7777-7777-7777-777777777777', 'assistant', 'The captain of the Pequod.'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '77777777-7777-7777-7777-777777777777', 'user', 'And Starbuck?'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '77777777-7777-7777-7777-777777777777', 'assistant', 'The first mate.'),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', '77777777-7777-7777-7777-777777777777', 'user', 'Old private question');
insert into chat_messages (chat_id, role, content, rating) values
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'user', 'Recommend a sea story', null),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'assistant', 'Try Two Years Before the Mast.', 1);
set role service_role;
select json_array_length(r->'chats') as all_3, r->'chats'->0->>'title' as newest_guest_chat, r->'chats'->0->>'guest' as is_guest,
  a->>'questions' as ahab_questions_2, a->>'reader' = left(md5('77777777-7777-7777-7777-777777777777'), 6) as reader_code,
  r::text like '%seven@example.com%' as has_email_false, r::text like '%Before the notice%' as old_chat_shown_false
from (select ask_admin_chats() r) x, lateral (select e from json_array_elements(r->'chats') e where e->>'title' = 'Who is Ahab?') y(a);
select json_array_length(ask_admin_chats('readers')->'chats') as readers_1, json_array_length(ask_admin_chats('guests')->'chats') as guests_2;
select ask_admin_chats('all', 'starbuck')->'chats'->0->>'title' as search_finds_ahab, json_array_length(ask_admin_chats('all', 'nothing like this')->'chats') as search_none_0;
select (ask_admin_chats('all', '', null, 1)->>'more') as more_true, ask_admin_chats('all', '', now() - interval '3 minutes')->'chats'->0->>'title' as before_3_min_ahab;
select json_array_length(c->'messages') as ahab_messages_4, c->'messages'->3->>'content' as last_answer
from (select ask_admin_chat('cccccccc-cccc-cccc-cccc-cccccccccccc') c) x;
select ask_admin_chat('dddddddd-dddd-dddd-dddd-dddddddddddd') is null as old_chat_hidden;
reset role;
update ask_config set transcripts_from = null;
set role service_role;
select ask_admin_chat('dddddddd-dddd-dddd-dddd-dddddddddddd')->>'title' as old_chat_after_clearing;
reset role;
set role authenticated; select set_config('request.jwt.claim.sub','77777777-7777-7777-7777-777777777777',false);
select ask_admin_chats();
select ask_admin_chat('cccccccc-cccc-cccc-cccc-cccccccccccc');
reset role;
