// Cererile de grup (pasul 11): cererea din aplicație, aprobarea și respingerea din panou (cu TOTP),
// grupurile create și răspunsul văzut în aplicație.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { KEY, URL, check, claims, finish, insert, psql, refused, req, rpc, sleep, totp } from './lib.mjs';

const run = Date.now().toString(36);
const started = psql('select now()');
async function user(tag, siruta) {
  const email = `c11-e2e-${tag.toLowerCase()}-${run}@example.com`;
  const s = await req('POST', '/auth/v1/signup', {
    email, password: 'parola-test-123',
    data: { first_name: `Test${tag}`, last_name: 'Ionescu', locality_siruta: siruta,
      consents: [{ kind: 'terms', version: 'test-1' }, { kind: 'privacy', version: 'test-1' }] },
  });
  check(`cont ${tag}`, s.status === 200, s);
  psql(`update auth.users set email_confirmed_at = now() where email = '${email}'`);
  const t = await req('POST', '/auth/v1/token?grant_type=password', { email, password: 'parola-test-123' });
  const token = t.body.access_token, id = t.body.user.id;
  const p = await req('PATCH', `/rest/v1/profiles?id=eq.${id}`, { age_group: '18_plus' }, token);
  check(`vârsta ${tag}: 18+`, p.status === 204, p);
  return { tag, email, token, id };
}

// Două zone fără grupuri și fără cereri (nu Florești, pe care o folosesc testele pgTAP).
const [s1, s2] = psql(`
  select distinct on (l.group_area_id) l.siruta from public.localities l
  where l.group_area_id <> (select group_area_id from public.localities where siruta = 57715)
    and not exists (select 1 from public.groups g where g.area_id = l.group_area_id)
    and not exists (select 1 from public.group_requests r where r.area_id = l.group_area_id)
  order by l.group_area_id, l.siruta limit 2`).split('\n').map(Number);
const areaOf = (siruta) => Number(psql(`select group_area_id from public.localities where siruta = ${siruta}`));
const area1 = areaOf(s1), area2 = areaOf(s2);

const R1 = await user('Ra', s1);
const R2 = await user('Rb', s1);
const R3 = await user('Rc', s2);
const X = await user('X', s1);
const Y = await user('Y', s1);
psql(`select private.set_role('${X.email}', 'admin')`);

// Cererea ---------------------------------------------------------------------------------------
let m = (await rpc('my_group_request', {}, R1.token)).body;
check('R1: zona fără grup, nicio cerere', m?.area_id === area1 && m.has_groups === false && m.pending_by_other === false && m.mine === null, m);
let r = await rpc('request_group', { wants_moderator: true }, R1.token);
check('R1: cere grupul, cu bifa de moderator', r.status === 200 && Number.isInteger(r.body), r);
const first = r.body;
m = (await rpc('my_group_request', {}, R1.token)).body;
check('R1: cererea în așteptare, cu bifa salvată', m?.mine?.status === 'pending' && m.mine.wants_moderator === true, m);
m = (await rpc('my_group_request', {}, R2.token)).body;
check('R2: vede „în curs de aprobare”, fără detaliile cererii', m?.pending_by_other === true && m.mine === null && !JSON.stringify(m).includes(R1.id), m);
check('R2: a doua cerere pe zonă refuzată', refused(await rpc('request_group', {}, R2.token), 'group_request_pending'));
r = await req('GET', '/rest/v1/group_requests?select=*', undefined, R2.token);
check('tabelul cererilor nu se citește direct', r.status >= 400, r);

check('R1: retrage cererea', (await rpc('withdraw_group_request', {}, R1.token)).status === 204);
check('R1: a doua retragere: group_request_not_found', refused(await rpc('withdraw_group_request', {}, R1.token), 'group_request_not_found'));
m = (await rpc('my_group_request', {}, R2.token)).body;
check('R2: după retragere, se poate cere', m?.pending_by_other === false, m);
r = await rpc('request_group', { wants_moderator: true }, R1.token);
check('R1: cere din nou', r.status === 200 && r.body !== first, r);
const rejectedId = r.body;

// Adminul: rolul și al doilea pas ----------------------------------------------------------------
check('fără rol: admin_required', refused(await rpc('admin_group_requests', {}, Y.token), 'admin_required'));
const xLogin = await req('POST', '/auth/v1/token?grant_type=password', { email: X.email, password: 'parola-test-123' });
const xAal1 = xLogin.body.access_token;
check('adminul are app_role în token, dar aal1', claims(xAal1).app_role === 'admin' && claims(xAal1).aal === 'aal1', claims(xAal1));
check('admin fără al doilea pas: admin_mfa_required', refused(await rpc('admin_group_requests', {}, xAal1), 'admin_mfa_required'));
check('admin fără al doilea pas nu aprobă', refused(await rpc('admin_approve_group_request', { request_id: rejectedId }, xAal1), 'admin_mfa_required'));

const enroll = await req('POST', '/auth/v1/factors', { factor_type: 'totp', friendly_name: 'e2e' }, xAal1);
check('adminul își adaugă TOTP', enroll.status === 200 && enroll.body?.totp?.secret, enroll.status);
const factor = enroll.body.id, secret = enroll.body.totp.secret;
const challenge = await req('POST', `/auth/v1/factors/${factor}/challenge`, {}, xAal1);
const bad = await req('POST', `/auth/v1/factors/${factor}/verify`, { challenge_id: challenge.body.id, code: '000000' === totp(secret) ? '111111' : '000000' }, xAal1);
check('cod greșit: refuzat', bad.status >= 400, bad.status);
const challenge2 = await req('POST', `/auth/v1/factors/${factor}/challenge`, {}, xAal1);
const verify = await req('POST', `/auth/v1/factors/${factor}/verify`, { challenge_id: challenge2.body.id, code: totp(secret) }, xAal1);
check('codul TOTP corect: sesiune aal2', verify.status === 200 && claims(verify.body.access_token).aal === 'aal2', verify.status);
const xAal2 = verify.body.access_token;

