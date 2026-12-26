-- Pasul 10 (A): Comunitatea pe server. Grupurile pe zone, accesul doar cu 16+, mesajele, „Bravo”,
-- blocările, raportările (ascunderea la 3), anti-spam, filtrul de cuvinte, numele afișate și regulile
-- profilului (categoria de vârstă, localitatea o dată la 30 de zile).
begin;
create extension if not exists pgtap with schema extensions;
select plan(119);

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

-- Cluj-Napoca = 54984, Florești = 57715 (alt UAT, aceeași regiune).
-- A Andrei 18+, B Maria 16–17, C Ioana sub 16, D Dan fără categorie, E Elena (Florești) 18+,
-- F Florin 18+, G George 18+, L Lucia 18+ (localitatea), H Horia 18+ cu cont nou (de azi).
select pg_temp.signup('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Andrei', 54984);
select pg_temp.signup('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Maria', 54984);
select pg_temp.signup('cccccccc-cccc-cccc-cccc-cccccccccccc', 'Ioana', 54984);
select pg_temp.signup('dddddddd-dddd-dddd-dddd-dddddddddddd', 'Dan', 54984);
select pg_temp.signup('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'Elena', 57715);
select pg_temp.signup('ffffffff-ffff-ffff-ffff-ffffffffffff', 'Florin', 54984);
select pg_temp.signup('11111111-1111-1111-1111-111111111111', 'George', 54984);
select pg_temp.signup('33333333-3333-3333-3333-333333333333', 'Lucia', 54984);
select pg_temp.signup('22222222-2222-2222-2222-222222222222', 'Horia', 54984);

update public.profiles set last_name = 'Popescu' where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
update public.profiles set age_group = '18_plus'
where id in ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee',
             'ffffffff-ffff-ffff-ffff-ffffffffffff', '11111111-1111-1111-1111-111111111111',
             '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222222');
update public.profiles set age_group = '16_17' where id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
update public.profiles set age_group = 'under_16' where id = 'cccccccc-cccc-cccc-cccc-cccccccccccc';
-- Toți, în afară de H, au conturi de o lună.
update auth.users set created_at = now() - interval '30 days' where id <> '22222222-2222-2222-2222-222222222222';
update public.profiles set created_at = now() - interval '30 days' where id <> '22222222-2222-2222-2222-222222222222';

-- Grupurile se creează doar din consolă ----------------------------------------------------------

-- Florești n-are grupuri în acest test (seed-ul local creează doar Cluj-Napoca).
delete from public.groups where area_id = (select group_area_id from public.localities where siruta = 57715);
create temp table audit_before as select count(*)::int as n from private.audit_log;

select is((select count(*)::int from private.create_groups_for(54984)), 3,
  'create_groups_for dă cele 3 grupuri ale zonei');
select is((select count(*)::int from private.create_groups_for(54984)), 3,
  'a doua oară nu se dublează nimic');
select is((select count(*)::int from private.audit_log where action = 'groups.created') >=
  (select 2), true, 'fiecare creare se scrie în jurnal');
select throws_ok($$select private.create_groups_for(999999)$$, 'P0002', 'locality_not_found',
  'o localitate inexistentă dă eroare');

create temp table ids as
select g.kind::text as kind, g.id
from public.groups g
where g.area_id = (select group_area_id from public.localities where siruta = 54984);
create temp table msgs (name text primary key, id uuid);
grant select on ids to authenticated, anon;
grant select, insert on msgs to authenticated;

create function pg_temp.g(k text) returns bigint language sql as $$ select id from ids where kind = k $$;
create function pg_temp.m(n text) returns uuid language sql as $$ select id from msgs where name = n $$;
create function pg_temp.post(n text, body text) returns void language sql as $$
  with x as (
    insert into public.messages (group_id, kind, body) values (pg_temp.g('general'), 'text', body) returning id
  )
  insert into msgs select n, id from x
$$;

set local role authenticated;

-- Categoria de vârstă ---------------------------------------------------------------------------

select pg_temp.as_user('dddddddd-dddd-dddd-dddd-dddddddddddd');
select lives_ok($$update public.profiles set age_group = '18_plus' where id = 'dddddddd-dddd-dddd-dddd-dddddddddddd'$$,
  'prima dată, categoria se poate pune');
