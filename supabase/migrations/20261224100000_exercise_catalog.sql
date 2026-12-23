-- Etapa 5, pasul 14: corecturile catalogului de exerciții, clipurile și linkurile spre magazine.
--
-- Reguli:
-- - aplicația are catalogul în cod (versiunea 0); serverul poate doar corecta exercițiile pe care
--   aplicația le cunoaște: ghidul ro/en, greutatea de start, seriile și repetările (sau secundele),
--   „scos din planurile noi” și clipul, cu datele lui (bucla, repetările, tempo-ul, indicațiile);
-- - numele, mușchii, echipamentul și zonele solicitate rămân în aplicație: de ele depinde logica;
-- - conținutul se schimbă doar prin migrări (se vede în git); nimeni nu scrie din aplicație sau din panou;
-- - catalogul și clipurile se citesc și fără cont: nu conțin date personale;
-- - telefonul validează din nou tot ce primește și, la date nevalide, folosește catalogul din cod.

-- Validări ------------------------------------------------------------------------------------------

-- Ghidul: `{"ro": {"steps": [3 texte], "mistake": "..."}, "en": {...}}`; oricare limbă poate lipsi.
create function private.exercise_guide_valid(guide jsonb)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  lang text;
  item jsonb;
  step jsonb;
begin
  if jsonb_typeof(guide) <> 'object' or guide = '{}'::jsonb then
    return false;
  end if;
  for lang, item in select key, value from jsonb_each(guide) loop
    if lang not in ('ro', 'en') or jsonb_typeof(item) <> 'object'
       or (select count(*) from jsonb_object_keys(item)) <> 2
       or jsonb_typeof(item -> 'steps') <> 'array' or jsonb_array_length(item -> 'steps') <> 3
       or jsonb_typeof(item -> 'mistake') <> 'string'
       or char_length(btrim(item ->> 'mistake')) not between 1 and 300 then
      return false;
    end if;
    for step in select value from jsonb_array_elements(item -> 'steps') loop
      if jsonb_typeof(step) <> 'string' or char_length(btrim(step #>> '{}')) not between 1 and 300 then
        return false;
      end if;
    end loop;
  end loop;
  return true;
end;
$$;

-- Indicațiile clipului: `[{"text": "controlDown", "start_ms": 0, "end_ms": 900}]`, cel mult 8.
-- Textul e cheia din aplicație (ARB); intervalul e în buclă, iar start > end trece peste capătul ei.
-- Intervalele nu se suprapun: toate indicațiile apar în același loc pe ecran.
create function private.exercise_cues_valid(cues jsonb, loop_ms integer)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  cue jsonb;
begin
  if jsonb_typeof(cues) <> 'array' or jsonb_array_length(cues) > 8 then
    return false;
  end if;
  for cue in select value from jsonb_array_elements(cues) loop
    if jsonb_typeof(cue) <> 'object'
       or (select count(*) from jsonb_object_keys(cue)) <> 3
       or jsonb_typeof(cue -> 'text') <> 'string' or (cue ->> 'text') !~ '^[a-z][A-Za-z]{1,40}$'
       or jsonb_typeof(cue -> 'start_ms') <> 'number' or jsonb_typeof(cue -> 'end_ms') <> 'number'
       or (cue ->> 'start_ms') !~ '^[0-9]{1,5}$' or (cue ->> 'end_ms') !~ '^[0-9]{1,5}$'
       or (cue ->> 'start_ms')::integer > loop_ms or (cue ->> 'end_ms')::integer > loop_ms
       or (cue ->> 'start_ms')::integer = (cue ->> 'end_ms')::integer then
      return false;
    end if;
  end loop;
  if exists (
    with c as (
      select t.ord, (t.value ->> 'start_ms')::integer as s, (t.value ->> 'end_ms')::integer as e
      from jsonb_array_elements(cues) with ordinality as t (value, ord)
    ), seg as (
      select ord, s, e from c where s < e
      union all select ord, s, loop_ms from c where s > e
      union all select ord, 0, e from c where s > e
    )
    select 1 from seg a join seg b on a.ord < b.ord and a.s < b.e and b.s < a.e
  ) then
    return false;
  end if;
  return true;
end;
$$;

-- Corecturile -----------------------------------------------------------------------------------------

-- Un rând pe exercițiu corectat. `exercise_id` e id-ul din aplicație scris cu `_`
-- (`dumbbellShoulderPress` → `dumbbell_shoulder_press`); clipul e `exercise-clips/<id>.mp4`.
-- Un câmp null = rămâne valoarea din aplicație.
create table public.exercise_catalog (
  exercise_id text primary key check (exercise_id ~ '^[a-z][a-z0-9_]{1,48}$'),
  guide jsonb check (guide is null or private.exercise_guide_valid(guide)),
  default_load_kg numeric(5, 2) check (default_load_kg between 0 and 200),
  sets smallint check (sets between 1 and 6),
  reps smallint check (reps between 1 and 30),
  hold_seconds smallint check (hold_seconds between 5 and 300),
  retired boolean not null default false,
  -- Revizia clipului: crește la fiecare fișier nou, ca telefoanele să nu păstreze clipul vechi.
  clip_revision integer check (clip_revision >= 1),
  clip_loop_ms integer check (clip_loop_ms between 2000 and 20000),
  clip_reps smallint check (clip_reps between 1 and 10),
  clip_up_ms integer check (clip_up_ms between 200 and 10000),
  clip_down_ms integer check (clip_down_ms between 200 and 10000),
  -- Faza cu care începe fiecare repetare din clip (genuflexiunile încep cu coborârea).
  clip_first_phase text check (clip_first_phase in ('up', 'down')),
  clip_cues jsonb,
  -- De ce s-a schimbat (de exemplu „verificat de antrenor, 24.12.2026”).
  note text check (char_length(note) <= 500),
  updated_at timestamptz not null default now(),
  constraint exercise_catalog_reps_or_hold check (reps is null or hold_seconds is null),
  constraint exercise_catalog_clip_complete check (
    (clip_revision is null and clip_loop_ms is null and clip_reps is null and clip_up_ms is null
      and clip_down_ms is null and clip_first_phase is null and clip_cues is null)
    or (clip_revision is not null and clip_loop_ms is not null and clip_reps is not null
      and clip_up_ms is not null and clip_down_ms is not null and clip_first_phase is not null
      and clip_cues is not null
      and clip_reps * (clip_up_ms + clip_down_ms) <= clip_loop_ms
      and private.exercise_cues_valid(clip_cues, clip_loop_ms))
  )
);

alter table public.exercise_catalog enable row level security;
revoke all on public.exercise_catalog from anon, authenticated;

-- Versiunea catalogului: crește la orice schimbare, ca telefonul să știe când are ceva nou.
create table private.catalog_state (
  id boolean primary key default true check (id),
  version bigint not null default 0,
  updated_at timestamptz not null default now()
);

insert into private.catalog_state (id, version) values (true, 0);

create function private.bump_catalog_version()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update private.catalog_state set version = version + 1, updated_at = now() where id;
  return null;
end;
$$;

create function private.touch_exercise_catalog()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger exercise_catalog_touch
  before update on public.exercise_catalog
  for each row execute function private.touch_exercise_catalog();

create trigger exercise_catalog_version
  after insert or update or delete or truncate on public.exercise_catalog
  for each statement execute function private.bump_catalog_version();

-- Pentru aplicație, și fără cont. Dacă telefonul are deja versiunea, doar `{version, unchanged}`.
create function public.exercise_catalog(known_version bigint default 0)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when s.version = known_version then jsonb_build_object('version', s.version, 'unchanged', true)
    else jsonb_build_object(
      'version', s.version,
      'exercises', coalesce((
        select jsonb_agg(jsonb_build_object(
          'id', c.exercise_id,
          'guide', c.guide,
          'default_load_kg', c.default_load_kg,
          'sets', c.sets,
          'reps', c.reps,
          'hold_seconds', c.hold_seconds,
          'retired', c.retired,
          'clip', case when c.clip_revision is null then null else jsonb_build_object(
            'revision', c.clip_revision,
            'loop_ms', c.clip_loop_ms,
            'reps', c.clip_reps,
            'up_ms', c.clip_up_ms,
            'down_ms', c.clip_down_ms,
            'first_phase', c.clip_first_phase,
            'cues', c.clip_cues
          ) end
        ) order by c.exercise_id)
        from public.exercise_catalog c
      ), '[]'::jsonb)
    )
  end
  from private.catalog_state s
  where s.id
$$;

-- Clipurile -------------------------------------------------------------------------------------------

-- Citire publică (clipurile nu sunt date personale), doar MP4, cel mult 2 MB. Fără reguli de scriere:
-- fișierele se urcă doar din consola Supabase.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('exercise-clips', 'exercise-clips', true, 2097152, array['video/mp4'])
on conflict (id) do nothing;

-- Linkurile spre magazine -----------------------------------------------------------------------------

-- Se completează din consola SQL după publicare; până atunci ecranul „Actualizează aplicația”
-- rămâne fără buton spre magazin.
create table private.store_links (
  platform text primary key check (platform in ('android', 'ios')),
  url text not null,
  updated_at timestamptz not null default now(),
  constraint store_links_url_valid check (
    (platform = 'ios' and url ~ '^https://apps\.apple\.com/[A-Za-z0-9/._%-]+$')
    or (platform = 'android' and url ~ '^https://play\.google\.com/store/apps/details\?id=[A-Za-z0-9._]+$')
  )
);

-- Pentru aplicație, și fără cont: versiunea minimă și linkul spre magazin, pe fiecare platformă.
create or replace function public.app_requirements()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'android', (select c.min_version from private.app_config c where c.platform = 'android'),
    'ios', (select c.min_version from private.app_config c where c.platform = 'ios'),
    'android_store', (select l.url from private.store_links l where l.platform = 'android'),
    'ios_store', (select l.url from private.store_links l where l.platform = 'ios')
  )
$$;

-- Drepturile ------------------------------------------------------------------------------------------

revoke all on function private.exercise_guide_valid(jsonb) from public, anon, authenticated;
revoke all on function private.exercise_cues_valid(jsonb, integer) from public, anon, authenticated;
revoke all on function private.bump_catalog_version() from public, anon, authenticated;
revoke all on function private.touch_exercise_catalog() from public, anon, authenticated;
revoke all on function public.exercise_catalog(bigint) from public;
grant execute on function public.exercise_catalog(bigint) to anon, authenticated;
-- `create or replace` păstrează drepturile de la pasul 13 (anon și authenticated).