let list = (await rpc('admin_group_requests', {}, xAal2)).body;
const row = Array.isArray(list) ? list.find((x) => x.id === rejectedId) : null;
check('panoul: cererea în listă, cu localitatea, județul, numele scurt și bifa', row && row.area_id === area1 && row.county && row.requester_name === 'TestRa I.' && row.wants_moderator === true, row ?? list);
check('panoul: fără emailul solicitantului', !JSON.stringify(list).includes('@example.com'));
check('panoul: cererea retrasă nu e în așteptare', !list.some((x) => x.id === first));
let counts = (await rpc('admin_group_request_counts', {}, xAal2)).body;
check('panoul: cifrele de sus', counts?.pending >= 1 && 'approved_this_month' in counts && 'rejected_this_month' in counts, counts);

// Respingerea ----------------------------------------------------------------------------------
check('respingere fără motiv: reason_required', refused(await rpc('admin_reject_group_request', { request_id: rejectedId, reason: '  ' }, xAal2), 'reason_required'));
check('motiv prea lung: reason_too_long', refused(await rpc('admin_reject_group_request', { request_id: rejectedId, reason: 'x'.repeat(301) }, xAal2), 'reason_too_long'));
const reason = 'Localitatea e prea mică pentru un grup separat.';
check('respingerea cu motiv', (await rpc('admin_reject_group_request', { request_id: rejectedId, reason }, xAal2)).status === 204);
check('a doua decizie: group_request_not_pending', refused(await rpc('admin_approve_group_request', { request_id: rejectedId }, xAal2), 'group_request_not_pending'));
m = (await rpc('my_group_request', {}, R1.token)).body;
check('R1: răspunsul nevăzut, cu motivul', m?.mine?.status === 'rejected' && m.mine.reason === reason && m.mine.seen === false, m);
check('R1: marchează răspunsul văzut', (await rpc('mark_group_request_seen', {}, R1.token)).status === 204);
check('R1: văzut', (await rpc('my_group_request', {}, R1.token)).body?.mine?.seen === true);
r = await rpc('request_group', {}, R1.token);
const retry = new Date(r.body?.details ?? '');
const days = (retry - Date.now()) / 86400000;
check('R1: din nou abia după 7 zile (group_request_too_soon, cu data)', refused(r, 'group_request_too_soon') && days > 6 && days <= 7, r);

// Aprobarea -----------------------------------------------------------------------------------
r = await rpc('request_group', { wants_moderator: true }, R2.token);
check('R2: cere grupul după respingerea lui R1', r.status === 200, r);
const approvedId = r.body;
check('aprobarea', (await rpc('admin_approve_group_request', { request_id: approvedId }, xAal2)).status === 204);
const zone = (await rpc('my_community', {}, R2.token)).body;
check('cele 3 grupuri create, în ordine', JSON.stringify(zone?.groups?.map((g) => g.kind)) === '["general","beginners","home"]', zone?.groups);
m = (await rpc('my_group_request', {}, R2.token)).body;
check('R2: aprobarea nevăzută; zona are acum grupuri', m?.has_groups === true && m.mine?.status === 'approved' && m.mine.seen === false, m);
check('R2 a devenit moderator local în zona lui', psql(`select count(*) from private.local_moderators where user_id = '${R2.id}' and area_id = ${area1} and granted_by = '${X.id}'`) === '1');
check('R1 (respins) nu e moderator local', psql(`select count(*) from private.local_moderators where user_id = '${R1.id}'`) === '0');
check('cu grupul creat: group_exists', refused(await rpc('request_group', {}, Y.token), 'group_exists'));

const audit = psql(`select string_agg(action || ':' || coalesce(details->>'reason', '') || ':' || coalesce(target_user_id::text, ''), '|' order by at, id)
  from private.audit_log where at >= '${started}' and actor_id = '${X.id}'`);
check('jurnalul: respingerea cu motivul, aprobarea, moderatorul local', audit === `group_request.rejected:${reason}:|group_request.approved::|local_moderator.granted::${R2.id}`, audit);
check('jurnalul nu se șterge prin REST', (await req('DELETE', '/rest/v1/audit_log?id=gt.0', undefined, xAal2)).status >= 400);

// Ștergerea contului ---------------------------------------------------------------------------
r = await rpc('request_group', {}, R3.token);
check('R3: cerere în altă zonă', r.status === 200, r);
const r3Request = r.body;
check('R3: își șterge contul', (await rpc('delete_my_account', {}, R3.token)).status === 204);
check('cererea în așteptare a lui R3 a dispărut', psql(`select count(*) from public.group_requests where id = ${r3Request}`) === '0');
check('cererea aprobată a lui R2 rămâne', psql(`select count(*) from public.group_requests where id = ${approvedId}`) === '1');

// Curățenie: conturile, cererile și grupurile create aici (testele pgTAP numără cererile lunii).
psql(`delete from auth.users where email like 'c11-e2e-%-${run}@example.com'`);
psql(`delete from public.group_requests where area_id in (${area1}, ${area2})`);
psql(`delete from public.groups where area_id in (${area1}, ${area2})`);
check('curățenie: conturile, cererile și grupurile de test șterse',
  psql(`select (select count(*) from auth.users where email like 'c11-e2e-%-${run}@example.com') + (select count(*) from public.group_requests where area_id in (${area1}, ${area2})) + (select count(*) from public.groups where area_id in (${area1}, ${area2}))`) === '0');
finish();
