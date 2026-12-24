-- Forma, Etapa 7, pasul 7E: limita zilnică a recunoașterii aparatelor în cloud.
--
-- Doar pe serverul local până la aprobare (nu pe forma-dev, nu în producție).
--
-- Funcția `recognize-equipment` cheamă `begin_equipment_recognition()` cu tokenul utilizatorului
-- (fără cheia service_role), înainte de apelul spre model. RPC-ul, atomic:
-- - cere o sesiune;
-- - cere ultimul răspuns la acordul `equipment_recognition` să fie „da” (o retragere are efect la
--   scanarea următoare, fără cache);
-- - numără scanarea: cel mult 30 pe zi și pe cont, ziua după ora României. Scanarea se numără la
--   începerea apelului; o eroare a modelului nu o dă înapoi, ca limita să nu poată fi ocolită;
-- - întoarce câte scanări mai rămân azi.
--
-- Tabelul ține doar un număr pe zi (fără poze, fără rezultate) și doar pentru azi și ieri: rândurile
-- mai vechi se șterg la scanarea următoare a contului și, pentru toate conturile, de jobul zilnic
-- `forma-recognition-usage`. Pleacă odată cu contul (`on delete cascade`) și apare în export.

create table private.equipment_recognition_usage (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  scans integer not null check (scans between 1 and 30),
  primary key (user_id, day)
);

create function public.begin_equipment_recognition()
returns integer
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  daily_limit constant integer := 30;
  me uuid := (select auth.uid());
  today date := (now() at time zone 'Europe/Bucharest')::date;
  consented boolean;
  used integer;
begin
  if me is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;

  select c.granted into consented
  from public.consents c
  where c.user_id = me and c.kind = 'equipment_recognition'
  order by c.created_at desc, c.id desc
  limit 1;
  if consented is not true then
    raise exception 'recognition_consent_required' using errcode = 'P0001';
  end if;

  insert into private.equipment_recognition_usage as u (user_id, day, scans)
  values (me, today, 1)
  on conflict (user_id, day) do update set scans = u.scans + 1
    where u.scans < daily_limit
  returning u.scans into used;
  if used is null then
    raise exception 'recognition_daily_limit' using errcode = 'P0001';
  end if;

  delete from private.equipment_recognition_usage u where u.user_id = me and u.day < today - 1;
  return daily_limit - used;
end;
$$;

comment on function public.begin_equipment_recognition() is
  'Chemată de funcția recognize-equipment înainte de model: sesiune, acord, cel mult 30 de scanări pe zi. Întoarce câte rămân.';

create function private.purge_recognition_usage()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  removed integer;
begin
  delete from private.equipment_recognition_usage u
  where u.day < (now() at time zone 'Europe/Bucharest')::date - 1;
  get diagnostics removed = row_count;
  return removed;
end;
$$;

-- Exportul datelor: și contorul scanărilor ------------------------------------------------------------------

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
        'locality_changed_at', p.locality_changed_at,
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
    -- Etapa 7: câte scanări a trimis spre recunoașterea în cloud (azi și ieri; pozele nu se păstrează).
    'equipment_recognition', coalesce((
      select jsonb_agg(jsonb_build_object('day', r.day, 'scans', r.scans) order by r.day)
      from private.equipment_recognition_usage r
      where r.user_id = me
    ), '[]'::jsonb),
    -- Comunitatea: doar ce a scris, a dat sau a făcut utilizatorul. Fără textul mesajelor altora și
    -- fără id-uri interne; la blocări, numele afișat („Andrei P.”), ca în aplicație.
    'community', jsonb_build_object(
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

-- Accesul ----------------------------------------------------------------------------------------------------

revoke all on private.equipment_recognition_usage from public, anon, authenticated;
revoke all on function public.begin_equipment_recognition() from public, anon;
revoke all on function private.purge_recognition_usage() from public, anon, authenticated;
grant execute on function public.begin_equipment_recognition() to authenticated;

-- În fiecare noapte la 04:07 (UTC), după `forma-retention` (03:47).
select cron.schedule('forma-recognition-usage', '7 4 * * *', 'select private.purge_recognition_usage()');
