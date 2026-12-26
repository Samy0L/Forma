-- Etapa 14: două comunități (design/DESIGN-doua-comunitati.md).
--
-- Reguli:
-- - un cont e în cel mult 2 comunități (zone de grup: UAT, în București sectorul); „Acasă” e cea din
--   zona localității contului, a doua e aleasă din lista SIRUTA (pe server ajunge doar codul localității);
-- - ieșirea e permisă oricând, imediat (și din „Acasă”; localitatea contului rămâne);
-- - intrarea într-o comunitate nouă: cel mult o dată la 30 de zile de la ultima schimbare (intrare,
--   ieșire sau schimbarea localității contului într-o altă zonă);
-- - perioada liberă: în primele 7 zile de la prima intrare în Comunitate (momentul în care contul
--   primește prima dată categoria 16+, adică răspunsul de pe primul ecran al tabului), schimbările nu
--   consumă nimic; data ultimei schimbări nici nu se scrie;
-- - schimbarea localității contului într-o altă zonă intră sub aceeași regulă și mută comunitatea
--   „Acasă”; înainte de prima intrare, localitatea se schimbă liber (fără acces la mesaje oricum);
-- - suspendarea se aplică în ambele comunități; moderatorii locali moderează doar zona „Acasă”;
-- - ceilalți membri nu văd în ce altă comunitate mai e cineva: comunitățile le vede doar omul însuși;
-- - serverul ține doar data ultimei schimbări (`community_changed_at`), nu istoricul;
-- - cererea unui grup nou nu consumă schimbarea; intrarea după aprobare, da (în afara perioadei libere);
-- - comunitățile intră în export și se șterg odată cu contul (`on delete cascade`).
--
-- Tabelul se citește și se scrie doar prin funcțiile de mai jos (`security definer`); rolurile API
-- n-au niciun drept direct pe el, iar cele două date din `profiles` nu se pot scrie din aplicație.

-- Datele din profil --------------------------------------------------------------------------------------

alter table public.profiles
  -- Prima intrare în Comunitate (începutul celor 7 zile libere). Ținută de server.
  add column community_started_at timestamptz,
  -- Ultima schimbare care contează la regula de 30 de zile. Ținută de server.
  add column community_changed_at timestamptz;

comment on column public.profiles.locality_changed_at is
  'Nefolosită din Etapa 14 (înlocuită de community_changed_at). Rămâne pentru versiunile vechi ale aplicației, care o cer în profil.';

-- Comunitățile ---------------------------------------------------------------------------------------------

create table public.community_memberships (
  user_id uuid not null references auth.users (id) on delete cascade,
  area_id bigint not null references public.group_areas (id),
  joined_at timestamptz not null default now(),
  primary key (user_id, area_id)
);
create index community_memberships_area_idx on public.community_memberships (area_id);

alter table public.community_memberships enable row level security;
revoke all on public.community_memberships from anon, authenticated;

-- Cel mult 2 comunități pe cont. Lacătul pe cont face ca două intrări simultane să nu treacă amândouă.
create function private.check_membership_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform pg_advisory_xact_lock(hashtextextended('community_membership:' || new.user_id::text, 0));
  if (select count(*) from public.community_memberships m where m.user_id = new.user_id) >= 2 then
    raise exception 'community_limit_reached' using errcode = 'check_violation';
  end if;
  -- Ora serverului; doar migrarea conturilor existente (mai jos) trimite o dată din trecut.
  if new.joined_at is null or new.joined_at > now() then
    new.joined_at := now();
  end if;
  return new;
end;
$$;

create trigger community_memberships_limit
before insert on public.community_memberships
for each row execute function private.check_membership_insert();

-- Un rând nu se mută în altă zonă și nici la alt cont: ieșirea e o ștergere, intrarea un rând nou.
create function private.refuse_membership_update()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'community_membership_immutable' using errcode = 'check_violation';
end;
$$;

create trigger community_memberships_immutable
before update on public.community_memberships
for each row execute function private.refuse_membership_update();

-- Regulile ---------------------------------------------------------------------------------------------------

-- Contul are acum acces la Comunitate: 16+ și fără suspendare.
create function private.has_community_access(account uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select public.current_age_group(p.age_group, p.age_group_set_at) in ('16_17', '18_plus')
      and p.community_started_at is not null
      and not private.is_suspended(p.id)
    from public.profiles p where p.id = account
  ), false)
$$;

