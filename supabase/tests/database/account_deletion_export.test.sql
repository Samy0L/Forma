-- Pasul 9: ștergerea contului (doar a propriului cont, cu jurnal fără date personale) și exportul.
begin;
create extension if not exists pgtap with schema extensions;
select plan(24);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

create function pg_temp.signup(id uuid, first_name text) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', first_name, 'locality_siruta', 54984,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))),
    'authenticated', 'authenticated')
$$;

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', id, 'role', 'authenticated')::text, true)
$$;

-- A = 7777…, B = 8888…, C = 9999…
select pg_temp.signup('77777777-7777-7777-7777-777777777777', 'Andrei');
select pg_temp.signup('88888888-8888-8888-8888-888888888888', 'Maria');
select pg_temp.signup('99999999-9999-9999-9999-999999999999', 'Ioana');

-- Date de antrenament în cont (scrise direct, ca proprietarul bazei).
insert into public.health_documents (user_id, kind, schema_version, payload) values
  ('77777777-7777-7777-7777-777777777777', 'plan', 5, '{"variant": 1}'),
  ('77777777-7777-7777-7777-777777777777', 'schedule', 1, '{"skips": []}'),
  ('88888888-8888-8888-8888-888888888888', 'plan', 5, '{"variant": 2}');
insert into public.workouts (user_id, id, schema_version, payload, payload_hash, started_at) values
  ('77777777-7777-7777-7777-777777777777', 'wa', 1, '{"kg": 12.5}', 'h', '2026-12-14 16:00+00'),
  ('88888888-8888-8888-8888-888888888888', 'wb', 1, '{"kg": 30}', 'h', '2026-12-15 16:00+00');

create temp table audit_before as select count(*)::int as n from private.audit_log;
grant select on audit_before to authenticated, anon;

-- Exportul, ca A ----------------------------------------------------------------------------------

set local role authenticated;
select pg_temp.as_user('77777777-7777-7777-7777-777777777777');

create temp table export_a as select public.export_my_data() as data;

select is((select data #>> '{profile,first_name}' from export_a), 'Andrei', 'exportul are profilul');
select is((select data #>> '{profile,email}' from export_a), '77777777-7777-7777-7777-777777777777@test.ro',
  'și emailul contului');
select is((select data #>> '{profile,locality,name}' from export_a), 'Cluj-Napoca', 'și localitatea, cu numele');
select is((select jsonb_array_length(data -> 'consents') from export_a), 2, 'tot jurnalul de acorduri');
select is((select data #>> '{consents,0,version}' from export_a), 't1', 'cu versiunea fiecărui acord');
select is((select data #>> '{plan,data,variant}' from export_a), '1', 'planul din cont');
select is((select data #>> '{schedule,schema_version}' from export_a), '1', 'programul din cont');
select is((select jsonb_path_query_array(data, '$.workouts[*].id') from export_a), '["wa"]'::jsonb,
  'doar antrenamentele lui A');
select is((select data #>> '{workouts,0,data,kg}' from export_a), '12.5', 'cu conținutul lor');

-- Ca B: exportul lui B nu conține nimic de la A.
select pg_temp.as_user('88888888-8888-8888-8888-888888888888');
select is((select public.export_my_data() #>> '{profile,first_name}'), 'Maria', 'B primește profilul lui');
select is((select jsonb_path_query_array(public.export_my_data(), '$.workouts[*].id')), '["wb"]'::jsonb,
  'și doar antrenamentele lui');

-- Nimeni nu poate șterge contul altcuiva -----------------------------------------------------------

select throws_ok($$select public.delete_my_account('77777777-7777-7777-7777-777777777777'::uuid)$$,
  '42883', null, 'funcția nu primește un id: nu se poate cere ștergerea altui cont');
select throws_ok($$delete from auth.users where id = '77777777-7777-7777-7777-777777777777'$$,
  '42501', null, 'tabela conturilor nu se atinge prin API');
select throws_ok($$select count(*) from private.audit_log$$, '42501', null, 'jurnalul nu se citește prin API');
select throws_ok($$insert into private.audit_log (action) values ('account.deleted')$$, '42501', null,
  'și nici nu se scrie prin API');

-- A își șterge contul -------------------------------------------------------------------------

select pg_temp.as_user('77777777-7777-7777-7777-777777777777');
select lives_ok($$select public.delete_my_account()$$, 'A își șterge contul');
select throws_ok($$select public.delete_my_account()$$, 'P0002', null,
  'cu tokenul vechi, a doua ștergere spune că nu mai există contul');

reset role;
select is((select count(*)::int from auth.users where id = '77777777-7777-7777-7777-777777777777'), 0,
  'contul lui A nu mai există');
select is(
  (select count(*)::int from public.profiles where id = '77777777-7777-7777-7777-777777777777')
  + (select count(*)::int from public.consents where user_id = '77777777-7777-7777-7777-777777777777')
  + (select count(*)::int from public.health_documents where user_id = '77777777-7777-7777-7777-777777777777')
  + (select count(*)::int from public.workouts where user_id = '77777777-7777-7777-7777-777777777777'),
  0, 'profilul, acordurile, planul, programul și antrenamentele lui A s-au șters');
select is(
  (select count(*)::int from public.health_documents where user_id = '88888888-8888-8888-8888-888888888888')
  + (select count(*)::int from public.workouts where user_id = '88888888-8888-8888-8888-888888888888')
  + (select count(*)::int from auth.users where id in ('88888888-8888-8888-8888-888888888888',
                                                       '99999999-9999-9999-9999-999999999999')),
  4, 'B și C au rămas cu toate datele');

select is((select count(*)::int from private.audit_log) - (select n from audit_before), 1,
  'o singură intrare nouă în jurnal');
select is(
  (select jsonb_build_object('action', action, 'actor', actor_id, 'target', target_user_id, 'details', details)
   from private.audit_log order by id desc limit 1),
  jsonb_build_object('action', 'account.deleted', 'actor', null, 'target', null, 'details', '{}'::jsonb),
  'jurnalul spune doar că un cont a fost șters (și când): fără id, fără email');

-- Fără cont ------------------------------------------------------------------------------------

set local role anon;
select set_config('request.jwt.claims', '', true);
select throws_ok($$select public.delete_my_account()$$, '42501', null, 'fără cont, ștergerea nu se poate apela');
select throws_ok($$select public.export_my_data()$$, '42501', null, 'și nici exportul');

select * from finish();
rollback;
