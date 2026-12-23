-- Sincronizarea datelor de antrenament (Etapa 5, pasul 8).
--
-- Planul (cu răspunsurile din chestionar: echipament, dureri, Forță, sex), programul săptămânii
-- (mutări, sărituri) și antrenamentele terminate sunt date de sănătate: ajung aici doar cu
-- consimțământul `health_data` în vigoare. Telefonul rămâne sursa principală; serverul ține o
-- copie, ca planul și istoricul să revină pe alt telefon.
--
-- La retragerea consimțământului, copia se șterge pe loc (trigger pe `consents`). La ștergerea
-- contului se șterge odată cu el (on delete cascade). Calendarul și pozele nu ajung pe server.

-- Consimțământul pentru datele de sănătate al utilizatorului autentificat (ultimul rând).
create function public.health_sync_allowed()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select c.granted
    from public.consents c
    where c.user_id = (select auth.uid()) and c.kind = 'health_data'
    order by c.created_at desc, c.id desc
    limit 1
  ), false)
$$;

revoke all on function public.health_sync_allowed() from public, anon;
grant execute on function public.health_sync_allowed() to authenticated;

-- Planul și programul: câte un document pe utilizator.
create table public.health_documents (
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in ('plan', 'schedule')),
  -- Versiunea formatului din aplicație (ca în fișierele de pe telefon).
  schema_version integer not null check (schema_version between 1 and 1000),
  payload jsonb not null check (jsonb_typeof(payload) = 'object' and pg_column_size(payload) <= 262144),
  updated_at timestamptz not null default now(),
  primary key (user_id, kind)
);

-- Antrenamentele terminate: câte un rând, ca să se trimită doar ce lipsește sau s-a schimbat.
create table public.workouts (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (char_length(id) between 1 and 64),
  schema_version integer not null check (schema_version between 1 and 1000),
  payload jsonb not null check (jsonb_typeof(payload) = 'object' and pg_column_size(payload) <= 65536),
  -- Amprenta conținutului, calculată de aplicație: arată ce s-a schimbat fără să citească tot.
  payload_hash text not null check (char_length(payload_hash) between 1 and 64),
  started_at timestamptz not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create trigger health_documents_touch
before update on public.health_documents
for each row execute function private.touch_updated_at();

create trigger workouts_touch
before update on public.workouts
for each row execute function private.touch_updated_at();

-- Retragerea consimțământului șterge copia de pe server.
create function private.purge_health_data()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.kind = 'health_data' and not new.granted then
    delete from public.health_documents where user_id = new.user_id;
    delete from public.workouts where user_id = new.user_id;
  end if;
  return new;
end;
$$;

create trigger consents_purge_health_data
after insert on public.consents
for each row execute function private.purge_health_data();

revoke all on function private.purge_health_data() from public, anon, authenticated;

-- Acces: doar proprietarul și doar cu consimțământul în vigoare. Ștergerea propriilor date
-- e mereu permisă.
alter table public.health_documents enable row level security;
alter table public.workouts enable row level security;

revoke all on public.health_documents, public.workouts from anon, authenticated;
grant select, insert, update, delete on public.health_documents, public.workouts to authenticated;

create policy "owner reads with consent" on public.health_documents for select to authenticated
  using ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner writes with consent" on public.health_documents for insert to authenticated
  with check ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner updates with consent" on public.health_documents for update to authenticated
  using ((select auth.uid()) = user_id and (select public.health_sync_allowed()))
  with check ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner deletes" on public.health_documents for delete to authenticated
  using ((select auth.uid()) = user_id);

create policy "owner reads with consent" on public.workouts for select to authenticated
  using ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner writes with consent" on public.workouts for insert to authenticated
  with check ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner updates with consent" on public.workouts for update to authenticated
  using ((select auth.uid()) = user_id and (select public.health_sync_allowed()))
  with check ((select auth.uid()) = user_id and (select public.health_sync_allowed()));
create policy "owner deletes" on public.workouts for delete to authenticated
  using ((select auth.uid()) = user_id);