select is((select age_group_set_at is not null from public.profiles), true, 'serverul ține data categoriei');
select lives_ok($$update public.profiles set age_group = '16_17' where id = 'dddddddd-dddd-dddd-dddd-dddddddddddd'$$,
  'spre o categorie mai mică, oricând');
select throws_ok($$update public.profiles set age_group = '18_plus' where id = 'dddddddd-dddd-dddd-dddd-dddddddddddd'$$,
  '23514', 'age_group_locked', 'de la 16–17 în sus nu se urcă de mână');
select throws_ok($$update public.profiles set age_group = null where id = 'dddddddd-dddd-dddd-dddd-dddddddddddd'$$,
  '23514', 'age_group_required', 'categoria nu se poate șterge');
select throws_ok($$update public.profiles set age_group_set_at = now() where id = 'dddddddd-dddd-dddd-dddd-dddddddddddd'$$,
  '42501', null, 'data categoriei nu se scrie din aplicație');
select throws_ok($$update public.profiles set age_corrected = false where id = 'dddddddd-dddd-dddd-dddd-dddddddddddd'$$,
  '42501', null, 'nici corectura');
select throws_ok($$update public.profiles set locality_changed_at = null where id = 'dddddddd-dddd-dddd-dddd-dddddddddddd'$$,
  '42501', null, 'nici data schimbării localității');

select pg_temp.as_user('cccccccc-cccc-cccc-cccc-cccccccccccc');
select lives_ok($$update public.profiles set age_group = '16_17' where id = 'cccccccc-cccc-cccc-cccc-cccccccccccc'$$,
  'de la sub 16 în sus: o dată (ca „Am greșit anul nașterii”)');
select is((select age_corrected from public.profiles), true, 'corectura e folosită');
select lives_ok($$update public.profiles set age_group = 'under_16' where id = 'cccccccc-cccc-cccc-cccc-cccccccccccc'$$,
  'înapoi la sub 16, oricând');
select throws_ok($$update public.profiles set age_group = '16_17' where id = 'cccccccc-cccc-cccc-cccc-cccccccccccc'$$,
  '23514', 'age_group_locked', 'a doua corectură nu mai merge');

select is(public.current_age_group('16_17', now() - interval '3 years'), '18_plus'::public.age_group,
  '16–17 de acum 3 ani înseamnă azi 18+');
select is(public.current_age_group('16_17', now() - interval '1 year'), '16_17'::public.age_group,
  'de acum un an, tot 16–17');

-- Localitatea: aceeași regulă ca intrarea într-o comunitate nouă (Etapa 14; restul în two_communities) ------

select pg_temp.as_user('22222222-2222-2222-2222-222222222222');
select lives_ok($$update public.profiles set locality_siruta = 57715 where id = '22222222-2222-2222-2222-222222222222'$$,
  'în primele 7 zile de la prima intrare: localitatea se schimbă');
select lives_ok($$update public.profiles set locality_siruta = 54984 where id = '22222222-2222-2222-2222-222222222222'$$,
  'și încă o dată, tot în perioada liberă');

reset role;
update public.profiles set community_started_at = now() - interval '30 days'
where id = '33333333-3333-3333-3333-333333333333';
set local role authenticated;
select pg_temp.as_user('33333333-3333-3333-3333-333333333333');
select lives_ok($$update public.profiles set locality_siruta = 57715 where id = '33333333-3333-3333-3333-333333333333'$$,
  'după perioada liberă: prima schimbare merge');
