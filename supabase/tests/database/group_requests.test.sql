-- Pasul 11: cererile de grup. O cerere în așteptare pe zonă, retragerea, limitele, funcțiile
-- adminului (rolul din tabel și sesiunea în doi pași), jurnalul, moderatorul local la aprobare și
-- ștergerea contului.
begin;
create extension if not exists pgtap with schema extensions;
select plan(54);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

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

create function pg_temp.error_detail(query text) returns text language plpgsql as $$
declare
  detail text;
begin
  execute query;
  return null;
exception when others then
  get stacked diagnostics detail = pg_exception_detail;
  return detail;
end;
$$;

-- Zone fără grupuri: Florești (Cluj) = 57715; alte trei localități din zone diferite, tot fără grupuri.
create temp table places as
select 57715 as florești,
  (select l.siruta from public.localities l where l.name = 'Florești' and l.siruta <> 57715
   and l.group_area_id <> (select group_area_id from public.localities where siruta = 57715) order by l.siruta limit 1) as altă,
  (select l.siruta from public.localities l where l.tip = 22
   and l.group_area_id not in (select group_area_id from public.localities where siruta in (57715, 54984))
   order by l.siruta limit 1 offset 10) as a_treia,
  (select l.siruta from public.localities l where l.tip = 22
   and l.group_area_id not in (select group_area_id from public.localities where siruta in (57715, 54984))
   order by l.siruta limit 1 offset 20) as a_patra;
grant select on places to authenticated;

-- A Andrei, B Bianca: Florești, 18+. C Cristi: Florești, sub 16. D Dana: Cluj-Napoca (are grupuri).
-- E Emil: altă zonă (vrea să fie moderator). F Filip: a treia zonă (limita). G Gina: a patra zonă
-- (ștergerea contului). X Xenia: admin. Y Yan: fără rol.
select pg_temp.signup('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Andrei', 57715);
select pg_temp.signup('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Bianca', 57715);
select pg_temp.signup('cccccccc-cccc-cccc-cccc-cccccccccccc', 'Cristi', 57715);
select pg_temp.signup('dddddddd-dddd-dddd-dddd-dddddddddddd', 'Dana', 54984);
select pg_temp.signup('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'Emil', (select altă from places));
select pg_temp.signup('ffffffff-ffff-ffff-ffff-ffffffffffff', 'Filip', (select a_treia from places));
select pg_temp.signup('99999999-9999-9999-9999-999999999999', 'Gina', (select a_patra from places));
select pg_temp.signup('11111111-1111-1111-1111-111111111111', 'Xenia', 54984);
select pg_temp.signup('22222222-2222-2222-2222-222222222222', 'Yan', 54984);
update public.profiles set last_name = 'Popescu' where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
update public.profiles set age_group = '18_plus' where id <> 'cccccccc-cccc-cccc-cccc-cccccccccccc'
  and id in (select id from auth.users where email like '%@test.ro');
update public.profiles set age_group = 'under_16' where id = 'cccccccc-cccc-cccc-cccc-cccccccccccc';
insert into private.user_roles (user_id, role) values ('11111111-1111-1111-1111-111111111111', 'admin');

delete from public.groups where area_id in (select group_area_id from public.localities, places
  where siruta in (places.florești, places.altă, places.a_treia, places.a_patra));

select isnt((select altă from places), null, 'există o a doua zonă fără grupuri');
select isnt((select a_patra from places), null, 'există și a treia și a patra zonă');
select is((select relrowsecurity from pg_class where oid = 'public.group_requests'::regclass), true,
  'RLS e pornit pe cereri');

set local role authenticated;

-- Starea zonei și cererea ------------------------------------------------------------------------------

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select is(public.my_group_request() ->> 'has_groups', 'false', 'Florești n-are grupuri');
select is(public.my_group_request() ->> 'pending_by_other', 'false', 'nicio cerere în așteptare');
select is(public.my_group_request() -> 'mine', 'null'::jsonb, 'nicio cerere a mea');
select throws_ok($$select * from public.group_requests$$, '42501', null, 'tabelul nu se citește direct');

select pg_temp.as_user('cccccccc-cccc-cccc-cccc-cccccccccccc');
select is(public.my_group_request(), null, 'sub 16: fără stare');
select throws_ok($$select public.request_group(false)$$, '42501', 'community_access_required', 'sub 16: fără cerere');

select pg_temp.as_user('dddddddd-dddd-dddd-dddd-dddddddddddd');
select throws_ok($$select public.request_group(false)$$, '23514', 'group_exists', 'zona cu grupuri: fără cerere');

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select public.request_group(true)$$, 'Andrei cere grupul, ca moderator local');
select is(public.my_group_request() -> 'mine' ->> 'status', 'pending', 'cererea lui e în așteptare');
select is(public.my_group_request() -> 'mine' ->> 'wants_moderator', 'true', 'cu bifa de moderator');
select is(public.my_group_request() ->> 'pending_by_other', 'false', 'cererea proprie nu e „a altcuiva”');
select throws_ok($$select public.request_group(false)$$, '23514', 'group_request_pending', 'a doua cerere: refuzată');

