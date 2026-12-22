-- Avatarele din design și ștergerea propriului cont.
begin;
create extension if not exists pgtap with schema extensions;
select plan(9);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

create function pg_temp.signup(id uuid) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', 'Andrei', 'locality_siruta', 54984,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))),
    'authenticated', 'authenticated')
$$;

select pg_temp.signup('55555555-5555-5555-5555-555555555555');
select pg_temp.signup('66666666-6666-6666-6666-666666666666');

select is((select avatar from public.profiles where id = '55555555-5555-5555-5555-555555555555'),
  'initials-1', 'avatarul implicit: inițialele pe lime');

-- Ca primul utilizator ----------------------------------------------------------------------------

set local role authenticated;
select set_config('request.jwt.claims',
  json_build_object('sub', '55555555-5555-5555-5555-555555555555', 'role', 'authenticated')::text, true);

select lives_ok(
  $$update public.profiles set avatar = 'silhouette-9' where id = '55555555-5555-5555-5555-555555555555'$$,
  'o siluetă din design se poate alege');
select throws_ok(
  $$update public.profiles set avatar = 'silhouette-10' where id = '55555555-5555-5555-5555-555555555555'$$,
  '23514', null, 'un avatar care nu e în design e refuzat');
select throws_ok(
  $$update public.profiles set avatar = 'initials-4' where id = '55555555-5555-5555-5555-555555555555'$$,
  '23514', null, 'doar 3 avatare cu inițiale');

select lives_ok($$select public.delete_my_account()$$, 'își șterge contul');

reset role;
select is((select count(*)::int from auth.users where id = '55555555-5555-5555-5555-555555555555'), 0,
  'contul nu mai există');
select is(
  (select count(*)::int from public.consents where user_id = '55555555-5555-5555-5555-555555555555')
  + (select count(*)::int from public.profiles where id = '55555555-5555-5555-5555-555555555555'),
  0, 'profilul și acordurile s-au șters odată cu el');
select is((select count(*)::int from auth.users where id = '66666666-6666-6666-6666-666666666666'), 1,
  'celălalt cont a rămas');

-- Fără cont ------------------------------------------------------------------------------------

set local role anon;
select set_config('request.jwt.claims', '', true);
select throws_ok($$select public.delete_my_account()$$, '42501', null, 'fără cont, funcția nu se poate apela');

select * from finish();
rollback;
