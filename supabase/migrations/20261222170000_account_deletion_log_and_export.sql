-- Etapa 5, pasul 9: ștergerea contului cu jurnal și exportul datelor din cont.
--
-- Ștergerea: identitatea vine doar din tokenul sesiunii (`auth.uid()`); funcția nu primește un id,
-- deci nimeni nu poate șterge contul altcuiva. În jurnal rămâne doar faptul că un cont a fost
-- șters și când: fără id, fără email. Profilul, acordurile și datele de antrenament din cont se
-- șterg odată cu utilizatorul (on delete cascade).
--
-- Mesajele din Comunitate nu există încă pe server: când vin tabelele lor, ștergerea contului le
-- șterge și pe ele, iar cele raportate și aflate în moderare se păstrează cel mult 90 de zile
-- (vezi TODO.md).

create or replace function public.delete_my_account()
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
  delete from auth.users where id = me;
  if not found then
    raise exception 'account_not_found' using errcode = 'P0002';
  end if;
  insert into private.audit_log (actor_id, action, target_user_id, details)
  values (null, 'account.deleted', null, '{}'::jsonb);
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- Exportul (dreptul de acces, GDPR): tot ce ține serverul despre contul care îl cere.
-- Pozele de progres nu ajung niciodată pe server, deci nu sunt aici.
create function public.export_my_data()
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
        'avatar', p.avatar,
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
    ), '[]'::jsonb)
  )
  into result;
  return result;
end;
$$;

revoke all on function public.export_my_data() from public, anon;
grant execute on function public.export_my_data() to authenticated;