-- E în perioada liberă (primele 7 zile de la prima intrare).
create function private.in_free_period(started_at timestamptz)
returns boolean
language sql
stable
set search_path = ''
as $$
  select started_at is not null and now() < started_at + interval '7 days'
$$;

-- De când se poate face următoarea schimbare; `null` dacă se poate acum (sau Comunitatea n-a început).
create function private.next_change_from(started_at timestamptz, changed_at timestamptz)
returns timestamptz
language sql
stable
set search_path = ''
as $$
  select case
    when started_at is null or private.in_free_period(started_at) or changed_at is null then null
    when now() >= changed_at + interval '30 days' then null
    else changed_at + interval '30 days'
  end
$$;

create function private.next_community_change(account uuid)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select private.next_change_from(p.community_started_at, p.community_changed_at)
  from public.profiles p where p.id = account
$$;

-- O schimbare făcută: în afara perioadei libere, data ei pornește cele 30 de zile.
create function private.record_community_change(account uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.profiles p
  set community_changed_at = now()
  where p.id = account and p.community_started_at is not null and not private.in_free_period(p.community_started_at)
$$;

create function private.iso_time(value timestamptz)
returns text
language sql
immutable
set search_path = ''
as $$
  select to_char(value at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')
$$;

-- Zonele comunităților contului din token, doar cu acces (16+, fără suspendare). Folosită de regulile
-- de acces: suspendarea golește lista, deci se aplică în ambele comunități.
create function public.community_areas()
returns setof bigint
language sql
stable
security definer
set search_path = ''
as $$
  select m.area_id
  from public.community_memberships m
  where m.user_id = (select auth.uid()) and private.has_community_access(m.user_id)
$$;

-- Pentru versiunile vechi ale aplicației: zona „Acasă”, dacă omul e în ea și are acces.
create or replace function public.community_area()
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select x.area
  from (select private.user_area((select auth.uid())) as area) x
  where x.area in (select public.community_areas())
$$;

-- Profilul: prima intrare, schimbarea localității și mutarea comunității „Acasă” -------------------------------

-- Ca la pasul 10 pentru categoria de vârstă; localitatea urmează acum regula comunităților.
create or replace function private.check_profile_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  available_from timestamptz;
  old_area bigint;
  new_area bigint;
begin
  if new.age_group is distinct from old.age_group then
    if new.age_group is null then
      raise exception 'age_group_required' using errcode = 'check_violation';
    end if;
    if old.age_group is null
      or private.age_rank(new.age_group)
         <= private.age_rank(public.current_age_group(old.age_group, old.age_group_set_at)) then
      -- Prima dată sau spre o categorie mai mică (ori egală cu cea de azi): oricând.
      null;
    elsif old.age_group = 'under_16' and not old.age_corrected then
      new.age_corrected := true;
    else
      raise exception 'age_group_locked' using errcode = 'check_violation';
    end if;
    new.age_group_set_at := now();
  end if;

  -- Prima intrare în Comunitate: prima categorie de 16+. Coloana nu se scrie din aplicație (fără drept
  -- de `update` pe ea), deci odată pusă nu se mai mută.
  if new.community_started_at is null
    and public.current_age_group(new.age_group, new.age_group_set_at) in ('16_17', '18_plus') then
    new.community_started_at := now();
  end if;

  if new.locality_siruta is distinct from old.locality_siruta then
    select l.group_area_id into old_area from public.localities l where l.siruta = old.locality_siruta;
    select l.group_area_id into new_area from public.localities l where l.siruta = new.locality_siruta;
    -- Altă localitate din aceeași zonă nu mută nicio comunitate: liber.
    if old_area is distinct from new_area then
      perform pg_advisory_xact_lock(hashtextextended('community_membership:' || new.id::text, 0));
      available_from := private.next_change_from(old.community_started_at, old.community_changed_at);
      if available_from is not null then
        raise exception 'locality_change_too_soon' using errcode = 'check_violation',
          detail = private.iso_time(available_from);
      end if;
      if old.community_started_at is not null and not private.in_free_period(old.community_started_at) then
        new.community_changed_at := now();
      end if;
      -- „Acasă” se mută în zona nouă; dacă zona nouă e chiar a doua comunitate, rămâne doar ea.
      if exists (select 1 from public.community_memberships m where m.user_id = new.id and m.area_id = old_area) then
        delete from public.community_memberships m where m.user_id = new.id and m.area_id = old_area;
        insert into public.community_memberships (user_id, area_id) values (new.id, new_area)
        on conflict (user_id, area_id) do nothing;
      end if;
    end if;
  end if;
  return new;
end;
$$;

-- Contul nou: comunitatea „Acasă” (accesul vine abia cu 16+, ca până acum).
create function private.add_home_membership()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.community_memberships (user_id, area_id)
  select new.id, l.group_area_id from public.localities l where l.siruta = new.locality_siruta
  on conflict (user_id, area_id) do nothing;
  return new;
end;
$$;

create trigger profiles_add_home_membership
after insert on public.profiles
for each row execute function private.add_home_membership();

-- Conturile existente: „Acasă”, prima intrare la data categoriei (dacă au 16+) și data ultimei schimbări
-- de localitate (regula veche se termină aici).
insert into public.community_memberships (user_id, area_id, joined_at)
select p.id, l.group_area_id, p.created_at
from public.profiles p join public.localities l on l.siruta = p.locality_siruta
on conflict (user_id, area_id) do nothing;

alter table public.profiles disable trigger profiles_check_change;
update public.profiles p
set community_started_at = case
      when public.current_age_group(p.age_group, p.age_group_set_at) in ('16_17', '18_plus')
        then coalesce(p.age_group_set_at, p.created_at)
    end,
    community_changed_at = p.locality_changed_at,
    locality_changed_at = null;
alter table public.profiles enable trigger profiles_check_change;

-- Rezumatul unei zone pentru aplicație ------------------------------------------------------------------------

-- Câți membri are o zonă: comunitățile cu 16+ din ea. Numărul exact nu pleacă niciodată spre aplicație sub
-- `private.few_members()` (vezi `area_summary`): într-o zonă mică, schimbarea lui ar trăda cine a intrat sau a
-- ieșit (deci a doua comunitate a cuiva).
create function private.few_members()
returns integer
language sql
immutable
set search_path = ''
as $$ select 10 $$;

create function private.member_count(area bigint)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::integer
  from public.community_memberships m
  join public.profiles p on p.id = m.user_id
  where m.area_id = area
    and public.current_age_group(p.age_group, p.age_group_set_at) in ('16_17', '18_plus')
$$;

-- `{area: {id, name, county, sector}, members, members_under, groups: [{id, kind}]}`, ca `my_community()` de la
-- pasul 10. Sub 10 membri: `members` e null și `members_under` e 10 („sub 10 membri”); altfel numărul exact.
create function private.area_summary(area bigint)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'area', jsonb_build_object(
      'id', a.id,
      'name', a.name,
      'county', c.name,
      'sector', exists (select 1 from public.localities s where s.siruta = a.source_siruta and s.tip = 6)
    ),
    'members', case when n.count >= private.few_members() then n.count end,
    'members_under', case when n.count < private.few_members() then private.few_members() end,
    'groups', coalesce((
      select jsonb_agg(jsonb_build_object('id', g.id, 'kind', g.kind) order by g.kind)
      from public.groups g
      where g.area_id = a.id
    ), '[]'::jsonb)
  )
  from public.group_areas a
  join public.counties c on c.code = a.county_code
  cross join lateral (select private.member_count(a.id) as count) n
  where a.id = area
$$;

-- Funcțiile pentru aplicație -----------------------------------------------------------------------------------

-- Comunitățile tale: lista (întâi „Acasă”), zona contului (și dacă omul a ieșit din ea), perioada liberă,
-- data ultimei schimbări și de când se poate intra într-o comunitate nouă (`null` = acum). `null` fără
-- acces (sub 16 ani, fără categorie sau suspendat).
create function public.my_communities()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'started_at', p.community_started_at,
    'free_until', p.community_started_at + interval '7 days',
    'changed_at', p.community_changed_at,
    'next_change_at', private.next_change_from(p.community_started_at, p.community_changed_at),
    'home', private.area_summary(l.group_area_id)
      || jsonb_build_object('siruta', l.siruta, 'locality', l.name),
    'communities', coalesce((
      select jsonb_agg(
        private.area_summary(m.area_id)
          || jsonb_build_object('joined_at', m.joined_at, 'home', m.area_id = l.group_area_id)
        order by (m.area_id = l.group_area_id) desc, m.joined_at, m.area_id
      )
      from public.community_memberships m
      where m.user_id = p.id
    ), '[]'::jsonb)
  )
  from public.profiles p
  join public.localities l on l.siruta = p.locality_siruta
  where p.id = (select auth.uid()) and private.has_community_access(p.id)
