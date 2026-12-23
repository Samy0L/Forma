-- Etapa 5, pasul 13: funcțiile panoului de administrare.
--
-- Toate funcțiile `admin_*` cer rolul `admin` din tabel și sesiunea în doi pași (`aal2`), prin
-- `private.assert_admin()`, și scriu în jurnal fiecare acțiune. Panoul nu are cheia `service_role`.
--
-- - suspendările (temporare sau definitive, cu motiv): un cont suspendat pierde accesul la
--   Comunitate (`community_area()` întoarce null); restul aplicației merge;
-- - căutarea utilizatorilor: fără emailuri și fără telefoane în rezultate (emailul se poate căuta
--   doar scris exact);
-- - anunțurile pe zone, citite de aplicație;
-- - versiunea minimă a aplicației, citită de aplicație și fără cont;
-- - jurnalul, doar de citit;
-- - exportul datelor primește cererile de grup, moderarea și suspendările.

-- Suspendările -------------------------------------------------------------------------------------------

create table private.suspensions (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  reason text not null check (char_length(reason) <= 300 and btrim(reason) <> ''),
  starts_at timestamptz not null default now(),
  -- `null` = definitivă.
  ends_at timestamptz,
  created_by uuid references auth.users (id) on delete set null,
  lifted_at timestamptz,
  lifted_by uuid references auth.users (id) on delete set null,
  lift_reason text check (lift_reason is null or (char_length(lift_reason) <= 300 and btrim(lift_reason) <> '')),
  check (ends_at is null or ends_at > starts_at),
  check ((lifted_at is null) = (lift_reason is null))
);
create index suspensions_user_idx on private.suspensions (user_id, starts_at desc);

-- Suspendarea activă a unui cont (cea mai nouă), dacă există.
create function private.active_suspension(account uuid)
returns private.suspensions
language sql
stable
security definer
set search_path = ''
as $$
  select s.*
  from private.suspensions s
  where s.user_id = account and s.lifted_at is null and s.starts_at <= now()
    and (s.ends_at is null or s.ends_at > now())
  order by s.starts_at desc, s.id desc
  limit 1
$$;

