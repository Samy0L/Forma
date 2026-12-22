-- Etapa 5, pasul 12: moderatorii locali.
--
-- Reguli:
-- - un moderator local moderează doar zona lui (rândul din `private.local_moderators`), doar cât
--   locuiește acolo (zona din profil) și doar cu 18+; un admin cu sesiune `aal2` moderează oriunde;
-- - moderatorul vede mesajele raportate, numele scurt al autorului, motivele și numărul raportărilor;
--   niciodată emailuri, telefoane sau cine a raportat;
-- - poate ascunde un mesaj (raportările se închid ca „removed”) sau îl poate restabili (raportările
--   se închid ca „dismissed”); nu poate suspenda conturi (suspendările sunt doar ale adminilor);
-- - fiecare acțiune se scrie în jurnal; rolul de moderator local îl dă și îl ia doar un admin;
-- - moderatorii locali au 18+: bifa din cererea de grup se refuză sub 18 ani, iar la aprobare rolul
--   se dă doar dacă autorul are încă 18+.

-- Mesajele ascunse de moderare ------------------------------------------------------------------------

alter table public.messages
  drop constraint messages_hidden_reason_check,
  add constraint messages_hidden_reason_check
    check (hidden_reason in ('reports', 'filter', 'account_deleted', 'moderator'));

-- Cine moderează ---------------------------------------------------------------------------------------

-- Categoria de vârstă de azi a unui cont: 18+.
create function private.is_adult(account uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select public.current_age_group(p.age_group, p.age_group_set_at) = '18_plus'
     from public.profiles p where p.id = account),
    false)
$$;

-- Zona din profilul unui cont (fără condiția de vârstă).
create function private.user_area(account uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select l.group_area_id
  from public.profiles p
  join public.localities l on l.siruta = p.locality_siruta
  where p.id = account
$$;

-- Adminul din token, cu sesiunea în doi pași, fără eroare (pentru funcțiile comune cu moderatorii).
create function private.is_admin_session()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from private.user_roles r where r.user_id = (select auth.uid()) and r.role = 'admin')
    and coalesce((select auth.jwt()) ->> 'aal', '') = 'aal2'
$$;

-- Zonele pe care utilizatorul din token le moderează acum ca moderator local.
create function private.my_moderated_areas()
returns setof bigint
language sql
stable
security definer
set search_path = ''
as $$
  select m.area_id
  from private.local_moderators m
  where m.user_id = (select auth.uid())
    and m.area_id = public.community_area()
    and private.is_adult(m.user_id)
$$;

-- Zona mesajului, dacă utilizatorul din token o poate modera; altfel eroare.
create function private.assert_can_moderate(target_message uuid)
returns bigint
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  area bigint;
begin
  select g.area_id into area
  from public.messages m join public.groups g on g.id = m.group_id
  where m.id = target_message;
  if private.is_admin_session() then
    if area is null then
      raise exception 'message_not_found' using errcode = 'P0002';
    end if;
    return area;
  end if;
  if not exists (select 1 from private.my_moderated_areas()) then
    raise exception 'moderator_required' using errcode = '42501';
  end if;
  -- Un mesaj din altă zonă arată ca unul inexistent: moderatorul nu află nimic despre alte zone.
  if area is null or area not in (select private.my_moderated_areas()) then
    raise exception 'message_not_found' using errcode = 'P0002';
  end if;
  return area;
end;
$$;

-- Moderarea --------------------------------------------------------------------------------------------

-- Pentru aplicație: `null` pentru cine nu e moderator local; altfel zonele lui și câte mesaje au
-- raportări deschise acolo.
create function public.my_moderation()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case when count(*) = 0 then null else jsonb_build_object(
    'areas', jsonb_agg(jsonb_build_object('id', a.id, 'name', a.name, 'county', c.name) order by a.name),
    'open', (
      select count(distinct r.message_id)
      from public.message_reports r
      join public.messages msg on msg.id = r.message_id
      join public.groups g on g.id = msg.group_id
      where r.status = 'open' and g.area_id in (select private.my_moderated_areas())
    )
  ) end
  from private.my_moderated_areas() as mine (area_id)
  join public.group_areas a on a.id = mine.area_id
  join public.counties c on c.code = a.county_code
$$;