$$;

-- O comunitate a contului (zona dată sau, implicit, „Acasă”). Fără parametru, înainte de prima intrare,
-- arată zona contului (ecranul „Grupul localității tale”), ca la pasul 10. `null` în rest.
drop function public.my_community();
create function public.my_community(target_area bigint default null)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.area_summary(x.area)
  from (
    select case
      when target_area is not null then (select a from public.community_areas() a where a = target_area)
      else coalesce(
        (select public.community_area()),
        (select private.user_area(p.id) from public.profiles p
         where p.id = (select auth.uid()) and p.community_started_at is null
           and private.has_community_access(p.id)))
    end as area
  ) x
  where x.area is not null
$$;

-- Intrarea într-o comunitate nouă (sau din nou în „Acasă”), după codul unei localități din ea.
create function public.join_community(locality_siruta integer)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
  area bigint;
  started timestamptz;
  next_change timestamptz;
begin
  if me is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;
  if private.is_suspended(me) then
    raise exception 'community_suspended' using errcode = '42501';
  end if;
  if not private.has_community_access(me) then
    raise exception 'community_access_required' using errcode = '42501';
  end if;
  select l.group_area_id into area from public.localities l where l.siruta = join_community.locality_siruta;
  if area is null then
    raise exception 'locality_not_found' using errcode = 'P0002';
  end if;
  -- Întâi rândul din `profiles`, apoi lacătul contului: aceeași ordine ca la schimbarea localității
  -- (unde `update` ține deja rândul), ca două apeluri simultane să nu se blocheze reciproc.
  select p.community_started_at into started from public.profiles p where p.id = me for update;
  perform pg_advisory_xact_lock(hashtextextended('community_membership:' || me::text, 0));
  if started is null then
    raise exception 'community_not_started' using errcode = 'check_violation';
  end if;
  if exists (select 1 from public.community_memberships m where m.user_id = me and m.area_id = area) then
    raise exception 'community_already_member' using errcode = 'check_violation';
  end if;
  if (select count(*) from public.community_memberships m where m.user_id = me) >= 2 then
    raise exception 'community_limit_reached' using errcode = 'check_violation';
  end if;
  if not private.area_has_groups(area) then
    raise exception 'community_without_groups' using errcode = 'check_violation';
  end if;
  next_change := private.next_community_change(me);
  if next_change is not null then
    raise exception 'community_change_too_soon' using errcode = 'check_violation',
      detail = private.iso_time(next_change);
  end if;
  insert into public.community_memberships (user_id, area_id) values (me, area);
  perform private.record_community_change(me);
  return area;
