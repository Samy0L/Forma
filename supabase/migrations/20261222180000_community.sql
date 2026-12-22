-- Etapa 5, pasul 10 (A): Comunitatea pe server.
--
-- Reguli:
-- - grupul cuiva ține de zona localității din profil (comuna sau orașul; în București, sectorul);
--   o zonă are cel mult 3 grupuri (General, Începători, Antrenament acasă), create doar din consolă
--   (private.create_groups_for); cererile de grup vin la pasul 11;
-- - Comunitatea e doar pentru 16+, la citire și la scriere: aplicația trimite în profil doar
--   categoria de vârstă (sub 16 / 16–17 / 18+), nu anul nașterii (verificarea reală e în TODO);
-- - din profilul altora se văd doar prenumele, inițiala numelui de familie și avatarul;
-- - nimeni nu vede mesajele celor pe care i-a blocat și nici pe cele pe care le-a raportat; un
--   mesaj ascuns (3 raportări sau filtrul de cuvinte) îl vede doar autorul;
-- - anti-spam: conturile mai noi de 7 zile trimit cel mult 10 mesaje pe oră, fără linkuri; celelalte,
--   30 pe oră, cu linkuri; un mesaj identic cu unul trimis de același autor în ultimele 24 de ore se
--   refuză pentru toți;
-- - localitatea din profil se schimbă cel mult o dată la 30 de zile; în primele 24 de ore după
--   crearea contului se poate schimba oricât (ultima schimbare pornește totuși cele 30 de zile).
--
-- Ștergerea contului (mesajele raportate păstrate cel mult 90 de zile) și exportul vin în
-- migrarea următoare (pasul 10, B).

-- Profilul: categoria de vârstă și data schimbării localității -----------------------------------

create type public.age_group as enum ('under_16', '16_17', '18_plus');

alter table public.profiles
  add column age_group public.age_group,
  -- Când s-a stabilit categoria: „16–17” devine „18+” după 2 ani.
  add column age_group_set_at timestamptz,
  -- A folosit deja corectura unică de la „sub 16” în sus (ca „Am greșit anul nașterii”).
  add column age_corrected boolean not null default false,
  add column locality_changed_at timestamptz;

-- Doar categoria se scrie din aplicație; data, corectura și data schimbării localității le ține serverul.
grant update (age_group) on public.profiles to authenticated;

create function private.age_rank(value public.age_group)
returns integer
language sql
immutable
set search_path = ''
as $$
  select case value when 'under_16' then 0 when '16_17' then 1 when '18_plus' then 2 end
$$;

-- Categoria de azi: cine avea 16–17 ani acum cel puțin 2 ani are acum 18+.
create function public.current_age_group(value public.age_group, set_at timestamptz)
returns public.age_group
language sql
stable
set search_path = ''
as $$
  select case
    when value = '16_17' and set_at <= now() - interval '2 years' then '18_plus'::public.age_group
    else value
  end
$$;

-- Cu drepturile proprietarului: apelează funcții din `private`, pe care rolul `authenticated` nu le
-- poate folosi.
create function private.check_profile_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  available_from timestamptz;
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

  if new.locality_siruta is distinct from old.locality_siruta then
    available_from := old.locality_changed_at + interval '30 days';
    if now() >= old.created_at + interval '24 hours' and now() < available_from then
      raise exception 'locality_change_too_soon' using errcode = 'check_violation',
        detail = to_char(available_from at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
    end if;
    new.locality_changed_at := now();
  end if;
  return new;
end;
$$;

create trigger profiles_check_change
before update on public.profiles
for each row execute function private.check_profile_change();

-- Zona Comunității pentru utilizatorul din token: cea a localității din profil, doar cu 16+.
-- `null` fără cont, fără categorie de vârstă sau sub 16 ani. Folosită de regulile de acces.
create function public.community_area()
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
$$;

-- Contul are mai puțin de 7 zile (limitele mai stricte și raportările care nu ascund automat).
create function private.is_new_account(account uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select u.created_at > now() - interval '7 days' from auth.users u where u.id = account), true)
$$;

-- Grupurile ---------------------------------------------------------------------------------------

create type public.group_kind as enum ('general', 'beginners', 'home');

create table public.groups (
  id bigint generated always as identity primary key,
  area_id bigint not null references public.group_areas (id),
  kind public.group_kind not null,
  created_at timestamptz not null default now(),
  unique (area_id, kind)
);

