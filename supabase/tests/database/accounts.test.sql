-- Conturile: profilul și consimțămintele de la creare, regulile de acces, rolurile și jurnalul.
begin;
create extension if not exists pgtap with schema extensions;
select plan(47);

-- Versiunile în vigoare pentru test (mai noi decât cele din seed.sql).
insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p'),
  ('health_data', 't1', 'https://forma.invalid/h'),
  ('analytics', 't1', 'https://forma.invalid/a'),
  ('marketing', 't1', 'https://forma.invalid/m');

create temporary table ids (name text primary key, id uuid not null);
insert into ids values
  ('alice', '11111111-1111-1111-1111-111111111111'),
  ('bob', '22222222-2222-2222-2222-222222222222');
grant select on ids to anon, authenticated;

create function pg_temp.signup(id uuid, email text, meta jsonb) returns void
language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, email, meta, 'authenticated', 'authenticated')
$$;

create function pg_temp.meta(first_name text, locality integer, consents text[], version text default 't1')
returns jsonb language sql as $$
  select jsonb_build_object(
    'first_name', first_name,
    'locality_siruta', locality,
    'consents', (select coalesce(jsonb_agg(jsonb_build_object('kind', k, 'version', version)), '[]'::jsonb)
                 from unnest(consents) k)
  )
$$;

-- Crearea contului ------------------------------------------------------------------------

select lives_ok(
  $$select pg_temp.signup((select id from ids where name = 'alice'), 'alice@test.ro',
      pg_temp.meta('Ana-Maria', 1026, array['terms', 'privacy', 'analytics']))$$,
  'contul se creează cu prenumele, localitatea și consimțămintele'
);
select results_eq(
  $$select first_name, locality_siruta, avatar, last_name, phone from public.profiles
    where id = (select id from ids where name = 'alice')$$,
  $$values ('Ana-Maria'::text, 1026, 'initials-1'::text, null::text, null::text)$$,
  'profilul are datele din formular și avatarul implicit'
);
select results_eq(
  $$select kind::text, version, granted from public.consents
    where user_id = (select id from ids where name = 'alice') order by kind$$,
  $$values ('analytics', 't1', true), ('privacy', 't1', true), ('terms', 't1', true)$$,
  'consimțămintele bifate sunt înregistrate, cu versiunea în vigoare'
);
select lives_ok(
  $$select pg_temp.signup((select id from ids where name = 'bob'), 'bob@test.ro',
      pg_temp.meta('Ioan Ștefan', 179141, array['terms', 'privacy']))$$,
  'prenumele cu diacritice și Bucureștiul pe sector merg'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), 'x1@test.ro', pg_temp.meta('Ion', 1026, array['terms']))$$,
  '23514', 'signup_required_consents_missing', 'fără Politica de confidențialitate nu se creează contul'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), 'x2@test.ro', pg_temp.meta('Ion', 1026, array['terms', 'privacy'], 'test-1'))$$,
  '23514', 'consent_version_not_current', 'o versiune veche a documentelor e refuzată'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), 'x3@test.ro', '{"first_name": "Ion", "locality_siruta": 1026}')$$,
  '23514', 'signup_consents_missing', 'fără consimțăminte nu se creează contul'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), 'x4@test.ro', pg_temp.meta('Ion', 999999, array['terms', 'privacy']))$$,
  '23503', null, 'localitatea trebuie să existe în SIRUTA'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), 'x5@test.ro', pg_temp.meta('Ion2', 1026, array['terms', 'privacy']))$$,
  '23514', null, 'prenumele are doar litere'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), 'x6@test.ro', pg_temp.meta(' Ion', 1026, array['terms', 'privacy']))$$,
  '23514', null, 'prenumele nu începe cu spațiu'
);
select throws_ok(
  $$select pg_temp.signup(gen_random_uuid(), 'x7@test.ro', pg_temp.meta(null, 1026, array['terms', 'privacy']))$$,
  '23502', null, 'prenumele e obligatoriu'
);

-- Ca Alice --------------------------------------------------------------------------------

