-- Forma, Etapa 5, pasul 2: profilurile, documentele legale, consimțămintele și rolurile.
--
-- Reguli:
-- - fiecare își vede și își modifică doar profilul lui; emailul stă în auth.users, telefonul și
--   numele de familie nu se văd de alții (profilul public se deschide la pasul cu grupurile);
-- - consimțămintele sunt un jurnal: fiecare acordare sau retragere e un rând nou, cu data
--   serverului și versiunea documentului în vigoare; nu se modifică și nu se șterg;
-- - rolurile (moderator, admin) se dau doar din consola Supabase (private.set_role), ajung în
--   token prin funcția de autentificare și orice schimbare se scrie în jurnal.

-- Documentele legale și consimțămintele -------------------------------------------------------

create type public.consent_kind as enum ('terms', 'privacy', 'health_data', 'analytics', 'marketing');

-- O versiune a unui document (Termeni, Politica de confidențialitate) sau a textului unui
-- consimțământ. Versiunea în vigoare e ultima publicată. Se adaugă doar din consolă.
create table public.legal_documents (
  kind public.consent_kind not null,
  version text not null check (version ~ '^[0-9A-Za-z.-]{1,20}$'),
  url text not null check (url ~ '^https://[^\s]+$'),
  published_at timestamptz not null default now(),
  primary key (kind, version)
);

create view public.current_legal_documents
with (security_invoker = true) as
select distinct on (kind) kind, version, url, published_at
from public.legal_documents
where published_at <= now()
order by kind, published_at desc;

-- Versiunea în vigoare a unui document; null dacă nu e publicat încă.
create function private.current_document_version(doc public.consent_kind)
returns text
language sql
stable
set search_path = ''
as $$
  select version
  from public.legal_documents
  where kind = doc and published_at <= now()
  order by published_at desc
  limit 1
$$;

-- Termenii și Politica nu se pot retrage: fără ele contul se șterge (pasul cu ștergerea).
create function private.is_required_consent(kind public.consent_kind)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select kind in ('terms', 'privacy')
$$;

create table public.consents (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  kind public.consent_kind not null,
  version text not null,
  granted boolean not null,
  created_at timestamptz not null default now(),
  foreign key (kind, version) references public.legal_documents (kind, version)
);
create index consents_user_kind_idx on public.consents (user_id, kind, created_at desc, id desc);

-- Data e mereu cea a serverului, iar versiunea trebuie să fie cea în vigoare.
create function private.check_consent()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.created_at := now();
  if new.version is distinct from private.current_document_version(new.kind) then
    raise exception 'consent_version_not_current' using errcode = 'check_violation',
      detail = format('%s: versiunea în vigoare e %s', new.kind, private.current_document_version(new.kind));
  end if;
  if not new.granted and private.is_required_consent(new.kind) then
    raise exception 'consent_required' using errcode = 'check_violation',
      detail = format('%s nu se poate retrage; contul se poate șterge', new.kind);
  end if;
  return new;
end;
$$;

create trigger consents_check
before insert on public.consents
for each row execute function private.check_consent();

create function private.forbid_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception '% nu se modifică și nu se șterge', tg_table_name using errcode = 'insufficient_privilege';
end;
$$;

create trigger consents_append_only
before update or delete on public.consents
for each row
-- Ștergerea contului (on delete cascade) rămâne posibilă.
when (pg_trigger_depth() = 0)
execute function private.forbid_change();

-- Starea actuală: ultimul rând pentru fiecare fel de consimțământ.
create view public.my_consents
with (security_invoker = true) as
select distinct on (kind) kind, version, granted, created_at
from public.consents
where user_id = (select auth.uid())
order by kind, created_at desc, id desc;

-- Profilul ------------------------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  first_name text not null,
  last_name text,
  -- Doar inițiala numelui de familie apare în profilul public.
  last_initial text generated always as (upper(left(last_name, 1))) stored,
  -- Format internațional (+40722123456); telefonul normalizează aplicația.
  phone text check (phone ~ '^\+[1-9][0-9]{7,14}$'),
  locality_siruta integer not null references public.localities (siruta),
  -- Din setul predefinit; lista finală vine odată cu designul avatarelor.
  avatar text not null default 'initials-1' check (avatar ~ '^[a-z]+-[0-9]{1,2}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint first_name_valid check (
    first_name = btrim(first_name)
    and char_length(first_name) between 1 and 40
    and first_name ~ '^[[:alpha:]][[:alpha:] ''.-]*$'
  ),
  constraint last_name_valid check (
    last_name is null or (
      last_name = btrim(last_name)
      and char_length(last_name) between 1 and 40
      and last_name ~ '^[[:alpha:]][[:alpha:] ''.-]*$'
    )
  )
);
create index profiles_locality_siruta_idx on public.profiles (locality_siruta);

