// Moderatorii locali (pasul 12): rolul dat din panou, lista „De verificat”, ascunderea și
// restabilirea, limitele zonei.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { KEY, URL, check, claims, finish, insert, psql, refused, req, rpc, sleep, totp } from './lib.mjs';

const run = Date.now().toString(36);
const started = psql('select now()');
async function user(tag, siruta) {
  const email = `c12-e2e-${tag.toLowerCase()}-${run}@example.com`;
  const s = await req('POST', '/auth/v1/signup', {
    email, password: 'parola-test-123',
    data: { first_name: `Test${tag}`, last_name: 'Ionescu', locality_siruta: siruta,
      consents: [{ kind: 'terms', version: 'test-1' }, { kind: 'privacy', version: 'test-1' }] },
  });
  check(`cont ${tag}`, s.status === 200, s);
  // Conturi „vechi”: raportările lor contează la ascunderea automată.
  psql(`update auth.users set email_confirmed_at = now(), created_at = now() - interval '30 days' where email = '${email}'`);
  const t = await req('POST', '/auth/v1/token?grant_type=password', { email, password: 'parola-test-123' });
  const token = t.body.access_token, id = t.body.user.id;
  const p = await req('PATCH', `/rest/v1/profiles?id=eq.${id}`, { age_group: '18_plus' }, token);
  check(`vârsta ${tag}: 18+`, p.status === 204, p);
  return { tag, email, token, id };
}

// Două zone fără grupuri (nu Florești și nu Cluj-Napoca), cu grupurile create aici.
const [sa, sb] = psql(`
  select distinct on (l.group_area_id) l.siruta from public.localities l
  where l.group_area_id not in (select group_area_id from public.localities where siruta in (57715, 54984))
    and not exists (select 1 from public.groups g where g.area_id = l.group_area_id)
  order by l.group_area_id desc, l.siruta limit 2`).split('\n').map(Number);
psql(`select private.create_groups_for(${sa}); select private.create_groups_for(${sb});`);
const areaOf = (siruta) => Number(psql(`select group_area_id from public.localities where siruta = ${siruta}`));
const areaA = areaOf(sa), areaB = areaOf(sb);
const groupA = Number(psql(`select id from public.groups where area_id = ${areaA} and kind = 'general'`));
const groupB = Number(psql(`select id from public.groups where area_id = ${areaB} and kind = 'general'`));

const M = await user('Mara', sa);
const N = await user('Nae', sa);
const Au = await user('Ana', sa);
const Ra = await user('Radu', sa);
const Rb = await user('Rita', sa);
const Rc = await user('Rares', sa);
const Bu = await user('Bogdan', sb);
const Br = await user('Bianca', sb);
const X = await user('Xenia', sa);
psql(`select private.set_role('${X.email}', 'admin')`);

const post = async (u, group, body) => {
  const r = await req('POST', '/rest/v1/messages?select=id', { group_id: group, kind: 'text', body }, u.token,
    { Prefer: 'return=representation', Accept: 'application/vnd.pgrst.object+json' });
  check(`${u.tag} scrie „${body}”`, r.status === 201, r);
  return r.body.id;
};
const report = async (u, message, reason) =>
  check(`${u.tag} raportează`, (await req('POST', '/rest/v1/message_reports', { message_id: message, reason }, u.token)).status === 201);
const visibleTo = async (u, group, message) =>
  ((await rpc('group_messages', { target_group: group }, u.token)).body ?? []).some((m) => m.id === message && !m.hidden);

const m1 = await post(Au, groupA, 'Cumpărați suplimente de la mine');
const m2 = await post(Au, groupA, 'Ești prea slab ca să vii la sală');
const mB = await post(Bu, groupB, 'Mesaj din cealaltă zonă');
await report(N, m1, 'spam');
for (const r of [Ra, Rb, Rc]) await report(r, m2, 'harassment');
await report(Br, mB, 'spam');
check('pregătire: mesajul 2 ascuns automat pentru ceilalți', !(await visibleTo(N, groupA, m2)));

// Adminul cu TOTP dă rolul ----------------------------------------------------------------------------
const enroll = await req('POST', '/auth/v1/factors', { factor_type: 'totp', friendly_name: 'e2e' }, X.token);
const factor = enroll.body.id, secret = enroll.body.totp.secret;
const challenge = await req('POST', `/auth/v1/factors/${factor}/challenge`, {}, X.token);
const verify = await req('POST', `/auth/v1/factors/${factor}/verify`, { challenge_id: challenge.body.id, code: totp(secret) }, X.token);
const xAal2 = verify.body.access_token;
check('adminul: sesiune aal2', claims(xAal2).aal === 'aal2');
check('fără al doilea pas: adminul nu dă rolul', refused(await rpc('admin_grant_local_moderator', { target_user: M.id, area: areaA }, X.token), 'admin_mfa_required'));
check('un membru nu dă rolul', refused(await rpc('admin_grant_local_moderator', { target_user: M.id, area: areaA }, N.token), 'admin_required'));
check('rolul nu se dă în altă zonă', refused(await rpc('admin_grant_local_moderator', { target_user: M.id, area: areaB }, xAal2), 'moderator_outside_area'));
check('adminul o face pe Mara moderatoare în zona A', (await rpc('admin_grant_local_moderator', { target_user: M.id, area: areaA }, xAal2)).status === 204);
let list = (await rpc('admin_local_moderators', { area_filter: areaA }, xAal2)).body;
check('lista adminului: Mara, activă', list?.length === 1 && list[0].display_name === 'TestMara I.' && list[0].active === true, list);