set local role authenticated;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from ids where name = 'alice'), 'role', 'authenticated')::text, true);

select results_eq($$select first_name from public.profiles$$, $$values ('Ana-Maria'::text)$$,
  'Alice își vede doar profilul ei');
select lives_ok(
  $$update public.profiles set last_name = 'Ștefănescu', phone = '+40722123456', avatar = 'silhouette-3'
    where id = (select id from ids where name = 'alice')$$,
  'Alice își completează numele de familie, telefonul și avatarul'
);
select results_eq($$select last_initial from public.profiles$$, $$values ('Ș'::text)$$,
  'inițiala numelui păstrează diacritica');
select throws_ok(
  $$update public.profiles set phone = '0722 123 456' where id = (select id from ids where name = 'alice')$$,
  '23514', null, 'telefonul e în format internațional'
);
select throws_ok(
  $$update public.profiles set avatar = 'https://poza.ro/eu.jpg' where id = (select id from ids where name = 'alice')$$,
  '23514', null, 'avatarul e doar unul din set, nu o poză'
);
select throws_ok(
  $$update public.profiles set id = gen_random_uuid() where id = (select id from ids where name = 'alice')$$,
  '42501', null, 'id-ul profilului nu se schimbă'
);
select throws_ok(
  $$update public.profiles set created_at = now() - interval '1 year'$$,
  '42501', null, 'data creării nu se schimbă'
);
select is_empty(
  $$update public.profiles set first_name = 'Hacker' where id = (select id from ids where name = 'bob') returning id$$,
  'Alice nu poate modifica profilul lui Bob'
);
select throws_ok(
  $$insert into public.profiles (id, first_name, locality_siruta) values (gen_random_uuid(), 'X', 1026)$$,
  '42501', null, 'profilurile nu se creează prin API'
);
select throws_ok($$delete from public.profiles$$, '42501', null, 'profilurile nu se șterg prin API');

select lives_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ((select id from ids where name = 'alice'), 'analytics', 't1', false)$$,
  'Alice își retrage acordul pentru statistici'
);
select results_eq(
  $$select kind::text, granted from public.my_consents order by kind$$,
  $$values ('analytics', false), ('privacy', true), ('terms', true)$$,
  'starea actuală arată retragerea'
);
select lives_ok(
  $$insert into public.consents (user_id, kind, version, granted, created_at)
    values ((select id from ids where name = 'alice'), 'health_data', 't1', true, '2020-01-01')$$,
  'Alice acceptă datele de sănătate'
);
select is(
  (select created_at from public.consents where kind = 'health_data'),
  now(),
  'data e a serverului, nu cea trimisă de telefon'
);
select throws_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ((select id from ids where name = 'alice'), 'terms', 't1', false)$$,
  '23514', 'consent_required', 'Termenii nu se pot retrage (doar contul se poate șterge)'
);
select throws_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ((select id from ids where name = 'alice'), 'marketing', 'test-1', true)$$,
  '23514', 'consent_version_not_current', 'acordul se dă doar pentru versiunea în vigoare'
);
select throws_ok(
  $$insert into public.consents (user_id, kind, version, granted)
    values ((select id from ids where name = 'bob'), 'marketing', 't1', true)$$,
  '42501', null, 'Alice nu poate da acorduri în numele lui Bob'
);
select throws_ok($$update public.consents set granted = true$$, '42501', null,
  'consimțămintele nu se modifică');
select throws_ok($$delete from public.consents$$, '42501', null, 'consimțămintele nu se șterg');
select is((select count(*)::int from public.consents where user_id <> (select id from ids where name = 'alice')), 0,
  'Alice nu vede consimțămintele altora');
select throws_ok($$select * from private.user_roles$$, '42501', null, 'rolurile nu se văd prin API');
select throws_ok($$select private.set_role('alice@test.ro', 'admin')$$, '42501', null,
  'nimeni nu-și dă singur un rol');
select throws_ok(
  $$insert into public.legal_documents (kind, version, url) values ('terms', 't9', 'https://x.invalid')$$,
  '42501', null, 'documentele legale nu se publică prin API'
);
reset role;

