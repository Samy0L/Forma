// Ștergerea contului și exportul (pasul 9): exportul are doar datele contului care îl cere; ștergerea
// pleacă doar din token, șterge tot ce ține de cont și lasă în jurnal doar faptul că un cont a fost
// șters, fără id sau email.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { check, confirmedUser, currentConsents, finish, psql, req, rpc, runId } from './lib.mjs';

const [{ version: healthVersion }] = await currentConsents(['health_data']);
const A = await confirmedUser(`del-e2e-a-${runId}@forma.invalid`);
const B = await confirmedUser(`del-e2e-b-${runId}@forma.invalid`);
for (const { token, id } of [A, B]) {
  await req('POST', '/rest/v1/consents', [{ user_id: id, kind: 'health_data', version: healthVersion, granted: true }], token);
  await req('POST', '/rest/v1/health_documents', { user_id: id, kind: 'plan', schema_version: 5, payload: { who: id } }, token);
  await req('POST', '/rest/v1/workouts', [{ user_id: id, id: `w-${id.slice(0, 4)}`, schema_version: 1, payload: { kg: 12.5 },
    payload_hash: 'h', started_at: '2026-12-14T16:00:00Z' }], token);
  await req('POST', '/rest/v1/nutrition_days', [{ user_id: id, day: '2026-12-14', schema_version: 1, payload: { who: id }, payload_hash: 'h' }], token);
}

let r = await rpc('export_my_data', {}, A.token);
const data = r.body;
check('exportul lui A: un obiect', r.status === 200 && data && typeof data === 'object', r);
check('exportul: emailul și localitatea', data?.profile?.email === A.email && data?.profile?.locality?.name === 'Cluj-Napoca', data?.profile);
check('exportul: cele 3 acorduri, cu versiunea',
  JSON.stringify((data?.consents ?? []).map((c) => c.kind)) === JSON.stringify(['terms', 'privacy', 'health_data']), data?.consents);
check('exportul: doar planul lui A', JSON.stringify(data?.plan?.data) === JSON.stringify({ who: A.id }), data?.plan);
check('exportul: doar antrenamentul lui A', JSON.stringify((data?.workouts ?? []).map((w) => w.id)) === JSON.stringify([`w-${A.id.slice(0, 4)}`]), data?.workouts);
check('exportul: doar jurnalul de nutriție al lui A', JSON.stringify((data?.nutrition?.days ?? []).map((d) => d.data)) === JSON.stringify([{ who: A.id }]), data?.nutrition);
check('exportul: fără id-uri interne', !('id' in (data?.profile ?? {})) && !JSON.stringify(data ?? {}).includes('user_id'));
check('exportul fără cont: refuzat', [401, 403].includes((await rpc('export_my_data', {})).status));
check('ștergerea fără cont: refuzată', [401, 403].includes((await rpc('delete_my_account', {})).status));
r = await rpc('delete_my_account', { id: B.id }, A.token);
check('ștergerea cu un id dat: funcția nu există', r.status === 400 || r.status === 404, r);

r = await req('POST', '/auth/v1/token?grant_type=password', { email: A.email, password: 'parola-rea-000' });
check('„Confirm cu parola”, parola greșită: invalid_credentials', r.status === 400 && r.body?.error_code === 'invalid_credentials', r.body);
r = await req('POST', '/auth/v1/token?grant_type=password', { email: A.email, password: 'parola-test-123' });
check('„Confirm cu parola”, parola bună: același cont', r.status === 200 && r.body?.user?.id === A.id, r.status);

const logged = () => Number(psql("select count(*) from private.audit_log where action = 'account.deleted'"));
const before = logged();
r = await rpc('delete_my_account', {}, A.token);
check('A își șterge contul', r.status === 200 || r.status === 204, r);
check('A nu mai există', psql(`select count(*) from auth.users where id = '${A.id}'`) === '0');
check('datele lui A au dispărut', psql(`select (select count(*) from public.profiles where id = '${A.id}')
  + (select count(*) from public.consents where user_id = '${A.id}') + (select count(*) from public.health_documents where user_id = '${A.id}')
  + (select count(*) from public.workouts where user_id = '${A.id}') + (select count(*) from public.nutrition_days where user_id = '${A.id}')`) === '0');
const keptB = psql(`select (select count(*) from public.profiles where id = '${B.id}') || ',' || (select count(*) from public.consents where user_id = '${B.id}')
  || ',' || (select count(*) from public.health_documents where user_id = '${B.id}') || ',' || (select count(*) from public.workouts where user_id = '${B.id}')
  || ',' || (select count(*) from public.nutrition_days where user_id = '${B.id}')`);
check('B e neatins (profil, 3 acorduri, plan, antrenament, o zi de nutriție)', keptB === '1,3,1,1,1', keptB);
check('jurnalul: un rând nou', logged() === before + 1);
const row = psql("select coalesce(actor_id::text, 'null') || '|' || coalesce(target_user_id::text, 'null') || '|' || details::text from private.audit_log where action = 'account.deleted' order by id desc limit 1");
check('jurnalul: fără id, fără email, fără detalii', row === 'null|null|{}', row);
check('emailul și id-ul nu apar în jurnal', psql(`select count(*) from private.audit_log where details::text like '%${A.email}%' or details::text like '%${A.id}%'`) === '0');
r = await rpc('delete_my_account', {}, A.token);
check('a doua ștergere cu tokenul vechi: eroare', r.status >= 400, r);

psql(`delete from auth.users where id = '${B.id}'`);
check('curățenie: contul B șters', psql(`select count(*) from auth.users where id = '${B.id}'`) === '0');
finish();
