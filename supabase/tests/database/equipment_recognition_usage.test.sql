-- Recunoașterea aparatelor (Etapa 7, 7E): acordul și limita zilnică, verificate de
-- `begin_equipment_recognition()` înainte de apelul spre model.
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

insert into public.legal_documents (kind, version, url) values
  ('terms', 'eu1', 'https://forma.invalid/t'),
  ('privacy', 'eu1', 'https://forma.invalid/p'),
  ('equipment_recognition', 'eu1', 'https://forma.invalid/r');

insert into auth.users (id, email, raw_user_meta_data, aud, role)
select id, email,
  jsonb_build_object('first_name', name, 'locality_siruta', 1026,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 'eu1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 'eu1'))),
  'authenticated', 'authenticated'
from (values
  ('41111111-1111-1111-1111-111111111111'::uuid, 'ana-eu@test.ro', 'Ana'),
  ('42222222-2222-2222-2222-222222222222'::uuid, 'dan-eu@test.ro', 'Dan')
) as t(id, email, name);

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', jsonb_build_object('sub', id, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.today() returns date language sql as $$
  select (now() at time zone 'Europe/Bucharest')::date;
$$;

-- Accesul -----------------------------------------------------------------------------------------

select ok(not has_function_privilege('anon', 'public.begin_equipment_recognition()', 'execute'),
  'fără cont nu se poate chema');
select ok(not has_function_privilege('authenticated', 'private.purge_recognition_usage()', 'execute'),
  'curățarea e doar a jobului');

set local role authenticated;
select set_config('request.jwt.claims', '{"role": "authenticated"}', true);
select throws_ok($$select public.begin_equipment_recognition()$$, '42501', 'not_authenticated',
  'fără sesiune: refuzat');

-- Acordul -----------------------------------------------------------------------------------------

select pg_temp.as_user('41111111-1111-1111-1111-111111111111');
select throws_ok($$select public.begin_equipment_recognition()$$, 'P0001', 'recognition_consent_required',
  'fără răspuns la acord: refuzat');

insert into public.consents (user_id, kind, version, granted)
values ('41111111-1111-1111-1111-111111111111', 'equipment_recognition', 'eu1', true);
select is(public.begin_equipment_recognition(), 29, 'cu acord: prima scanare, mai rămân 29');
select is(public.begin_equipment_recognition(), 28, 'a doua: mai rămân 28');

insert into public.consents (user_id, kind, version, granted)
values ('41111111-1111-1111-1111-111111111111', 'equipment_recognition', 'eu1', false);
select throws_ok($$select public.begin_equipment_recognition()$$, 'P0001', 'recognition_consent_required',
  'după retragere: refuzat imediat');

insert into public.consents (user_id, kind, version, granted)
values ('41111111-1111-1111-1111-111111111111', 'equipment_recognition', 'eu1', true);
select is(public.begin_equipment_recognition(), 27, 'acordul dat din nou: numărătoarea zilei continuă');

select throws_ok($$select * from private.equipment_recognition_usage$$, '42501', null,
  'contorul nu se citește direct');

-- Limita ------------------------------------------------------------------------------------------

reset role;
update private.equipment_recognition_usage set scans = 29
where user_id = '41111111-1111-1111-1111-111111111111';
insert into private.equipment_recognition_usage (user_id, day, scans) values
  ('41111111-1111-1111-1111-111111111111', pg_temp.today() - 1, 30),
  ('41111111-1111-1111-1111-111111111111', pg_temp.today() - 5, 30),
  ('42222222-2222-2222-2222-222222222222', pg_temp.today() - 3, 4);

set local role authenticated;
select pg_temp.as_user('41111111-1111-1111-1111-111111111111');
select is(public.begin_equipment_recognition(), 0, 'a 30-a scanare trece, nu mai rămâne niciuna');
select throws_ok($$select public.begin_equipment_recognition()$$, 'P0001', 'recognition_daily_limit',
  'a 31-a: limita zilnică');
select is(
  (select jsonb_agg(x -> 'scans' order by x ->> 'day') from jsonb_array_elements(public.export_my_data() -> 'equipment_recognition') x),
  '[30, 30]'::jsonb,
  'în export: doar azi și ieri (rândul de acum 5 zile s-a șters la scanare), refuzul nu e numărat'
);

select pg_temp.as_user('42222222-2222-2222-2222-222222222222');
insert into public.consents (user_id, kind, version, granted)
values ('42222222-2222-2222-2222-222222222222', 'equipment_recognition', 'eu1', true);
select is(public.begin_equipment_recognition(), 29, 'limita e pe cont: celălalt cont începe de la 30');
select is(jsonb_array_length(public.export_my_data() -> 'equipment_recognition'), 1,
  'exportul arată doar contul propriu (rândul vechi se șterge la scanare)');

-- Curățarea și ștergerea contului -----------------------------------------------------------------

reset role;
insert into private.equipment_recognition_usage (user_id, day, scans) values
  ('42222222-2222-2222-2222-222222222222', pg_temp.today() - 2, 3);
select is(private.purge_recognition_usage(), 1, 'jobul zilnic șterge ce e mai vechi de ieri, la toate conturile');
select is(
  (select count(*)::int from private.equipment_recognition_usage where day < pg_temp.today() - 1),
  0,
  'nu rămâne nimic mai vechi de ieri'
);
select ok(exists(select 1 from cron.job where jobname = 'forma-recognition-usage'), 'jobul zilnic e programat');

delete from auth.users where id = '41111111-1111-1111-1111-111111111111';
select is(
  (select count(*)::int from private.equipment_recognition_usage
   where user_id = '41111111-1111-1111-1111-111111111111'),
  0,
  'contorul pleacă odată cu contul'
);

select * from finish();
rollback;
