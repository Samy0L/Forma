-- Pasul 12: moderatorii locali. Doar zona lor, doar cât locuiesc acolo și au 18+; fără emailuri și
-- fără cine a raportat; ascunderea și restabilirea, cu jurnal; rolul dat și luat de admin.
begin;
create extension if not exists pgtap with schema extensions;
select plan(63);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

create function pg_temp.signup(id uuid, first_name text, locality integer) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role, created_at)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', first_name, 'locality_siruta', locality,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))),
    'authenticated', 'authenticated', now() - interval '30 days')
$$;

create function pg_temp.as_user(id uuid, aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', id, 'role', 'authenticated', 'aal', aal)::text, true)
$$;

-- Cluj-Napoca (54984) are grupuri; Florești (57715) primește grupuri aici; „fără” e o zonă fără grupuri.
create temp table places as
select 54984 as cluj, 57715 as florești,
  (select l.siruta from public.localities l where l.tip = 22
   and l.group_area_id not in (select group_area_id from public.localities where siruta in (57715, 54984))
   order by l.siruta limit 1 offset 30) as fără;
create temp table areas as
select (select group_area_id from public.localities where siruta = 54984) as cluj,
  (select group_area_id from public.localities where siruta = 57715) as florești,
  (select l.group_area_id from public.localities l, places where l.siruta = places.fără) as fără;
grant select on places, areas to authenticated;

select private.create_groups_for(57715);
delete from public.groups where area_id = (select fără from areas);

-- M Mara: moderatoare în Cluj. N Nae: membru în Cluj. T Toma: 16–17 ani, Cluj. A Ana, R1–R3: Cluj.
-- B Bogdan, P Petra: Florești. Z Zoe: zona fără grupuri. D Dan: Cluj, își va șterge contul.
-- X Xenia: admin.
select pg_temp.signup('a0000000-0000-0000-0000-00000000000a', 'Mara', 54984);
select pg_temp.signup('a0000000-0000-0000-0000-00000000000b', 'Nae', 54984);
select pg_temp.signup('a0000000-0000-0000-0000-00000000000c', 'Toma', 54984);
select pg_temp.signup('a0000000-0000-0000-0000-00000000000d', 'Ana', 54984);
select pg_temp.signup('a0000000-0000-0000-0000-000000000001', 'Radu', 54984);
select pg_temp.signup('a0000000-0000-0000-0000-000000000002', 'Rita', 54984);
select pg_temp.signup('a0000000-0000-0000-0000-000000000003', 'Rares', 54984);
select pg_temp.signup('b0000000-0000-0000-0000-00000000000b', 'Bogdan', 57715);
select pg_temp.signup('b0000000-0000-0000-0000-00000000000c', 'Petra', 57715);
select pg_temp.signup('c0000000-0000-0000-0000-00000000000c', 'Zoe', (select fără from places));
select pg_temp.signup('d0000000-0000-0000-0000-00000000000d', 'Dan', 54984);
select pg_temp.signup('e0000000-0000-0000-0000-00000000000e', 'Xenia', 54984);
update public.profiles set last_name = 'Pop' where id = 'a0000000-0000-0000-0000-00000000000d';
update public.profiles set age_group = '18_plus' where id in (select id from auth.users where email like '%@test.ro');
update public.profiles set age_group = '16_17' where id = 'a0000000-0000-0000-0000-00000000000c';
insert into private.user_roles (user_id, role) values ('e0000000-0000-0000-0000-00000000000e', 'admin');

-- Mesajele: 1 raportat o dată (în verificare), 2 raportat de 3 conturi vechi (ascuns automat),
-- 3 neraportat, F în Florești (raportat), D al lui Dan (raportat; contul se șterge).
create temp table msgs as
select
  (select id from public.groups where area_id = (select cluj from areas) and kind = 'general') as cluj_group,
  (select id from public.groups where area_id = (select florești from areas) and kind = 'general') as flo_group;
insert into public.messages (id, group_id, author_id, kind, body) values
  ('f0000000-0000-0000-0000-000000000001', (select cluj_group from msgs), 'a0000000-0000-0000-0000-00000000000d', 'text', 'Primul mesaj'),
  ('f0000000-0000-0000-0000-000000000002', (select cluj_group from msgs), 'a0000000-0000-0000-0000-00000000000d', 'text', 'Al doilea mesaj'),
  ('f0000000-0000-0000-0000-000000000003', (select cluj_group from msgs), 'a0000000-0000-0000-0000-00000000000d', 'text', 'Al treilea mesaj'),
  ('f0000000-0000-0000-0000-00000000000f', (select flo_group from msgs), 'b0000000-0000-0000-0000-00000000000b', 'text', 'Mesaj din Florești'),
  ('f0000000-0000-0000-0000-00000000000d', (select cluj_group from msgs), 'd0000000-0000-0000-0000-00000000000d', 'text', 'Mesajul lui Dan');
insert into public.message_reports (message_id, reporter_id, reason) values
  ('f0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-00000000000b', 'spam'),
  ('f0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'harassment'),
  ('f0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000002', 'harassment'),
  ('f0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', 'inappropriate'),
  ('f0000000-0000-0000-0000-00000000000f', 'b0000000-0000-0000-0000-00000000000c', 'spam'),
  ('f0000000-0000-0000-0000-00000000000d', 'a0000000-0000-0000-0000-00000000000b', 'other');

select is((select hidden_reason from public.messages where id = 'f0000000-0000-0000-0000-000000000002'), 'reports',
  'pregătire: mesajul 2 e ascuns automat');
select is((select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.proname in ('my_moderation', 'moderation_cases', 'moderate_hide_message',
    'moderate_restore_message', 'admin_local_moderators', 'admin_grant_local_moderator', 'admin_revoke_local_moderator')
  and p.prosecdef and p.proconfig @> array['search_path=""']), 7,
  'funcțiile noi au security definer și search_path gol');
select is(has_function_privilege('authenticated', 'private.my_moderated_areas()', 'execute'), false,
  'funcțiile private nu se apelează din aplicație');
select is(has_function_privilege('anon', 'public.moderation_cases(bigint, text, integer)', 'execute'), false,
  'fără cont: fără moderare');

set local role authenticated;

-- Rolul: dat de admin, cu reguli ---------------------------------------------------------------------

select pg_temp.as_user('a0000000-0000-0000-0000-00000000000b');
select throws_ok($$select public.admin_grant_local_moderator('a0000000-0000-0000-0000-00000000000a', (select cluj from areas))$$,
  '42501', 'admin_required', 'un membru nu dă rolul');
select pg_temp.as_user('e0000000-0000-0000-0000-00000000000e');
select throws_ok($$select public.admin_grant_local_moderator('a0000000-0000-0000-0000-00000000000a', (select cluj from areas))$$,
  '42501', 'admin_mfa_required', 'adminul fără al doilea pas nu dă rolul');
select pg_temp.as_user('e0000000-0000-0000-0000-00000000000e', 'aal2');
select lives_ok($$select public.admin_grant_local_moderator('a0000000-0000-0000-0000-00000000000a', (select cluj from areas))$$,
  'adminul o face pe Mara moderatoare în Cluj');
select throws_ok($$select public.admin_grant_local_moderator('a0000000-0000-0000-0000-00000000000a', (select cluj from areas))$$,
  '23514', 'already_local_moderator', 'de două ori: refuzat');
select throws_ok($$select public.admin_grant_local_moderator('a0000000-0000-0000-0000-00000000000c', (select cluj from areas))$$,
  '23514', 'moderator_requires_adult', '16–17 ani: refuzat');
select throws_ok($$select public.admin_grant_local_moderator('a0000000-0000-0000-0000-00000000000b', (select florești from areas))$$,
  '23514', 'moderator_outside_area', 'în altă zonă decât a lui: refuzat');
select throws_ok($$select public.admin_grant_local_moderator('c0000000-0000-0000-0000-00000000000c', (select fără from areas))$$,
  '23514', 'group_missing', 'zona fără grupuri: refuzat');
select throws_ok($$select public.admin_grant_local_moderator('ffffffff-0000-0000-0000-000000000000', (select cluj from areas))$$,
  'P0002', 'user_not_found', 'cont inexistent: refuzat');
select lives_ok($$select public.admin_grant_local_moderator('b0000000-0000-0000-0000-00000000000b', (select florești from areas))$$,
  'Bogdan, moderator în Florești');
select results_eq(
  $$select display_name, area_id = (select cluj from areas), active from public.admin_local_moderators((select cluj from areas))$$,
  $$values ('Mara'::text, true, true)$$,
  'lista adminului: Mara, Cluj, activă');

-- Ce vede moderatorul -------------------------------------------------------------------------------

select pg_temp.as_user('a0000000-0000-0000-0000-00000000000b');
select is(public.my_moderation(), null, 'un membru nu e moderator');
select throws_ok($$select * from public.moderation_cases()$$, '42501', 'moderator_required', 'un membru nu vede cazurile');
select throws_ok($$select public.moderate_hide_message('f0000000-0000-0000-0000-000000000001')$$,
  '42501', 'moderator_required', 'un membru nu ascunde');

select pg_temp.as_user('a0000000-0000-0000-0000-00000000000a');
select is(public.my_moderation() -> 'areas' -> 0 ->> 'name', 'Cluj-Napoca', 'Mara: zona Cluj-Napoca');
select is((public.my_moderation() ->> 'open')::int, 3, 'Mara: 3 mesaje de verificat');
select results_eq(
  $$select message_id, status, open_reports, reasons::text[], author_name, author_id from public.moderation_cases()
    where message_id <> 'f0000000-0000-0000-0000-00000000000d' order by message_id$$,
  $$values
    ('f0000000-0000-0000-0000-000000000001'::uuid, 'in_review'::text, 1, array['spam'], 'Ana P.'::text, null::uuid),
    ('f0000000-0000-0000-0000-000000000002'::uuid, 'auto_hidden'::text, 3, array['harassment', 'inappropriate'], 'Ana P.'::text, null::uuid)$$,
  'Mara vede cazurile din Cluj: starea, raportările, motivele, numele scurt, fără id-ul autorului');
select is((select count(*)::int from public.moderation_cases() where area_id <> (select cluj from areas)), 0,
  'nimic din Florești');
select is((select position('@test.ro' in string_agg(c::text, '')) from public.moderation_cases() c), 0,
  'niciun email în cazuri');
select throws_ok($$select * from public.moderation_cases(null, 'all')$$, '22023', 'invalid_view', 'vedere necunoscută');
select throws_ok($$select public.moderate_hide_message('f0000000-0000-0000-0000-00000000000f')$$,
  'P0002', 'message_not_found', 'mesajul din Florești: ca inexistent');
select throws_ok($$select public.moderate_restore_message('f0000000-0000-0000-0000-00000000000f')$$,
  'P0002', 'message_not_found', 'nici restabilirea în Florești');
select throws_ok($$select * from private.local_moderators$$, '42501', null, 'tabelul moderatorilor nu se citește');
select throws_ok($$select * from private.audit_log$$, '42501', null, 'moderatorul nu citește jurnalul');

-- Ascunderea și restabilirea -----------------------------------------------------------------------

select lives_ok($$select public.moderate_hide_message('f0000000-0000-0000-0000-000000000001')$$,
  'Mara ascunde mesajul 1 (în verificare)');
select throws_ok($$select public.moderate_hide_message('f0000000-0000-0000-0000-000000000001')$$,
  '23514', 'message_already_hidden', 'de două ori: refuzat');
select results_eq(
  $$select message_id, status, open_reports, reasons::text[] from public.moderation_cases(null, 'hidden')$$,
  $$values ('f0000000-0000-0000-0000-000000000001'::uuid, 'hidden_by_moderator'::text, 0, array['spam'])$$,
  '„Ascunse de moderare”: mesajul 1, cu motivul raportării');
select lives_ok($$select public.moderate_hide_message('f0000000-0000-0000-0000-000000000002')$$,
  'Mara confirmă ascunderea mesajului 2');
select lives_ok($$select public.moderate_restore_message('f0000000-0000-0000-0000-000000000001')$$,
  'Mara restabilește mesajul 1');
select throws_ok($$select public.moderate_restore_message('f0000000-0000-0000-0000-000000000003')$$,
  '23514', 'message_not_reported', 'un mesaj vizibil, neraportat: nimic de restabilit');
select lives_ok($$select public.moderate_hide_message('f0000000-0000-0000-0000-000000000003')$$,
  'un mesaj neraportat din zona ei se poate ascunde');

reset role;
select results_eq(
  $$select id, hidden_reason from public.messages where id in ('f0000000-0000-0000-0000-000000000001',
    'f0000000-0000-0000-0000-000000000002', 'f0000000-0000-0000-0000-000000000003') order by id$$,
  $$values ('f0000000-0000-0000-0000-000000000001'::uuid, null::text),
           ('f0000000-0000-0000-0000-000000000002'::uuid, 'moderator'::text),
           ('f0000000-0000-0000-0000-000000000003'::uuid, 'moderator'::text)$$,
  'mesajele: 1 vizibil, 2 și 3 ascunse de moderare');
select results_eq(
  $$select message_id, status::text, count(*)::int from public.message_reports
    where message_id in ('f0000000-0000-0000-0000-000000000001', 'f0000000-0000-0000-0000-000000000002')
    group by 1, 2 order by 1, 2$$,
  $$values ('f0000000-0000-0000-0000-000000000001'::uuid, 'dismissed'::text, 1),
           ('f0000000-0000-0000-0000-000000000002'::uuid, 'removed'::text, 3)$$,
  'raportările: 1 respinsă (după restabilire), 3 închise ca „removed”');
select results_eq(
  $$select action, details ->> 'message_id', details ->> 'role', details ->> 'before', (details ->> 'open_reports')::int
    from private.audit_log where actor_id = 'a0000000-0000-0000-0000-00000000000a' and at >= now() order by id$$,
  $$values
    ('moderation.hidden'::text, 'f0000000-0000-0000-0000-000000000001'::text, 'local_moderator'::text, 'visible'::text, 1),
    ('moderation.hidden', 'f0000000-0000-0000-0000-000000000002', 'local_moderator', 'reports', 3),
    ('moderation.restored', 'f0000000-0000-0000-0000-000000000001', 'local_moderator', 'moderator', 0),
    ('moderation.hidden', 'f0000000-0000-0000-0000-000000000003', 'local_moderator', 'visible', 0)$$,
  'jurnalul: fiecare acțiune, cu rolul, starea de dinainte și raportările');
select is((select details -> 'reasons' from private.audit_log where actor_id = 'a0000000-0000-0000-0000-00000000000a'
  and action = 'moderation.hidden' and details ->> 'message_id' = 'f0000000-0000-0000-0000-000000000002' and at >= now()),
  '["harassment", "inappropriate"]'::jsonb, 'jurnalul păstrează motivele raportărilor');

-- Mesajul unui cont șters ---------------------------------------------------------------------------

delete from auth.users where id = 'd0000000-0000-0000-0000-00000000000d';
select is((select hidden_reason from public.messages where id = 'f0000000-0000-0000-0000-00000000000d'), 'account_deleted',
  'pregătire: mesajul raportat al contului șters rămâne pentru moderare');
set local role authenticated;
select pg_temp.as_user('a0000000-0000-0000-0000-00000000000a');
select is((select author_name from public.moderation_cases() where message_id = 'f0000000-0000-0000-0000-00000000000d'), null,
  'cazul apare fără autor');
select throws_ok($$select public.moderate_restore_message('f0000000-0000-0000-0000-00000000000d')$$,
  '23514', 'message_author_deleted', 'mesajul unui cont șters nu se restabilește');
select lives_ok($$select public.moderate_hide_message('f0000000-0000-0000-0000-00000000000d')$$,
  'ascunderea închide cazul');
reset role;
select is((select count(*)::int from public.messages where id = 'f0000000-0000-0000-0000-00000000000d'), 0,
  'mesajul contului șters s-a șters la închiderea cazului');
set local role authenticated;

-- Adminul -----------------------------------------------------------------------------------------

select pg_temp.as_user('e0000000-0000-0000-0000-00000000000e');
select throws_ok($$select * from public.moderation_cases()$$, '42501', 'moderator_required',
  'adminul fără al doilea pas nu vede cazurile');
select is(public.my_moderation(), null, 'adminul nu e moderator local');
select pg_temp.as_user('e0000000-0000-0000-0000-00000000000e', 'aal2');
select results_eq(
  $$select message_id, author_id from public.moderation_cases() where area_id = (select florești from areas)$$,
  $$values ('f0000000-0000-0000-0000-00000000000f'::uuid, 'b0000000-0000-0000-0000-00000000000b'::uuid)$$,
  'adminul vede și Floreștiul, cu id-ul autorului (pentru suspendare)');
select is((select count(*)::int from public.moderation_cases((select cluj from areas))), 0,
  'filtrul pe zonă: Cluj nu mai are cazuri deschise');
select lives_ok($$select public.moderate_restore_message('f0000000-0000-0000-0000-00000000000f')$$,
  'adminul respinge raportarea din Florești');
reset role;
select is((select details ->> 'role' from private.audit_log where actor_id = 'e0000000-0000-0000-0000-00000000000e'
  and action = 'moderation.restored' and at >= now()), 'admin', 'jurnalul: rolul admin');

-- Mutarea și retragerea rolului ------------------------------------------------------------------------

update public.profiles set locality_siruta = 57715 where id = 'a0000000-0000-0000-0000-00000000000a';
set local role authenticated;
select pg_temp.as_user('a0000000-0000-0000-0000-00000000000a');
select is(public.my_moderation(), null, 'Mara s-a mutat în Florești: nu mai moderează Clujul');
select throws_ok($$select * from public.moderation_cases()$$, '42501', 'moderator_required', 'și nu mai vede cazurile');
select pg_temp.as_user('e0000000-0000-0000-0000-00000000000e', 'aal2');
select is((select active from public.admin_local_moderators((select cluj from areas))), false,
  'lista adminului: Mara, inactivă');
select lives_ok($$select public.admin_revoke_local_moderator('a0000000-0000-0000-0000-00000000000a', (select cluj from areas))$$,
  'adminul îi ia rolul');
select throws_ok($$select public.admin_revoke_local_moderator('a0000000-0000-0000-0000-00000000000a', (select cluj from areas))$$,
  'P0002', 'local_moderator_not_found', 'de două ori: refuzat');
select pg_temp.as_user('b0000000-0000-0000-0000-00000000000b');
select is(public.my_moderation() -> 'areas' -> 0 ->> 'name', 'Florești', 'Bogdan moderează Floreștiul');
reset role;
update public.profiles set age_group = 'under_16' where id = 'b0000000-0000-0000-0000-00000000000b';
set local role authenticated;
select is(public.my_moderation(), null, 'cu vârsta corectată sub 18: nu mai moderează');

reset role;
select results_eq(
  $$select action, target_user_id, (details ->> 'area_id')::bigint = (select cluj from areas)
    from private.audit_log where actor_id = 'e0000000-0000-0000-0000-00000000000e'
      and action like 'local_moderator.%' and target_user_id = 'a0000000-0000-0000-0000-00000000000a' and at >= now()
    order by id$$,
  $$values ('local_moderator.granted'::text, 'a0000000-0000-0000-0000-00000000000a'::uuid, true),
           ('local_moderator.revoked', 'a0000000-0000-0000-0000-00000000000a'::uuid, true)$$,
  'jurnalul: rolul dat și luat, cu omul și zona');

-- Cererea de grup: bifa de moderator doar cu 18+ ------------------------------------------------------

update public.profiles set locality_siruta = (select fără from places), age_group = '16_17'
  where id = 'a0000000-0000-0000-0000-00000000000c';
set local role authenticated;
select pg_temp.as_user('a0000000-0000-0000-0000-00000000000c');
select throws_ok($$select public.request_group(true)$$, '23514', 'moderator_requires_adult',
  '16–17 ani: cererea cu bifa de moderator e refuzată');
select lives_ok($$select public.request_group(false)$$, '16–17 ani: cererea fără bifă merge');
select pg_temp.as_user('c0000000-0000-0000-0000-00000000000c');
select throws_ok($$select public.request_group(true)$$, '23514', 'group_request_pending', 'Zoe: cererea lui Toma e în așteptare');

reset role;
update public.group_requests set wants_moderator = true where requester_id = 'a0000000-0000-0000-0000-00000000000c';
create temp table toma_request as
select id from public.group_requests where requester_id = 'a0000000-0000-0000-0000-00000000000c';
grant select on toma_request to authenticated;
set local role authenticated;
select pg_temp.as_user('e0000000-0000-0000-0000-00000000000e', 'aal2');
select lives_ok($$select public.admin_approve_group_request((select id from toma_request))$$,
  'aprobarea unei cereri cu bifa, de la cineva cu 16–17 ani');
reset role;
select is((select count(*)::int from private.local_moderators where user_id = 'a0000000-0000-0000-0000-00000000000c'), 0,
  'grupul s-a creat, dar fără moderator local sub 18 ani');
select is((select count(*)::int from public.groups where area_id = (select fără from areas)), 3, 'cele 3 grupuri există');

select * from finish();
rollback;
