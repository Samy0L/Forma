-- Acordurile de prelucrare legate de versiunea textului (Etapa 7): `my_consents.is_current` și
-- `begin_equipment_recognition()` după publicarea unei versiuni noi.
begin;
create extension if not exists pgtap with schema extensions;
select plan(20);

-- Versiunile vechi sunt publicate cu o clipă înainte (dar după seed); cele noi, mai jos, „acum”.
insert into public.legal_documents (kind, version, url, published_at) values
  ('terms', 'cv1', 'https://forma.invalid/t', now() - interval '1 millisecond'),
  ('privacy', 'cv1', 'https://forma.invalid/p', now() - interval '1 millisecond'),
  ('analytics', 'cv1', 'https://forma.invalid/a', now() - interval '1 millisecond'),
  ('health_data', 'cv1', 'https://forma.invalid/h', now() - interval '1 millisecond'),
  ('equipment_recognition', 'cv1', 'https://forma.invalid/r', now() - interval '1 millisecond');

insert into auth.users (id, email, raw_user_meta_data, aud, role)
select id, email,
  jsonb_build_object('first_name', name, 'locality_siruta', 1026,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 'cv1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 'cv1'))),
  'authenticated', 'authenticated'
from (values
  ('51111111-1111-1111-1111-111111111111'::uuid, 'ana-cv@test.ro', 'Ana'),
  ('52222222-2222-2222-2222-222222222222'::uuid, 'dan-cv@test.ro', 'Dan')
) as t(id, email, name);

insert into public.consents (user_id, kind, version, granted) values
  ('51111111-1111-1111-1111-111111111111', 'analytics', 'cv1', true),
  ('51111111-1111-1111-1111-111111111111', 'health_data', 'cv1', true),
  ('51111111-1111-1111-1111-111111111111', 'equipment_recognition', 'cv1', true),
  ('52222222-2222-2222-2222-222222222222', 'equipment_recognition', 'cv1', false);

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', jsonb_build_object('sub', id, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.current_of(k text) returns boolean language sql as $$
  select is_current from public.my_consents where kind::text = k;
$$;

-- Înainte de versiunea nouă -------------------------------------------------------------------------

set local role authenticated;
select pg_temp.as_user('51111111-1111-1111-1111-111111111111');
select is(
  (select array_agg(kind::text || ':' || is_current order by kind::text) from public.my_consents),
  array['analytics:true', 'equipment_recognition:true', 'health_data:true', 'privacy:true', 'terms:true'],
  'toate răspunsurile sunt date pentru textul în vigoare'
);
select is(public.begin_equipment_recognition(), 29, 'cu acord pentru textul în vigoare: scanarea trece');
select is(public.health_sync_allowed(), true, 'datele de sănătate: sincronizarea e permisă');
insert into public.health_documents (user_id, kind, schema_version, payload)
values ('51111111-1111-1111-1111-111111111111', 'plan', 1, '{"zile": 3}');

-- Versiunea nouă a celor două texte de prelucrare și a Termenilor ------------------------------------

reset role;
insert into public.legal_documents (kind, version, url) values
  ('analytics', 'cv2', 'https://forma.invalid/a2'),
  ('equipment_recognition', 'cv2', 'https://forma.invalid/r2'),
  ('terms', 'cv2', 'https://forma.invalid/t2'),
  ('health_data', 'cv2', 'https://forma.invalid/h2');

set local role authenticated;
select pg_temp.as_user('51111111-1111-1111-1111-111111111111');
select is(pg_temp.current_of('analytics'), false, 'statisticile: „da” pentru textul vechi');
select is(pg_temp.current_of('equipment_recognition'), false, 'recunoașterea: „da” pentru textul vechi');
select is(pg_temp.current_of('terms'), false, 'și Termenii apar ca vechi (aplicația îi ignoră, LANSARE.md §3)');
select is((select granted from public.my_consents where kind = 'equipment_recognition'), true,
  'răspunsul rămâne cel dat: istoricul nu se rescrie');
select throws_ok($$select public.begin_equipment_recognition()$$, 'P0001', 'recognition_consent_required',
  'textul s-a schimbat: recunoașterea e oprită până la un acord nou');

reset role;
select is(
  (select scans from private.equipment_recognition_usage where user_id = '51111111-1111-1111-1111-111111111111'),
  1,
  'refuzul nu e numărat'
);

set local role authenticated;
select pg_temp.as_user('51111111-1111-1111-1111-111111111111');
select throws_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ('51111111-1111-1111-1111-111111111111', 'equipment_recognition', 'cv1', true)$$,
  '23514', 'consent_version_not_current',
  'un „da” nou se poate da doar pentru textul în vigoare'
);
insert into public.consents (user_id, kind, version, granted)
values ('51111111-1111-1111-1111-111111111111', 'equipment_recognition', 'cv2', true);
select is(pg_temp.current_of('equipment_recognition'), true, 'acordul dat pentru textul nou');
select is(public.begin_equipment_recognition(), 28, 'scanarea trece din nou; numărătoarea zilei continuă');

-- Datele de sănătate cu „da” pentru textul vechi: sincronizarea oprită, copia rămâne ----------------

select is(public.health_sync_allowed(), false, 'sănătatea: „da” pentru textul vechi, sincronizarea e oprită');
select is((select count(*)::int from public.health_documents), 0, 'copia din cont nu se mai citește din aplicație');
select throws_ok(
  $$insert into public.health_documents (user_id, kind, schema_version, payload)
    values ('51111111-1111-1111-1111-111111111111', 'schedule', 1, '{}')$$,
  '42501', null,
  'și nici nu se mai scrie'
);
reset role;
select is((select count(*)::int from public.health_documents where user_id = '51111111-1111-1111-1111-111111111111'), 1,
  'copia din cont nu se șterge (doar un „nu” o șterge)');
set local role authenticated;
select pg_temp.as_user('51111111-1111-1111-1111-111111111111');
insert into public.consents (user_id, kind, version, granted)
values ('51111111-1111-1111-1111-111111111111', 'health_data', 'cv2', true);
select is(public.health_sync_allowed(), true, 'acordul dat pentru textul nou: sincronizarea pornește din nou');
select is((select count(*)::int from public.health_documents), 1, 'copia din cont se vede din nou');

-- Un refuz vechi rămâne refuz -------------------------------------------------------------------------

select pg_temp.as_user('52222222-2222-2222-2222-222222222222');
select is(
  (select granted::text || ':' || is_current from public.my_consents where kind = 'equipment_recognition'),
  'false:false',
  'refuzul dat pentru textul vechi'
);
select throws_ok($$select public.begin_equipment_recognition()$$, 'P0001', 'recognition_consent_required',
  'refuzul vechi: tot oprită');

select * from finish();
rollback;