select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select is(public.my_group_request() ->> 'pending_by_other', 'true', 'Bianca vede „în curs de aprobare”');
select is(public.my_group_request() -> 'mine', 'null'::jsonb, 'și nicio cerere a ei');
select ok(public.my_group_request()::text not like '%aaaaaaaa%', 'fără id-ul celui care a cerut');
select throws_ok($$select public.request_group(true)$$, '23514', 'group_request_pending',
  'o singură cerere în așteptare pe zonă');
select throws_ok($$select public.withdraw_group_request()$$, 'P0002', 'group_request_not_found',
  'Bianca nu poate retrage cererea lui Andrei');

-- Funcțiile adminului ------------------------------------------------------------------------------

select pg_temp.as_user('22222222-2222-2222-2222-222222222222', 'aal2');
select throws_ok($$select * from public.admin_group_requests()$$, '42501', 'admin_required', 'fără rol: refuzat');
select throws_ok($$select public.admin_approve_group_request(1)$$, '42501', 'admin_required', 'fără rol: nu aprobă');

select pg_temp.as_user('11111111-1111-1111-1111-111111111111', 'aal1');
select throws_ok($$select * from public.admin_group_requests()$$, '42501', 'admin_mfa_required',
  'adminul fără al doilea pas: refuzat');

select pg_temp.as_user('11111111-1111-1111-1111-111111111111', 'aal2');
create temp table req_a as select id from public.admin_group_requests() limit 1;
select results_eq(
  $$select area_name, county, requester_name, wants_moderator, status::text from public.admin_group_requests()$$,
  $$values ('Florești'::text, 'Cluj'::text, 'Andrei P.'::text, true, 'pending'::text)$$,
  'adminul vede localitatea, județul, numele scurt și bifa');
select is(public.admin_group_request_counts() ->> 'pending', '1', 'o cerere în așteptare');
select throws_ok(format('select public.admin_reject_group_request(%s, null)', (select id from req_a)),
  '23514', 'reason_required', 'respingerea cere motiv');
select throws_ok(format('select public.admin_reject_group_request(%s, %L)', (select id from req_a), '   '),
  '23514', 'reason_required', 'un motiv gol nu e motiv');
select throws_ok(format('select public.admin_reject_group_request(%s, %L)', (select id from req_a), repeat('a', 301)),
  '23514', 'reason_too_long', 'motivul are cel mult 300 de caractere');
select lives_ok(format('select public.admin_reject_group_request(%s, %L)', (select id from req_a),
  '  Zona are deja un grup în apropiere.  '), 'adminul respinge, cu motiv');
select throws_ok(format('select public.admin_approve_group_request(%s)', (select id from req_a)),
  '23514', 'group_request_not_pending', 'o cerere decisă nu se mai aprobă');

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select is(public.my_group_request() -> 'mine' ->> 'status', 'rejected', 'Andrei vede respingerea');
select is(public.my_group_request() -> 'mine' ->> 'reason', 'Zona are deja un grup în apropiere.', 'cu motivul, fără spații');
select is(public.my_group_request() -> 'mine' ->> 'seen', 'false', 'răspunsul nu e văzut încă');
select is(pg_temp.error_detail('select public.request_group(true)') is not null, true,
  'după respingere: încă o cerere abia după 7 zile, cu data');