create function private.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_touch
before update on public.profiles
for each row execute function private.touch_updated_at();

-- Contul nou: profilul și consimțămintele din formularul de creare a contului, trimise de
-- aplicație în metadatele cererii (`signUp(data: {...})`):
--   first_name, locality_siruta, consents: [{"kind": "terms", "version": "1.0"}, ...]
-- Numele de familie și telefonul se completează după, din Profil (nu ajung în metadate,
-- deci nici în token). Fără Termeni și Politică acceptate, contul nu se creează.
create function private.handle_new_user()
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
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function private.handle_new_user();

-- Rolurile și jurnalul -------------------------------------------------------------------------

create type private.app_role as enum ('moderator', 'admin');

-- Fără rând = utilizator obișnuit. Doar în schema privată: nu se vede și nu se schimbă prin API.
create table private.user_roles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  role private.app_role not null,
  granted_at timestamptz not null default now()
);

-- Jurnalul acțiunilor de administrare. Nimeni nu-l poate modifica sau șterge; adminii îl vor
-- citi prin funcțiile de pe server (pasul cu panoul de administrare).
create table private.audit_log (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  -- Cine a făcut acțiunea; null = din consola Supabase.
  actor_id uuid,
  action text not null check (action <> ''),
  target_user_id uuid,
  details jsonb not null default '{}'::jsonb
);

create trigger audit_log_append_only
before update or delete on private.audit_log
for each row execute function private.forbid_change();

-- Dă sau ia un rol. Se rulează doar din SQL Editor (consola Supabase), cu emailul scris acolo:
--   select private.set_role('emailul@tau.ro', 'admin');
--   select private.set_role('emailul@tau.ro', null);   -- înapoi la utilizator obișnuit
-- Rolul nou ajunge în token la următoarea reîmprospătare (cel mult o oră).
create function private.set_role(target_email text, new_role private.app_role)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  target uuid;
begin
  select id into target from auth.users where lower(email) = lower(btrim(target_email));
  if target is null then
    raise exception 'Nu există un cont cu emailul %', target_email;
  end if;
  if new_role is null then
    delete from private.user_roles where user_id = target;
  else
    insert into private.user_roles (user_id, role) values (target, new_role)
    on conflict (user_id) do update set role = excluded.role, granted_at = now();
  end if;
  insert into private.audit_log (actor_id, action, target_user_id, details)
  values (auth.uid(), 'role.set', target, jsonb_build_object('role', new_role));
end;
$$;

-- Funcția de autentificare (Custom Access Token Hook): pune rolul în token, ca `app_role`
-- (user / moderator / admin). Pe proiectul din cloud se activează din Authentication → Hooks.
-- Aplicația folosește rolul din token doar pentru afișare; funcțiile de pe server verifică
-- tabelul, fiindcă tokenul poate fi vechi de până la o oră.
create function private.custom_access_token_hook(event jsonb)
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
  claims := jsonb_set(claims, '{app_role}', to_jsonb(coalesce(user_role::text, 'user')));
  return jsonb_set(event, '{claims}', claims);
end;
$$;

-- Drepturi -------------------------------------------------------------------------------------

alter table public.legal_documents enable row level security;
alter table public.consents enable row level security;
alter table public.profiles enable row level security;

revoke all on public.legal_documents, public.consents, public.profiles from anon, authenticated;
revoke all on public.current_legal_documents, public.my_consents from anon, authenticated;

-- Documentele se citesc și înainte de cont (ecranul de consimțăminte).
grant select on public.legal_documents, public.current_legal_documents to anon, authenticated;
create policy "public read" on public.legal_documents for select to anon, authenticated using (true);

grant select, insert on public.consents to authenticated;
grant select on public.my_consents to authenticated;
create policy "owner reads" on public.consents for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "owner records" on public.consents for insert to authenticated
  with check ((select auth.uid()) = user_id);

-- Profilul se creează doar la crearea contului și se șterge odată cu contul.
grant select on public.profiles to authenticated;
grant update (first_name, last_name, phone, locality_siruta, avatar) on public.profiles to authenticated;
create policy "owner reads" on public.profiles for select to authenticated
  using ((select auth.uid()) = id);
create policy "owner updates" on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Funcțiile interne nu se pot apela prin API; rolul serviciului de autentificare citește doar
-- rolurile, pentru token.
revoke all on all functions in schema private from public, anon, authenticated;
grant usage on schema private to supabase_auth_admin;
grant execute on function private.custom_access_token_hook(jsonb) to supabase_auth_admin;
grant select on private.user_roles to supabase_auth_admin;