select is((select community_changed_at from public.profiles), now(), 'serverul ține data schimbării');
select is(pg_temp.error_detail($$update public.profiles set locality_siruta = 54984
                                 where id = '33333333-3333-3333-3333-333333333333'$$),
  to_char((now() + interval '30 days') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
  'eroarea spune data de la care se poate schimba din nou');
select throws_ok($$update public.profiles set locality_siruta = 54984 where id = '33333333-3333-3333-3333-333333333333'$$,
  '23514', 'locality_change_too_soon', 'a doua schimbare în 30 de zile e refuzată');

reset role;
update public.profiles set community_changed_at = now() - interval '31 days'
where id = '33333333-3333-3333-3333-333333333333';
set local role authenticated;
select pg_temp.as_user('33333333-3333-3333-3333-333333333333');
select lives_ok($$update public.profiles set locality_siruta = 54984 where id = '33333333-3333-3333-3333-333333333333'$$,
  'după 30 de zile, din nou');

-- Cine vede grupurile ------------------------------------------------------------------------------

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select is((select count(*)::int from public.groups), 3, 'A vede cele 3 grupuri ale zonei lui');
select throws_ok($$select private.create_groups_for(54984)$$, '42501', null, 'grupurile nu se creează prin API');
select pg_temp.as_user('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee');
select is((select count(*)::int from public.groups), 0, 'E (Florești) nu vede grupurile din Cluj-Napoca');
select pg_temp.as_user('cccccccc-cccc-cccc-cccc-cccccccccccc');
select is((select count(*)::int from public.groups), 0, 'sub 16 ani: niciun grup');

reset role;
create temp table expected_members as
select count(*)::int as n
from public.profiles p
join public.localities l on l.siruta = p.locality_siruta
where l.group_area_id = (select group_area_id from public.localities where siruta = 54984)
  and public.current_age_group(p.age_group, p.age_group_set_at) in ('16_17', '18_plus');
grant select on expected_members to authenticated;
set local role authenticated;

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select is((select public.my_community() #>> '{area,name}'), 'Cluj-Napoca', 'my_community: numele zonei');
select is((select public.my_community() #>> '{area,county}'), 'Cluj', 'și județul');
select is((select (public.my_community() #>> '{area,sector}')::boolean), false, 'nu e un sector al Bucureștiului');
select is((select jsonb_array_length(public.my_community() -> 'groups')), 3, 'cele 3 grupuri');
select is((select (public.my_community() ->> 'members')::int), (select case when n >= 10 then n end from expected_members),
  'membrii: doar cei cu 16+ din zonă (sub 10, fără numărul exact)');
select is((select (public.my_community() ->> 'members_under')::int), (select case when n < 10 then 10 end from expected_members),
  'sub 10 membri: doar „sub 10”');
select pg_temp.as_user('cccccccc-cccc-cccc-cccc-cccccccccccc');
select is(public.my_community(), null, 'sub 16 ani: fără Comunitate');
select pg_temp.as_user('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee');
select is((select public.my_community() #>> '{area,name}'), 'Florești', 'E: zona Florești');
select is((select public.my_community() -> 'groups'), '[]'::jsonb, 'fără grupuri încă (cererea vine la pasul 11)');

-- Mesajele -----------------------------------------------------------------------------------------

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select pg_temp.post('a_salut', 'Salut tuturor!')$$, 'A scrie în grupul zonei');
select is((select author_id from public.messages where id = pg_temp.m('a_salut')),
  'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'::uuid, 'autorul e cel din token');
select is((select created_at from public.messages where id = pg_temp.m('a_salut')), now(), 'cu ora serverului');
select throws_ok($$insert into public.messages (group_id, kind, body, author_id)
                   values (pg_temp.g('general'), 'text', 'fals', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb')$$,
  '42501', null, 'nimeni nu scrie în numele altuia');
select throws_ok($$insert into public.messages (group_id, kind, body, created_at)
                   values (pg_temp.g('general'), 'text', 'trecut', now() - interval '1 day')$$,
  '42501', null, 'ora nu se alege din aplicație');
select throws_ok($$update public.messages set body = 'altceva' where id = pg_temp.m('a_salut')$$,
  '42501', null, 'mesajele nu se modifică');
select throws_ok($$delete from public.messages where id = pg_temp.m('a_salut')$$,
  '42501', null, 'și nu se șterg prin API');

select pg_temp.as_user('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee');
select throws_ok($$insert into public.messages (group_id, kind, body) values (pg_temp.g('general'), 'text', 'Bună!')$$,
  '42501', null, 'E nu scrie în grupul altei zone');
select is((select count(*)::int from public.messages), 0, 'și nu-l citește');
select pg_temp.as_user('cccccccc-cccc-cccc-cccc-cccccccccccc');
select throws_ok($$insert into public.messages (group_id, kind, body) values (pg_temp.g('general'), 'text', 'Bună!')$$,
  '42501', null, 'sub 16 ani nu se scrie');
select is((select count(*)::int from public.messages), 0, 'și nici nu se citește');
select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select is((select body from public.messages where id = pg_temp.m('a_salut')), 'Salut tuturor!', 'B (16–17) îl citește');

reset role;
set local role anon;
select set_config('request.jwt.claims', '{"role": "anon"}', true);
select throws_ok($$select count(*) from public.messages$$, '42501', null, 'fără cont, mesajele nu se citesc');
select throws_ok($$select count(*) from public.groups$$, '42501', null, 'nici grupurile');
reset role;
set local role authenticated;

-- „Bravo” pe cardurile de antrenament ---------------------------------------------------------------

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$with x as (
    insert into public.messages (group_id, kind, workout_title, exercise_count, new_records)
    values (pg_temp.g('general'), 'workout', 'Corp întreg A', 6, 2) returning id)
  insert into msgs select 'a_workout', id from x$$, 'A partajează un antrenament');
select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select lives_ok($$insert into public.message_reactions (message_id) values (pg_temp.m('a_workout'))$$,
  'B dă „Bravo”');
select throws_ok($$insert into public.message_reactions (message_id) values (pg_temp.m('a_salut'))$$,
  '42501', null, '„Bravo” doar pe cardurile de antrenament');
select throws_ok($$insert into public.message_reactions (message_id, user_id)
                   values (pg_temp.m('a_workout'), 'ffffffff-ffff-ffff-ffff-ffffffffffff')$$,
  '42501', null, 'nimeni nu dă „Bravo” în numele altuia');
select is((select bravo_count from public.group_messages(pg_temp.g('general')) where id = pg_temp.m('a_workout')), 1,
  'group_messages numără „Bravo”');
select is((select bravo_by_me from public.group_messages(pg_temp.g('general')) where id = pg_temp.m('a_workout')), true,
  'și știe că B l-a dat');
select lives_ok($$delete from public.message_reactions where message_id = pg_temp.m('a_workout')$$, 'B îl retrage');
select is((select bravo_count from public.group_messages(pg_temp.g('general')) where id = pg_temp.m('a_workout')), 0,
  '„Bravo” retras');
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select throws_ok($$insert into public.message_reactions (message_id) values (pg_temp.m('a_workout'))$$,
  '42501', null, 'nici pe propriul card');

-- Blocările ------------------------------------------------------------------------------------------

select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select lives_ok($$insert into public.blocks (blocked_id) values ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa')$$,
  'B îl blochează pe A');
select is((select count(*)::int from public.messages where author_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), 0,
  'B nu mai vede mesajele lui A, direct de pe server');
select throws_ok($$insert into public.blocks (blocked_id) values ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb')$$,
  '23514', null, 'nimeni nu se blochează pe sine');
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select is((select count(*)::int from public.messages where author_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), 2,
  'A își vede mesajele');
select is((select count(*)::int from public.blocks), 0, 'și nu află cine l-a blocat');
select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select is((select count(*)::int from public.messages where author_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), 2,
  'ceilalți îi văd mesajele în continuare');
select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select lives_ok($$delete from public.blocks where blocked_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'$$, 'B îl deblochează');
select is((select count(*)::int from public.messages where author_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), 2,
  'și îi vede din nou mesajele');

-- Raportările și ascunderea la 3 ------------------------------------------------------------------------

select lives_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_salut'), 'spam')$$,
  'B raportează mesajul lui A');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_salut')), 0,
  'B nu mai vede mesajul raportat');
select is((select counts_for_hiding from public.message_reports), true, 'B are cont vechi: raportarea contează');
select throws_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_salut'), 'spam')$$,
  '42501', null, 'același om nu raportează de două ori (mesajul nu i se mai arată)');
select lives_ok($$select pg_temp.post('b_buna', 'Bună dimineața!')$$, 'B scrie un mesaj');
select throws_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('b_buna'), 'spam')$$,
  '23514', 'report_own_message', 'nimeni nu-și raportează propriul mesaj');
select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select throws_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('b_buna'), 'word_filter')$$,
  '23514', 'report_reason_reserved', 'motivul „filtru” îl pune doar serverul');

select pg_temp.as_user('22222222-2222-2222-2222-222222222222');
select lives_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_salut'), 'spam')$$,
  'H (cont nou) raportează');
select is((select counts_for_hiding from public.message_reports), false, 'dar raportarea lui nu ascunde automat');
select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select lives_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_salut'), 'harassment')$$,
  'F raportează');
select pg_temp.as_user('11111111-1111-1111-1111-111111111111');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_salut')), 1,
  'cu 2 raportări care contează, mesajul se vede încă');
