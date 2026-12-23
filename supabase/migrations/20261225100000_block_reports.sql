-- Etapa 6, pasul 6C: blocarea pornită dintr-un mesaj îl trimite și la moderare.
--
-- Apple cere ca blocarea unui utilizator abuziv să anunțe și moderatorii. „Blochează” dintr-un mesaj
-- devine `block_message_author(message_id)`: în aceeași tranzacție, o raportare a mesajului cu motivul
-- nou `blocked`, apoi blocarea autorului.
--
-- - Funcția rulează cu drepturile utilizatorului: regulile RLS de la raportare și blocare se aplică la
--   fel (doar un mesaj pe care îl vede, din zona lui; un cont suspendat nu vede nimic).
-- - Raportarea se numără la pragul de 3 ca oricare alta (doar de la conturi mai vechi de 7 zile).
--   Indexul unic (mesaj, persoană) face ca raportare + blocare să conteze o singură dată.
-- - Motivul `blocked` e rezervat funcției, ca `word_filter` serverului: o raportare directă cu el e
--   refuzată.
-- - Blocarea din „Persoane blocate” și deblocarea rămân ca înainte (tabelul `blocks`).

alter type public.report_reason add value if not exists 'blocked';

-- Ca la pasul 10, plus motivul rezervat `blocked`.
create or replace function private.check_new_report()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.status := 'open';
  new.closed_at := null;
  if new.reporter_id is null then
    -- Doar serverul raportează fără autor (filtrul de cuvinte).
    return new;
  end if;
  if new.reason = 'word_filter' then
    raise exception 'report_reason_reserved' using errcode = 'check_violation';
  end if;
  -- Semnalul e pus doar de `block_message_author`, doar în tranzacția ei.
  if new.reason = 'blocked' and coalesce(current_setting('forma.block_report', true), '') <> 'on' then
    raise exception 'report_reason_reserved' using errcode = 'check_violation';
  end if;
  if exists (select 1 from public.messages m where m.id = new.message_id and m.author_id = new.reporter_id) then
    raise exception 'report_own_message' using errcode = 'check_violation';
  end if;
  new.counts_for_hiding := not private.is_new_account(new.reporter_id);
  return new;
end;
$$;

-- „Blochează pe …” dintr-un mesaj: raportarea mesajului (`blocked`), apoi blocarea autorului.
-- Un mesaj deja raportat de aceeași persoană nu primește a doua raportare.
create function public.block_message_author(message_id uuid)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
-- `on conflict (message_id, …)` numește coloana, nu parametrul.
#variable_conflict use_column
declare
  me uuid := (select auth.uid());
  author uuid;
begin
  if me is null then
    raise exception 'not_authenticated' using errcode = '42501';
  end if;
  -- Regula „members read”: doar un mesaj pe care utilizatorul îl vede acum.
  select m.author_id into author from public.messages m where m.id = block_message_author.message_id;
  if not found then
    raise exception 'message_not_found' using errcode = 'P0002';
  end if;
  if author is null then
    raise exception 'message_author_deleted' using errcode = 'check_violation';
  end if;
  if author = me then
    raise exception 'block_own_message' using errcode = 'check_violation';
  end if;

  perform set_config('forma.block_report', 'on', true);
  insert into public.message_reports (message_id, reason)
  values (block_message_author.message_id, 'blocked')
  on conflict (message_id, reporter_id) where reporter_id is not null do nothing;
  perform set_config('forma.block_report', 'off', true);

  insert into public.blocks (blocked_id) values (author)
  on conflict (blocker_id, blocked_id) do nothing;
end;
$$;

revoke all on function public.block_message_author(uuid) from public, anon;
grant execute on function public.block_message_author(uuid) to authenticated;
revoke all on function private.check_new_report() from public, anon, authenticated;
