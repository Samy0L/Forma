-- Etapa 5, pasul 11: cererile de grup.
--
-- Reguli:
-- - o zonă fără grupuri poate avea o singură cerere în așteptare; cine vine după vede doar că grupul
--   e „în curs de aprobare”, niciodată cine l-a cerut;
-- - cererea se face doar pentru zona din profil și doar cu acces la Comunitate (16+);
-- - aprobarea și respingerea (cu motiv obligatoriu) le face doar un admin, cu sesiune în doi pași
--   (`aal2`), prin funcțiile de mai jos; fiecare decizie se scrie în jurnal, fără id-ul autorului
--   cererii (jurnalul ține id-uri doar la rolurile date sau luate);
-- - la aprobare se creează cele 3 grupuri, iar autorul devine moderator local dacă a bifat;
-- - ștergerea contului șterge cererile lui în așteptare; cele decise rămân fără autor.

-- Adminii -------------------------------------------------------------------------------------------

-- Adminul din token: rolul din tabel (tokenul poate fi vechi) și sesiunea în doi pași (TOTP).
create function private.assert_admin()
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
begin
  if me is null or not exists (select 1 from private.user_roles r where r.user_id = me and r.role = 'admin') then
    raise exception 'admin_required' using errcode = '42501';
  end if;
  if coalesce((select auth.jwt()) ->> 'aal', '') <> 'aal2' then
    raise exception 'admin_mfa_required' using errcode = '42501';
  end if;
  return me;
end;
$$;

-- Moderatorii locali: o zonă de grup fiecare (funcțiile lor vin la pasul 12). Doar în schema privată.
create table private.local_moderators (
  user_id uuid not null references auth.users (id) on delete cascade,
  area_id bigint not null references public.group_areas (id),
  granted_at timestamptz not null default now(),
  granted_by uuid references auth.users (id) on delete set null,
  primary key (user_id, area_id)
);
create index local_moderators_area_idx on private.local_moderators (area_id);

-- Cererile -------------------------------------------------------------------------------------------

create type public.group_request_status as enum ('pending', 'approved', 'rejected', 'withdrawn');

create table public.group_requests (
  id bigint generated always as identity primary key,
  area_id bigint not null references public.group_areas (id),
  -- `null` după ștergerea contului (doar la cererile decise; cele în așteptare se șterg).
  requester_id uuid default auth.uid() references auth.users (id) on delete set null,
  wants_moderator boolean not null default false,
  status public.group_request_status not null default 'pending',
  created_at timestamptz not null default now(),
  -- Când s-a aprobat, respins sau retras.
  decided_at timestamptz,
  decided_by uuid references auth.users (id) on delete set null,
  reason text check (reason is null or (char_length(reason) <= 300 and btrim(reason) <> '')),
  -- Când autorul a văzut răspunsul (punctul de pe tab dispare).
  seen_at timestamptz,
  check ((status = 'pending') = (decided_at is null)),
  check ((status = 'rejected') = (reason is not null))
);
create unique index group_requests_one_pending_idx on public.group_requests (area_id) where status = 'pending';
create index group_requests_requester_idx on public.group_requests (requester_id, created_at desc);
create index group_requests_status_idx on public.group_requests (status, created_at desc);

-- Doar prin funcțiile de mai jos.
alter table public.group_requests enable row level security;
revoke all on public.group_requests from anon, authenticated;

create function private.area_has_groups(area bigint)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.groups g where g.area_id = area)
$$;

-- Starea pentru zona din profil: dacă are grupuri, dacă altcineva a cerut deja grupul și cererea mea
-- cea mai nouă (fără cele retrase). `null` fără acces la Comunitate.
create function public.my_group_request()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'area_id', x.area,
    'has_groups', private.area_has_groups(x.area),
    'pending_by_other', exists (
      select 1 from public.group_requests r
      where r.area_id = x.area and r.status = 'pending' and r.requester_id is distinct from x.me
    ),
    'mine', (
      select jsonb_build_object(
        'id', r.id,
        'status', r.status,
        'wants_moderator', r.wants_moderator,
        'created_at', r.created_at,
        'decided_at', r.decided_at,
        'reason', r.reason,
        'seen', r.seen_at is not null
      )
      from public.group_requests r
      where r.area_id = x.area and r.requester_id = x.me and r.status <> 'withdrawn'
      order by r.created_at desc, r.id desc
      limit 1
    )
  )
  from (select public.community_area() as area, (select auth.uid()) as me) x
  where x.area is not null
$$;

-- Cererea pentru zona din profil.
create function public.request_group(wants_moderator boolean default false)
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

-- „Retrage cererea”: doar cererea proprie, cât e în așteptare.
create function public.withdraw_group_request()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.group_requests r
  set status = 'withdrawn', decided_at = now()
  where r.requester_id = (select auth.uid()) and r.status = 'pending';
  if not found then
    raise exception 'group_request_not_found' using errcode = 'P0002';
  end if;
end;
$$;