-- Mesajele de moderat: cele cu raportări deschise (`open`) sau cele ascunse de moderare (`hidden`),
-- doar din zonele celui care cere. `author_id` doar pentru admini (suspendarea, pasul 13).
create function public.moderation_cases(
  area_filter bigint default null,
  view text default 'open',
  max_results integer default 100
)
returns table (
  message_id uuid,
  group_id bigint,
  group_kind public.group_kind,
  area_id bigint,
  area_name text,
  kind public.message_kind,
  body text,
  workout_title text,
  exercise_count smallint,
  new_records smallint,
  author_id uuid,
  author_name text,
  created_at timestamptz,
  hidden_at timestamptz,
  status text,
  open_reports integer,
  reasons public.report_reason[],
  last_reported_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  admin boolean := private.is_admin_session();
begin
  if not admin and not exists (select 1 from private.my_moderated_areas()) then
    raise exception 'moderator_required' using errcode = '42501';
  end if;
  if view is null or view not in ('open', 'hidden') then
    raise exception 'invalid_view' using errcode = '22023';
  end if;
  return query
  select m.id, m.group_id, g.kind, g.area_id, a.name, m.kind, m.body, m.workout_title, m.exercise_count,
    m.new_records,
    case when admin then m.author_id end,
    p.first_name || coalesce(' ' || p.last_initial || '.', ''),
    m.created_at, m.hidden_at,
    case
      when m.hidden_reason = 'moderator' then 'hidden_by_moderator'
      when m.hidden_at is not null then 'auto_hidden'
      else 'in_review'
    end,
    stats.open_reports, stats.reasons, stats.last_reported_at
  from public.messages m
  join public.groups g on g.id = m.group_id
  join public.group_areas a on a.id = g.area_id
  left join public.profiles p on p.id = m.author_id
  cross join lateral (
    select count(*) filter (where r.status = 'open')::integer as open_reports,
      coalesce(array_agg(distinct r.reason order by r.reason)
        filter (where r.status = 'open' or (view = 'hidden' and r.status = 'removed')), '{}') as reasons,
      max(r.created_at) as last_reported_at
    from public.message_reports r where r.message_id = m.id
  ) stats
  where (admin or g.area_id in (select private.my_moderated_areas()))
    and (area_filter is null or g.area_id = area_filter)
    and case view
      when 'open' then stats.open_reports > 0
      else m.hidden_reason = 'moderator'
    end
  order by case when view = 'open' then stats.last_reported_at else m.hidden_at end desc nulls last, m.id
  limit least(greatest(coalesce(max_results, 100), 1), 200);
end;
$$;

-- „Ascunde”: raportările deschise se închid ca „removed”, iar mesajul e ascuns de moderare. Mesajul
-- unui cont șters se șterge (regula de la pasul 10, prin `close_moderation_case`).
create function public.moderate_hide_message(message_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  area bigint := private.assert_can_moderate(message_id);
  msg public.messages;
  closed integer;
  reasons public.report_reason[];
begin
  select * into msg from public.messages m where m.id = message_id for update;
  if msg.hidden_reason = 'moderator' then
    raise exception 'message_already_hidden' using errcode = 'check_violation';
  end if;
  select coalesce(array_agg(distinct r.reason order by r.reason), '{}') into reasons
  from public.message_reports r where r.message_id = msg.id and r.status = 'open';
  -- Întâi mesajul, apoi raportările: la ultima raportare închisă, regula de la pasul 10 îl lasă ascuns.
  update public.messages m
  set hidden_at = coalesce(m.hidden_at, now()), hidden_reason = 'moderator'
  where m.id = msg.id;
  update public.message_reports r set status = 'removed', closed_at = now()
  where r.message_id = msg.id and r.status = 'open';
  get diagnostics closed = row_count;
  insert into private.audit_log (actor_id, action, details)
  values ((select auth.uid()), 'moderation.hidden', jsonb_build_object(
    'message_id', msg.id, 'group_id', msg.group_id, 'area_id', area,
    'role', case when private.is_admin_session() then 'admin' else 'local_moderator' end,
    'before', coalesce(msg.hidden_reason, 'visible'), 'open_reports', closed, 'reasons', to_jsonb(reasons)));
end;
$$;

-- „Restabilește” (sau „Respinge raportul” la un mesaj încă vizibil): raportările deschise se închid ca
-- „dismissed”, iar mesajul e din nou vizibil.
create function public.moderate_restore_message(message_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  area bigint := private.assert_can_moderate(message_id);
  msg public.messages;
  closed integer;
begin
  select * into msg from public.messages m where m.id = message_id for update;
  if msg.author_id is null then
    raise exception 'message_author_deleted' using errcode = 'check_violation';
  end if;
  if msg.hidden_at is null
    and not exists (select 1 from public.message_reports r where r.message_id = msg.id and r.status = 'open') then
    raise exception 'message_not_reported' using errcode = 'check_violation';
  end if;
  update public.message_reports r set status = 'dismissed', closed_at = now()
  where r.message_id = msg.id and r.status = 'open';
  get diagnostics closed = row_count;
  -- O decizie de ascundere de dinainte se anulează și ea.
  update public.message_reports r set status = 'dismissed'
  where r.message_id = msg.id and r.status = 'removed';
  update public.messages m set hidden_at = null, hidden_reason = null where m.id = msg.id;
  insert into private.audit_log (actor_id, action, details)
  values ((select auth.uid()), 'moderation.restored', jsonb_build_object(
    'message_id', msg.id, 'group_id', msg.group_id, 'area_id', area,
    'role', case when private.is_admin_session() then 'admin' else 'local_moderator' end,
    'before', coalesce(msg.hidden_reason, 'visible'), 'open_reports', closed));
end;
$$;

-- Rolul de moderator local, dat și luat de admin --------------------------------------------------------

-- Lista pentru panou: numele scurt, zona, de când și dacă rolul e activ (contul locuiește încă în
-- zonă și are 18+).
create function public.admin_local_moderators(area_filter bigint default null)
returns table (
  user_id uuid,
  display_name text,
  area_id bigint,
  area_name text,
  county text,
  granted_at timestamptz,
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
  select m.user_id, p.first_name || coalesce(' ' || p.last_initial || '.', ''), m.area_id, a.name, c.name,
    m.granted_at,
    private.user_area(m.user_id) = m.area_id and private.is_adult(m.user_id)
  from private.local_moderators m
  join public.group_areas a on a.id = m.area_id
  join public.counties c on c.code = a.county_code
  left join public.profiles p on p.id = m.user_id
  where area_filter is null or m.area_id = area_filter
  order by a.name, m.granted_at;
end;
$$;

-- Rolul se dă doar unui cont 18+ care locuiește în zonă, într-o zonă care are grupuri.
create function public.admin_grant_local_moderator(target_user uuid, area bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
begin
  if not exists (select 1 from public.profiles p where p.id = target_user) then
    raise exception 'user_not_found' using errcode = 'P0002';
  end if;
  if not private.is_adult(target_user) then
    raise exception 'moderator_requires_adult' using errcode = 'check_violation';
  end if;
  if private.user_area(target_user) is distinct from area then
    raise exception 'moderator_outside_area' using errcode = 'check_violation';
  end if;
  if not private.area_has_groups(area) then
    raise exception 'group_missing' using errcode = 'check_violation';
  end if;
  insert into private.local_moderators (user_id, area_id, granted_by)
  values (target_user, area, actor)
  on conflict (user_id, area_id) do nothing;
  if not found then
    raise exception 'already_local_moderator' using errcode = 'check_violation';
  end if;
  insert into private.audit_log (actor_id, action, target_user_id, details)
  values (actor, 'local_moderator.granted', target_user, jsonb_build_object('area_id', area));
end;
$$;

create function public.admin_revoke_local_moderator(target_user uuid, area bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
begin
  delete from private.local_moderators m where m.user_id = target_user and m.area_id = area;
  if not found then
    raise exception 'local_moderator_not_found' using errcode = 'P0002';
  end if;
  insert into private.audit_log (actor_id, action, target_user_id, details)
  values (actor, 'local_moderator.revoked', target_user, jsonb_build_object('area_id', area));
end;
$$;

-- Cererea de grup: bifa de moderator doar cu 18+ ---------------------------------------------------------

create or replace function public.request_group(wants_moderator boolean default false)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
  area bigint := public.community_area();
  last_rejected timestamptz;
  created bigint;
begin
  if me is null or area is null then
    raise exception 'community_access_required' using errcode = '42501';
  end if;
  if coalesce(wants_moderator, false) and not private.is_adult(me) then
    raise exception 'moderator_requires_adult' using errcode = 'check_violation';
  end if;
  -- Două cereri trimise în același timp pentru aceeași zonă nu trec amândouă.
  perform pg_advisory_xact_lock(hashtextextended('group_request:' || area::text, 0));

  if private.area_has_groups(area) then
    raise exception 'group_exists' using errcode = 'check_violation';
  end if;
  if exists (select 1 from public.group_requests r where r.area_id = area and r.status = 'pending') then
    raise exception 'group_request_pending' using errcode = 'check_violation';
  end if;
  select max(r.decided_at) into last_rejected
  from public.group_requests r
  where r.area_id = area and r.requester_id = me and r.status = 'rejected';
  if last_rejected > now() - interval '7 days' then
    raise exception 'group_request_too_soon' using errcode = 'check_violation',
      detail = to_char((last_rejected + interval '7 days') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
  end if;
  if (select count(*) from public.group_requests r
      where r.requester_id = me and r.created_at > now() - interval '24 hours') >= 3 then
    raise exception 'group_request_limit' using errcode = 'check_violation';
  end if;

  insert into public.group_requests (area_id, requester_id, wants_moderator)
  values (area, me, coalesce(wants_moderator, false))
  returning id into created;
  return created;
end;
$$;

-- Aprobarea: moderatorul local doar dacă autorul a bifat, încă are 18+ și locuiește încă în zonă.
create or replace function public.admin_approve_group_request(request_id bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
  req public.group_requests;
begin
  select * into req from public.group_requests r where r.id = request_id for update;
  if not found then
    raise exception 'group_request_not_found' using errcode = 'P0002';
  end if;
  if req.status <> 'pending' then
    raise exception 'group_request_not_pending' using errcode = 'check_violation';
  end if;

  insert into public.groups (area_id, kind)
  select req.area_id, k from unnest(enum_range(null::public.group_kind)) as k
  on conflict (area_id, kind) do nothing;

  update public.group_requests r
  set status = 'approved', decided_at = now(), decided_by = actor
  where r.id = req.id;

  insert into private.audit_log (actor_id, action, details)
  values (actor, 'group_request.approved', jsonb_build_object('request_id', req.id, 'area_id', req.area_id));

  if req.wants_moderator and req.requester_id is not null
    and private.is_adult(req.requester_id)
    and private.user_area(req.requester_id) = req.area_id then
    insert into private.local_moderators (user_id, area_id, granted_by)
    values (req.requester_id, req.area_id, actor)
    on conflict (user_id, area_id) do nothing;
    if found then
      insert into private.audit_log (actor_id, action, target_user_id, details)
      values (actor, 'local_moderator.granted', req.requester_id,
              jsonb_build_object('area_id', req.area_id, 'request_id', req.id));
    end if;
  end if;
end;
$$;

-- Accesul ------------------------------------------------------------------------------------------------

revoke all on function private.is_adult(uuid) from public, anon, authenticated;
revoke all on function private.user_area(uuid) from public, anon, authenticated;
revoke all on function private.is_admin_session() from public, anon, authenticated;
revoke all on function private.my_moderated_areas() from public, anon, authenticated;
revoke all on function private.assert_can_moderate(uuid) from public, anon, authenticated;

revoke all on function public.my_moderation() from public, anon;
revoke all on function public.moderation_cases(bigint, text, integer) from public, anon;
revoke all on function public.moderate_hide_message(uuid) from public, anon;
revoke all on function public.moderate_restore_message(uuid) from public, anon;
revoke all on function public.admin_local_moderators(bigint) from public, anon;
revoke all on function public.admin_grant_local_moderator(uuid, bigint) from public, anon;
revoke all on function public.admin_revoke_local_moderator(uuid, bigint) from public, anon;

-- Toate verifică singure rolul (moderator local al zonei sau admin cu sesiune în doi pași).
grant execute on function public.my_moderation() to authenticated;
grant execute on function public.moderation_cases(bigint, text, integer) to authenticated;
grant execute on function public.moderate_hide_message(uuid) to authenticated;
grant execute on function public.moderate_restore_message(uuid) to authenticated;
grant execute on function public.admin_local_moderators(bigint) to authenticated;
grant execute on function public.admin_grant_local_moderator(uuid, bigint) to authenticated;
grant execute on function public.admin_revoke_local_moderator(uuid, bigint) to authenticated;
