-- Datele de antrenament pe server: doar cu consimțământul pentru sănătate, doar ale tale,
-- șterse la retragere și la ștergerea contului.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p'),
  ('health_data', 't1', 'https://forma.invalid/h');

create function pg_temp.signup(id uuid, health boolean) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', 'Andrei', 'locality_siruta', 54984,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))
                || case when health then jsonb_build_array(jsonb_build_object('kind', 'health_data', 'version', 't1'))
                        else '[]'::jsonb end),
    'authenticated', 'authenticated')
$$;

create function pg_temp.act_as(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', id, 'role', 'authenticated')::text, true)
$$;

select pg_temp.signup('77777777-7777-7777-7777-777777777777', true);
select pg_temp.signup('88888888-8888-8888-8888-888888888888', false);

set local role authenticated;

-- Cu consimțământ -------------------------------------------------------------------------------
select pg_temp.act_as('77777777-7777-7777-7777-777777777777');
select is(public.health_sync_allowed(), true, 'consimțământul pentru sănătate e în vigoare');

select lives_ok($$
  insert into public.health_documents (user_id, kind, schema_version, payload)
  values ('77777777-7777-7777-7777-777777777777', 'plan', 2, '{"input": {}}')
$$, 'cu consimțământ, planul se salvează');

select lives_ok($$
  insert into public.workouts (user_id, id, schema_version, payload, payload_hash, started_at)
  values ('77777777-7777-7777-7777-777777777777', 'w1', 1, '{"id": "w1"}', 'abc', now())
$$, 'cu consimțământ, antrenamentul se salvează');

select lives_ok($$
  update public.workouts set payload = '{"id": "w1", "x": 1}', payload_hash = 'def' where id = 'w1'
$$, 'și se actualizează');

select throws_ok($$
  insert into public.workouts (user_id, id, schema_version, payload, payload_hash, started_at)
  values ('88888888-8888-8888-8888-888888888888', 'w2', 1, '{}', 'abc', now())
$$, '42501', null, 'nu se scrie în numele altcuiva');

select throws_ok($$
  insert into public.health_documents (user_id, kind, schema_version, payload)
  values ('77777777-7777-7777-7777-777777777777', 'calendar', 1, '{}')
$$, '23514', null, 'calendarul nu ajunge pe server');

select throws_ok($$
  insert into public.workouts (user_id, id, schema_version, payload, payload_hash, started_at)
  values ('77777777-7777-7777-7777-777777777777', 'big', 1,
          jsonb_build_object('x', (select string_agg(md5(i::text), '') from generate_series(1, 4000) i)), 'h', now())
$$, '23514', null, 'un antrenament prea mare e refuzat');

-- Fără consimțământ -----------------------------------------------------------------------------
select pg_temp.act_as('88888888-8888-8888-8888-888888888888');
select is(public.health_sync_allowed(), false, 'fără consimțământ pentru sănătate');

select throws_ok($$
  insert into public.health_documents (user_id, kind, schema_version, payload)
  values ('88888888-8888-8888-8888-888888888888', 'plan', 2, '{}')
$$, '42501', null, 'fără consimțământ, planul rămâne pe telefon');

select is((select count(*) from public.workouts), 0::bigint, 'nu vede antrenamentele altcuiva');

-- Consimțământul dat mai târziu permite sincronizarea.
insert into public.consents (user_id, kind, version, granted)
values ('88888888-8888-8888-8888-888888888888', 'health_data', 't1', true);
select lives_ok($$
  insert into public.health_documents (user_id, kind, schema_version, payload)
  values ('88888888-8888-8888-8888-888888888888', 'schedule', 1, '{"moves": {}}')
$$, 'după acord, programul se salvează');

-- Retragerea ------------------------------------------------------------------------------------
select pg_temp.act_as('77777777-7777-7777-7777-777777777777');
insert into public.consents (user_id, kind, version, granted)
values ('77777777-7777-7777-7777-777777777777', 'health_data', 't1', false);

select is(public.health_sync_allowed(), false, 'acordul e retras');
select throws_ok($$
  insert into public.workouts (user_id, id, schema_version, payload, payload_hash, started_at)
  values ('77777777-7777-7777-7777-777777777777', 'w3', 1, '{}', 'abc', now())
$$, '42501', null, 'după retragere nu se mai scrie nimic');

reset role;
select is((select count(*) from public.workouts where user_id = '77777777-7777-7777-7777-777777777777'),
  0::bigint, 'la retragere, antrenamentele se șterg de pe server');
select is((select count(*) from public.health_documents where user_id = '77777777-7777-7777-7777-777777777777'),
  0::bigint, 'la retragere, planul se șterge de pe server');

-- Ștergerea contului ----------------------------------------------------------------------------
delete from auth.users where id = '88888888-8888-8888-8888-888888888888';
select is((select count(*) from public.health_documents where user_id = '88888888-8888-8888-8888-888888888888'),
  0::bigint, 'la ștergerea contului, copia se șterge');

select * from finish();
rollback;
