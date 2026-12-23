-- Pasul 13: funcțiile panoului de administrare. Rolul și sesiunea în doi pași, suspendările (și
-- efectul lor în Comunitate), căutarea fără emailuri, anunțurile, versiunea minimă, jurnalul și exportul.
begin;
create extension if not exists pgtap with schema extensions;
select plan(78);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

-- Testul numără doar anunțurile lui: baza locală poate avea anunțuri din verificările manuale sau
-- cap-coadă. Tranzacția se anulează la final, deci nu se pierde nimic.
delete from public.announcements;

create function pg_temp.signup(id uuid, first_name text, locality integer) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', first_name, 'locality_siruta', locality,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))),
    'authenticated', 'authenticated')
$$;

create function pg_temp.as_user(id uuid, aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', id, 'role', 'authenticated', 'aal', aal)::text, true)
$$;

create function pg_temp.as_anon() returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true)
$$;

create temp table areas as
select (select group_area_id from public.localities where siruta = 54984) as cluj,
  (select group_area_id from public.localities where siruta = 57715) as florești;
grant select on areas to authenticated, anon;

-- U Ursu: membru în Cluj (va fi suspendat). V Vlad: membru în Cluj. F Fănel: Florești.
-- M Mara: moderatoare locală în Cluj. X Xenia, W Wanda: admini. Z Zamfir: fără rol.
select pg_temp.signup('10000000-0000-0000-0000-000000000001', 'Ursu', 54984);
select pg_temp.signup('10000000-0000-0000-0000-000000000002', 'Vlad', 54984);
select pg_temp.signup('10000000-0000-0000-0000-000000000003', 'Fanel', 57715);
select pg_temp.signup('10000000-0000-0000-0000-000000000004', 'Mara', 54984);
select pg_temp.signup('10000000-0000-0000-0000-000000000005', 'Xenia', 54984);
select pg_temp.signup('10000000-0000-0000-0000-000000000006', 'Wanda', 54984);
select pg_temp.signup('10000000-0000-0000-0000-000000000007', 'Zamfir', 54984);
update public.profiles set last_name = 'Ilie' where id = '10000000-0000-0000-0000-000000000001';
update public.profiles set age_group = '18_plus' where id in (select id from auth.users where email like '%@test.ro');
insert into private.user_roles (user_id, role) values
  ('10000000-0000-0000-0000-000000000005', 'admin'),
  ('10000000-0000-0000-0000-000000000006', 'admin');
insert into private.local_moderators (user_id, area_id) values
  ('10000000-0000-0000-0000-000000000004', (select cluj from areas));

select is((select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and (p.proname like 'admin\_%' or p.proname in ('my_suspension', 'my_announcements', 'app_requirements'))
    and not (p.prosecdef and p.proconfig @> array['search_path=""'])), 0,
  'toate funcțiile adminului și cele noi au security definer și search_path gol');
select is((select relrowsecurity from pg_class where oid = 'public.announcements'::regclass), true, 'RLS pe anunțuri');
select is(has_function_privilege('anon', 'public.admin_me()', 'execute'), false, 'fără cont: fără funcțiile adminului');
select is(has_function_privilege('anon', 'public.app_requirements()', 'execute'), true, 'versiunea minimă se citește și fără cont');

set local role authenticated;

-- Cine intră în panou --------------------------------------------------------------------------------------

select pg_temp.as_user('10000000-0000-0000-0000-000000000007');
select throws_ok($$select public.admin_me()$$, '42501', 'admin_required', 'fără rol: admin_required');
select pg_temp.as_user('10000000-0000-0000-0000-000000000005');
select throws_ok($$select public.admin_me()$$, '42501', 'admin_mfa_required', 'admin fără al doilea pas: admin_mfa_required');
select throws_ok($$select * from public.admin_audit_log()$$, '42501', 'admin_mfa_required', 'nici jurnalul fără al doilea pas');
select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select is(public.admin_me() ->> 'display_name', 'Xenia', 'cu TOTP: numele adminului');

-- Suspendările --------------------------------------------------------------------------------------------

select throws_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000001', '  ')$$,
  '23514', 'reason_required', 'fără motiv: refuzat');
select throws_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000001', repeat('x', 301))$$,
  '23514', 'reason_too_long', 'motiv prea lung: refuzat');