-- Fără cont --------------------------------------------------------------------------------

set local role anon;
select results_eq(
  $$select kind::text, version from public.current_legal_documents where kind in ('terms', 'privacy') order by kind$$,
  $$values ('privacy', 't1'), ('terms', 't1')$$,
  'versiunile în vigoare se văd și înainte de cont'
);
select throws_ok($$select * from public.profiles$$, '42501', null, 'fără cont nu se văd profiluri');
select throws_ok($$select * from public.consents$$, '42501', null, 'fără cont nu se văd consimțăminte');
reset role;

-- Rolurile și jurnalul (din consolă) --------------------------------------------------------

select set_config('request.jwt.claims', '', true);

select lives_ok($$select private.set_role('ALICE@test.ro', 'admin')$$, 'din consolă, Alice devine admin');
select results_eq(
  -- Doar rândurile scrise în tranzacția testului (jurnalul nu se golește).
  $$select action, target_user_id, details ->> 'role', actor_id from private.audit_log where at >= now()$$,
  $$select 'role.set', (select id from ids where name = 'alice'), 'admin', null::uuid$$,
  'schimbarea rolului e în jurnal, făcută din consolă'
);

-- Serviciul de autentificare poate apela funcția și citi rolurile, nimic altceva.
select ok(
  has_function_privilege('supabase_auth_admin', 'private.custom_access_token_hook(jsonb)', 'execute')
  and has_table_privilege('supabase_auth_admin', 'private.user_roles', 'select')
  and not has_table_privilege('supabase_auth_admin', 'private.user_roles', 'insert')
  and not has_table_privilege('supabase_auth_admin', 'private.audit_log', 'select'),
  'serviciul de autentificare doar citește rolurile'
);
select ok(
  not has_function_privilege('authenticated', 'private.custom_access_token_hook(jsonb)', 'execute')
  and not has_function_privilege('anon', 'private.custom_access_token_hook(jsonb)', 'execute')
  and not has_schema_privilege('authenticated', 'private', 'usage')
  and not has_schema_privilege('anon', 'private', 'usage'),
  'utilizatorii nu ajung la schema privată'
);
select is(
  private.custom_access_token_hook(jsonb_build_object(
    'user_id', (select id from ids where name = 'alice'),
    'claims', jsonb_build_object('sub', (select id from ids where name = 'alice'), 'role', 'authenticated')
  )) -> 'claims' ->> 'app_role',
  'admin',
  'tokenul lui Alice are rolul admin'
);
select is(
  private.custom_access_token_hook(jsonb_build_object(
    'user_id', (select id from ids where name = 'bob'),
    'claims', jsonb_build_object('sub', (select id from ids where name = 'bob'), 'role', 'authenticated')
  )) -> 'claims',
  jsonb_build_object('sub', (select id from ids where name = 'bob'), 'role', 'authenticated', 'app_role', 'user',
    'email', '', 'phone', ''),
  'tokenul lui Bob are rolul user, iar restul datelor rămân (emailul și telefonul goale, vezi token.test.sql)'
);

select throws_ok($$select private.set_role('nimeni@test.ro', 'admin')$$, 'P0001', null,
  'un email necunoscut e semnalat');
select throws_ok($$delete from private.audit_log$$, '42501', null, 'jurnalul nu se șterge, nici din consolă');

-- Ștergerea contului ia cu ea profilul, consimțămintele și rolul.
delete from auth.users where id = (select id from ids where name = 'alice');
select is(
  (select count(*)::int from public.profiles where id = (select id from ids where name = 'alice'))
  + (select count(*)::int from public.consents where user_id = (select id from ids where name = 'alice'))
  + (select count(*)::int from private.user_roles where user_id = (select id from ids where name = 'alice')),
  0,
  'la ștergerea contului dispar profilul, consimțămintele și rolul'
);
select throws_ok($$delete from public.consents$$, '42501', null,
  'în afara ștergerii contului, consimțămintele nu se șterg nici din consolă');

select * from finish();
rollback;