end;
$$;

-- Ieșirea: oricând, imediat. În afara perioadei libere, pornește cele 30 de zile.
create function public.leave_community(target_area bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
begin
  if me is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;
  perform 1 from public.profiles p where p.id = me for update;
  perform pg_advisory_xact_lock(hashtextextended('community_membership:' || me::text, 0));
  delete from public.community_memberships m where m.user_id = me and m.area_id = target_area;
  if not found then
    raise exception 'community_not_member' using errcode = 'P0002';
  end if;
  perform private.record_community_change(me);
end;
$$;

-- Căutarea pentru „A doua comunitate”: localitățile găsite, câte una pe zonă (cea mai potrivită), cu
-- grupurile și membrii zonei. Doar cu acces la Comunitate.
create function public.search_community_areas(query text, max_results integer default 20)
returns table (
  siruta integer,
  locality text,
  area_id bigint,
  area_name text,
  county text,
  sector boolean,
  groups integer,
  members integer,
  members_under integer
)
language sql
stable
security definer
set search_path = ''
as $$
  with found as (
    select s.siruta, s.name, s.ord
    from public.search_localities(query, 50) with ordinality as s (siruta, name, uat_name, uat_kind, county_name, ord)
    where private.has_community_access((select auth.uid()))
  ),
  best as (
    select distinct on (l.group_area_id) l.group_area_id as area, f.siruta, f.name, f.ord
    from found f join public.localities l on l.siruta = f.siruta
    order by l.group_area_id, f.ord
  )
  select b.siruta, b.name, a.id, a.name, c.name,
    exists (select 1 from public.localities s where s.siruta = a.source_siruta and s.tip = 6),
    (select count(*)::integer from public.groups g where g.area_id = a.id),
    case when n.count >= private.few_members() then n.count end,
    case when n.count < private.few_members() then private.few_members() end
  from best b
  cross join lateral (select private.member_count(b.area) as count) n
  join public.group_areas a on a.id = b.area
  join public.counties c on c.code = a.county_code
  order by b.ord
  limit least(greatest(coalesce(max_results, 20), 1), 50)
$$;

-- Accesul la grupuri și mesaje: toate comunitățile contului ------------------------------------------------------

drop policy "members read" on public.groups;
create policy "members read" on public.groups for select to authenticated
  using (area_id in (select public.community_areas()));

drop policy "members read" on public.messages;
create policy "members read" on public.messages for select to authenticated
  using (
    group_id in (select g.id from public.groups g where g.area_id in (select public.community_areas()))
    and (messages.hidden_at is null or messages.author_id = (select auth.uid()))
    and not exists (
      select 1 from public.blocks b
      where b.blocker_id = (select auth.uid()) and b.blocked_id = messages.author_id
    )
    and messages.id <> all (array(select public.my_reported_messages()))
  );

drop policy "members write" on public.messages;
create policy "members write" on public.messages for insert to authenticated
  with check (
    author_id = (select auth.uid())
    and group_id in (select g.id from public.groups g where g.area_id in (select public.community_areas()))
  );

-- Numele afișate: ca la pasul 10, pentru autorii din oricare comunitate a contului.
create or replace function public.community_profiles(ids uuid[])
returns table (id uuid, display_name text, avatar text)
language sql
stable
security definer
set search_path = ''
as $$
  select p.id, p.first_name || coalesce(' ' || p.last_initial || '.', ''), p.avatar
  from public.profiles p
  where cardinality(ids) <= 200
    and p.id = any (ids)
    and (
      p.id = (select auth.uid())
      or exists (
        select 1
        from public.messages m
        join public.groups g on g.id = m.group_id
        where m.author_id = p.id and g.area_id in (select public.community_areas())
      )
      or exists (
        select 1 from public.blocks b where b.blocker_id = (select auth.uid()) and b.blocked_id = p.id
      )
    )
$$;

-- Anunțurile: ale ambelor comunități (și cele pentru toate zonele, cu acces).
create or replace function public.my_announcements()
returns table (id bigint, title text, body text, starts_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select a.id, a.title, a.body, a.starts_at
  from public.announcements a
  where exists (select 1 from public.community_areas())
    and (a.area_id is null or a.area_id in (select public.community_areas()))
    and a.ended_at is null and a.starts_at <= now() and (a.ends_at is null or a.ends_at > now())
  order by a.starts_at desc, a.id desc
  limit 5
$$;

-- Moderatorii locali: doar zona „Acasă”, cât sunt membri acolo, cu 18+ și fără suspendare.
create or replace function private.my_moderated_areas()
returns setof bigint
language sql
stable
security definer
set search_path = ''
as $$
  select m.area_id
  from private.local_moderators m
  where m.user_id = (select auth.uid())
    and m.area_id = private.user_area(m.user_id)
    and m.area_id in (select public.community_areas())
    and private.is_adult(m.user_id)
$$;

create or replace function public.admin_local_moderators(area_filter bigint default null)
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
      and exists (select 1 from public.community_memberships x where x.user_id = m.user_id and x.area_id = m.area_id)
  from private.local_moderators m
  join public.group_areas a on a.id = m.area_id
  join public.counties c on c.code = a.county_code
  left join public.profiles p on p.id = m.user_id
  where area_filter is null or m.area_id = area_filter
  order by a.name, m.granted_at;
end;
$$;

-- Cererea de grup: pentru zona „Acasă” sau pentru o zonă nouă ----------------------------------------------------

-- Zona pentru o cerere: cea a localității date sau, implicit, „Acasă”. O zonă nouă doar dacă omul are loc
-- pentru ea (mai puțin de 2 comunități, nu e deja membru). `null` fără acces.
create function private.request_area(account uuid, locality integer)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select x.area
  from (
    select coalesce((select l.group_area_id from public.localities l where l.siruta = locality),
                    case when locality is null then private.user_area(account) end) as area
  ) x
  where private.has_community_access(account)
    and x.area is not null
    and (
      x.area = private.user_area(account)
      or (
        (select count(*) from public.community_memberships m where m.user_id = account) < 2
        and not exists (select 1 from public.community_memberships m where m.user_id = account and m.area_id = x.area)
      )
    )
$$;

-- Starea pentru o zonă: dacă are grupuri, dacă altcineva a cerut deja grupul și cererea mea cea mai nouă.
-- Implicit, zona „Acasă”; atunci și `other_answer`: răspunsul nevăzut la o cerere pentru altă zonă.
drop function public.my_group_request();
create function public.my_group_request(locality_siruta integer default null)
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
    ),
    'other_answer', case when my_group_request.locality_siruta is null then (
      select jsonb_build_object(
        'id', r.id,
        'status', r.status,
        'wants_moderator', r.wants_moderator,
        'created_at', r.created_at,
        'decided_at', r.decided_at,
        'reason', r.reason,
        'seen', false,
        'area', private.area_summary(r.area_id)
      )
      from public.group_requests r
      where r.requester_id = x.me and r.area_id <> x.area
        and r.status in ('approved', 'rejected') and r.seen_at is null
      order by r.decided_at desc, r.id desc
      limit 1
    ) end
  )
  from (
    select (select auth.uid()) as me,
      case
        when my_group_request.locality_siruta is null then private.user_area((select auth.uid()))
        else (select l.group_area_id from public.localities l where l.siruta = my_group_request.locality_siruta)
      end as area
  ) x
  where x.area is not null and private.has_community_access(x.me)