// Ce vede moderatoarea ---------------------------------------------------------------------------------
check('un membru: fără moderare', (await rpc('my_moderation', {}, N.token)).body === null);
check('un membru nu vede cazurile', refused(await rpc('moderation_cases', {}, N.token), 'moderator_required'));
const mine = (await rpc('my_moderation', {}, M.token)).body;
check('Mara: zona ei și 2 mesaje de verificat', mine?.areas?.[0]?.id === areaA && mine.open === 2, mine);
let cases = (await rpc('moderation_cases', {}, M.token)).body;
const byId = (id) => cases.find((c) => c.message_id === id);
check('Mara vede cele 2 cazuri din zona A, nimic din B', cases?.length === 2 && byId(m1) && byId(m2) && !byId(mB), cases);
check('stările: în verificare și ascuns automat', byId(m1)?.status === 'in_review' && byId(m2)?.status === 'auto_hidden');
check('numele scurt, fără id-ul autorului și fără emailuri', byId(m1)?.author_name === 'TestAna I.' && byId(m1)?.author_id === null && !JSON.stringify(cases).includes('@example.com'));
check('fără cine a raportat', !JSON.stringify(cases).includes(N.id) && !JSON.stringify(cases).includes(Ra.id));
check('mesajul din zona B: ca inexistent', refused(await rpc('moderate_hide_message', { message_id: mB }, M.token), 'message_not_found'));
check('moderatoarea nu dă roluri', refused(await rpc('admin_grant_local_moderator', { target_user: N.id, area: areaA }, M.token), 'admin_required'));
check('moderatoarea nu citește jurnalul prin REST', (await req('GET', '/rest/v1/audit_log?select=*', undefined, M.token)).status >= 400);
const other = await req('GET', `/rest/v1/profiles?id=eq.${Au.id}&select=id,phone`, undefined, M.token);
check('moderatoarea nu vede telefonul (profilul altcuiva nu se citește)', other.status === 200 && Array.isArray(other.body) && other.body.length === 0, other);

// Deciziile ------------------------------------------------------------------------------------------
check('Mara ascunde mesajul 1', (await rpc('moderate_hide_message', { message_id: m1 }, M.token)).status === 204);
check('mesajul 1 nu se mai vede în grup', !(await visibleTo(N, groupA, m1)));
check('Mara restabilește mesajul 2', (await rpc('moderate_restore_message', { message_id: m2 }, M.token)).status === 204);
check('mesajul 2 se vede din nou', await visibleTo(N, groupA, m2));
cases = (await rpc('moderation_cases', { view: 'hidden' }, M.token)).body;
check('„Ascunse de moderare”: mesajul 1', cases?.length === 1 && cases[0].message_id === m1 && cases[0].status === 'hidden_by_moderator', cases);
check('Mara: nimic de verificat', (await rpc('my_moderation', {}, M.token)).body?.open === 0);

// Adminul vede tot, cu id-ul autorului ------------------------------------------------------------------
cases = (await rpc('moderation_cases', {}, xAal2)).body;
const caseB = cases.find((c) => c.message_id === mB);
check('adminul vede cazul din zona B, cu id-ul autorului', caseB?.author_id === Bu.id, caseB);

// Mutarea și retragerea rolului -------------------------------------------------------------------------
let p = await req('PATCH', `/rest/v1/profiles?id=eq.${M.id}`, { locality_siruta: sb }, M.token);
check('Mara se mută în zona B', p.status === 204, p);
check('după mutare nu mai moderează zona A', (await rpc('my_moderation', {}, M.token)).body === null);
list = (await rpc('admin_local_moderators', { area_filter: areaA }, xAal2)).body;
check('lista adminului: Mara, inactivă', list?.[0]?.active === false, list);
check('adminul îi ia rolul', (await rpc('admin_revoke_local_moderator', { target_user: M.id, area: areaA }, xAal2)).status === 204);

const audit = psql(`select string_agg(action || ':' || coalesce(details->>'role', '') || ':' || coalesce(details->>'before', ''), '|' order by at, id)
  from private.audit_log where at >= '${started}' and actor_id in ('${M.id}', '${X.id}')`);
check('jurnalul: rolul dat, ascunderea, restabilirea, rolul luat',
  audit === 'local_moderator.granted::|moderation.hidden:local_moderator:visible|moderation.restored:local_moderator:reports|local_moderator.revoked::', audit);

// Curățenie: conturile și grupurile create aici (cu mesajele lor).
psql(`delete from auth.users where email like 'c12-e2e-%-${run}@example.com'`);
psql(`delete from public.groups where area_id in (${areaA}, ${areaB})`);
check('curățenie: conturile și grupurile de test șterse',
  psql(`select (select count(*) from auth.users where email like 'c12-e2e-%-${run}@example.com') + (select count(*) from public.groups where area_id in (${areaA}, ${areaB}))`) === '0');
finish();