create function private.is_suspended(account uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select (private.active_suspension(account)).id is not null
$$;

-- Zona Comunității: ca la pasul 10, dar `null` și pentru un cont suspendat.
create or replace function public.community_area()
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select l.group_area_id
  from public.profiles p
  join public.localities l on l.siruta = p.locality_siruta
  where p.id = (select auth.uid())
    and public.current_age_group(p.age_group, p.age_group_set_at) in ('16_17', '18_plus')
    and not private.is_suspended(p.id)
$$;

-- Pentru aplicație: `{reason, starts_at, ends_at}` (ends_at null = definitivă) sau null.
create function public.my_suspension()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case when s.id is null then null
    else jsonb_build_object('reason', s.reason, 'starts_at', s.starts_at, 'ends_at', s.ends_at) end
  from private.active_suspension((select auth.uid())) s
$$;

create function private.check_reason(reason text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
begin
  if reason is null or btrim(reason) = '' then
    raise exception 'reason_required' using errcode = 'check_violation';
  end if;
  if char_length(btrim(reason)) > 300 then
    raise exception 'reason_too_long' using errcode = 'check_violation';
  end if;
  return btrim(reason);
end;
$$;

-- Suspendă un cont (`until` null = definitiv). Nu se poate suspenda pe sine și nici alt admin.
create function public.admin_suspend_user(target_user uuid, reason text, until timestamptz default null)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
  clean text := private.check_reason(reason);
  created bigint;
begin
  if not exists (select 1 from public.profiles p where p.id = target_user) then
    raise exception 'user_not_found' using errcode = 'P0002';
  end if;
  if target_user = actor then
    raise exception 'cannot_suspend_self' using errcode = 'check_violation';
  end if;
  if exists (select 1 from private.user_roles r where r.user_id = target_user and r.role = 'admin') then
    raise exception 'cannot_suspend_admin' using errcode = 'check_violation';
  end if;
  if until is not null and until <= now() then
    raise exception 'invalid_until' using errcode = 'check_violation';
  end if;
  if private.is_suspended(target_user) then
    raise exception 'already_suspended' using errcode = 'check_violation';
  end if;
  insert into private.suspensions (user_id, reason, ends_at, created_by)
  values (target_user, clean, until, actor)
  returning id into created;
  insert into private.audit_log (actor_id, action, target_user_id, details)
  values (actor, 'user.suspended', target_user,
          jsonb_build_object('suspension_id', created, 'reason', clean, 'until', until));
  return created;
end;
$$;

-- Ridică suspendarea activă, cu motiv.
create function public.admin_lift_suspension(target_user uuid, reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
  clean text := private.check_reason(reason);
  active private.suspensions := private.active_suspension(target_user);
begin
  if active.id is null then
    raise exception 'suspension_not_found' using errcode = 'P0002';
  end if;
  update private.suspensions s
  set lifted_at = now(), lifted_by = actor, lift_reason = clean
  where s.id = active.id;
  insert into private.audit_log (actor_id, action, target_user_id, details)
  values (actor, 'user.unsuspended', target_user, jsonb_build_object('suspension_id', active.id, 'reason', clean));
end;
$$;

create function public.admin_user_suspensions(target_user uuid)
returns table (
  id bigint,
  reason text,
  starts_at timestamptz,
  ends_at timestamptz,
  created_by_name text,
  lifted_at timestamptz,
  lift_reason text,
  active boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.assert_admin();
  return query
  select s.id, s.reason, s.starts_at, s.ends_at,
    p.first_name || coalesce(' ' || p.last_initial || '.', ''),
    s.lifted_at, s.lift_reason,
    s.lifted_at is null and s.starts_at <= now() and (s.ends_at is null or s.ends_at > now())
  from private.suspensions s
  left join public.profiles p on p.id = s.created_by
  where s.user_id = target_user
  order by s.starts_at desc, s.id desc;
end;
$$;

-- Utilizatorii --------------------------------------------------------------------------------------------

-- Caută după prenume („Andrei”, „Andrei P”) sau după emailul scris exact. Fără email și telefon în
-- rezultate.
create function public.admin_search_users(query text, max_results integer default 50)
returns table (
  user_id uuid,
  display_name text,
  locality text,
  county text,
  member_since timestamptz,
  age_group public.age_group,
  suspended boolean,
  suspended_until timestamptz,
  is_admin boolean,
  moderator_areas text[]
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  q text := btrim(coalesce(query, ''));
  pattern text;
begin
  perform private.assert_admin();
  if char_length(q) < 2 then
    raise exception 'query_too_short' using errcode = '22023';
  end if;
  pattern := replace(replace(replace(q, '\', '\\'), '%', '\%'), '_', '\_') || '%';
  return query
  select p.id, p.first_name || coalesce(' ' || p.last_initial || '.', ''), l.name, c.name, p.created_at,
    public.current_age_group(p.age_group, p.age_group_set_at),
    private.is_suspended(p.id),
    (private.active_suspension(p.id)).ends_at,
    exists (select 1 from private.user_roles r where r.user_id = p.id and r.role = 'admin'),
    coalesce((select array_agg(a.name order by a.name) from private.local_moderators m
              join public.group_areas a on a.id = m.area_id where m.user_id = p.id), '{}')
  from public.profiles p
  join auth.users u on u.id = p.id
  join public.localities l on l.siruta = p.locality_siruta
  join public.uats ua on ua.siruta = l.uat_siruta
  join public.counties c on c.code = ua.county_code
  where p.first_name ilike pattern
    or (p.first_name || ' ' || coalesce(p.last_initial, '')) ilike pattern
    or lower(u.email) = lower(q)
  order by p.first_name, p.created_at
  limit least(greatest(coalesce(max_results, 50), 1), 200);
end;
$$;

-- Zonele, pentru anunțuri și moderatori: după nume, cu județul și dacă au grupuri.
create function public.admin_search_areas(query text, max_results integer default 20)
returns table (area_id bigint, name text, county text, has_groups boolean)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  q text := btrim(coalesce(query, ''));
begin
  perform private.assert_admin();
  if char_length(q) < 2 then
    raise exception 'query_too_short' using errcode = '22023';
  end if;
  return query
  select a.id, a.name, c.name, private.area_has_groups(a.id)
  from public.group_areas a
  join public.counties c on c.code = a.county_code
  where a.name ilike replace(replace(replace(q, '\', '\\'), '%', '\%'), '_', '\_') || '%'
  order by private.area_has_groups(a.id) desc, a.name, c.name
  limit least(greatest(coalesce(max_results, 20), 1), 100);
end;
$$;

-- Anunțurile pe zone -------------------------------------------------------------------------------------

create table public.announcements (
  id bigint generated always as identity primary key,
  -- `null` = toate zonele.
  area_id bigint references public.group_areas (id),
  title text not null check (char_length(title) <= 80 and btrim(title) <> ''),
  body text not null check (char_length(body) <= 500 and btrim(body) <> ''),
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  ended_at timestamptz,
  ended_by uuid references auth.users (id) on delete set null,
  check (ends_at is null or ends_at > starts_at)
);
create index announcements_area_idx on public.announcements (area_id, starts_at desc);

-- Doar prin funcțiile de mai jos.
alter table public.announcements enable row level security;
revoke all on public.announcements from anon, authenticated;

-- Pentru aplicație: anunțurile active ale zonei (și cele pentru toate zonele), cele mai noi întâi.
create function public.my_announcements()
returns table (id bigint, title text, body text, starts_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select a.id, a.title, a.body, a.starts_at
  from public.announcements a
  where (select public.community_area()) is not null
    and (a.area_id is null or a.area_id = (select public.community_area()))
    and a.ended_at is null and a.starts_at <= now() and (a.ends_at is null or a.ends_at > now())
  order by a.starts_at desc, a.id desc
  limit 5
$$;

create function public.admin_announcements(include_ended boolean default false)
returns table (
  id bigint,
  area_id bigint,
  area_name text,
  county text,
  title text,
  body text,
  starts_at timestamptz,
  ends_at timestamptz,
  created_by_name text,
  active boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.assert_admin();
  return query
  select a.id, a.area_id, ga.name, c.name, a.title, a.body, a.starts_at, a.ends_at,
    p.first_name || coalesce(' ' || p.last_initial || '.', ''),
    a.ended_at is null and a.starts_at <= now() and (a.ends_at is null or a.ends_at > now())
  from public.announcements a
  left join public.group_areas ga on ga.id = a.area_id
  left join public.counties c on c.code = ga.county_code
  left join public.profiles p on p.id = a.created_by
  where coalesce(include_ended, false)
    or (a.ended_at is null and (a.ends_at is null or a.ends_at > now()))
  order by a.starts_at desc, a.id desc
  limit 200;
end;
$$;

create function public.admin_create_announcement(
  area bigint,
  title text,
  body text,
  until timestamptz default null
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
  created bigint;
begin
  if title is null or btrim(title) = '' then
    raise exception 'title_required' using errcode = 'check_violation';
  end if;
  if char_length(btrim(title)) > 80 then
    raise exception 'title_too_long' using errcode = 'check_violation';
  end if;
  if body is null or btrim(body) = '' then
    raise exception 'body_required' using errcode = 'check_violation';
  end if;
  if char_length(btrim(body)) > 500 then
    raise exception 'body_too_long' using errcode = 'check_violation';
  end if;
  if until is not null and until <= now() then
    raise exception 'invalid_until' using errcode = 'check_violation';
  end if;
  if area is not null and not exists (select 1 from public.group_areas a where a.id = area) then
    raise exception 'area_not_found' using errcode = 'P0002';
  end if;
  insert into public.announcements (area_id, title, body, ends_at, created_by)
  values (area, btrim(title), btrim(body), until, actor)
  returning id into created;
  insert into private.audit_log (actor_id, action, details)
  values (actor, 'announcement.created',
          jsonb_build_object('announcement_id', created, 'area_id', area, 'title', btrim(title), 'until', until));
  return created;
end;
$$;

create function public.admin_end_announcement(announcement_id bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
  item public.announcements;
begin
  select * into item from public.announcements a where a.id = announcement_id for update;
  if not found then
    raise exception 'announcement_not_found' using errcode = 'P0002';
  end if;
  if item.ended_at is not null or (item.ends_at is not null and item.ends_at <= now()) then
    raise exception 'announcement_already_ended' using errcode = 'check_violation';
  end if;
  update public.announcements a set ended_at = now(), ended_by = actor where a.id = item.id;
  insert into private.audit_log (actor_id, action, details)
  values (actor, 'announcement.ended', jsonb_build_object('announcement_id', item.id, 'area_id', item.area_id));
end;
$$;

-- Versiunea minimă a aplicației ----------------------------------------------------------------------------

create table private.app_config (
  platform text primary key check (platform in ('android', 'ios')),
  min_version text not null check (min_version ~ '^[0-9]{1,4}\.[0-9]{1,4}\.[0-9]{1,4}$'),
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users (id) on delete set null
);

-- Pentru aplicație, și fără cont: `{android, ios}`, fiecare versiunea minimă sau null.
create function public.app_requirements()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'android', (select c.min_version from private.app_config c where c.platform = 'android'),
    'ios', (select c.min_version from private.app_config c where c.platform = 'ios')
  )
$$;

-- `version` null = fără versiune minimă.
create function public.admin_set_min_version(platform text, version text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
  previous text;
begin
  if platform is null or platform not in ('android', 'ios') then
    raise exception 'invalid_platform' using errcode = 'check_violation';
  end if;
  if version is not null and version !~ '^[0-9]{1,4}\.[0-9]{1,4}\.[0-9]{1,4}$' then
    raise exception 'invalid_version' using errcode = 'check_violation';
  end if;
  select c.min_version into previous from private.app_config c where c.platform = admin_set_min_version.platform;
  if version is null then
    delete from private.app_config c where c.platform = admin_set_min_version.platform;
  else
    insert into private.app_config (platform, min_version, updated_by)
    values (admin_set_min_version.platform, version, actor)
    on conflict on constraint app_config_pkey
    do update set min_version = excluded.min_version, updated_at = now(), updated_by = excluded.updated_by;
  end if;
  insert into private.audit_log (actor_id, action, details)
  values (actor, 'app.min_version',
          jsonb_build_object('platform', admin_set_min_version.platform, 'version', version, 'previous', previous));
end;
$$;

-- Jurnalul, doar de citit ----------------------------------------------------------------------------------

create function public.admin_audit_log(before_id bigint default null, max_results integer default 100)
returns table (
  id bigint,
  at timestamptz,
  actor_name text,
  action text,
  target_name text,
  details jsonb
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.assert_admin();
  return query
  select l.id, l.at,
    pa.first_name || coalesce(' ' || pa.last_initial || '.', ''),
    l.action,
    pt.first_name || coalesce(' ' || pt.last_initial || '.', ''),
    l.details
  from private.audit_log l
  left join public.profiles pa on pa.id = l.actor_id
  left join public.profiles pt on pt.id = l.target_user_id
  where before_id is null or l.id < before_id
  order by l.id desc
  limit least(greatest(coalesce(max_results, 100), 1), 500);
end;
$$;

-- Bara de sus și meniul --------------------------------------------------------------------------------------

-- Numele adminului din token. Refuzul spune panoului ce să arate: `admin_required` (fără acces) sau
-- `admin_mfa_required` (codul TOTP).
create function public.admin_me()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
begin
  return (
    select jsonb_build_object('user_id', p.id, 'display_name', p.first_name || coalesce(' ' || p.last_initial || '.', ''))
    from public.profiles p where p.id = actor
  );
end;
$$;

create function public.admin_overview()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.assert_admin();
  return jsonb_build_object(
    'pending_requests', (select count(*) from public.group_requests r where r.status = 'pending'),
    'open_reports', (select count(distinct r.message_id) from public.message_reports r where r.status = 'open')
  );
end;
$$;

-- Exportul datelor: și cererile de grup, moderarea și suspendările ----------------------------------------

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

revoke all on function private.active_suspension(uuid) from public, anon, authenticated;
revoke all on function private.is_suspended(uuid) from public, anon, authenticated;
revoke all on function private.check_reason(text) from public, anon, authenticated;

revoke all on function public.my_suspension() from public, anon;
revoke all on function public.my_announcements() from public, anon;
revoke all on function public.admin_suspend_user(uuid, text, timestamptz) from public, anon;
revoke all on function public.admin_lift_suspension(uuid, text) from public, anon;
revoke all on function public.admin_user_suspensions(uuid) from public, anon;
revoke all on function public.admin_search_users(text, integer) from public, anon;
revoke all on function public.admin_search_areas(text, integer) from public, anon;
revoke all on function public.admin_announcements(boolean) from public, anon;
revoke all on function public.admin_create_announcement(bigint, text, text, timestamptz) from public, anon;
revoke all on function public.admin_end_announcement(bigint) from public, anon;
revoke all on function public.admin_set_min_version(text, text) from public, anon;
revoke all on function public.admin_audit_log(bigint, integer) from public, anon;
revoke all on function public.admin_me() from public, anon;
revoke all on function public.admin_overview() from public, anon;
revoke all on function public.app_requirements() from public;

grant execute on function public.my_suspension() to authenticated;
grant execute on function public.my_announcements() to authenticated;
-- Versiunea minimă se citește și înainte de cont.
grant execute on function public.app_requirements() to anon, authenticated;
-- Funcțiile adminului verifică singure rolul și sesiunea în doi pași.
grant execute on function public.admin_suspend_user(uuid, text, timestamptz) to authenticated;
grant execute on function public.admin_lift_suspension(uuid, text) to authenticated;
grant execute on function public.admin_user_suspensions(uuid) to authenticated;
grant execute on function public.admin_search_users(text, integer) to authenticated;
grant execute on function public.admin_search_areas(text, integer) to authenticated;
grant execute on function public.admin_announcements(boolean) to authenticated;
grant execute on function public.admin_create_announcement(bigint, text, text, timestamptz) to authenticated;
grant execute on function public.admin_end_announcement(bigint) to authenticated;
grant execute on function public.admin_set_min_version(text, text) to authenticated;
grant execute on function public.admin_audit_log(bigint, integer) to authenticated;
grant execute on function public.admin_me() to authenticated;
grant execute on function public.admin_overview() to authenticated;