select lives_ok($$insert into public.message_reports (message_id, reason) values (pg_temp.m('a_salut'), 'other')$$,
  'G raportează: a treia raportare care contează');
select pg_temp.as_user('dddddddd-dddd-dddd-dddd-dddddddddddd');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_salut')), 0,
  'mesajul s-a ascuns pentru ceilalți');
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select is((select hidden from public.group_messages(pg_temp.g('general')) where id = pg_temp.m('a_salut')), true,
  'autorul îl vede, marcat ca ascuns');
select is((select count(*)::int from public.message_reports), 0, 'autorul nu vede cine l-a raportat');
reset role;
select is((select hidden_reason from public.messages where id = pg_temp.m('a_salut')), 'reports',
  'motivul ascunderii: raportările');
set local role authenticated;

-- Anti-spam ------------------------------------------------------------------------------------------

-- Cont nou (H): linkurile.
select pg_temp.as_user('22222222-2222-2222-2222-222222222222');
select throws_ok($$select pg_temp.post('h1', 'vezi www.exemplu.ro')$$, '23514', 'community_links_not_allowed',
  'cont nou: fără www.');
select throws_ok($$select pg_temp.post('h2', 'intră pe exemplu.ro acum')$$, '23514', 'community_links_not_allowed',
  'fără domenii');
