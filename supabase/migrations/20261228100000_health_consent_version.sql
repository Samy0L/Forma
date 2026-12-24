-- Forma, Etapa 8: și acordul pentru datele de sănătate e legat de versiunea textului.
--
-- Hotărârea utilizatorului (24.12.2026): la „Datele de sănătate în cont” și „Noutăți prin notificări”
-- se aplică aceeași regulă ca la statistici și recunoaștere: un „da” e valabil doar pentru versiunea
-- textului la care s-a dat (`my_consents.is_current`, migrarea 20261227100000).
--
-- Aici, partea de server pentru datele de sănătate: `health_sync_allowed()` (folosită de politicile
-- RLS pe `health_documents` și `workouts`) cere „da” pentru versiunea în vigoare. Cu un „da” vechi,
-- sincronizarea se oprește până la un răspuns nou:
-- - copia din cont NU se șterge (doar un „nu” o șterge, prin `purge_health_data`), dar nici nu se
--   mai citește sau scrie din aplicație; rămâne în „Exportă datele mele” și pleacă odată cu contul;
-- - datele de pe telefon rămân.
-- Noutățile nu trec prin server (nu se trimit încă); regula lor e doar în aplicație.

create or replace function public.health_sync_allowed()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select c.granted and c.version = private.current_document_version('health_data')
    from public.consents c
    where c.user_id = (select auth.uid()) and c.kind = 'health_data'
    order by c.created_at desc, c.id desc
    limit 1
  ), false)
$$;

comment on function public.health_sync_allowed() is
  'Sincronizarea datelor de sănătate e permisă: ultimul răspuns e „da”, dat pentru versiunea în vigoare a textului.';