$$;

-- Cererea: ca la pasul 12, pentru zona „Acasă” sau pentru o zonă nouă; bifa de moderator doar pentru
-- „Acasă” (moderatorul locuiește în zonă). Nu consumă schimbarea.
drop function public.request_group(boolean);
create function public.request_group(wants_moderator boolean default false, locality_siruta integer default null)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
  area bigint := private.request_area(me, request_group.locality_siruta);
  last_rejected timestamptz;
  created bigint;
begin
  if me is null or area is null then
    raise exception 'community_access_required' using errcode = '42501';
  end if;
  if coalesce(request_group.wants_moderator, false) then
    if area is distinct from private.user_area(me)
      or not exists (select 1 from public.community_memberships m where m.user_id = me and m.area_id = area) then
      raise exception 'moderator_requires_home' using errcode = 'check_violation';
    end if;
    if not private.is_adult(me) then
      raise exception 'moderator_requires_adult' using errcode = 'check_violation';
    end if;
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
      detail = private.iso_time(last_rejected + interval '7 days');
  end if;
  if (select count(*) from public.group_requests r
      where r.requester_id = me and r.created_at > now() - interval '24 hours') >= 3 then
    raise exception 'group_request_limit' using errcode = 'check_violation';
  end if;

  insert into public.group_requests (area_id, requester_id, wants_moderator)
  values (area, me, coalesce(request_group.wants_moderator, false))
  returning id into created;
  return created;
