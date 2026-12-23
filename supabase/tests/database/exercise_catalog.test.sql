-- Pasul 14: corecturile catalogului, versiunea lui, clipurile (bucket-ul) și linkurile spre magazine.
begin;
create extension if not exists pgtap with schema extensions;
select plan(48);

create function pg_temp.as_anon() returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true)
$$;

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', id, 'role', 'authenticated', 'aal', 'aal1')::text, true)
$$;

-- Testul numără doar rândurile lui: baza locală poate avea corecturi din verificările cap-coadă.
delete from public.exercise_catalog;

create temp table seen (label text primary key, version bigint);
grant all on seen to anon, authenticated;

-- Drepturile --------------------------------------------------------------------------------------------

select is((select relrowsecurity from pg_class where oid = 'public.exercise_catalog'::regclass), true,
  'RLS pornit pe exercise_catalog');
select is((select count(*)::integer from pg_policies where schemaname = 'public' and tablename = 'exercise_catalog'), 0,
  'fără politici: tabelul se citește doar prin funcție');
select is(has_table_privilege('anon', 'public.exercise_catalog', 'select'), false, 'anon nu citește tabelul');
select is(has_table_privilege('authenticated', 'public.exercise_catalog', 'insert'), false, 'un cont nu scrie în tabel');
select is(has_table_privilege('authenticated', 'public.exercise_catalog', 'update'), false, 'un cont nu modifică tabelul');
select is(has_function_privilege('anon', 'public.exercise_catalog(bigint)', 'execute'), true, 'catalogul se citește fără cont');
select is(has_function_privilege('authenticated', 'public.exercise_catalog(bigint)', 'execute'), true, 'și cu cont');
select is((select prosecdef from pg_proc where oid = 'public.exercise_catalog(bigint)'::regprocedure), true,
  'funcția catalogului e security definer');
select is(has_function_privilege('anon', 'private.exercise_guide_valid(jsonb)', 'execute'), false,
  'validările rămân private');
select is(has_schema_privilege('anon', 'private', 'usage'), false, 'anon nu vede schema private');

-- Versiunea ---------------------------------------------------------------------------------------------

insert into seen values ('start', (public.exercise_catalog() ->> 'version')::bigint);

