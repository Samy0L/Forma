// Sincronizarea (pasul 8): fără acordul pentru datele de sănătate serverul refuză; cu acord,
// planul și antrenamentele se scriu peste aceleași id-uri; la retragere copia din cont se șterge.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { check, confirmedUser, currentConsents, finish, psql, req, runId } from './lib.mjs';

const { token, id } = await confirmedUser(`sync-e2e-${runId}@forma.invalid`);
const [{ version: healthVersion }] = await currentConsents(['health_data']);
const merge = 'resolution=merge-duplicates';
const putWorkout = (hash) =>
  req('POST', '/rest/v1/workouts?on_conflict=user_id,id', [{ user_id: id, id: 'w1', schema_version: 1,
    payload: { kg: 12.0 }, payload_hash: hash, started_at: '2026-12-14T16:00:00Z' }], token, { Prefer: merge });
const putPlan = (payload) =>
  req('POST', '/rest/v1/health_documents?on_conflict=user_id,kind', { user_id: id, kind: 'plan', schema_version: 5, payload }, token, { Prefer: merge });
const putDay = (hash) =>
  req('POST', '/rest/v1/nutrition_days?on_conflict=user_id,day', [{ user_id: id, day: '2026-12-18', schema_version: 1,
    payload: { kcal: 612 }, payload_hash: hash }], token, { Prefer: merge });
const consent = (granted) =>
  req('POST', '/rest/v1/consents', [{ user_id: id, kind: 'health_data', version: healthVersion, granted }], token);

let r = await putWorkout('h1');
check('fără acord: antrenamentul e refuzat', r.status === 401 || r.status === 403, r);
r = await putDay('n1');
check('fără acord: jurnalul de nutriție e refuzat', r.status === 401 || r.status === 403, r);
r = await consent(true);
check('acordul pentru datele de sănătate', r.status === 201, r);
r = await putWorkout('h1');
check('cu acord: antrenamentul se scrie', r.status === 200 || r.status === 201, r);
r = await putWorkout('h2');
check('același id: se scrie peste', r.status === 200 || r.status === 201, r);
check('planul', [200, 201].includes((await putPlan({ a: 1 })).status));
check('planul, a doua oară', [200, 201].includes((await putPlan({ a: 2 })).status));
r = await req('GET', '/rest/v1/workouts?select=id,payload_hash,payload', undefined, token);
check('antrenamentele citite înapoi', r.status === 200 && JSON.stringify(r.body) === JSON.stringify([{ id: 'w1', payload_hash: 'h2', payload: { kg: 12.0 } }]), r);
r = await req('GET', '/rest/v1/health_documents?select=kind,schema_version,payload', undefined, token);
check('planul citit înapoi', r.status === 200 && JSON.stringify(r.body) === JSON.stringify([{ kind: 'plan', schema_version: 5, payload: { a: 2 } }]), r);
check('ziua din jurnal', [200, 201].includes((await putDay('n1')).status));
check('ziua din jurnal, a doua oară', [200, 201].includes((await putDay('n2')).status));
check('datele de nutriție', [200, 201].includes((await req('POST', '/rest/v1/health_documents?on_conflict=user_id,kind',
  { user_id: id, kind: 'nutrition', schema_version: 1, payload: { enabled: true } }, token, { Prefer: merge })).status));
r = await req('GET', '/rest/v1/nutrition_days?select=day,payload_hash&order=day&limit=1000&offset=0', undefined, token);
check('zilele citite înapoi', r.status === 200 && JSON.stringify(r.body) === JSON.stringify([{ day: '2026-12-18', payload_hash: 'n2' }]), r);
r = await req('GET', '/rest/v1/nutrition_days?select=day&order=day&limit=1000&offset=1', undefined, token);
check('pagina de după ultima zi: goală, nu o eroare', r.status === 200 && r.body.length === 0, r);
r = await req('GET', '/rest/v1/nutrition_days?select=day');
check('fără cont: nicio zi', r.status !== 200 || r.body.length === 0, r);
// „Șterge datele de nutriție”: doar ele; planul și antrenamentul rămân.
r = await req('GET', '/rest/v1/nutrition_deletions?select=deleted_at', undefined, token);
check('nicio ștergere încă', r.status === 200 && r.body.length === 0, r);
r = await req('POST', '/rest/v1/rpc/delete_my_nutrition', {});
check('fără cont: ștergerea e refuzată', r.status === 401 || r.status === 403, r);
r = await req('POST', '/rest/v1/rpc/delete_my_nutrition', {}, token);
const deletedAt = r.body;
check('ștergerea întoarce momentul', r.status === 200 && !Number.isNaN(Date.parse(deletedAt)), r);
r = await req('GET', '/rest/v1/nutrition_deletions?select=deleted_at', undefined, token);
check('și telefoanele citesc același moment', r.status === 200 && Date.parse(r.body[0]?.deleted_at) === Date.parse(deletedAt), r);
check('jurnalul și datele de nutriție au plecat; planul și antrenamentul rămân',
  psql(`select (select count(*) from public.nutrition_days where user_id = '${id}') || ','
    || (select string_agg(kind, ' ') from public.health_documents where user_id = '${id}') || ','
    || (select count(*) from public.workouts where user_id = '${id}')`) === '0,plan,1');
check('după ștergere, o zi nouă se scrie', [200, 201].includes((await putDay('n3')).status));
r = await req('POST', '/rest/v1/rpc/nu_exista', {}, token);
check('o funcție care lipsește: PGRST202 (aplicația șterge doar de pe telefon)', r.status === 404 && r.body?.code === 'PGRST202', r);
r = await req('GET', '/rest/v1/nu_exista?select=day', undefined, token);
check('o tabelă care lipsește: PGRST205 (aplicația sare peste ea)', r.status === 404 && r.body?.code === 'PGRST205', r);
r = await req('GET', '/rest/v1/workouts?select=id');
check('fără cont: nimic', r.status !== 200 || r.body.length === 0, r);
r = await consent(false);
check('acordul retras', r.status === 201, r);
check('după retragere, copia din cont e ștearsă',
  psql(`select (select count(*) from public.workouts where user_id = '${id}') + (select count(*) from public.health_documents where user_id = '${id}')
    + (select count(*) from public.nutrition_days where user_id = '${id}')`) === '0');

psql(`delete from auth.users where id = '${id}'`);
check('curățenie: contul de test șters', psql(`select count(*) from auth.users where id = '${id}'`) === '0');
finish();