-- Cele 3 grupuri ale zonei din care face parte localitatea [locality_siruta]. Se rulează doar din
-- SQL Editor (consola Supabase), de ex. pentru Cluj-Napoca:
--   select * from private.create_groups_for(54984);
-- Grupurile care există deja rămân neschimbate. Cererile de grup și aprobarea lor vin la pasul 11.
create function private.create_groups_for(locality_siruta integer)
returns setof public.groups
language plpgsql
security definer
set search_path = ''
as $$
declare
  area bigint;
begin
  select l.group_area_id into area from public.localities l where l.siruta = locality_siruta;
  if area is null then
    raise exception 'locality_not_found' using errcode = 'P0002', detail = locality_siruta::text;
  end if;
  insert into public.groups (area_id, kind)
  select area, k from unnest(enum_range(null::public.group_kind)) as k
  on conflict (area_id, kind) do nothing;
  insert into private.audit_log (actor_id, action, details)
  values (null, 'groups.created', jsonb_build_object('area_id', area));
  return query select g.* from public.groups g where g.area_id = area order by g.kind;
end;
$$;

-- Mesajele ----------------------------------------------------------------------------------------

create type public.message_kind as enum ('text', 'workout');

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  group_id bigint not null references public.groups (id) on delete cascade,
  -- `null` după ștergerea contului (doar mesajele păstrate pentru moderare, vezi pasul 10 B).
  author_id uuid default auth.uid() references auth.users (id) on delete set null,
  kind public.message_kind not null,
  body text,
  -- Cardul „a terminat Corp întreg A / 6 exerciții · 2 recorduri noi” (fără poze, fără locație).
  workout_title text,
  exercise_count smallint,
  new_records smallint,
  created_at timestamptz not null default now(),
  hidden_at timestamptz,
  hidden_reason text check (hidden_reason in ('reports', 'filter')),
  check ((hidden_at is null) = (hidden_reason is null)),
  check (
    (kind = 'text'
      and body is not null and char_length(body) <= 500 and btrim(body, E' \t\r\n') <> ''
      and workout_title is null and exercise_count is null and new_records is null)
    or (kind = 'workout'
      and body is null
      and workout_title is not null and char_length(workout_title) <= 60 and btrim(workout_title) <> ''
      and exercise_count between 1 and 30 and new_records between 0 and 30)
  )
);
create index messages_group_created_idx on public.messages (group_id, created_at desc);
create index messages_author_created_idx on public.messages (author_id, created_at desc);