select throws_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000001', 'Spam', now() - interval '1 day')$$,
  '23514', 'invalid_until', 'data de final în trecut: refuzat');
select throws_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000005', 'Test')$$,
  '23514', 'cannot_suspend_self', 'adminul nu se suspendă pe sine');
select throws_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000006', 'Test')$$,
  '23514', 'cannot_suspend_admin', 'adminul nu suspendă alt admin');
select throws_ok($$select public.admin_suspend_user('ffffffff-0000-0000-0000-000000000000', 'Test')$$,
  'P0002', 'user_not_found', 'cont inexistent');

select pg_temp.as_user('10000000-0000-0000-0000-000000000001');
select isnt(public.community_area(), null, 'înainte: Ursu are acces la Comunitate');
select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select lives_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000001', 'Mesaje jignitoare repetate', now() + interval '7 days')$$,
  'Ursu suspendat 7 zile');
select throws_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000001', 'Iar')$$,
  '23514', 'already_suspended', 'a doua suspendare activă: refuzată');

select pg_temp.as_user('10000000-0000-0000-0000-000000000001');
select is(public.community_area(), null, 'suspendat: fără zonă');
select is(public.my_community(), null, 'suspendat: fără Comunitate');
select is(public.my_suspension() ->> 'reason', 'Mesaje jignitoare repetate', 'my_suspension: motivul');
select ok((public.my_suspension() ->> 'ends_at')::timestamptz > now() + interval '6 days', 'my_suspension: până când');
select throws_ok($$insert into public.messages (group_id, kind, body)
  values ((select id from public.groups where area_id = (select cluj from areas) and kind = 'general'), 'text', 'Salut')$$,
  '42501', null, 'suspendat: nu scrie în grup');
select throws_ok($$select public.request_group(false)$$, '42501', 'community_access_required', 'suspendat: nu cere grupuri');
select pg_temp.as_user('10000000-0000-0000-0000-000000000002');
select is(public.my_suspension(), null, 'Vlad nu e suspendat');

select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select throws_ok($$select public.admin_lift_suspension('10000000-0000-0000-0000-000000000001', '')$$,
  '23514', 'reason_required', 'ridicarea cere motiv');
select lives_ok($$select public.admin_lift_suspension('10000000-0000-0000-0000-000000000001', 'A promis să respecte regulile')$$,
  'suspendarea ridicată');
select throws_ok($$select public.admin_lift_suspension('10000000-0000-0000-0000-000000000001', 'Iar')$$,
  'P0002', 'suspension_not_found', 'nimic de ridicat');
select lives_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000004', 'Abuz de moderare')$$,
  'Mara suspendată definitiv');
select results_eq(
  $$select reason, ends_at is null, active, lift_reason from public.admin_user_suspensions('10000000-0000-0000-0000-000000000001')$$,
  $$values ('Mesaje jignitoare repetate'::text, false, false, 'A promis să respecte regulile'::text)$$,
  'istoricul suspendărilor lui Ursu');
select pg_temp.as_user('10000000-0000-0000-0000-000000000001');
select isnt(public.community_area(), null, 'după ridicare: acces din nou');
select pg_temp.as_user('10000000-0000-0000-0000-000000000004');
select is(public.my_moderation(), null, 'moderatoarea suspendată nu mai moderează');
select is(public.my_suspension() ->> 'ends_at', null, 'suspendarea definitivă: fără dată de final');

reset role;
insert into private.suspensions (user_id, reason, starts_at, ends_at, created_by)
values ('10000000-0000-0000-0000-000000000002', 'Expirată', now() - interval '10 days', now() - interval '3 days', null);
select is(private.is_suspended('10000000-0000-0000-0000-000000000002'), false, 'o suspendare expirată nu mai contează');
select results_eq(
  $$select action, target_user_id, details ->> 'reason' from private.audit_log
    where action like 'user.%' and target_user_id = '10000000-0000-0000-0000-000000000001' and at >= now() order by id$$,
  $$values ('user.suspended'::text, '10000000-0000-0000-0000-000000000001'::uuid, 'Mesaje jignitoare repetate'::text),
           ('user.unsuspended', '10000000-0000-0000-0000-000000000001'::uuid, 'A promis să respecte regulile')$$,
  'jurnalul: suspendarea și ridicarea, cu omul și motivul');
set local role authenticated;

-- Căutarea utilizatorilor și a zonelor --------------------------------------------------------------------

