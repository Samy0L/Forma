-- Pasul 10 (B): ștergerea contului în Comunitate (doar mesajele în moderare rămân, fără autor, cel
-- mult 90 de zile de la prima raportare), închiderea cazurilor, jobul zilnic și exportul.
begin;
create extension if not exists pgtap with schema extensions;
select plan(35);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

create function pg_temp.signup(id uuid, first_name text) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role, created_at)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', first_name, 'locality_siruta', 54984,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))),
    'authenticated', 'authenticated', now() - interval '30 days')
$$;

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', id, 'role', 'authenticated')::text, true)
$$;

-- A Andrei (își șterge contul), B Maria, F Florin, G George, K Karina (ștearsă din consolă).
select pg_temp.signup('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Andrei');
select pg_temp.signup('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Maria');
select pg_temp.signup('ffffffff-ffff-ffff-ffff-ffffffffffff', 'Florin');
select pg_temp.signup('11111111-1111-1111-1111-111111111111', 'George');
select pg_temp.signup('44444444-4444-4444-4444-444444444444', 'Karina');
update public.profiles set age_group = '18_plus', created_at = now() - interval '30 days';
update public.profiles set last_name = 'Popescu' where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
select private.create_groups_for(54984);

create temp table ids as
select g.kind::text as kind, g.id from public.groups g
where g.area_id = (select group_area_id from public.localities where siruta = 54984);
create temp table msgs (name text primary key, id uuid);
grant select on ids to authenticated;
grant select, insert on msgs to authenticated;
create function pg_temp.g(k text) returns bigint language sql as $$ select id from ids where kind = k $$;
create function pg_temp.m(n text) returns uuid language sql as $$ select id from msgs where name = n $$;

-- Mesajele, scrise direct (ca proprietarul bazei), cu orele dorite.
create function pg_temp.msg(n text, author uuid, body text) returns void language sql as $$
  with x as (
    insert into public.messages (group_id, author_id, kind, body, created_at)
    values (pg_temp.g('general'), author, 'text', body,
            now() - interval '200 days' + (select count(*) from msgs) * interval '1 minute') returning id
  )
  insert into msgs select n, id from x
$$;
create function pg_temp.report(n text, reporter uuid, at timestamptz) returns void language sql as $$
  insert into public.message_reports (message_id, reporter_id, reason, created_at)
  values (pg_temp.m(n), reporter, 'spam', at)
$$;

select pg_temp.msg('a_liber', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'fără raportări');
select pg_temp.msg('a_raportat', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'raportat de B');
select pg_temp.msg('a_respins', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'raportare respinsă');
select pg_temp.msg('a_vechi', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'raportat acum 100 de zile');
select pg_temp.msg('b_mesaj', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'mesajul Mariei');
with x as (
  insert into public.messages (group_id, author_id, kind, workout_title, exercise_count, new_records, created_at)
  values (pg_temp.g('general'), 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'workout', 'Corp întreg A', 6, 1,
          now() - interval '2 days') returning id)
insert into msgs select 'a_card', id from x;
with x as (
  insert into public.messages (group_id, author_id, kind, workout_title, exercise_count, new_records, created_at)
  values (pg_temp.g('general'), 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'workout', 'Corp întreg B', 5, 0,
          now() - interval '2 days') returning id)
insert into msgs select 'b_card', id from x;

