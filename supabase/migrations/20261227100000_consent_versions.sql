-- Forma, Etapa 7: acordurile de prelucrare sunt legate de versiunea textului.
--
-- Hotărârea utilizatorului (24.12.2026): la „Statistici anonime” și „Recunoaștere aparate în cloud”,
-- un „da” e valabil doar pentru versiunea textului la care s-a dat. Când se publică o versiune nouă
-- (alt furnizor, altă regiune, alte date), aplicația cere din nou acordul, iar până atunci prelucrarea
-- rămâne oprită. Pentru Termeni și Politică rămâne hotărârea din LANSARE.md §3 (fără o nouă acceptare).
--
-- - `my_consents` primește coloana `is_current`: ultimul răspuns e dat pentru versiunea în vigoare.
--   Aplicația o citește și tratează un „da” vechi la cele două acorduri ca „fără acord”.
-- - `begin_equipment_recognition()` cere „da” pentru versiunea în vigoare a textului
--   `equipment_recognition`; altfel `recognition_consent_required` (403 în funcție), fără să numere.
--   Statisticile anonime se opresc în aplicație (nu trec prin server).

create or replace view public.my_consents
with (security_invoker = true) as
select distinct on (c.kind) c.kind, c.version, c.granted, c.created_at,
  coalesce(c.version = d.version, false) as is_current
from public.consents c
left join public.current_legal_documents d on d.kind = c.kind
where c.user_id = (select auth.uid())
order by c.kind, c.created_at desc, c.id desc;

comment on view public.my_consents is
  'Ultimul răspuns al contului la fiecare acord; is_current = dat pentru versiunea în vigoare a textului.';

create or replace function public.begin_equipment_recognition()
returns integer
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  daily_limit constant integer := 30;
  me uuid := (select auth.uid());
  today date := (now() at time zone 'Europe/Bucharest')::date;
  consented boolean;
  used integer;
begin
  if me is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;

  -- Ultimul răspuns, și doar dacă e dat pentru textul în vigoare.
  select c.granted and c.version = private.current_document_version('equipment_recognition')
  into consented
  from public.consents c
  where c.user_id = me and c.kind = 'equipment_recognition'
  order by c.created_at desc, c.id desc
  limit 1;
  if consented is not true then
    raise exception 'recognition_consent_required' using errcode = 'P0001';
  end if;

  insert into private.equipment_recognition_usage as u (user_id, day, scans)
  values (me, today, 1)
  on conflict (user_id, day) do update set scans = u.scans + 1
    where u.scans < daily_limit
  returning u.scans into used;
  if used is null then
    raise exception 'recognition_daily_limit' using errcode = 'P0001';
  end if;

  delete from private.equipment_recognition_usage u where u.user_id = me and u.day < today - 1;
  return daily_limit - used;
end;
$$;

comment on function public.begin_equipment_recognition() is
  'Chemată de funcția recognize-equipment înainte de model: sesiune, acord pentru textul în vigoare, cel mult 30 de scanări pe zi. Întoarce câte rămân.';