select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select results_eq(
  $$select display_name, locality, suspended, is_admin from public.admin_search_users('Urs')$$,
  $$values ('Ursu I.'::text, 'Cluj-Napoca'::text, false, false)$$,
  'după prenume: numele scurt, localitatea, starea');
select results_eq(
  $$select display_name from public.admin_search_users('10000000-0000-0000-0000-000000000003@TEST.ro')$$,
  $$values ('Fanel'::text)$$,
  'după emailul scris exact (fără diferență de litere mari)');
select is((select count(*)::int from public.admin_search_users('10000000-0000-0000-0000-00000000000')), 0,
  'un email scris pe jumătate nu găsește nimic');
select is((select count(*)::int from public.admin_search_users('%%')), 0, 'caracterele speciale nu găsesc pe toată lumea');
select is((select position('@' in string_agg(r::text, '')) from public.admin_search_users('Ma') r), 0, 'niciun email în rezultate');
select results_eq(
  $$select suspended, suspended_until is null, moderator_areas from public.admin_search_users('Mara')$$,
  $$values (true, true, array['Cluj-Napoca'])$$,
  'Mara: suspendată definitiv, moderatoare în Cluj-Napoca');
select is((select is_admin from public.admin_search_users('Wanda')), true, 'Wanda: admin');
select throws_ok($$select * from public.admin_search_users('a')$$, '22023', 'query_too_short', 'căutarea cere cel puțin 2 litere');
select results_eq(
  $$select name, county, has_groups from public.admin_search_areas('Cluj-Nap')$$,
  $$values ('Cluj-Napoca'::text, 'Cluj'::text, true)$$,
  'zonele: Cluj-Napoca, cu grupuri');

-- Anunțurile --------------------------------------------------------------------------------------------

select throws_ok($$select public.admin_create_announcement(null, ' ', 'Text')$$, '23514', 'title_required', 'fără titlu');
select throws_ok($$select public.admin_create_announcement(null, 'Titlu', repeat('x', 501))$$, '23514', 'body_too_long', 'text prea lung');
select throws_ok($$select public.admin_create_announcement(-1, 'Titlu', 'Text')$$, 'P0002', 'area_not_found', 'zonă inexistentă');
select throws_ok($$select public.admin_create_announcement(null, 'Titlu', 'Text', now() - interval '1 hour')$$,
  '23514', 'invalid_until', 'finalul în trecut');
select lives_ok($$select public.admin_create_announcement((select cluj from areas), 'Întâlnire în parc', 'Sâmbătă la 10, în Parcul Central.')$$,
  'anunț pentru Cluj-Napoca');
select lives_ok($$select public.admin_create_announcement(null, 'Regulile noi', 'Am actualizat regulile grupurilor.', now() + interval '3 days')$$,
  'anunț pentru toate zonele');
select throws_ok($$select * from public.announcements$$, '42501', null, 'tabelul anunțurilor nu se citește direct');

select pg_temp.as_user('10000000-0000-0000-0000-000000000002');
select results_eq($$select title from public.my_announcements() order by title$$,
  $$values ('Întâlnire în parc'::text), ('Regulile noi'::text)$$, 'Vlad (Cluj) vede ambele anunțuri');
select pg_temp.as_user('10000000-0000-0000-0000-000000000003');
select results_eq($$select title from public.my_announcements()$$, $$values ('Regulile noi'::text)$$,
  'Fănel (Florești) vede doar anunțul pentru toate zonele');
select pg_temp.as_user('10000000-0000-0000-0000-000000000004');
select is((select count(*)::int from public.my_announcements()), 0, 'suspendată: niciun anunț');

select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select is((select count(*)::int from public.admin_announcements()), 2, 'panoul: 2 anunțuri active');
select lives_ok($$select public.admin_end_announcement((select id from public.admin_announcements() where title = 'Întâlnire în parc'))$$,
  'anunțul din Cluj oprit');
select throws_ok($$select public.admin_end_announcement((select id from public.admin_announcements(true) where title = 'Întâlnire în parc'))$$,
  '23514', 'announcement_already_ended', 'de două ori: refuzat');
select results_eq($$select title, active from public.admin_announcements(true) order by title$$,
  $$values ('Întâlnire în parc'::text, false), ('Regulile noi'::text, true)$$, 'cu cele oprite: starea fiecăruia');
