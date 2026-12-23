-- Pasul 16 (A): curățarea zilnică (jurnalul > 2 ani, suspendările încheiate de > 2 ani, conturile
-- neconfirmate > 7 zile), paza jurnalului și jobul.
-- Baza locală poate avea date lăsate de scripturile cap-coadă: verificările numără doar rândurile
-- testului (după id sau după `at = now()`, adică scrise în această tranzacție).
begin;
create extension if not exists pgtap with schema extensions;
select plan(28);

insert into public.legal_documents (kind, version, url) values
  ('terms', 'r1', 'https://forma.invalid/t'),
  ('privacy', 'r1', 'https://forma.invalid/p');

create function pg_temp.signup(id uuid, created interval, sent interval, confirmed boolean) returns void
language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role, created_at, confirmation_sent_at, email_confirmed_at)
  values (id, id::text || '@forma.invalid', jsonb_build_object(
    'first_name', 'Test', 'locality_siruta', 54984,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 'r1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 'r1'))),
    'authenticated', 'authenticated', now() - created,
    case when sent is null then null else now() - sent end,
    case when confirmed then now() - created + interval '1 hour' end)
$$;

-- A: neconfirmat, creat acum 8 zile, emailul tot de atunci → se șterge.
-- B: neconfirmat, creat acum 8 zile, emailul retrimis ieri → rămâne.
-- C: neconfirmat, creat acum 6 zile → rămâne.
-- D: confirmat, creat acum 30 de zile → rămâne.
-- E: neconfirmat, creat acum 10 zile, fără dată de trimitere → se șterge.
select pg_temp.signup('aaaaaaaa-0000-0000-0000-000000000016', interval '8 days', interval '8 days', false);
select pg_temp.signup('bbbbbbbb-0000-0000-0000-000000000016', interval '8 days', interval '1 day', false);
select pg_temp.signup('cccccccc-0000-0000-0000-000000000016', interval '6 days', interval '6 days', false);
select pg_temp.signup('dddddddd-0000-0000-0000-000000000016', interval '30 days', interval '30 days', true);
select pg_temp.signup('eeeeeeee-0000-0000-0000-000000000016', interval '10 days', null, false);

select is((select count(*)::int from public.profiles where id::text like '%-000000000016'), 5,
  'profilurile se creează și pentru conturile neconfirmate');

-- Jurnalul: o intrare de acum 3 ani, una de acum 2 ani fără o zi.
insert into private.audit_log (at, actor_id, action, details) values
  (now() - interval '3 years', null, 'test.old', '{}'),
  (now() - interval '2 years' + interval '1 day', null, 'test.recent', '{}');

-- Suspendările (toate ale contului D): ridicată acum 3 ani, expirată acum 3 ani, ridicată acum
-- un an, definitivă de acum 5 ani (activă), temporară încă activă.
insert into private.suspensions (user_id, reason, starts_at, ends_at, lifted_at, lift_reason) values
  ('dddddddd-0000-0000-0000-000000000016', 'ridicata-veche', now() - interval '4 years', null, now() - interval '3 years', 'ok'),
  ('dddddddd-0000-0000-0000-000000000016', 'expirata-veche', now() - interval '4 years', now() - interval '3 years', null, null),
  ('dddddddd-0000-0000-0000-000000000016', 'ridicata-recent', now() - interval '13 months', null, now() - interval '1 year', 'ok'),
  ('dddddddd-0000-0000-0000-000000000016', 'definitiva', now() - interval '5 years', null, null, null),
  ('dddddddd-0000-0000-0000-000000000016', 'activa', now() - interval '1 day', now() + interval '6 days', null, null);

-- Paza jurnalului ---------------------------------------------------------------------------------------------

select throws_ok($$ delete from private.audit_log where action = 'test.old' $$, '42501', null,
  'fără semnal, jurnalul nu se șterge');
select throws_ok($$ update private.audit_log set action = 'altceva' where action = 'test.old' $$, '42501', null,
  'jurnalul nu se modifică');
select set_config('forma.retention_purge', 'on', true);
select throws_ok($$ delete from private.audit_log where action = 'test.recent' $$, '42501', null,
  'nici cu semnalul, o intrare mai nouă de 2 ani nu se șterge');
select throws_ok($$ update private.audit_log set action = 'altceva' where action = 'test.old' $$, '42501', null,
  'cu semnalul, jurnalul tot nu se modifică');
select set_config('forma.retention_purge', 'off', true);

-- Curățarea ---------------------------------------------------------------------------------------------------

create temp table run1 as select private.purge_retention() as result;

select ok((select (result->>'audit_log')::int >= 1 from run1), 'numără intrările șterse din jurnal');
select ok((select (result->>'suspensions')::int >= 2 from run1), 'numără suspendările șterse');
select ok((select (result->>'unconfirmed_accounts')::int >= 2 from run1), 'numără conturile șterse');

select is((select count(*)::int from private.audit_log where action = 'test.old'), 0, 'jurnalul mai vechi de 2 ani se șterge');
select is((select count(*)::int from private.audit_log where action = 'test.recent'), 1, 'jurnalul de 2 ani fără o zi rămâne');
select is(current_setting('forma.retention_purge', true), 'off', 'semnalul nu rămâne pornit după curățare');

select is((select count(*)::int from private.suspensions where reason = 'ridicata-veche'), 0, 'ridicată acum 3 ani: ștearsă');
select is((select count(*)::int from private.suspensions where reason = 'expirata-veche'), 0, 'expirată acum 3 ani: ștearsă');
select is((select count(*)::int from private.suspensions where reason = 'ridicata-recent'), 1, 'ridicată acum un an: rămâne');
select is((select count(*)::int from private.suspensions where reason = 'definitiva'), 1, 'definitivă, activă: rămâne');
select is((select count(*)::int from private.suspensions where reason = 'activa'), 1, 'temporară, activă: rămâne');

select is((select count(*)::int from auth.users where id = 'aaaaaaaa-0000-0000-0000-000000000016'), 0,
  'neconfirmat de 8 zile: șters');
select is((select count(*)::int from public.profiles where id = 'aaaaaaaa-0000-0000-0000-000000000016'), 0,
  'profilul lui pleacă odată cu el');
select is((select count(*)::int from public.consents where user_id = 'aaaaaaaa-0000-0000-0000-000000000016'), 0,
  'acordurile lui pleacă odată cu el');
select is((select count(*)::int from auth.users where id = 'eeeeeeee-0000-0000-0000-000000000016'), 0,
  'neconfirmat de 10 zile, fără dată de trimitere: șters');
select is((select count(*)::int from auth.users where id = 'bbbbbbbb-0000-0000-0000-000000000016'), 1,
  'emailul retrimis ieri: contul rămâne');
select is((select count(*)::int from auth.users where id = 'cccccccc-0000-0000-0000-000000000016'), 1,
  'neconfirmat de 6 zile: rămâne');
select is((select count(*)::int from auth.users where id = 'dddddddd-0000-0000-0000-000000000016'), 1,
  'confirmat: rămâne, oricât de vechi');

select is(
  (select details from private.audit_log where action = 'retention.purged' and at = now()),
  (select result from run1),
  'în jurnal: o singură intrare, doar cu numerele');
select is(
  (select count(*)::int from private.audit_log where action = 'retention.purged' and at = now()
     and actor_id is null and target_user_id is null),
  1, 'fără autor și fără cont țintă');

-- A doua rulare nu mai are ce șterge din datele testului; dacă nu șterge nimic, nu scrie în jurnal.
select private.purge_retention();
select is((select count(*)::int from auth.users where id::text like '%-000000000016'), 3, 'a doua rulare nu atinge ce a rămas');

-- Jobul și drepturile -----------------------------------------------------------------------------------------

select is((select count(*)::int from cron.job where jobname = 'forma-retention' and schedule = '47 3 * * *'), 1,
  'jobul rulează zilnic la 03:47 UTC');
select ok(not has_function_privilege('authenticated', 'private.purge_retention()', 'execute')
  and not has_function_privilege('anon', 'private.purge_retention()', 'execute'),
  'aplicația nu poate porni curățarea');

select * from finish();
rollback;
