-- Datele SIRUTA și zonele de grup; doar citire prin API.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

select is((select count(*)::int from public.counties), 42, '41 de județe și Bucureștiul');
select is((select count(*)::int from public.uats), 3181, 'toate UAT-urile');
select is((select count(*)::int from public.localities), 13755, 'toate localitățile');
select is((select count(*)::int from public.localities where group_area_id is null), 0,
  'fiecare localitate are o zonă de grup');
select is((select count(*)::int from public.group_areas), 3181 - 1 + 6,
  'o zonă pe UAT, iar Bucureștiul împărțit în 6 sectoare');

select results_eq(
  $$select a.name from public.localities l join public.group_areas a on a.id = l.group_area_id
    where l.tip = 6 order by l.siruta$$,
  $$values ('București, Sectorul 1'), ('București, Sectorul 2'), ('București, Sectorul 3'),
           ('București, Sectorul 4'), ('București, Sectorul 5'), ('București, Sectorul 6')$$,
  'în București, fiecare sector e o zonă'
);
select is_empty(
  $$select 1 from public.group_areas a join public.uats u on u.siruta = a.source_siruta
    where u.name = 'București'$$,
  'nicio zonă pentru tot Bucureștiul'
);
select is_empty(
  $$select l.uat_siruta from public.localities l where l.tip <> 6
    group by l.uat_siruta having count(distinct l.group_area_id) > 1$$,
  'satele unei comune sunt în zona comunei'
);
select is(
  (select a.name || ' · ' || c.name
   from public.localities l
   join public.group_areas a on a.id = l.group_area_id
   join public.counties c on c.code = a.county_code
   where l.name = 'Florești' and a.name = 'Florești' and c.name = 'Cluj'),
  'Florești · Cluj',
  'o comună are zona ei, în județul ei'
);
select is(
  (select count(distinct l.group_area_id)::int from public.localities l
   join public.uats u on u.siruta = l.uat_siruta where u.name = 'Cluj-Napoca'),
  1,
  'Cluj-Napoca e o singură zonă'
);
select is((select count(*)::int from public.localities where name ~ '[ŞşŢţ]'), 0,
  'numele folosesc ș și ț cu virgulă, nu cu sedilă');
select isnt_empty($$select 1 from public.localities where name = 'Aiudul de Sus'$$,
  'numele sunt scrise normal, nu cu majuscule');

set local role anon;
select isnt_empty($$select 1 from public.localities limit 1$$, 'oricine citește localitățile');
select throws_ok($$insert into public.counties (code, siruta, name) values (99, 999999, 'X')$$,
  '42501', null, 'nimeni nu adaugă date prin API');
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub": "00000000-0000-0000-0000-000000000001", "role": "authenticated"}', true);
select throws_ok($$update public.localities set name = 'X' where siruta = 1026$$,
  '42501', null, 'nici un utilizator autentificat nu modifică localitățile');
select throws_ok($$delete from public.group_areas where id = 1$$,
  '42501', null, 'nici nu șterge zone');
reset role;

select * from finish();
rollback;
