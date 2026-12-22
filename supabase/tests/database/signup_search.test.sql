-- Crearea contului cu numele și telefonul opționale, și căutarea localităților.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

create function pg_temp.signup(id uuid, meta jsonb) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, id::text || '@test.ro', meta, 'authenticated', 'authenticated')
$$;

create function pg_temp.meta(extra jsonb default '{}'::jsonb) returns jsonb language sql as $$
  select jsonb_build_object(
    'first_name', 'Andrei',
    'locality_siruta', 54984,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))
  ) || extra
$$;

-- Numele și telefonul ---------------------------------------------------------------------------

select lives_ok(
  $$select pg_temp.signup('44444444-4444-4444-4444-444444444444',
      pg_temp.meta('{"last_name": "Popescu", "phone": "+40722123456"}'))$$,
  'contul se creează cu numele și telefonul'
);
select is(
  (select (last_name, last_initial, phone)::text from public.profiles where id = '44444444-4444-4444-4444-444444444444'),
  '(Popescu,P,+40722123456)',
  'numele și telefonul sunt în profil („Andrei P.”)'
);
select ok(
  not ((select raw_user_meta_data from auth.users where id = '44444444-4444-4444-4444-444444444444')
       ?| array['first_name', 'last_name', 'phone', 'locality_siruta', 'consents']),
  'nimic din formular nu rămâne în metadatele contului'
);
select lives_ok(
  $$select pg_temp.signup('55555555-5555-5555-5555-555555555555', pg_temp.meta('{"last_name": "", "phone": ""}'))$$,
  'câmpurile opționale goale sunt acceptate'
);
select is(
  (select (last_name is null and phone is null) from public.profiles where id = '55555555-5555-5555-5555-555555555555'),
  true,
  'câmpurile goale devin null'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), pg_temp.meta('{"phone": "0722123456"}'))$$,
  '23514', null,
  'telefonul doar în format internațional (+40…)'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), pg_temp.meta('{"last_name": "<script>"}'))$$,
  '23514', null,
  'numele doar cu litere, spații, apostrof, punct și cratimă'
);

-- Căutarea localităților ----------------------------------------------------------------------

select is(
  (select name from public.search_localities('cluj') limit 1),
  'Cluj-Napoca',
  'municipiul înaintea satelor cu nume asemănător'
);
select ok(
  (select bool_and(name = 'Florești') from public.search_localities('floresti', 3)),
  'fără diacritice: „floresti” găsește Florești'
);
select is(
  (select count(*)::int from public.search_localities('FLOREȘTI', 50) where name = 'Florești'),
  19,
  'toate cele 19 localități Florești, cu județul și comuna pentru a le deosebi'
);
select is(
  (select count(*)::int from public.search_localities('bucuresti') where name like 'Sectorul %'),
  6,
  'sectoarele Bucureștiului se găsesc după „București”'
);
select is(
  (select count(*)::int from public.search_localities('c')),
  0,
  'o singură literă nu caută nimic'
);
select lives_ok(
  $$select * from public.search_localities('(%_\')$$,
  'caracterele speciale nu strică interogarea'
);
select is(
  (select count(*)::int from public.search_localities('%%')),
  0,
  '% se caută ca atare, nu ca tipar'
);
select is(
  (select count(*)::int from public.search_localities('ar', 500)),
  50,
  'cel mult 50 de rezultate, chiar dacă se cer mai multe'
);
select ok(
  has_function_privilege('anon', 'public.search_localities(text, integer)', 'execute')
  and not has_function_privilege('anon', 'private.handle_new_user()', 'execute'),
  'căutarea merge și fără cont (formularul de creare); funcțiile private, nu'
);

select * from finish();
rollback;