select pg_temp.as_user('10000000-0000-0000-0000-000000000002');
select results_eq($$select title from public.my_announcements()$$, $$values ('Regulile noi'::text)$$, 'Vlad nu mai vede anunțul oprit');

-- Suspendarea permanentă (fără dată de sfârșit): motiv obligatoriu, în jurnal, se poate ridica -----------

select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select throws_ok($$select public.admin_suspend_user('10000000-0000-0000-0000-000000000003', '  ', null)$$,
  '23514', 'reason_required', 'permanentă fără motiv: refuzată');
select lives_ok($$select public.admin_lift_suspension('10000000-0000-0000-0000-000000000004', 'Contestație acceptată')$$,
  'permanentă: ridicată cu motiv');
select pg_temp.as_user('10000000-0000-0000-0000-000000000004');
select is(public.my_suspension(), null, 'după ridicarea celei permanente: nicio suspendare');
select isnt(public.my_moderation(), null, 'după ridicare: Mara moderează din nou');
reset role;
select results_eq(
  $$select action, details ->> 'reason', details ? 'until' and details ->> 'until' is null from private.audit_log
    where target_user_id = '10000000-0000-0000-0000-000000000004' and action like 'user.%' order by id$$,
  $$values ('user.suspended'::text, 'Abuz de moderare'::text, true),
           ('user.unsuspended', 'Contestație acceptată', false)$$,
  'jurnalul: suspendarea permanentă (fără final) și ridicarea, cu motivele');
set local role authenticated;

-- Versiunea minimă ---------------------------------------------------------------------------------------

select pg_temp.as_anon();
set local role anon;
select is(public.app_requirements(), '{"ios": null, "android": null, "ios_store": null, "android_store": null}'::jsonb,
  'fără cont: nicio versiune minimă și niciun link spre magazin');
set local role authenticated;
select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select throws_ok($$select public.admin_set_min_version('web', '1.0.0')$$, '23514', 'invalid_platform', 'platformă necunoscută');
select throws_ok($$select public.admin_set_min_version('android', '1.0')$$, '23514', 'invalid_version', 'versiune greșită');
select lives_ok($$select public.admin_set_min_version('android', '1.2.0')$$, 'Android: minimum 1.2.0');
select lives_ok($$select public.admin_set_min_version('android', '1.3.0')$$, 'Android: minimum 1.3.0');
select is(public.app_requirements() ->> 'android', '1.3.0', 'aplicația citește 1.3.0');
select lives_ok($$select public.admin_set_min_version('android', null)$$, 'fără minimum');
select is(public.app_requirements() ->> 'android', null, 'minimul șters');
select pg_temp.as_user('10000000-0000-0000-0000-000000000007');
select throws_ok($$select public.admin_set_min_version('ios', '9.9.9')$$, '42501', 'admin_required', 'un membru nu schimbă versiunea');

-- Jurnalul, cifrele și exportul ----------------------------------------------------------------------------

select pg_temp.as_user('10000000-0000-0000-0000-000000000005', 'aal2');
select results_eq(
  $$select action, details ->> 'version', details ->> 'previous' from public.admin_audit_log(null, 3)$$,
  $$values ('app.min_version'::text, null::text, '1.3.0'::text),
           ('app.min_version', '1.3.0', '1.2.0'),
           ('app.min_version', '1.2.0', null)$$,
  'jurnalul, cele mai noi întâi, cu valoarea de dinainte');
select is((select actor_name from public.admin_audit_log(null, 1)), 'Xenia', 'jurnalul: numele adminului');
select is((select count(*)::int from public.admin_audit_log((select max(id) from public.admin_audit_log(null, 1)), 2)), 2,
  'jurnalul pe pagini (before_id)');
select ok((public.admin_overview() ->> 'pending_requests') is not null and (public.admin_overview() ->> 'open_reports') is not null,
  'cifrele din meniu');
select pg_temp.as_user('10000000-0000-0000-0000-000000000001');
select is(jsonb_array_length(public.export_my_data() -> 'community' -> 'suspensions'), 1, 'exportul: suspendarea proprie');
select ok(public.export_my_data() -> 'community' ? 'group_requests' and public.export_my_data() -> 'community' ? 'moderated_areas',
  'exportul: cererile de grup și zonele moderate');

select * from finish();
rollback;