select pg_temp.report('a_raportat', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', now() - interval '10 days');
select pg_temp.report('a_raportat', 'ffffffff-ffff-ffff-ffff-ffffffffffff', now() - interval '5 days');
select pg_temp.report('a_respins', 'ffffffff-ffff-ffff-ffff-ffffffffffff', now() - interval '20 days');
update public.message_reports set status = 'dismissed', closed_at = now() - interval '19 days'
where message_id = pg_temp.m('a_respins');
select pg_temp.report('a_vechi', '11111111-1111-1111-1111-111111111111', now() - interval '100 days');
select pg_temp.report('b_mesaj', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', now() - interval '1 day');

insert into public.message_reactions (message_id, user_id) values
  (pg_temp.m('a_card'), 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb'),
  (pg_temp.m('b_card'), 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
insert into public.blocks (blocker_id, blocked_id) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'ffffffff-ffff-ffff-ffff-ffffffffffff'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'),
  ('11111111-1111-1111-1111-111111111111', '44444444-4444-4444-4444-444444444444');

-- Exportul, înainte de ștergere --------------------------------------------------------------------

set local role authenticated;
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
create temp table export_a as select public.export_my_data() as data;
select is((select data #>> '{profile,age_group}' from export_a), '18_plus', 'exportul are categoria de vârstă');
select is((select jsonb_array_length(data #> '{community,messages}') from export_a), 5, 'și toate mesajele lui A');
select is((select data #>> '{community,messages,0,text}' from export_a), 'fără raportări', 'cu textul lor');
select is((select data #>> '{community,messages,0,group,kind}' from export_a), 'general', 'și grupul');
select is((select data #>> '{community,messages,4,workout,title}' from export_a), 'Corp întreg A',
  'cardul de antrenament, cu titlul');
select is((select jsonb_array_length(data #> '{community,bravo_given}') from export_a), 1, '„Bravo” date');
select is((select data #>> '{community,reports,0,reason}' from export_a), 'spam', 'raportările lui, cu motivul');
select is((select data #> '{community,reports,0}' ? 'text' from export_a), false,
  'fără textul mesajului raportat (e al altcuiva)');
select is((select data #>> '{community,blocked,0,name}' from export_a), 'Florin', 'blocările, cu numele afișat');
select is((select data::text like '%"id"%' from (select data -> 'community' as data from export_a) x), false,
  'fără id-uri interne în partea Comunității');

-- A își șterge contul -----------------------------------------------------------------------------------

reset role;
create temp table audit_before as
select count(*)::int as n from private.audit_log where action = 'account.deleted';
set local role authenticated;
select pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select public.delete_my_account()$$, 'A își șterge contul');
reset role;

select is((select count(*)::int from public.messages where id = pg_temp.m('a_liber')), 0,
  'mesajul fără raportări s-a șters');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_respins')), 0,
  'și cel cu raportarea deja închisă');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_vechi')), 0,
  'și cel raportat acum peste 90 de zile');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_card')), 0,
  'și cardul de antrenament');
select is((select count(*)::int from public.message_reactions where message_id = pg_temp.m('a_card')), 0,
  'cu „Bravo” primite');
select is((select count(*)::int from public.message_reactions where user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), 0,
  '„Bravo” date de A au dispărut');
select is((select count(*)::int from public.blocks
           where 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' in (blocker_id, blocked_id)), 0,
  'blocările lui A și cele ale altora față de A au dispărut');

select is((select author_id from public.messages where id = pg_temp.m('a_raportat')), null,
  'mesajul în moderare rămâne, fără autor');
select is((select hidden_reason from public.messages where id = pg_temp.m('a_raportat')), 'account_deleted',
  'ascuns pentru toți');
select is((select retain_until from public.messages where id = pg_temp.m('a_raportat')),
  now() - interval '10 days' + interval '90 days', 'până la prima raportare + 90 de zile');
select is((select reporter_id from public.message_reports where message_id = pg_temp.m('b_mesaj')), null,
  'raportarea făcută de A rămâne, fără numele lui');
select is((select count(*)::int from private.audit_log where action = 'account.deleted'),
  (select n + 1 from audit_before), 'jurnalul are un rând nou pentru ștergere');
select is((select count(*)::int from private.audit_log where action = 'account.deleted'
           and (target_user_id is not null or actor_id is not null or details <> '{}'::jsonb)), 0,
  'doar faptul că un cont a fost șters: fără id, fără detalii');

set local role authenticated;
select pg_temp.as_user('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb');
select is((select count(*)::int from public.messages where id = pg_temp.m('a_raportat')), 0,
  'B nu mai vede mesajul păstrat pentru moderare');
reset role;

-- Închiderea cazului --------------------------------------------------------------------------------------

update public.message_reports set status = 'dismissed', closed_at = now()
where message_id = pg_temp.m('a_raportat') and reporter_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
select is((select count(*)::int from public.messages where id = pg_temp.m('a_raportat')), 1,
  'cât mai e o raportare deschisă, mesajul rămâne');
update public.message_reports set status = 'removed', closed_at = now()
where message_id = pg_temp.m('a_raportat') and status = 'open';
select is((select count(*)::int from public.messages where id = pg_temp.m('a_raportat')), 0,
  'cazul închis: mesajul unui cont șters se șterge pe loc');

-- Un cont activ: toate raportările respinse → mesajul revine vizibil; „removed” îl lasă ascuns.
select pg_temp.msg('b_ascuns', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'ascuns de raportări');
update public.messages set hidden_at = now(), hidden_reason = 'reports' where id = pg_temp.m('b_ascuns');
select pg_temp.report('b_ascuns', 'ffffffff-ffff-ffff-ffff-ffffffffffff', now() - interval '1 day');
select pg_temp.report('b_ascuns', '11111111-1111-1111-1111-111111111111', now() - interval '1 day');
update public.message_reports set status = 'dismissed', closed_at = now() where message_id = pg_temp.m('b_ascuns');
select is((select hidden_at from public.messages where id = pg_temp.m('b_ascuns')), null,
  'raportările respinse: mesajul unui cont activ revine vizibil');
select pg_temp.msg('b_scos', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'scos de moderator');
update public.messages set hidden_at = now(), hidden_reason = 'reports' where id = pg_temp.m('b_scos');
select pg_temp.report('b_scos', 'ffffffff-ffff-ffff-ffff-ffffffffffff', now() - interval '1 day');
update public.message_reports set status = 'removed', closed_at = now() where message_id = pg_temp.m('b_scos');
select is((select hidden_reason from public.messages where id = pg_temp.m('b_scos')), 'reports',
  'decizia „removed” nu-l face vizibil');

-- Ștergerea din consolă urmează aceleași reguli ------------------------------------------------------------

select pg_temp.msg('k_liber', '44444444-4444-4444-4444-444444444444', 'Karina, fără raportări');
select pg_temp.msg('k_raportat', '44444444-4444-4444-4444-444444444444', 'Karina, raportat');
select pg_temp.report('k_raportat', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', now() - interval '1 day');
delete from auth.users where id = '44444444-4444-4444-4444-444444444444';
select is((select count(*)::int from public.messages where id = pg_temp.m('k_liber')), 0,
  'din consolă: mesajele fără raportări se șterg');
select is((select author_id is null and retain_until is not null from public.messages where id = pg_temp.m('k_raportat')),
  true, 'cele în moderare rămân, fără autor, cu termen');
select is((select count(*)::int from public.blocks where blocked_id = '44444444-4444-4444-4444-444444444444'), 0,
  'blocările față de Karina au dispărut');

-- Jobul zilnic ---------------------------------------------------------------------------------------------

update public.messages set retain_until = now() - interval '1 minute' where id = pg_temp.m('k_raportat');
select pg_temp.msg('x_viitor', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'păstrat încă');
select pg_temp.report('x_viitor', 'ffffffff-ffff-ffff-ffff-ffffffffffff', now());
update public.messages set author_id = null, hidden_at = now(), hidden_reason = 'account_deleted',
  retain_until = now() + interval '30 days' where id = pg_temp.m('x_viitor');
select is(private.purge_expired_moderation(), 1, 'jobul șterge doar ce a trecut de termen');
select is((select count(*)::int from public.messages where id = pg_temp.m('x_viitor')), 1,
  'cel cu termenul în viitor rămâne');
select is((select count(*)::int from cron.job where jobname = 'forma-purge-moderation' and schedule = '17 3 * * *'), 1,
  'jobul e programat în fiecare noapte');

select * from finish();
rollback;