select throws_ok($$select pg_temp.post('h3', 'HTTPS://cineva.net/x')$$, '23514', 'community_links_not_allowed',
  'fără http(s)://');
select lives_ok($$select pg_temp.post('h4', 'Am alergat 3.5 km azi, ora 7.30!')$$, 'cifrele cu punct nu sunt linkuri');

-- Cont nou: 10 mesaje pe oră.
reset role;
insert into public.messages (group_id, author_id, kind, body, created_at)
select pg_temp.g('general'), '22222222-2222-2222-2222-222222222222', 'text', 'h-vechi ' || i, now() - interval '10 minutes'
from generate_series(1, 8) as i;
set local role authenticated;
select pg_temp.as_user('22222222-2222-2222-2222-222222222222');
select lives_ok($$select pg_temp.post('h10', 'al zecelea')$$, 'cont nou: al 10-lea mesaj din oră trece');
select throws_ok($$select pg_temp.post('h11', 'al unsprezecelea')$$, '23514', 'community_rate_limited',
  'al 11-lea e refuzat');

-- Cont vechi (F): 30 pe oră, cu ora de la care se poate scrie din nou.
reset role;
insert into public.messages (group_id, author_id, kind, body, created_at)
select pg_temp.g('general'), 'ffffffff-ffff-ffff-ffff-ffffffffffff', 'text', 'f-vechi ' || i, now() - interval '30 minutes'
from generate_series(1, 29) as i;
set local role authenticated;
select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select lives_ok($$select pg_temp.post('f30', 'al treizecilea')$$, 'cont vechi: al 30-lea mesaj trece');
select is(pg_temp.error_detail($$select pg_temp.post('f31', 'al treizeci și unulea')$$),
  to_char((now() + interval '30 minutes') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
  'al 31-lea e refuzat, cu ora de la care se poate scrie din nou');

-- Linkurile, permise după 7 zile; mesajele identice, refuzate pentru toți.
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select pg_temp.post('a_link', 'Ghidul e aici: https://forma.ro/ghid')$$, 'cont vechi: linkurile merg');
select throws_ok($$select pg_temp.post('a_dublu', '  salut   TUTUROR! ')$$, '23514', 'community_duplicate_message',
  'același text (alte majuscule și spații) în 24 de ore e refuzat');
reset role;
update public.messages set created_at = now() - interval '25 hours' where id = pg_temp.m('a_salut');
set local role authenticated;
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select pg_temp.post('a_dublu', '  salut   TUTUROR! ')$$, 'după 24 de ore, se poate din nou');

-- Filtrul de cuvinte ------------------------------------------------------------------------------------

