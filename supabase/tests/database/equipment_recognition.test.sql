-- Recunoașterea aparatelor (Etapa 7): acordul separat „Recunoaștere aparate în cloud”.
begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

insert into public.legal_documents (kind, version, url) values
  ('terms', 'er1', 'https://forma.invalid/t'),
  ('privacy', 'er1', 'https://forma.invalid/p'),
  ('equipment_recognition', 'er1', 'https://forma.invalid/r');

insert into auth.users (id, email, raw_user_meta_data, aud, role) values (
  '31111111-1111-1111-1111-111111111111', 'ana-er@test.ro',
  jsonb_build_object('first_name', 'Ana', 'locality_siruta', 1026,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 'er1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 'er1'))),
  'authenticated', 'authenticated');

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', jsonb_build_object('sub', id, 'role', 'authenticated')::text, true);
$$;

select ok(
  'equipment_recognition' = any(enum_range(null::public.consent_kind)::text[]),
  'acordul nou e un fel de consimțământ'
);

set local role authenticated;
select pg_temp.as_user('31111111-1111-1111-1111-111111111111');

select is(
  (select count(*)::int from public.my_consents where kind = 'equipment_recognition'),
  0,
  'la crearea contului nu e cerut (nici dat, nici refuzat)'
);
select lives_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ('31111111-1111-1111-1111-111111111111', 'equipment_recognition', 'er1', true)$$,
  'se dă la prima scanare, cu versiunea în vigoare'
);
select results_eq(
  $$select granted from public.my_consents where kind = 'equipment_recognition'$$,
  $$values (true)$$,
  'starea actuală: dat'
);
select lives_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ('31111111-1111-1111-1111-111111111111', 'equipment_recognition', 'er1', false)$$,
  'se retrage oricând (nu e obligatoriu, ca Termenii)'
);
select results_eq(
  $$select granted from public.my_consents where kind = 'equipment_recognition'$$,
  $$values (false)$$,
  'după retragere: nedat'
);
select throws_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ('31111111-1111-1111-1111-111111111111', 'equipment_recognition', 'vechi', true)$$,
  '23514',
  'consent_version_not_current',
  'doar cu versiunea în vigoare a documentului'
);

select * from finish();
rollback;
