-- Etapa 6, pasul 6C: blocarea pornită dintr-un mesaj (`block_message_author`) trimite și o raportare
-- cu motivul `blocked`. Se numără la pragul de 3, o singură dată de persoană pentru același mesaj.
begin;
create extension if not exists pgtap with schema extensions;
select plan(30);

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

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', id, 'role', 'authenticated')::text, true)
$$;

-- Cluj-Napoca = 54984, Florești = 57715. A Andrei (autorul), B Bogdan, F Florin, G George, H Horia
-- (cont nou, de azi), E Elena (Florești). Toți 18+.
select pg_temp.signup('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Andrei', 54984);
select pg_temp.signup('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Bogdan', 54984);
select pg_temp.signup('ffffffff-ffff-ffff-ffff-ffffffffffff', 'Florin', 54984);
select pg_temp.signup('11111111-1111-1111-1111-111111111111', 'George', 54984);
select pg_temp.signup('22222222-2222-2222-2222-222222222222', 'Horia', 54984);
select pg_temp.signup('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'Elena', 57715);
update public.profiles set age_group = '18_plus';
update auth.users set created_at = now() - interval '30 days' where id <> '22222222-2222-2222-2222-222222222222';
update public.profiles set created_at = now() - interval '30 days' where id <> '22222222-2222-2222-2222-222222222222';

select private.create_groups_for(54984);
create temp table msgs (name text primary key, id uuid);
grant select, insert on msgs to authenticated;
create function pg_temp.m(n text) returns uuid language sql as $$ select id from msgs where name = n $$;
create function pg_temp.post(n text, body text) returns void language sql as $$
  with x as (
    insert into public.messages (group_id, kind, body)
    values ((select g.id from public.groups g
             where g.area_id = (select group_area_id from public.localities where siruta = 54984)
               and g.kind = 'general'), 'text', body)
    returning id
  )
  insert into msgs select n, id from x
$$;
create function pg_temp.reports(n text) returns table (reason text, counts boolean, status text)
language sql as $$
  select r.reason::text, r.counts_for_hiding, r.status::text from public.message_reports r
  where r.message_id = pg_temp.m(n) order by r.id
$$;

set local role authenticated;
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select pg_temp.post('a_unu', 'Primul mesaj al lui Andrei');
select pg_temp.post('a_doi', 'Al doilea mesaj al lui Andrei');
select pg_temp.post('a_trei', 'Al treilea mesaj al lui Andrei');

-- Funcția și drepturile ---------------------------------------------------------------------------

reset role;
select is((select prosecdef from pg_proc where oid = 'public.block_message_author(uuid)'::regprocedure), false,
  'block_message_author rulează cu drepturile utilizatorului (RLS)');
select is(has_function_privilege('anon', 'public.block_message_author(uuid)', 'execute'), false,
  'anon nu poate bloca');
select is(has_function_privilege('authenticated', 'public.block_message_author(uuid)', 'execute'), true,
  'authenticated poate');
select ok('blocked' = any(enum_range(null::public.report_reason)::text[]), 'motivul nou există');

-- Blocarea: raportarea și blocarea, în aceeași tranzacție -------------------------------------------

set local role authenticated;
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select throws_ok($$select public.block_message_author(pg_temp.m('a_unu'))$$, '23514', 'block_own_message',
  'propriul mesaj nu se poate bloca');

select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select throws_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_unu'), 'blocked')$$,
  '23514', 'report_reason_reserved', 'motivul blocked nu se poate pune direct');
select is((select count(*)::int from public.message_reports), 0, 'raportarea refuzată nu lasă nimic');
select lives_ok($$select public.block_message_author(pg_temp.m('a_unu'))$$, 'B îl blochează pe A din mesaj');
select is((select count(*)::int from public.blocks where blocked_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), 1,
  'A e blocat de B');
select is((select count(*)::int from public.messages), 0, 'B nu mai vede mesajele lui A');
select is(current_setting('forma.block_report', true), 'off', 'semnalul e oprit după raportare');
select throws_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_doi'), 'blocked')$$,
  '23514', 'report_reason_reserved', 'nici după blocare motivul nu se poate pune direct');
select throws_ok($$select public.block_message_author(pg_temp.m('a_doi'))$$, 'P0002', 'message_not_found',
  'un mesaj pe care nu-l mai vede nu se poate folosi');

reset role;
select results_eq($$select * from pg_temp.reports('a_unu')$$,
  $$values ('blocked', true, 'open')$$, 'mesajul are raportarea „blocked”, deschisă, care contează');
select is((select hidden_at from public.messages where id = pg_temp.m('a_unu')), null,
  'o singură raportare nu ascunde mesajul');
select is((select count(*)::int from public.message_reports where message_id = pg_temp.m('a_doi')), 0,
  'blocarea raportează doar mesajul din care a pornit');

-- O persoană contează o singură dată: după o raportare, mesajul nu mai e vizibil pentru ea -----------

set local role authenticated;
select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select lives_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_unu'), 'spam')$$,
  'F raportează mesajul');
select throws_ok($$select public.block_message_author(pg_temp.m('a_unu'))$$, 'P0002', 'message_not_found',
  'apoi nu-l mai poate bloca din același mesaj');
select is((select count(*)::int from public.message_reports where message_id = pg_temp.m('a_unu')), 1,
  'F are o singură raportare pe mesaj (raportare + blocare = 1)');
select is((select count(*)::int from public.blocks), 0, 'și blocarea eșuată nu lasă nimic');

-- Contul nou și pragul de 3 ------------------------------------------------------------------------

select pg_temp.as_user('22222222-2222-2222-2222-222222222222');
select lives_ok($$select public.block_message_author(pg_temp.m('a_unu'))$$, 'H (cont nou) blochează');
reset role;
select is((select hidden_at from public.messages where id = pg_temp.m('a_unu')), null,
  'blocarea unui cont nou nu se numără la ascunderea automată');
select results_eq(
  $$select counts from pg_temp.reports('a_unu') where reason = 'blocked' order by counts$$,
  $$values (false), (true)$$, 'raportarea lui H are counts_for_hiding = false');

set local role authenticated;
select pg_temp.as_user('11111111-1111-1111-1111-111111111111');
select lives_ok($$select public.block_message_author(pg_temp.m('a_unu'))$$, 'G blochează (a treia persoană veche)');
reset role;
select is((select hidden_reason::text from public.messages where id = pg_temp.m('a_unu')), 'reports',
  'B (blocare) + F (raportare) + G (blocare) = 3: mesajul se ascunde');
select is((select count(*)::int from public.message_reports where message_id = pg_temp.m('a_unu')), 4,
  'patru raportări, câte una de persoană');

-- Alte zone, contul șters ----------------------------------------------------------------------------

set local role authenticated;
select pg_temp.as_user('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee');
select throws_ok($$select public.block_message_author(pg_temp.m('a_trei'))$$, 'P0002', 'message_not_found',
  'din altă zonă, mesajul nu există pentru E');

reset role;
update public.messages set author_id = null where id = pg_temp.m('a_trei');
set local role authenticated;
select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select throws_ok($$select public.block_message_author(pg_temp.m('a_trei'))$$, '23514', 'message_author_deleted',
  'autorul unui cont șters nu se poate bloca');
reset role;
select is((select count(*)::int from public.message_reports where message_id = pg_temp.m('a_trei')), 0,
  'și nu rămâne nicio raportare');

set local role anon;
select throws_ok($$select public.block_message_author(gen_random_uuid())$$, '42501', null,
  'anon nu poate apela funcția');
reset role;

select * from finish();
rollback;
