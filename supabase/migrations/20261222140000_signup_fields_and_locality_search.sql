-- Etapa 5, pasul 5: crearea contului din aplicație.
--
-- 1. Numele de familie și telefonul (opționale) vin acum tot în metadatele cererii de creare a
--    contului, ca să ajungă în profil și când contul încă nu e confirmat (până la confirmarea
--    emailului nu există sesiune, deci aplicația n-ar putea scrie profilul). Ca prenumele, se scot
--    din metadate imediat după crearea profilului (20261222130000_minimal_token.sql).
-- 2. Căutarea localităților din lista SIRUTA, fără diacritice („floresti” găsește „Florești”).

create or replace function private.strip_signup_metadata(meta jsonb)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select coalesce(meta, '{}'::jsonb) - 'first_name' - 'last_name' - 'phone' - 'locality_siruta' - 'consents'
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

  -- Câmpurile goale devin null; restul le verifică regulile tabelului `profiles`.
  insert into public.profiles (id, first_name, last_name, phone, locality_siruta)
  values (
    new.id,
    meta ->> 'first_name',
    nullif(meta ->> 'last_name', ''),
    nullif(meta ->> 'phone', ''),
    (meta ->> 'locality_siruta')::integer
  );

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

-- Căutarea localităților ----------------------------------------------------------------------

-- Fără diacritice și cu litere mici (ș și ş, ț și ţ sunt aceeași literă).
create function public.fold_ro(value text)
returns text
language sql
immutable
parallel safe
set search_path = ''
as $$
  select lower(translate(value, 'ĂÂÎȘȚŞŢăâîșțşţ', 'AAISTSTaaistst'))
$$;

-- Localitățile care se potrivesc cu [query] (cel puțin 2 litere), cele mai potrivite primele:
-- numele întreg, apoi începutul numelui, apoi începutul unui cuvânt, apoi oriunde în nume. La
-- egalitate: orașele și reședințele de comună înaintea satelor. Sectoarele Bucureștiului se găsesc
-- și după „București”.
create function public.search_localities(query text, max_results integer default 20)
returns table (
  siruta integer,
  name text,
  uat_name text,
  uat_kind public.uat_kind,
  county_name text
)
language sql
stable
set search_path = ''
as $$
  -- Textul scris nu e un tipar: %, _ și \ se caută ca atare.
  with q as (
    select replace(replace(replace(public.fold_ro(btrim(query)), '\', '\\'), '%', '\%'), '_', '\_') as term
  )
  select l.siruta, l.name, u.name, u.kind, c.name
  from q, public.localities l
  join public.uats u on u.siruta = l.uat_siruta
  join public.counties c on c.code = u.county_code
  where char_length(q.term) >= 2
    and (
      public.fold_ro(l.name) like '%' || q.term || '%'
      or (l.tip = 6 and public.fold_ro(u.name) like q.term || '%')
    )
  order by
    case
      when public.fold_ro(l.name) = q.term then 0
      when public.fold_ro(l.name) like q.term || '%' then 1
      when l.tip = 6 then 1
      when public.fold_ro(l.name) like '% ' || q.term || '%' or public.fold_ro(l.name) like '%-' || q.term || '%' then 2
      else 3
    end,
    case when l.tip in (6, 9, 17) then 0 when l.tip = 22 then 1 else 2 end,
    char_length(l.name),
    l.name,
    c.name
  limit least(greatest(coalesce(max_results, 20), 1), 50)
$$;

revoke all on function public.fold_ro(text) from public;
revoke all on function public.search_localities(text, integer) from public;
grant execute on function public.fold_ro(text) to anon, authenticated;
grant execute on function public.search_localities(text, integer) to anon, authenticated;