select lives_ok($$select public.mark_group_request_seen()$$, 'Andrei a văzut răspunsul');
select is(public.my_group_request() -> 'mine' ->> 'seen', 'true', 'răspunsul e văzut');

-- Bianca cere, fără bifă; aprobarea creează cele 3 grupuri.
select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select lives_ok($$select public.request_group(false)$$, 'Bianca cere grupul după respingerea lui Andrei');
select pg_temp.as_user('11111111-1111-1111-1111-111111111111', 'aal2');
select lives_ok(format('select public.admin_approve_group_request(%s)',
  (select id from public.admin_group_requests() limit 1)), 'adminul aprobă');
select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select is(public.my_group_request() ->> 'has_groups', 'true', 'zona are acum grupuri');
select is(public.my_group_request() -> 'mine' ->> 'status', 'approved', 'Bianca vede aprobarea');
select is(jsonb_array_length(public.my_community() -> 'groups'), 3, 'cele 3 grupuri: General, Începători, Acasă');

-- Emil cere ca moderator local: la aprobare devine moderatorul zonei.
select pg_temp.as_user('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee');
select lives_ok($$select public.request_group(true)$$, 'Emil cere grupul zonei lui, ca moderator');
select pg_temp.as_user('11111111-1111-1111-1111-111111111111', 'aal2');
select lives_ok(format('select public.admin_approve_group_request(%s)',
  (select id from public.admin_group_requests() limit 1)), 'adminul aprobă cererea lui Emil');

-- Limita: cel mult 3 cereri în 24 de ore (și cele retrase contează).
select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select public.request_group(false);
select public.withdraw_group_request();
select is(public.my_group_request() -> 'mine', 'null'::jsonb, 'o cerere retrasă nu mai apare');
select public.request_group(false);
select public.withdraw_group_request();
select public.request_group(false);
select public.withdraw_group_request();
select throws_ok($$select public.request_group(false)$$, '23514', 'group_request_limit', 'a patra cerere în 24 de ore');

-- Gina are o cerere în așteptare.
select pg_temp.as_user('99999999-9999-9999-9999-999999999999');
select lives_ok($$select public.request_group(true)$$, 'Gina cere grupul zonei ei');

reset role;
set local role anon;
select throws_ok($$select public.my_group_request()$$, '42501', null, 'fără cont: fără stare');
reset role;

-- Ce vede doar consola: moderatorii locali, jurnalul, ștergerea contului ------------------------------------

select is((select count(*)::int from private.local_moderators where user_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee'
  and area_id = (select group_area_id from public.localities, places where siruta = places.altă)), 1,
  'Emil e moderatorul local al zonei lui');
select is((select count(*)::int from private.local_moderators where user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb'), 0,
  'Bianca n-a bifat: nu e moderator');
select is((select count(*)::int from private.audit_log where action = 'group_request.rejected' and at >= now()
  and details ->> 'reason' = 'Zona are deja un grup în apropiere.' and target_user_id is null), 1,
  'respingerea e în jurnal, cu motivul, fără id-ul autorului');
select is((select count(*)::int from private.audit_log where action = 'group_request.approved' and target_user_id is null
  and at >= now()), 2,
  'aprobările sunt în jurnal');
select is((select count(*)::int from private.audit_log where action = 'local_moderator.granted' and at >= now()
  and target_user_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee'), 1, 'rolul de moderator local dat e în jurnal');

delete from auth.users where id = '99999999-9999-9999-9999-999999999999';
select is((select count(*)::int from public.group_requests r where r.status = 'pending'
  and r.area_id = (select group_area_id from public.localities, places where siruta = places.a_patra)), 0,
  'ștergerea contului șterge cererea în așteptare');
delete from auth.users where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
select is((select count(*)::int from public.group_requests r where r.status = 'rejected' and r.requester_id is null
  and r.area_id = (select group_area_id from public.localities, places where siruta = places.florești)), 1,
  'cererea decisă rămâne, fără autor');

select * from finish();
rollback;