-- Linkurile (conturile mai noi de 7 zile nu le pot trimite): adrese cu http(s):// sau www., ori un
-- nume de domeniu cu o terminație obișnuită (exemplu.ro, t.me/…). Aplicația folosește aceeași regulă.
create function private.has_link(value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select coalesce(
    value ~* '(https?://|www\.)'
    or value ~* '\m[a-z0-9][a-z0-9-]*\.(ro|md|eu|com|net|org|info|biz|io|co|me|app|dev|xyz|site|online|shop|store|link|live|club|top|ly|gl|gg|tv|to|cc|ws|tk|ru|ua|de|fr|it|es|uk|us)\M',
    false)
$$;

-- Ce contează la „mesaj identic”: textul fără diferențe de majuscule și de spații.
create function private.message_fingerprint(value text)
returns text
language sql
immutable
set search_path = ''
as $$
  select lower(regexp_replace(btrim(value, E' \t\r\n'), '\s+', ' ', 'g'))
$$;

-- Lista de cuvinte filtrate: pornește goală și se completează doar din consolă. Un mesaj cu un
-- cuvânt din listă (cuvânt întreg, fără diferențe de majuscule și diacritice) intră ascuns, la
-- moderare.
create table private.blocked_terms (
  term text primary key check (term <> '' and term = public.fold_ro(btrim(term))),
  added_at timestamptz not null default now()
);

--   select private.add_blocked_term('cuvânt');
create function private.add_blocked_term(term text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  folded text := public.fold_ro(btrim(term));
begin
  insert into private.blocked_terms (term) values (folded) on conflict do nothing;
  insert into private.audit_log (actor_id, action, details)
  values (null, 'filter.term_added', jsonb_build_object('term', folded));
end;
$$;

--   select private.remove_blocked_term('cuvânt');
create function private.remove_blocked_term(term text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  folded text := public.fold_ro(btrim(term));
begin
  delete from private.blocked_terms t where t.term = folded;
  insert into private.audit_log (actor_id, action, details)
  values (null, 'filter.term_removed', jsonb_build_object('term', folded));
end;
$$;

create function private.has_blocked_term(value text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select value is not null and exists (
    select 1
    from private.blocked_terms t
    where public.fold_ro(value)
      ~ ('\m' || regexp_replace(t.term, '([.^$*+?()\[\]{}|\\-])', '\\\1', 'g') || '\M')
  )
$$;

-- Înainte de fiecare mesaj nou: limita pe oră, linkurile, repetarea și filtrul de cuvinte. Erorile
-- au un cod pe care aplicația îl traduce (community_rate_limited are în `detail` ora de la care se
-- poate scrie din nou).
create function private.check_new_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  is_new boolean;
  hourly_limit integer;
  recent integer;
  oldest timestamptz;
begin
  new.hidden_at := null;
  new.hidden_reason := null;
  if new.author_id is null then
    raise exception 'message_author_required' using errcode = 'check_violation';
  end if;

  -- Două mesaje trimise în același timp de același om nu trec amândouă de limită.
  perform pg_advisory_xact_lock(hashtextextended(new.author_id::text, 0));

  is_new := private.is_new_account(new.author_id);
  hourly_limit := case when is_new then 10 else 30 end;
  select count(*), min(m.created_at) into recent, oldest
  from public.messages m
  where m.author_id = new.author_id and m.created_at > now() - interval '1 hour';
  if recent >= hourly_limit then
    raise exception 'community_rate_limited' using errcode = 'check_violation',
      detail = to_char((oldest + interval '1 hour') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
  end if;

  if is_new and (private.has_link(new.body) or private.has_link(new.workout_title)) then
    raise exception 'community_links_not_allowed' using errcode = 'check_violation';
  end if;

  if new.kind = 'text' and exists (
    select 1
    from public.messages m
    where m.author_id = new.author_id
      and m.kind = 'text'
      and m.created_at > now() - interval '24 hours'
      and private.message_fingerprint(m.body) = private.message_fingerprint(new.body)
  ) then
    raise exception 'community_duplicate_message' using errcode = 'check_violation';
  end if;

  if private.has_blocked_term(new.body) or private.has_blocked_term(new.workout_title) then
    new.hidden_at := now();
    new.hidden_reason := 'filter';
  end if;
  return new;
end;
$$;

create trigger messages_check_new
before insert on public.messages
for each row execute function private.check_new_message();

-- Reacțiile („Bravo”), raportările și blocările -------------------------------------------------------

create table public.message_reactions (
  message_id uuid not null references public.messages (id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (message_id, user_id)
);
create index message_reactions_user_idx on public.message_reactions (user_id);

create type public.report_reason as enum (
  'spam', 'harassment', 'inappropriate', 'dangerous_advice', 'other',
  -- Pus de server, când mesajul conține un cuvânt filtrat.
  'word_filter'
);
create type public.report_status as enum ('open', 'removed', 'dismissed');

create table public.message_reports (
  id bigint generated always as identity primary key,
  message_id uuid not null references public.messages (id) on delete cascade,
  -- `null` la raportările serverului (filtrul de cuvinte) și după ștergerea contului celui care a raportat.
  reporter_id uuid default auth.uid() references auth.users (id) on delete set null,
  reason public.report_reason not null,
  -- Contează la ascunderea automată: raportat de un cont mai vechi de 7 zile.
  counts_for_hiding boolean not null default false,
  created_at timestamptz not null default now(),
  status public.report_status not null default 'open',
  closed_at timestamptz,
  check ((status = 'open') = (closed_at is null))
);
create index message_reports_message_idx on public.message_reports (message_id);
create index message_reports_reporter_idx on public.message_reports (reporter_id);
create unique index message_reports_once_idx on public.message_reports (message_id, reporter_id)
  where reporter_id is not null;

create table public.blocks (
  blocker_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  blocked_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);
create index blocks_blocked_idx on public.blocks (blocked_id);

create function private.check_new_report()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.status := 'open';
  new.closed_at := null;
  if new.reporter_id is null then
    -- Doar serverul raportează fără autor (filtrul de cuvinte).
    return new;
  end if;
  if new.reason = 'word_filter' then
    raise exception 'report_reason_reserved' using errcode = 'check_violation';
  end if;
  if exists (select 1 from public.messages m where m.id = new.message_id and m.author_id = new.reporter_id) then
    raise exception 'report_own_message' using errcode = 'check_violation';
  end if;
  new.counts_for_hiding := not private.is_new_account(new.reporter_id);
  return new;
end;
$$;

create trigger message_reports_check_new
before insert on public.message_reports
for each row execute function private.check_new_report();

-- La 3 raportări deschise de la persoane diferite, cu conturi mai vechi de 7 zile, mesajul se ascunde.
create function private.hide_reported_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (
    select count(distinct r.reporter_id)
    from public.message_reports r
    where r.message_id = new.message_id and r.status = 'open' and r.counts_for_hiding
  ) >= 3 then
    update public.messages
    set hidden_at = now(), hidden_reason = 'reports'
    where id = new.message_id and hidden_at is null;
  end if;
  return null;
end;
$$;

create trigger message_reports_hide
after insert on public.message_reports
for each row execute function private.hide_reported_message();

-- Un mesaj oprit de filtru ajunge la moderare ca o raportare a serverului.
create function private.report_filtered_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.message_reports (message_id, reporter_id, reason)
  values (new.id, null, 'word_filter');
  return null;
end;
$$;

create trigger messages_report_filtered
after insert on public.messages
for each row
when (new.hidden_reason = 'filter')
execute function private.report_filtered_message();

-- Funcțiile pentru aplicație ------------------------------------------------------------------------

-- Comunitatea utilizatorului: zona, câți membri cu 16+ are și grupurile ei. `null` fără acces
-- (sub 16 ani sau categoria de vârstă netrimisă încă). Fără grupuri: `groups` e gol (pasul 11).
create function public.my_community()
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
      -- Sectoarele Bucureștiului (SIRUTA, tipul 6): antetul arată „București · Sector 3”.
      'sector', exists (select 1 from public.localities s where s.siruta = a.source_siruta and s.tip = 6)
    ),
    'members', (
      select count(*)
      from public.profiles p
      join public.localities l on l.siruta = p.locality_siruta
      where l.group_area_id = a.id
        and public.current_age_group(p.age_group, p.age_group_set_at) in ('16_17', '18_plus')
    ),
    'groups', coalesce((
      select jsonb_agg(jsonb_build_object('id', g.id, 'kind', g.kind) order by g.kind)
      from public.groups g
      where g.area_id = a.id
    ), '[]'::jsonb)
  )
  from public.group_areas a
  join public.counties c on c.code = a.county_code
  where a.id = (select public.community_area())
$$;

-- Mesajele unui grup, de la cel mai nou, cu numărul de „Bravo”. Regulile de acces ale tabelelor se
-- aplică (funcția rulează cu drepturile celui care o apelează).
create function public.group_messages(target_group bigint, older_than timestamptz default null,
  max_results integer default 100)
returns table (
  id uuid,
  author_id uuid,
  kind public.message_kind,
  body text,
  workout_title text,
  exercise_count smallint,
  new_records smallint,
  created_at timestamptz,
  hidden boolean,
  bravo_count integer,
  bravo_by_me boolean
)
language sql
stable
set search_path = ''
as $$
  select
    m.id, m.author_id, m.kind, m.body, m.workout_title, m.exercise_count, m.new_records, m.created_at,
    m.hidden_at is not null,
    (select count(*)::integer from public.message_reactions r where r.message_id = m.id),
    exists (
      select 1 from public.message_reactions r where r.message_id = m.id and r.user_id = (select auth.uid())
    )
  from public.messages m
  where m.group_id = target_group
    and (older_than is null or m.created_at < older_than)
  order by m.created_at desc, m.id desc
  limit least(greatest(coalesce(max_results, 100), 1), 200)
$$;

-- Numele afișate („Andrei P.”) și avatarele, doar pentru: utilizatorul însuși, autorii mesajelor din
-- grupurile zonei lui și oamenii pe care i-a blocat. Niciodată emailul, telefonul sau localitatea.
create function public.community_profiles(ids uuid[])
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
        where m.author_id = p.id and g.area_id = (select public.community_area())
      )
      or exists (
        select 1 from public.blocks b where b.blocker_id = (select auth.uid()) and b.blocked_id = p.id
      )
    )
$$;

-- Mesajele raportate de utilizatorul din token: nu le mai vede. O funcție, nu o subinterogare în
-- regula mesajelor: regula raportărilor citește mesajele, iar invers s-ar fi format un cerc.
create function public.my_reported_messages()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select r.message_id from public.message_reports r where r.reporter_id = (select auth.uid())
$$;

-- Accesul ------------------------------------------------------------------------------------------

alter table public.groups enable row level security;
alter table public.messages enable row level security;
alter table public.message_reactions enable row level security;
alter table public.message_reports enable row level security;
alter table public.blocks enable row level security;

-- Proiectele Supabase dau implicit toate drepturile rolurilor API; le scoatem explicit.
revoke all on public.groups, public.messages, public.message_reactions, public.message_reports, public.blocks
  from anon, authenticated;

grant select on public.groups to authenticated;
create policy "members read" on public.groups for select to authenticated
  using (area_id = (select public.community_area()));

grant select on public.messages to authenticated;
grant insert (group_id, kind, body, workout_title, exercise_count, new_records) on public.messages to authenticated;
create policy "members read" on public.messages for select to authenticated
  using (
    group_id in (select g.id from public.groups g where g.area_id = (select public.community_area()))
    and (messages.hidden_at is null or messages.author_id = (select auth.uid()))
    and not exists (
      select 1 from public.blocks b
      where b.blocker_id = (select auth.uid()) and b.blocked_id = messages.author_id
    )
    and messages.id <> all (array(select public.my_reported_messages()))
  );
create policy "members write" on public.messages for insert to authenticated
  with check (
    author_id = (select auth.uid())
    and group_id in (select g.id from public.groups g where g.area_id = (select public.community_area()))
  );

grant select, delete on public.message_reactions to authenticated;
grant insert (message_id) on public.message_reactions to authenticated;
create policy "members read" on public.message_reactions for select to authenticated
  using (exists (select 1 from public.messages m where m.id = message_reactions.message_id));
create policy "members cheer" on public.message_reactions for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.messages m
      where m.id = message_reactions.message_id and m.kind = 'workout' and m.author_id <> (select auth.uid())
    )
  );