insert into public.exercise_catalog (exercise_id, guide, default_load_kg, sets, reps, note,
  clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
values ('dumbbell_shoulder_press',
  '{"ro": {"steps": ["Unu", "Doi", "Trei"], "mistake": "Greșeala"}, "en": {"steps": ["One", "Two", "Three"], "mistake": "Mistake"}}',
  4, 3, 12, 'test',
  1, 8000, 2, 1000, 2000, 'up',
  '[{"text": "exhaleOnPush", "start_ms": 500, "end_ms": 1000}, {"text": "controlDown", "start_ms": 7500, "end_ms": 500}]');

select is((public.exercise_catalog() ->> 'version')::bigint, (select version + 1 from seen where label = 'start'),
  'o corectură nouă crește versiunea');

select pg_temp.as_anon();
set local role anon;
select is(public.exercise_catalog((select version + 1 from seen where label = 'start')) ->> 'unchanged', 'true',
  'fără cont: cu versiunea la zi, nimic de descărcat');
select is(public.exercise_catalog((select version + 1 from seen where label = 'start')) -> 'exercises', null,
  'cu versiunea la zi nu vin rândurile');
select is(jsonb_array_length(public.exercise_catalog(0) -> 'exercises'), 1, 'cu versiunea veche vin rândurile');
select is(public.exercise_catalog(0) #> '{exercises,0,id}', '"dumbbell_shoulder_press"'::jsonb, 'id-ul exercițiului');
select is(public.exercise_catalog(0) #> '{exercises,0,guide,ro,steps,1}', '"Doi"'::jsonb, 'ghidul în română');
select is(public.exercise_catalog(0) #> '{exercises,0,default_load_kg}', '4.00'::jsonb, 'greutatea de start');
select is(public.exercise_catalog(0) #> '{exercises,0,hold_seconds}', 'null'::jsonb, 'câmpurile fără corectură sunt null');
select is(public.exercise_catalog(0) #> '{exercises,0,clip}',
  '{"revision": 1, "loop_ms": 8000, "reps": 2, "up_ms": 1000, "down_ms": 2000, "first_phase": "up",
    "cues": [{"text": "exhaleOnPush", "start_ms": 500, "end_ms": 1000}, {"text": "controlDown", "start_ms": 7500, "end_ms": 500}]}'::jsonb,
  'datele clipului');
select throws_ok($$insert into public.exercise_catalog (exercise_id, sets) values ('plank', 2)$$, '42501', null,
  'fără cont nu se scrie în catalog');
reset role;

select pg_temp.as_user('10000000-0000-0000-0000-0000000000aa');
set local role authenticated;
select throws_ok($$update public.exercise_catalog set retired = true$$, '42501', null, 'cu cont nu se modifică catalogul');
reset role;

update public.exercise_catalog set retired = true where exercise_id = 'dumbbell_shoulder_press';
select is((public.exercise_catalog() ->> 'version')::bigint, (select version + 2 from seen where label = 'start'),
  'o modificare crește versiunea');
select is(public.exercise_catalog(0) #> '{exercises,0,retired}', 'true'::jsonb, 'scos din planurile noi');
update public.exercise_catalog set clip_revision = null, clip_loop_ms = null, clip_reps = null, clip_up_ms = null,
  clip_down_ms = null, clip_first_phase = null, clip_cues = null;
select is(public.exercise_catalog(0) #> '{exercises,0,clip}', 'null'::jsonb, 'fără clip: null');
delete from public.exercise_catalog;
select is((public.exercise_catalog() ->> 'version')::bigint, (select version + 4 from seen where label = 'start'),
  'și o ștergere crește versiunea');
select is(public.exercise_catalog(0) -> 'exercises', '[]'::jsonb, 'catalog fără corecturi: listă goală');

-- Limitele ----------------------------------------------------------------------------------------------

select throws_ok($$insert into public.exercise_catalog (exercise_id) values ('DumbbellPress')$$, '23514', null,
  'id-ul e scris cu litere mici și _');
select throws_ok($$insert into public.exercise_catalog (exercise_id, guide) values ('plank', '{"ro": {"steps": ["a", "b"], "mistake": "c"}}')$$,
  '23514', null, 'ghidul are exact 3 pași');
select throws_ok($$insert into public.exercise_catalog (exercise_id, guide) values ('plank', '{"fr": {"steps": ["a", "b", "c"], "mistake": "d"}}')$$,
  '23514', null, 'doar română și engleză');
select throws_ok($$insert into public.exercise_catalog (exercise_id, guide) values ('plank', '{"ro": {"steps": ["a", "b", "c"], "mistake": " "}}')$$,
  '23514', null, 'greșeala nu e goală');
select throws_ok($$insert into public.exercise_catalog (exercise_id, guide) values ('plank', '{"ro": {"steps": ["a", "b", "c"], "mistake": "d", "x": 1}}')$$,
  '23514', null, 'fără câmpuri în plus în ghid');
select throws_ok($$insert into public.exercise_catalog (exercise_id, default_load_kg) values ('leg_press', 250)$$, '23514', null,
  'greutatea de start cel mult 200 kg');
select throws_ok($$insert into public.exercise_catalog (exercise_id, default_load_kg) values ('leg_press', -1)$$, '23514', null,
  'greutatea de start nu e negativă');
select throws_ok($$insert into public.exercise_catalog (exercise_id, sets) values ('leg_press', 0)$$, '23514', null,
  'cel puțin o serie');
select throws_ok($$insert into public.exercise_catalog (exercise_id, reps, hold_seconds) values ('plank', 10, 30)$$, '23514', null,
  'repetări sau secunde, nu amândouă');
select throws_ok($$insert into public.exercise_catalog (exercise_id, clip_revision) values ('plank', 1)$$, '23514', null,
  'clipul are toate datele sau niciuna');
select throws_ok($$insert into public.exercise_catalog (exercise_id, clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
  values ('plank', 1, 8000, 3, 1000, 2000, 'up', '[]')$$, '23514', null, 'repetările clipului încap în buclă');
select throws_ok($$insert into public.exercise_catalog (exercise_id, clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
  values ('plank', 1, 8000, 2, 1000, 2000, 'up', '[{"text": "coreTight", "start_ms": 0, "end_ms": 9000}]')$$, '23514', null,
  'indicația rămâne în buclă');
select throws_ok($$insert into public.exercise_catalog (exercise_id, clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
  values ('plank', 1, 8000, 2, 1000, 2000, 'up', '[{"text": "core tight!", "start_ms": 0, "end_ms": 900}]')$$, '23514', null,
  'cheia indicației e un nume, nu un text');
select throws_ok($$insert into public.exercise_catalog (exercise_id, clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
  values ('plank', 1, 8000, 2, 1000, 2000, 'up', '[{"text": "coreTight", "start_ms": 500, "end_ms": 500}]')$$, '23514', null,
  'intervalul indicației nu e gol');
select throws_ok($$insert into public.exercise_catalog (exercise_id, clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
  values ('plank', 1, 8000, 2, 1000, 2000, 'sideways', '[]')$$, '23514', null, 'faza de început: sus sau jos');
select throws_ok($$insert into public.exercise_catalog (exercise_id, clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
  values ('plank', 1, 8000, 2, 1000, 2000, 'up', '[{"text": "coreTight", "start_ms": 7000, "end_ms": 500}, {"text": "chestUp", "start_ms": 200, "end_ms": 900}]')$$,
  '23514', null, 'două indicații nu se suprapun (nici peste capătul buclei)');
select lives_ok($$insert into public.exercise_catalog (exercise_id, clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
  values ('plank', 1, 8000, 2, 1000, 2000, 'up', '[{"text": "coreTight", "start_ms": 7000, "end_ms": 500}, {"text": "chestUp", "start_ms": 500, "end_ms": 900}]')$$,
  'una după alta, fără suprapunere');

-- Clipurile ---------------------------------------------------------------------------------------------

select results_eq($$select public, file_size_limit, allowed_mime_types from storage.buckets where id = 'exercise-clips'$$,
  $$values (true, 2097152::bigint, array['video/mp4'])$$, 'bucket public, cel mult 2 MB, doar MP4');
select is((select count(*)::integer from pg_policies where schemaname = 'storage'
  and (coalesce(qual, '') like '%exercise-clips%' or coalesce(with_check, '') like '%exercise-clips%')), 0,
  'nicio regulă de scriere pentru clipuri: urcă doar consola');

-- Linkurile spre magazine -------------------------------------------------------------------------------

select throws_ok($$insert into private.store_links (platform, url) values ('ios', 'http://apps.apple.com/app/id1')$$, '23514', null,
  'doar https');
select throws_ok($$insert into private.store_links (platform, url) values ('android', 'https://example.com/forma')$$, '23514', null,
  'doar magazinul platformei');
insert into private.store_links (platform, url) values ('android', 'https://play.google.com/store/apps/details?id=ro.forma.app');
select is(public.app_requirements() ->> 'android_store', 'https://play.google.com/store/apps/details?id=ro.forma.app',
  'aplicația primește linkul spre Google Play');

select * from finish();
rollback;