end;
$$;

-- Exportul datelor: și comunitățile ---------------------------------------------------------------------------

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

-- Accesul -----------------------------------------------------------------------------------------------------

revoke all on function private.check_membership_insert() from public, anon, authenticated;
revoke all on function private.refuse_membership_update() from public, anon, authenticated;
revoke all on function private.has_community_access(uuid) from public, anon, authenticated;
revoke all on function private.in_free_period(timestamptz) from public, anon, authenticated;
revoke all on function private.next_change_from(timestamptz, timestamptz) from public, anon, authenticated;
revoke all on function private.next_community_change(uuid) from public, anon, authenticated;
revoke all on function private.record_community_change(uuid) from public, anon, authenticated;
revoke all on function private.iso_time(timestamptz) from public, anon, authenticated;
revoke all on function private.add_home_membership() from public, anon, authenticated;
revoke all on function private.area_summary(bigint) from public, anon, authenticated;
revoke all on function private.few_members() from public, anon, authenticated;
revoke all on function private.member_count(bigint) from public, anon, authenticated;
revoke all on function private.request_area(uuid, integer) from public, anon, authenticated;

revoke all on function public.community_areas() from public, anon;
revoke all on function public.my_communities() from public, anon;
revoke all on function public.my_community(bigint) from public, anon;
revoke all on function public.join_community(integer) from public, anon;
revoke all on function public.leave_community(bigint) from public, anon;
revoke all on function public.search_community_areas(text, integer) from public, anon;
revoke all on function public.my_group_request(integer) from public, anon;
revoke all on function public.request_group(boolean, integer) from public, anon;

grant execute on function public.community_areas() to authenticated;
grant execute on function public.my_communities() to authenticated;
grant execute on function public.my_community(bigint) to authenticated;
grant execute on function public.join_community(integer) to authenticated;
grant execute on function public.leave_community(bigint) to authenticated;
grant execute on function public.search_community_areas(text, integer) to authenticated;
grant execute on function public.my_group_request(integer) to authenticated;
grant execute on function public.request_group(boolean, integer) to authenticated;
