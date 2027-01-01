-- Nutriția în cont: doar cu acordul pentru datele de sănătate, pentru versiunea în vigoare; doar ale
-- tale; în export; șterse la retragere și odată cu contul.
begin;
create extension if not exists pgtap with schema extensions;
select plan(38);

insert into public.legal_documents (kind, version, url, published_at) values
  ('terms', 't1', 'https://forma.invalid/t', now() - interval '1 millisecond'),
  ('privacy', 't1', 'https://forma.invalid/p', now() - interval '1 millisecond'),
  ('health_data', 't1', 'https://forma.invalid/h', now() - interval '1 millisecond');

create function pg_temp.signup(id uuid, health boolean) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', 'Andrei', 'locality_siruta', 54984,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))
                || case when health then jsonb_build_array(jsonb_build_object('kind', 'health_data', 'version', 't1'))
                        else '[]'::jsonb end),
    'authenticated', 'authenticated')
$$;

create function pg_temp.act_as(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', id, 'role', 'authenticated')::text, true)
$$;

create function pg_temp.add_day(id uuid, day date, payload jsonb default '{"entries": []}') returns void
language sql as $$
  insert into public.nutrition_days (user_id, day, schema_version, payload, payload_hash)
  values (id, day, 1, payload, 'h')
$$;

-- A = 7777… (cu acord), B = 8888… (fără), C = 9999… (cu acord)
select pg_temp.signup('77777777-7777-7777-7777-777777777777', true);
select pg_temp.signup('88888888-8888-8888-8888-888888888888', false);
select pg_temp.signup('99999999-9999-9999-9999-999999999999', true);
-- D = aaaa… (cu acord): își șterge datele de nutriție
select pg_temp.signup('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', true);

set local role authenticated;

-- Cu acord --------------------------------------------------------------------------------------
select pg_temp.act_as('77777777-7777-7777-7777-777777777777');
select lives_ok($$select pg_temp.add_day('77777777-7777-7777-7777-777777777777', '2026-12-18', '{"kcal": 612}')$$,
  'cu acord, ziua din jurnal se salvează');
select lives_ok($$select pg_temp.add_day('77777777-7777-7777-7777-777777777777', '2026-12-17', '{"kcal": 500}')$$,
  'și încă o zi');
select lives_ok($$
  insert into public.health_documents (user_id, kind, schema_version, payload)
  values ('77777777-7777-7777-7777-777777777777', 'nutrition', 1, '{"enabled": true}')
$$, 'cu acord, datele și scopul se salvează');
select lives_ok($$update public.nutrition_days set payload_hash = 'h2' where day = '2026-12-18'$$, 'ziua se actualizează');
select is((select payload_hash from public.nutrition_days where day = '2026-12-18'), 'h2', 'cu amprenta nouă');
select throws_ok($$select pg_temp.add_day('77777777-7777-7777-7777-777777777777', '2026-12-18')$$, '23505', null,
  'o zi are un singur rând');
select throws_ok($$select pg_temp.add_day('99999999-9999-9999-9999-999999999999', '2026-12-18')$$, '42501', null,
  'nu se scrie în numele altcuiva');
select throws_ok($$select pg_temp.add_day('77777777-7777-7777-7777-777777777777', '2026-12-16',
    jsonb_build_object('x', (select string_agg(md5(i::text), '') from generate_series(1, 8000) i)))$$,
  '23514', null, 'o zi prea mare e refuzată');
select throws_ok($$select pg_temp.add_day('77777777-7777-7777-7777-777777777777', '2026-12-15', '[]')$$,
  '23514', null, 'conținutul trebuie să fie un obiect');

-- Exportul --------------------------------------------------------------------------------------
select is((select jsonb_path_query_array(public.export_my_data(), '$.nutrition.days[*].day')),
  '["2026-12-17", "2026-12-18"]'::jsonb, 'exportul are jurnalul, în ordinea zilelor');
select is((select public.export_my_data() #>> '{nutrition,days,1,data,kcal}'), '612', 'cu conținutul zilelor');
select is((select public.export_my_data() #>> '{nutrition,settings,data,enabled}'), 'true', 'și datele de nutriție');

select pg_temp.act_as('99999999-9999-9999-9999-999999999999');
select is((select count(*)::int from public.nutrition_days), 0, 'C nu vede zilele lui A');
select is((select public.export_my_data() -> 'nutrition'), '{"settings": null, "days": [], "deleted_at": null}'::jsonb,
  'și nici în exportul lui nu apar');
select lives_ok($$select pg_temp.add_day('99999999-9999-9999-9999-999999999999', '2026-12-18')$$, 'C își scrie ziua lui');

select pg_temp.act_as('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select lives_ok($$select pg_temp.add_day('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '2026-12-18')$$, 'D are o zi în jurnal');
select lives_ok($$
  insert into public.health_documents (user_id, kind, schema_version, payload)
  values ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'nutrition', 1, '{}'), ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'plan', 1, '{}')
$$, 'datele de nutriție și un plan');

-- Fără acord ------------------------------------------------------------------------------------
select pg_temp.act_as('88888888-8888-8888-8888-888888888888');
select throws_ok($$select pg_temp.add_day('88888888-8888-8888-8888-888888888888', '2026-12-18')$$, '42501', null,
  'fără acord, jurnalul rămâne pe telefon');
select throws_ok($$
  insert into public.health_documents (user_id, kind, schema_version, payload)
  values ('88888888-8888-8888-8888-888888888888', 'nutrition', 1, '{}')
$$, '42501', null, 'și datele la fel');

-- Textul acordului se schimbă: „da” vechi nu mai ajunge, copia rămâne --------------------------------
reset role;
insert into public.legal_documents (kind, version, url) values ('health_data', 't2', 'https://forma.invalid/h2');
set local role authenticated;
select pg_temp.act_as('77777777-7777-7777-7777-777777777777');
select is((select count(*)::int from public.nutrition_days), 0, '„da” pentru textul vechi: jurnalul nu se mai citește');
select throws_ok($$select pg_temp.add_day('77777777-7777-7777-7777-777777777777', '2026-12-14')$$, '42501', null,
  'și nici nu se mai scrie');
insert into public.consents (user_id, kind, version, granted)
values ('77777777-7777-7777-7777-777777777777', 'health_data', 't2', true);
select is((select count(*)::int from public.nutrition_days), 2, 'după acordul nou, zilele sunt tot acolo');

-- Retragerea ------------------------------------------------------------------------------------
insert into public.consents (user_id, kind, version, granted)
values ('77777777-7777-7777-7777-777777777777', 'health_data', 't2', false);
reset role;
select is(
  (select count(*)::int from public.nutrition_days where user_id = '77777777-7777-7777-7777-777777777777')
  + (select count(*)::int from public.health_documents where user_id = '77777777-7777-7777-7777-777777777777'),
  0, 'la retragere, jurnalul și datele se șterg din cont');
select is((select count(*)::int from public.nutrition_days where user_id = '99999999-9999-9999-9999-999999999999'), 1,
  'ale altora rămân');

-- „Șterge datele de nutriție” ----------------------------------------------------------------------
set local role authenticated;
select pg_temp.act_as('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
select ok(not public.health_sync_allowed(), 'D a acceptat textul vechi: fără acord în vigoare');
select ok((select public.delete_my_nutrition()) is not null, 'ștergerea merge și așa și spune când a avut loc');
reset role;
select is((select count(*)::int from public.nutrition_days where user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), 0, 'jurnalul a plecat din cont');
select is((select array_agg(kind) from public.health_documents where user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'), array['plan'],
  'datele și ținta la fel; planul rămâne');
select is((select count(*)::int from public.nutrition_days where user_id = '99999999-9999-9999-9999-999999999999'), 1, 'jurnalul altcuiva rămâne');
set local role authenticated;
select is((select (public.export_my_data() #>> '{nutrition,deleted_at}')::timestamptz),
  (select deleted_at from public.nutrition_deletions), 'momentul se citește de telefon și e în export');
select lives_ok($$select public.delete_my_nutrition()$$, 'a doua oară merge la fel');
select is((select count(*)::int from public.nutrition_deletions), 1, 'cu un singur moment ținut minte');
select throws_ok($$insert into public.nutrition_deletions (user_id) values ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa')$$,
  '42501', null, 'momentul nu se scrie direct');
select pg_temp.act_as('99999999-9999-9999-9999-999999999999');
select is((select count(*)::int from public.nutrition_deletions), 0, 'C nu vede ștergerea lui D');
reset role;

-- Fără cont și ștergerea contului ------------------------------------------------------------------
set local role anon;
select set_config('request.jwt.claims', '', true);
select throws_ok($$select count(*) from public.nutrition_days$$, '42501', null, 'fără cont, tabela nu se citește');
select throws_ok($$select public.delete_my_nutrition()$$, '42501', null, 'și nici ștergerea nu se poate cere');
set local role authenticated;
select pg_temp.act_as('99999999-9999-9999-9999-999999999999');
select lives_ok($$select public.delete_my_account()$$, 'C își șterge contul');
reset role;
select is((select count(*)::int from public.nutrition_days where user_id = '99999999-9999-9999-9999-999999999999'), 0,
  'jurnalul lui C a plecat odată cu contul');

select * from finish();
rollback;
