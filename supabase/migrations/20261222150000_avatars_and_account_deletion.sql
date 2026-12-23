-- Etapa 5, pasul 6: avatarele din Avatar.dc.html și ștergerea propriului cont din Profil.

-- Avatarele: 9 siluete și 3 cu inițiale (`silhouette-1` … `silhouette-9`, `initials-1` …
-- `initials-3`), în ordinea din design. Implicit rămâne `initials-1` (inițialele pe lime).
alter table public.profiles drop constraint profiles_avatar_check;
alter table public.profiles add constraint avatar_valid
  check (avatar ~ '^(silhouette-[1-9]|initials-[1-3])$');

-- „Șterge contul”: fiecare își poate șterge doar contul lui. Profilul și acordurile se șterg
-- odată cu el (on delete cascade). Funcția rulează cu drepturile proprietarului, fiindcă
-- `auth.users` nu se poate atinge prin API.
create function public.delete_my_account()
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
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
