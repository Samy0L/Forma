-- Forma: nutriția, faza 1 (design/DESIGN-nutritie.md).
--
-- Înălțimea, greutatea, vârsta, scopul și jurnalul alimentar sunt date de sănătate. Merg sub aceeași
-- regulă ca planul și antrenamentele: pe telefon mereu, în cont doar cu „da” la `health_data` pentru
-- versiunea în vigoare a textului (`health_sync_allowed`).
-- - datele, scopul și comutatorul din Profil: documentul `nutrition` din `health_documents`;
-- - jurnalul: câte un rând pe zi în `nutrition_days`, ca să se trimită doar zilele schimbate;
-- - un „nu” la acord șterge copia din cont, la fel ștergerea contului; totul intră în export;
-- - „Șterge datele de nutriție” din Profil le șterge doar pe acestea (`delete_my_nutrition`).

-- Datele și scopul --------------------------------------------------------------------------------------------

alter table public.health_documents drop constraint health_documents_kind_check;
alter table public.health_documents
  add constraint health_documents_kind_check check (kind in ('plan', 'schedule', 'nutrition'));

-- Jurnalul ----------------------------------------------------------------------------------------------------

create table public.nutrition_days (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  -- Versiunea formatului din aplicație (ca în fișierul de pe telefon).
  schema_version integer not null check (schema_version between 1 and 1000),
  payload jsonb not null check (jsonb_typeof(payload) = 'object' and pg_column_size(payload) <= 131072),
  -- Amprenta conținutului, calculată de aplicație: arată ce s-a schimbat fără să citească tot.
  payload_hash text not null check (char_length(payload_hash) between 1 and 64),
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

comment on table public.nutrition_days is
  'Jurnalul alimentar, pe zile: copia din cont, doar cu acordul pentru datele de sănătate în vigoare.';

create trigger nutrition_days_touch
before update on public.nutrition_days
for each row execute function private.touch_updated_at();

-- Acces: doar proprietarul și doar cu acordul în vigoare. Ștergerea propriilor date e mereu permisă.
alter table public.nutrition_days enable row level security;

revoke all on public.nutrition_days from anon, authenticated;
grant select, insert, update, delete on public.nutrition_days to authenticated;

create policy "owner reads with consent" on public.nutrition_days for select to authenticated
  using ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner writes with consent" on public.nutrition_days for insert to authenticated
  with check ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner updates with consent" on public.nutrition_days for update to authenticated
  using ((select auth.uid()) = user_id and (select public.health_sync_allowed()))
  with check ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner deletes" on public.nutrition_days for delete to authenticated
  using ((select auth.uid()) = user_id);

-- „Șterge datele de nutriție” ------------------------------------------------------------------------------------
--
-- Rămâne doar momentul ștergerii, fără date de sănătate: altfel, un alt telefon al aceluiași cont și-ar
-- trimite copia înapoi la următoarea sincronizare.

create table public.nutrition_deletions (
  user_id uuid primary key references auth.users (id) on delete cascade,
  deleted_at timestamptz not null default now()
);

comment on table public.nutrition_deletions is
  'Când și-a șters ultima oară utilizatorul datele de nutriție. Telefoanele lui șterg ce aveau dinainte.';

alter table public.nutrition_deletions enable row level security;
revoke all on public.nutrition_deletions from anon, authenticated;
grant select on public.nutrition_deletions to authenticated;
create policy "owner reads" on public.nutrition_deletions for select to authenticated
  using ((select auth.uid()) = user_id);

-- Merge și fără acordul în vigoare (text schimbat): a șterge nu cere acord. Cu drepturile funcției, pentru
-- că fără acord rândurile nu se văd, deci un DELETE obișnuit n-ar șterge nimic și n-ar da nicio eroare.
create function public.delete_my_nutrition()
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
  result timestamptz;
begin
  if me is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;
  delete from public.nutrition_days where user_id = me;
  delete from public.health_documents where user_id = me and kind = 'nutrition';
  insert into public.nutrition_deletions (user_id, deleted_at)
  values (me, clock_timestamp())
  on conflict (user_id) do update set deleted_at = excluded.deleted_at
  returning deleted_at into result;
  return result;
end;
$$;

revoke all on function public.delete_my_nutrition() from public, anon;
grant execute on function public.delete_my_nutrition() to authenticated;

-- Retragerea acordului șterge și jurnalul ---------------------------------------------------------------------

create or replace function private.purge_health_data()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.kind = 'health_data' and not new.granted then
    delete from public.health_documents where user_id = new.user_id;
    delete from public.workouts where user_id = new.user_id;
    delete from public.nutrition_days where user_id = new.user_id;
  end if;
  return new;
end;
$$;

-- Exportul datelor: și nutriția -------------------------------------------------------------------------------

create or replace function public.export_my_data()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
  result jsonb;
begin
  if me is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;

  select jsonb_build_object(
    'profile', (
      select jsonb_build_object(
        'first_name', p.first_name,
        'last_name', p.last_name,
        'email', u.email,
        'phone', p.phone,
        'locality', jsonb_build_object(
          'siruta', l.siruta,
          'name', l.name,
          'uat', ua.name,
          'county', c.name
        ),
        -- Etapa 14: prima intrare în Comunitate și ultima schimbare (regula de 30 de zile).
        'community_started_at', p.community_started_at,
        'community_changed_at', p.community_changed_at,
        'avatar', p.avatar,
        'age_group', public.current_age_group(p.age_group, p.age_group_set_at),
        'member_since', p.created_at
      )
      from public.profiles p
      join auth.users u on u.id = p.id
      join public.localities l on l.siruta = p.locality_siruta
      join public.uats ua on ua.siruta = l.uat_siruta
      join public.counties c on c.code = ua.county_code
      where p.id = me
    ),
    'consents', coalesce((
      select jsonb_agg(
        jsonb_build_object('kind', k.kind, 'version', k.version, 'granted', k.granted, 'at', k.created_at)
        order by k.created_at, k.id
      )
      from public.consents k
      where k.user_id = me
    ), '[]'::jsonb),
    'plan', (
      select jsonb_build_object('schema_version', d.schema_version, 'updated_at', d.updated_at, 'data', d.payload)
      from public.health_documents d
      where d.user_id = me and d.kind = 'plan'
    ),
    'schedule', (
      select jsonb_build_object('schema_version', d.schema_version, 'updated_at', d.updated_at, 'data', d.payload)
      from public.health_documents d
      where d.user_id = me and d.kind = 'schedule'
    ),
    'workouts', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'id', w.id,
          'schema_version', w.schema_version,
          'started_at', w.started_at,
          'updated_at', w.updated_at,
          'data', w.payload
        )
        order by w.started_at, w.id
      )
      from public.workouts w
      where w.user_id = me
    ), '[]'::jsonb),
    -- Nutriția: datele, scopul și comutatorul, apoi jurnalul pe zile.
    'nutrition', jsonb_build_object(
      'settings', (
        select jsonb_build_object('schema_version', d.schema_version, 'updated_at', d.updated_at, 'data', d.payload)
        from public.health_documents d
        where d.user_id = me and d.kind = 'nutrition'
      ),
      'days', coalesce((
        select jsonb_agg(
          jsonb_build_object('day', n.day, 'schema_version', n.schema_version, 'updated_at', n.updated_at,
            'data', n.payload)
          order by n.day
        )
        from public.nutrition_days n
        where n.user_id = me
      ), '[]'::jsonb),
      'deleted_at', (select x.deleted_at from public.nutrition_deletions x where x.user_id = me)
    ),
    -- Etapa 7: câte scanări a trimis spre recunoașterea în cloud (azi și ieri; pozele nu se păstrează).
    'equipment_recognition', coalesce((
      select jsonb_agg(jsonb_build_object('day', r.day, 'scans', r.scans) order by r.day)
      from private.equipment_recognition_usage r
      where r.user_id = me
    ), '[]'::jsonb),
    -- Comunitatea: doar ce a scris, a dat sau a făcut utilizatorul. Fără textul mesajelor altora și
    -- fără id-uri interne; la blocări, numele afișat („Andrei P.”), ca în aplicație.
    'community', jsonb_build_object(
      -- Etapa 14: comunitățile contului (cel mult două), fără ceilalți membri.
      'communities', coalesce((
        select jsonb_agg(
          jsonb_build_object('area', a.name, 'county', c.name, 'home', m.area_id = private.user_area(me),
            'joined_at', m.joined_at)
          order by m.joined_at, m.area_id
        )
        from public.community_memberships m
        join public.group_areas a on a.id = m.area_id
        join public.counties c on c.code = a.county_code
        where m.user_id = me
      ), '[]'::jsonb),
      'messages', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'group', jsonb_build_object('area', a.name, 'kind', g.kind),
            'sent_at', m.created_at,
            'kind', m.kind,
            'text', m.body,
            'workout', case when m.kind = 'workout' then jsonb_build_object(
              'title', m.workout_title, 'exercises', m.exercise_count, 'new_records', m.new_records) end,
            'hidden', m.hidden_at is not null
          )
          order by m.created_at, m.id
        )
        from public.messages m
        join public.groups g on g.id = m.group_id
        join public.group_areas a on a.id = g.area_id
        where m.author_id = me
      ), '[]'::jsonb),
      'bravo_given', coalesce((
        select jsonb_agg(jsonb_build_object('at', x.created_at) order by x.created_at)
        from public.message_reactions x
        where x.user_id = me
      ), '[]'::jsonb),
      'reports', coalesce((
        select jsonb_agg(jsonb_build_object('reason', r.reason, 'at', r.created_at, 'status', r.status)
          order by r.created_at, r.id)
        from public.message_reports r
        where r.reporter_id = me
      ), '[]'::jsonb),
      'blocked', coalesce((
        select jsonb_agg(
          jsonb_build_object('name', p.first_name || coalesce(' ' || p.last_initial || '.', ''), 'since', b.created_at)
          order by b.created_at
        )
        from public.blocks b
        join public.profiles p on p.id = b.blocked_id
        where b.blocker_id = me
      ), '[]'::jsonb),
      -- Pasul 13: cererile de grup, moderarea locală și suspendările.
      'group_requests', coalesce((
        select jsonb_agg(
          jsonb_build_object('area', a.name, 'status', r.status, 'wants_moderator', r.wants_moderator,
            'created_at', r.created_at, 'decided_at', r.decided_at, 'reason', r.reason)
          order by r.created_at, r.id
        )
        from public.group_requests r
        join public.group_areas a on a.id = r.area_id
        where r.requester_id = me
      ), '[]'::jsonb),
      'moderated_areas', coalesce((
        select jsonb_agg(jsonb_build_object('area', a.name, 'since', m.granted_at) order by m.granted_at)
        from private.local_moderators m
        join public.group_areas a on a.id = m.area_id
        where m.user_id = me
      ), '[]'::jsonb),
      'moderation_actions', coalesce((
        select jsonb_agg(jsonb_build_object('action', l.action, 'at', l.at) order by l.at, l.id)
        from private.audit_log l
        where l.actor_id = me and l.action like 'moderation.%'
      ), '[]'::jsonb),
      'suspensions', coalesce((
        select jsonb_agg(
          jsonb_build_object('reason', s.reason, 'starts_at', s.starts_at, 'ends_at', s.ends_at,
            'lifted_at', s.lifted_at)
          order by s.starts_at, s.id
        )
        from private.suspensions s
        where s.user_id = me
      ), '[]'::jsonb)
    )
  )
  into result;
  return result;
end;
$$;