create policy "owner removes" on public.message_reactions for delete to authenticated
  using (user_id = (select auth.uid()));

grant select on public.message_reports to authenticated;
grant insert (message_id, reason) on public.message_reports to authenticated;
create policy "owner reads" on public.message_reports for select to authenticated
  using (reporter_id = (select auth.uid()));
create policy "members report" on public.message_reports for insert to authenticated
  with check (
    reporter_id = (select auth.uid())
    and exists (select 1 from public.messages m where m.id = message_reports.message_id)
  );

grant select, delete on public.blocks to authenticated;
grant insert (blocked_id) on public.blocks to authenticated;
create policy "owner reads" on public.blocks for select to authenticated
  using (blocker_id = (select auth.uid()));
create policy "owner blocks" on public.blocks for insert to authenticated
  with check (blocker_id = (select auth.uid()));
create policy "owner unblocks" on public.blocks for delete to authenticated
  using (blocker_id = (select auth.uid()));

revoke all on function public.current_age_group(public.age_group, timestamptz) from public, anon;
revoke all on function public.community_area() from public, anon;
revoke all on function public.my_community() from public, anon;
revoke all on function public.group_messages(bigint, timestamptz, integer) from public, anon;
revoke all on function public.community_profiles(uuid[]) from public, anon;
revoke all on function public.my_reported_messages() from public, anon;
grant execute on function public.current_age_group(public.age_group, timestamptz) to authenticated;
grant execute on function public.community_area() to authenticated;
grant execute on function public.my_community() to authenticated;
grant execute on function public.group_messages(bigint, timestamptz, integer) to authenticated;
grant execute on function public.community_profiles(uuid[]) to authenticated;
grant execute on function public.my_reported_messages() to authenticated;

revoke all on function private.age_rank(public.age_group) from public, anon, authenticated;
revoke all on function private.check_profile_change() from public, anon, authenticated;
revoke all on function private.is_new_account(uuid) from public, anon, authenticated;
revoke all on function private.create_groups_for(integer) from public, anon, authenticated;
revoke all on function private.has_link(text) from public, anon, authenticated;
revoke all on function private.message_fingerprint(text) from public, anon, authenticated;
revoke all on function private.add_blocked_term(text) from public, anon, authenticated;
revoke all on function private.remove_blocked_term(text) from public, anon, authenticated;
revoke all on function private.has_blocked_term(text) from public, anon, authenticated;
revoke all on function private.check_new_message() from public, anon, authenticated;
revoke all on function private.check_new_report() from public, anon, authenticated;
revoke all on function private.hide_reported_message() from public, anon, authenticated;
revoke all on function private.report_filtered_message() from public, anon, authenticated;

-- Mesajele noi și reacțiile ajung la aplicație pe loc (Supabase Realtime), cu aceleași reguli de acces.
alter publication supabase_realtime add table public.messages, public.message_reactions;
