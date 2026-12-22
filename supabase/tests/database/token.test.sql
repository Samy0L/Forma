-- Tokenul minim: doar id-ul și app_role (plus cheile tehnice cerute de Supabase), iar
-- prenumele, localitatea și consimțămintele nu rămân nici în metadatele contului.
begin;
create extension if not exists pgtap with schema extensions;
select plan(14);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

-- Un eveniment ca cel trimis de serverul de autentificare.
create function pg_temp.event(user_id uuid) returns jsonb language sql as $$
  select jsonb_build_object(
    'user_id', user_id,
    'authentication_method', 'password',
    'claims', jsonb_build_object(
      'iss', 'http://127.0.0.1:54321/auth/v1',
      'aud', 'authenticated',
      'exp', 1900000000,
      'iat', 1899996400,
      'sub', user_id,
      'email', 'carmen@test.ro',
      'phone', '40712345678',
      'role', 'authenticated',
      'aal', 'aal1',
      'amr', jsonb_build_array(jsonb_build_object('method', 'password', 'timestamp', 1899996400)),
      'session_id', '99999999-9999-9999-9999-999999999999',
      'is_anonymous', false,
      'app_metadata', jsonb_build_object('provider', 'email', 'providers', jsonb_build_array('email')),
      'user_metadata', jsonb_build_object('first_name', 'Carmen', 'locality_siruta', 1026,
        'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1')))
    )
  )
$$;

create function pg_temp.claims(user_id uuid) returns jsonb language sql as $$
  select private.custom_access_token_hook(pg_temp.event(user_id)) -> 'claims'
$$;

-- Tokenul ------------------------------------------------------------------------------------

select is(
  (select array_agg(k order by k) from jsonb_object_keys(pg_temp.claims('33333333-3333-3333-3333-333333333333')) k),
  array['aal', 'amr', 'app_role', 'aud', 'email', 'exp', 'iat', 'is_anonymous', 'iss', 'phone', 'role',
        'session_id', 'sub'],
  'tokenul are doar cheile tehnice, id-ul și app_role'
);

select ok(
  not (pg_temp.claims('33333333-3333-3333-3333-333333333333') ?| array['user_metadata', 'app_metadata']),
  'fără user_metadata (prenume, localitate, consimțăminte) și fără app_metadata'
);

select is(
  pg_temp.claims('33333333-3333-3333-3333-333333333333') ->> 'email', '',
  'emailul e cheie obligatorie, dar rămâne gol'
);

select is(
  pg_temp.claims('33333333-3333-3333-3333-333333333333') ->> 'phone', '',
  'telefonul e cheie obligatorie, dar rămâne gol'
);

select is(
  pg_temp.claims('33333333-3333-3333-3333-333333333333') ->> 'sub', '33333333-3333-3333-3333-333333333333',
  'id-ul rămâne'
);

select is(
  pg_temp.claims('33333333-3333-3333-3333-333333333333') ->> 'app_role', 'user',
  'fără rol: app_role = user'
);

select is(
  (pg_temp.claims('33333333-3333-3333-3333-333333333333') - 'email' - 'phone' - 'app_role' - 'user_metadata' - 'app_metadata'),
  (pg_temp.event('33333333-3333-3333-3333-333333333333') -> 'claims') - 'email' - 'phone' - 'user_metadata' - 'app_metadata',
  'cheile tehnice rămân neschimbate (inclusiv amr, pentru MFA)'
);

select is(
  private.custom_access_token_hook(pg_temp.event('33333333-3333-3333-3333-333333333333')) - 'claims',
  pg_temp.event('33333333-3333-3333-3333-333333333333') - 'claims',
  'restul evenimentului nu se schimbă'
);

-- Metadatele contului ----------------------------------------------------------------------

insert into auth.users (id, email, raw_user_meta_data, aud, role)
values ('33333333-3333-3333-3333-333333333333', 'carmen@test.ro',
  jsonb_build_object(
    'first_name', 'Carmen',
    'locality_siruta', 1026,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1')),
    'email_verified', false
  ),
  'authenticated', 'authenticated');

select is(
  (select first_name from public.profiles where id = '33333333-3333-3333-3333-333333333333'),
  'Carmen',
  'profilul e creat din metadate'
);

select is(
  (select count(*)::int from public.consents where user_id = '33333333-3333-3333-3333-333333333333'),
  2,
  'consimțămintele sunt înregistrate'
);

select is(
  (select raw_user_meta_data from auth.users where id = '33333333-3333-3333-3333-333333333333'),
  '{"email_verified": false}'::jsonb,
  'după creare, prenumele, localitatea și consimțămintele nu mai sunt în cont; restul rămâne'
);

update auth.users
set raw_user_meta_data = raw_user_meta_data || '{"first_name": "Carmen", "locality_siruta": 1026}'::jsonb
where id = '33333333-3333-3333-3333-333333333333';

select is(
  (select raw_user_meta_data from auth.users where id = '33333333-3333-3333-3333-333333333333'),
  '{"email_verified": false}'::jsonb,
  'nu se întorc nici la o rescriere a metadatelor'
);

select ok(
  not has_function_privilege('authenticated', 'private.strip_signup_metadata(jsonb)', 'execute')
  and not has_function_privilege('anon', 'private.keep_signup_metadata_out()', 'execute'),
  'funcțiile noi nu se pot apela prin API'
);

select ok(
  has_function_privilege('supabase_auth_admin', 'private.strip_signup_metadata(jsonb)', 'execute'),
  'serverul de autentificare poate rescrie metadatele (triggerul rulează cu rolul lui)'
);

select * from finish();
rollback;