-- Autorul a văzut răspunsul la cererile lui.
create function public.mark_group_request_seen()
returns void
language sql
security definer
set search_path = ''
as $$
  update public.group_requests r
  set seen_at = now()
  where r.requester_id = (select auth.uid()) and r.status in ('approved', 'rejected') and r.seen_at is null
$$;

-- Funcțiile adminului (panoul de la pasul 13) ------------------------------------------------------------

-- Cererile, cele mai noi întâi. Despre autor: doar numele scurt și de când are cont.
create function public.admin_group_requests(
  status_filter public.group_request_status default 'pending',
  max_results integer default 100
)
returns table (
  id bigint,
  area_id bigint,
  area_name text,
  county text,
  requester_name text,
  requester_since timestamptz,
  created_at timestamptz,
  wants_moderator boolean,
  status public.group_request_status,
  decided_at timestamptz,
  reason text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.assert_admin();
  return query
  select r.id, r.area_id, a.name, c.name,
    p.first_name || coalesce(' ' || p.last_initial || '.', ''), p.created_at,
    r.created_at, r.wants_moderator, r.status, r.decided_at, r.reason
  from public.group_requests r
  join public.group_areas a on a.id = r.area_id
  join public.counties c on c.code = a.county_code
  left join public.profiles p on p.id = r.requester_id
  where r.status = coalesce(status_filter, 'pending')
  order by r.created_at desc, r.id desc
  limit least(greatest(coalesce(max_results, 100), 1), 500);
end;
$$;

-- Cifrele de sus din panou: în așteptare, aprobate și respinse în luna curentă (ora României).
create function public.admin_group_request_counts()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  month_start timestamptz := date_trunc('month', now() at time zone 'Europe/Bucharest') at time zone 'Europe/Bucharest';
begin
  perform private.assert_admin();
  return jsonb_build_object(
    'pending', (select count(*) from public.group_requests r where r.status = 'pending'),
    'approved_this_month', (select count(*) from public.group_requests r
                            where r.status = 'approved' and r.decided_at >= month_start),
    'rejected_this_month', (select count(*) from public.group_requests r
                            where r.status = 'rejected' and r.decided_at >= month_start)
  );
end;
$$;

-- Aprobarea: cele 3 grupuri și, dacă autorul a bifat, moderatorul local.
create function public.admin_approve_group_request(request_id bigint)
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

  if req.wants_moderator and req.requester_id is not null then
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

-- Respingerea, cu motivul pe care îl vede autorul.
create function public.admin_reject_group_request(request_id bigint, reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := private.assert_admin();
  why text := btrim(coalesce(reason, ''));
  req public.group_requests;
begin
  if why = '' then
    raise exception 'reason_required' using errcode = 'check_violation';
  end if;
  if char_length(why) > 300 then
    raise exception 'reason_too_long' using errcode = 'check_violation';
  end if;
  select * into req from public.group_requests r where r.id = request_id for update;
  if not found then
    raise exception 'group_request_not_found' using errcode = 'P0002';
  end if;
  if req.status <> 'pending' then
    raise exception 'group_request_not_pending' using errcode = 'check_violation';
  end if;

  update public.group_requests r
  set status = 'rejected', decided_at = now(), decided_by = actor, reason = why
  where r.id = req.id;

  insert into private.audit_log (actor_id, action, details)
  values (actor, 'group_request.rejected',
          jsonb_build_object('request_id', req.id, 'area_id', req.area_id, 'reason', why));
end;
$$;

-- Ștergerea contului: cererile în așteptare dispar (cele decise rămân fără autor, prin `set null`).
create function private.forget_group_requests()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.group_requests r where r.requester_id = old.id and r.status = 'pending';
  return old;
end;
$$;

create trigger forget_group_requests
before delete on auth.users
for each row execute function private.forget_group_requests();

-- Accesul ------------------------------------------------------------------------------------------------

revoke all on function private.assert_admin() from public, anon, authenticated;
revoke all on function private.area_has_groups(bigint) from public, anon, authenticated;
revoke all on function private.forget_group_requests() from public, anon, authenticated;

revoke all on function public.my_group_request() from public, anon;
revoke all on function public.request_group(boolean) from public, anon;
revoke all on function public.withdraw_group_request() from public, anon;
revoke all on function public.mark_group_request_seen() from public, anon;
revoke all on function public.admin_group_requests(public.group_request_status, integer) from public, anon;
revoke all on function public.admin_group_request_counts() from public, anon;
revoke all on function public.admin_approve_group_request(bigint) from public, anon;
revoke all on function public.admin_reject_group_request(bigint, text) from public, anon;

grant execute on function public.my_group_request() to authenticated;
grant execute on function public.request_group(boolean) to authenticated;
grant execute on function public.withdraw_group_request() to authenticated;
grant execute on function public.mark_group_request_seen() to authenticated;
-- Funcțiile adminului verifică singure rolul și sesiunea în doi pași.
grant execute on function public.admin_group_requests(public.group_request_status, integer) to authenticated;
grant execute on function public.admin_group_request_counts() to authenticated;
grant execute on function public.admin_approve_group_request(bigint) to authenticated;
grant execute on function public.admin_reject_group_request(bigint, text) to authenticated;