reset role;
select private.add_blocked_term('  CuvântRău ');
select is((select term from private.blocked_terms), 'cuvantrau', 'cuvântul se păstrează fără diacritice și majuscule');
select is((select count(*)::int from private.audit_log where action = 'filter.term_added' and at >= now()), 1,
  'adăugarea se scrie în jurnal');
set local role authenticated;
select throws_ok($$select private.add_blocked_term('altceva')$$, '42501', null, 'lista nu se schimbă prin API');
select throws_ok($$select count(*) from private.blocked_terms$$, '42501', null, 'și nu se citește prin API');

select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select pg_temp.post('a_rau', 'Ce CUVÂNTRĂU zici')$$, 'mesajul cu un cuvânt filtrat se trimite');
select is((select hidden from public.group_messages(pg_temp.g('general')) where id = pg_temp.m('a_rau')), true,
  'dar intră ascuns; autorul îl vede');
select lives_ok($$select pg_temp.post('a_lung', 'cuvantraului nu e același cuvânt')$$, 'un cuvânt mai lung nu se filtrează');
select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_rau')), 0, 'ceilalți nu-l văd');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_lung')), 1, 'pe cel cu cuvântul mai lung, da');
reset role;
select is((select reason::text || '/' || coalesce(reporter_id::text, 'server') from public.message_reports
           where message_id = pg_temp.m('a_rau')), 'word_filter/server', 'mesajul filtrat ajunge la moderare');
select private.remove_blocked_term('cuvântrău');
set local role authenticated;
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select pg_temp.post('a_rau2', 'Iar cuvântrău, dar scos din listă')$$, 'după scoaterea din listă');
select is((select hidden from public.group_messages(pg_temp.g('general')) where id = pg_temp.m('a_rau2')), false,
  'mesajul nu mai e ascuns');

-- Numele afișate --------------------------------------------------------------------------------------

select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select is((select display_name from public.community_profiles(array['aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa']::uuid[])),
  'Andrei P.', 'numele afișat: prenumele și inițiala');
select is((select display_name from public.community_profiles(array['bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb']::uuid[])),
  'Maria', 'fără nume de familie, doar prenumele');
select is((select count(*)::int from public.community_profiles(array['eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee']::uuid[])), 0,
  'nimic despre cineva din altă zonă');
select lives_ok($$insert into public.blocks (blocked_id) values ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee')$$,
  'B o blochează pe E');
select is((select display_name from public.community_profiles(array['eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee']::uuid[])),
  'Elena', 'numele celor blocați apar (lista de deblocare)');
select pg_temp.as_user('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee');
select is((select count(*)::int from public.community_profiles(array['aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa']::uuid[])), 0,
  'E nu află nimic despre A');
select is(pg_get_function_result('public.community_profiles(uuid[])'::regprocedure),
  'TABLE(id uuid, display_name text, avatar text)', 'doar id, numele afișat și avatarul: fără email sau telefon');

-- Lista de mesaje și Realtime ----------------------------------------------------------------------------

select pg_temp.as_user('ffffffff-ffff-ffff-ffff-ffffffffffff');
select is((select count(*)::int from public.group_messages(pg_temp.g('general'), null, 5)), 5,
  'group_messages respectă limita');
select is((select id from public.group_messages(pg_temp.g('general'), null, 1)),
  (select id from public.messages where group_id = pg_temp.g('general') order by created_at desc, id desc limit 1),
  'de la cel mai nou');
reset role;
select is((select count(*)::int from pg_publication_tables
           where pubname = 'supabase_realtime' and schemaname = 'public' and tablename in ('messages', 'message_reactions')),
  2, 'mesajele și reacțiile ajung pe loc (Realtime)');

-- Un trigger rulează cu drepturile celui care scrie. Dacă folosește `private`, are nevoie de
-- `security definer`. Testele de mai sus nu prind lipsa lui: PL/pgSQL păstrează planul verificat
-- la primul apel, făcut ca postgres.
select is(
  (select coalesce(string_agg(distinct p.proname, ', '), '')
   from pg_trigger t
   join pg_proc p on p.oid = t.tgfoid
   join pg_class c on c.oid = t.tgrelid
   where not t.tgisinternal
     and c.relnamespace = 'public'::regnamespace
     and p.prosrc ~ 'private\.'
     and not p.prosecdef),
  '',
  'triggerele care folosesc private au security definer'
);

select * from finish();
rollback;
