-- Forma, Etapa 5, pasul 2: localitățile din SIRUTA și zonele de grup.
--
-- Datele (județe, UAT-uri, localități) vin din migrarea următoare, generată de
-- tool/siruta/build_siruta.py. Sunt date publice: oricine le poate citi, nimeni nu le
-- poate modifica prin API.

-- Schema „private” nu e expusă prin API (doar `public` și `graphql_public` sunt):
-- aici stau rolurile, jurnalul și funcțiile interne.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create type public.uat_kind as enum ('municipiu', 'oras', 'comuna');

-- Județele și Municipiul București (nivelul 1 din SIRUTA).
create table public.counties (
  code smallint primary key,
  siruta integer not null unique,
  name text not null check (name <> '')
);

-- Unitățile administrativ-teritoriale (nivelul 2): municipii, orașe, comune.
create table public.uats (
  siruta integer primary key,
  county_code smallint not null references public.counties (code),
  name text not null check (name <> ''),
  kind public.uat_kind not null
);
create index uats_county_code_idx on public.uats (county_code);

-- Zona unui grup din Comunitate. Implicit, un UAT cu toate satele lui; în București, un sector.
-- Un admin poate împărți mai târziu o zonă mare (de ex. un oraș pe cartiere): zonele noi au
-- `parent_id` = zona împărțită și nu au `source_siruta`. Cum alege utilizatorul subzona se
-- decide la pasul cu grupurile.
create table public.group_areas (
  id bigint generated always as identity primary key,
  county_code smallint not null references public.counties (code),
  name text not null check (name <> ''),
  -- UAT-ul sau sectorul din care s-a făcut zona; null la zonele create de un admin.
  source_siruta integer unique,
  parent_id bigint references public.group_areas (id),
  created_at timestamptz not null default now(),
  check (parent_id is null or source_siruta is null)
);
create index group_areas_parent_id_idx on public.group_areas (parent_id);

-- Localitățile (nivelul 3): orașe, sate, sectoarele Bucureștiului.
create table public.localities (
  siruta integer primary key,
  uat_siruta integer not null references public.uats (siruta),
  name text not null check (name <> ''),
  -- Tipul din legenda SIRUTA (6 = sector al Bucureștiului).
  tip smallint not null,
  -- Devine obligatoriu la finalul migrării cu date.
  group_area_id bigint references public.group_areas (id)
);
create index localities_uat_siruta_idx on public.localities (uat_siruta);
create index localities_group_area_id_idx on public.localities (group_area_id);

-- Acces: doar citire, pentru oricine (și înainte de cont, la alegerea localității).
-- Proiectele Supabase dau implicit toate drepturile rolurilor API; le scoatem explicit.
do $$
declare
  t text;
begin
  foreach t in array array['counties', 'uats', 'group_areas', 'localities'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
    execute format('grant select on public.%I to anon, authenticated', t);
    execute format('create policy "public read" on public.%I for select to anon, authenticated using (true)', t);
  end loop;
end;
$$;
