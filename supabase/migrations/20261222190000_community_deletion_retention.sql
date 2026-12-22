-- Etapa 5, pasul 10 (B): ștergerea contului în Comunitate, cele 90 de zile și exportul.
--
-- La ștergerea unui cont (din aplicație, cu delete_my_account, sau din consolă):
-- - mesajele lui, reacțiile și blocările (date sau primite) se șterg;
-- - excepție: mesajele cu o raportare deschisă rămân doar pentru moderare, ascunse pentru toți și
--   fără autor, cel mult 90 de zile de la prima raportare a mesajului (`retain_until`);
-- - când moderarea închide cazul mai devreme, mesajul unui cont șters se șterge pe loc;
-- - raportările făcute de cel șters rămân, fără numele lui (reporter_id = null).
-- Un job zilnic (pg_cron) șterge mesajele păstrate a căror dată a trecut.
--
-- Exportul (export_my_data) primește categoria de vârstă și datele din Comunitate.

-- Mesajele păstrate pentru moderare după ștergerea autorului ------------------------------------------

alter table public.messages
  add column retain_until timestamptz,
  drop constraint messages_hidden_reason_check,
  add constraint messages_hidden_reason_check check (hidden_reason in ('reports', 'filter', 'account_deleted')),
  -- Doar mesajele fără autor au un termen de păstrare.
  add constraint messages_retain_only_without_author check (retain_until is null or author_id is null);
create index messages_retain_until_idx on public.messages (retain_until) where retain_until is not null;

create function private.forget_community_member()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Mesajele fără raportare deschisă se șterg (împreună cu reacțiile și raportările lor închise).
  delete from public.messages m
  where m.author_id = old.id
    and not exists (select 1 from public.message_reports r where r.message_id = m.id and r.status = 'open');

  -- Cele în moderare rămân fără autor, ascunse, până la prima raportare + 90 de zile.
  update public.messages m
  set author_id = null,
      hidden_at = coalesce(m.hidden_at, now()),
      hidden_reason = coalesce(m.hidden_reason, 'account_deleted'),
      retain_until = (select min(r.created_at) from public.message_reports r where r.message_id = m.id)
                     + interval '90 days'
  where m.author_id = old.id;

  -- Cele care au depășit deja termenul nu mai așteaptă jobul de noapte.
  delete from public.messages m where m.author_id is null and m.retain_until <= now();

  -- Reacțiile și blocările se șterg prin `on delete cascade`, raportările lui rămân fără nume
  -- (`on delete set null`).
  return old;
end;
$$;

create trigger forget_community_member
before delete on auth.users
for each row execute function private.forget_community_member();

-- Când nu mai rămâne nicio raportare deschisă: mesajul unui cont șters se șterge; mesajul unui cont
-- activ, dacă toate raportările au fost respinse, devine din nou vizibil.
create function private.close_moderation_case()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  msg public.messages;
begin
  if new.status = 'open' or old.status <> 'open' then
    return null;
  end if;
  if exists (select 1 from public.message_reports r where r.message_id = new.message_id and r.status = 'open') then
    return null;
  end if;
  select * into msg from public.messages m where m.id = new.message_id;
  if not found then
    return null;
  end if;
  if msg.author_id is null then
    delete from public.messages m where m.id = msg.id;
  elsif msg.hidden_at is not null
    and not exists (select 1 from public.message_reports r where r.message_id = msg.id and r.status = 'removed') then
    update public.messages m set hidden_at = null, hidden_reason = null where m.id = msg.id;
  end if;
  return null;
end;
$$;

create trigger message_reports_close_case
after update of status on public.message_reports
for each row execute function private.close_moderation_case();

-- Jobul zilnic: mesajele păstrate pentru moderare a căror dată a trecut.
create function private.purge_expired_moderation()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  purged integer;
begin
  delete from public.messages m where m.author_id is null and m.retain_until <= now();
  get diagnostics purged = row_count;
  return purged;
end;
$$;

create extension if not exists pg_cron;
-- În fiecare noapte la 03:17 (UTC). `cron.schedule` cu același nume înlocuiește jobul existent.
select cron.schedule('forma-purge-moderation', '17 3 * * *', 'select private.purge_expired_moderation()');

revoke all on function private.forget_community_member() from public, anon, authenticated;
revoke all on function private.close_moderation_case() from public, anon, authenticated;
revoke all on function private.purge_expired_moderation() from public, anon, authenticated;

-- Ștergerea contului: comentariul de la pasul 9 spunea că mesajele vin mai târziu; acum le șterge
-- triggerul de mai sus. Funcția rămâne aceeași.
comment on function public.delete_my_account() is
  'Șterge contul din token. Mesajele din Comunitate se șterg (private.forget_community_member), în afară de cele în moderare, păstrate cel mult 90 de zile de la prima raportare.';

-- Exportul: și categoria de vârstă și datele din Comunitate ------------------------------------------------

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
      ), '[]'::jsonb)
    )
  )
  into result;
  return result;
end;
$$;

revoke all on function public.export_my_data() from public, anon;
grant execute on function public.export_my_data() to authenticated;
