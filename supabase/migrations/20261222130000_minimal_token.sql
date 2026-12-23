-- Tokenul conține doar ce trebuie: id-ul (`sub`) și rolul din aplicație (`app_role`).
--
-- Prenumele, localitatea și consimțămintele de la crearea contului nu mai ajung în token
-- (minimizarea datelor): aplicația le citește din `profiles` și `my_consents`.
--
-- Supabase cere câteva chei în orice token; ele rămân, fără date personale:
--   iss, aud, exp, iat, sub, role, aal, session_id, is_anonymous (tehnice);
--   amr (metoda și momentul autentificării, pentru MFA);
--   email și phone sunt obligatorii ca chei, deci rămân, dar goale.
-- `user_metadata` și `app_metadata` (opționale) se scot.

create or replace function private.custom_access_token_hook(event jsonb)
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
declare
  claims jsonb := coalesce(event -> 'claims', '{}'::jsonb);
  user_role private.app_role;
begin
  select r.role into user_role from private.user_roles r where r.user_id = (event ->> 'user_id')::uuid;
  claims := (claims - 'user_metadata' - 'app_metadata')
    || jsonb_build_object('email', '', 'phone', '', 'app_role', coalesce(user_role::text, 'user'));
  return jsonb_set(event, '{claims}', claims);
end;
$$;

-- Nici în contul din `auth.users` nu rămân: după ce profilul și consimțămintele sunt create,
-- cheile lor se scot din metadate (și la orice modificare ulterioară a metadatelor).

create function private.strip_signup_metadata(meta jsonb)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select coalesce(meta, '{}'::jsonb) - 'first_name' - 'locality_siruta' - 'consents'
$$;

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  item jsonb;
  accepted public.consent_kind[] := '{}';
begin
  if jsonb_typeof(meta -> 'consents') is distinct from 'array' then
    raise exception 'signup_consents_missing' using errcode = 'check_violation';
  end if;

  insert into public.profiles (id, first_name, locality_siruta)
  values (new.id, meta ->> 'first_name', (meta ->> 'locality_siruta')::integer);

  for item in select * from jsonb_array_elements(meta -> 'consents') loop
    insert into public.consents (user_id, kind, version, granted)
    values (new.id, (item ->> 'kind')::public.consent_kind, item ->> 'version', true);
    accepted := accepted || (item ->> 'kind')::public.consent_kind;
  end loop;

  if not (accepted @> array['terms', 'privacy']::public.consent_kind[]) then
    raise exception 'signup_required_consents_missing' using errcode = 'check_violation';
  end if;

  update auth.users set raw_user_meta_data = private.strip_signup_metadata(meta) where id = new.id;
  return new;
end;
$$;

-- Serverul de autentificare poate rescrie metadatele din memorie (de ex. la confirmarea
-- emailului); prenumele, localitatea și consimțămintele nu se mai întorc.
create function private.keep_signup_metadata_out()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.raw_user_meta_data := private.strip_signup_metadata(new.raw_user_meta_data);
  return new;
end;
$$;

create trigger strip_signup_metadata
before update of raw_user_meta_data on auth.users
for each row execute function private.keep_signup_metadata_out();

-- Conturile create înainte de migrare.
update auth.users
set raw_user_meta_data = private.strip_signup_metadata(raw_user_meta_data)
where raw_user_meta_data ?| array['first_name', 'locality_siruta', 'consents'];

revoke all on function private.strip_signup_metadata(jsonb) from public, anon, authenticated;
revoke all on function private.keep_signup_metadata_out() from public, anon, authenticated;
-- Triggerul rulează cu rolul serverului de autentificare (când acesta scrie metadatele).
grant execute on function private.strip_signup_metadata(jsonb) to supabase_auth_admin;
