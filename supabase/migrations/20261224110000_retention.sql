-- Etapa 5, pasul 16 (A): cât păstrează serverul jurnalul, suspendările încheiate și conturile
-- neconfirmate. Un job zilnic (pg_cron, `forma-retention`) șterge:
-- - intrările din jurnalul de administrare mai vechi de 2 ani;
-- - suspendările încheiate (ridicate sau expirate) la 2 ani de la final; cele active, inclusiv cele
--   definitive, nu se ating;
-- - conturile neconfirmate a căror creare și al căror ultim email de confirmare au mai mult de
--   7 zile (profilul și acordurile pleacă odată cu ele, prin `on delete cascade`). Un cont confirmat
--   nu e atins niciodată. Aplicația consideră contul șters după 8 zile (o zi în plus pentru job).
--
-- Jurnalul rămâne „doar adăugare”: ștergerea e permisă numai funcției de curățare, printr-un semnal
-- pe care îl setează ea, doar în tranzacția ei, și numai pentru intrările mai vechi de 2 ani. Când
-- a șters ceva, curățarea scrie în jurnal o singură intrare, doar cu numerele.

-- Paza jurnalului: înlocuiește `forbid_change` doar pentru `private.audit_log`.
create function private.guard_audit_log()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'DELETE'
    and current_setting('forma.retention_purge', true) = 'on'
    and old.at < now() - interval '2 years' then
    return old;
  end if;
  raise exception '% nu se modifică și nu se șterge', tg_table_name using errcode = 'insufficient_privilege';
end;
$$;

drop trigger audit_log_append_only on private.audit_log;
create trigger audit_log_append_only
before update or delete on private.audit_log
for each row execute function private.guard_audit_log();

create index audit_log_at_idx on private.audit_log (at);

-- Curățarea -------------------------------------------------------------------------------------------------

create function private.purge_retention()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  log_rows integer;
  suspension_rows integer;
  account_rows integer;
  result jsonb;
begin
  -- Semnalul ține doar până la finalul tranzacției.
  perform set_config('forma.retention_purge', 'on', true);
  delete from private.audit_log l where l.at < now() - interval '2 years';
  get diagnostics log_rows = row_count;
  perform set_config('forma.retention_purge', 'off', true);

  delete from private.suspensions s
  where coalesce(s.lifted_at, s.ends_at) < now() - interval '2 years';
  get diagnostics suspension_rows = row_count;

  delete from auth.users u
  where u.email_confirmed_at is null
    and u.created_at < now() - interval '7 days'
    and coalesce(u.confirmation_sent_at, u.created_at) < now() - interval '7 days';
  get diagnostics account_rows = row_count;

  result := jsonb_build_object(
    'audit_log', log_rows,
    'suspensions', suspension_rows,
    'unconfirmed_accounts', account_rows
  );
  if log_rows + suspension_rows + account_rows > 0 then
    insert into private.audit_log (actor_id, action, target_user_id, details)
    values (null, 'retention.purged', null, result);
  end if;
  return result;
end;
$$;

revoke all on function private.guard_audit_log() from public, anon, authenticated;
revoke all on function private.purge_retention() from public, anon, authenticated;

comment on function private.purge_retention() is
  'Jobul zilnic forma-retention: jurnalul > 2 ani, suspendările încheiate de > 2 ani, conturile neconfirmate > 7 zile.';

-- În fiecare noapte la 03:47 (UTC), după `forma-purge-moderation` (03:17).
select cron.schedule('forma-retention', '47 3 * * *', 'select private.purge_retention()');
