// Funcțiile panoului (pasul 13), cu TOTP: utilizatorii, suspendările, anunțurile, versiunea
// minimă, jurnalul; refuzurile pentru membri și fără aal2.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { KEY, URL, check, claims, finish, insert, psql, refused, req, rpc, sleep, totp } from './lib.mjs';

const run = Date.now().toString(36);
async function user(tag, siruta, age = '18_plus') {
  const email = `c13-e2e-${tag.toLowerCase()}-${run}@example.com`;
  const s = await req('POST', '/auth/v1/signup', {
    email, password: 'parola-test-123',
    data: { first_name: `Test${tag}`, last_name: 'Popescu', locality_siruta: siruta,
      consents: [{ kind: 'terms', version: 'test-1' }, { kind: 'privacy', version: 'test-1' }] },
  });
  check(`cont ${tag}`, s.status === 200, s);
  psql(`update auth.users set email_confirmed_at = now() where email = '${email}'`);
  const t = await req('POST', '/auth/v1/token?grant_type=password', { email, password: 'parola-test-123' });
  const token = t.body.access_token, id = t.body.user.id;
  await req('PATCH', `/rest/v1/profiles?id=eq.${id}`, { age_group: age }, token);
  return { tag, email, token, id };
}

// Două zone cu grupuri create aici (nu Florești și nu Cluj-Napoca).
const [sa, sb] = psql(`
  select distinct on (l.group_area_id) l.siruta from public.localities l
  where l.group_area_id not in (select group_area_id from public.localities where siruta in (57715, 54984))
    and not exists (select 1 from public.groups g where g.area_id = l.group_area_id)
  order by l.group_area_id, l.siruta limit 2`).split('\n').map(Number);
psql(`select private.create_groups_for(${sa}); select private.create_groups_for(${sb});`);
const areaOf = (siruta) => Number(psql(`select group_area_id from public.localities where siruta = ${siruta}`));
const areaA = areaOf(sa), areaB = areaOf(sb);
const areaAName = psql(`select name from public.group_areas where id = ${areaA}`);
const groupA = Number(psql(`select id from public.groups where area_id = ${areaA} and kind = 'general'`));

const A = await user('Andrei', sa);
const B = await user('Bogdan', sb);
const X = await user('Xenia', sa);
const Y = await user('Yolanda', sb);
psql(`select private.set_role('${X.email}', 'admin'); select private.set_role('${Y.email}', 'admin');`);
// Tokenul vechi nu are rolul: adminii intră din nou, ca în panou.
for (const u of [X, Y]) {
  const t = await req('POST', '/auth/v1/token?grant_type=password', { email: u.email, password: 'parola-test-123' });
  u.token = t.body.access_token;
}

// Intrarea în panou: parola, apoi TOTP -------------------------------------------------------------------
check('un membru: „Contul nu are acces”', refused(await rpc('admin_me', {}, A.token), 'admin_required'));
check('adminul fără al doilea pas: codul TOTP', refused(await rpc('admin_me', {}, X.token), 'admin_mfa_required'));
check('adminul fără al doilea pas nu vede nimic', refused(await rpc('admin_overview', {}, X.token), 'admin_mfa_required'));
const enroll = await req('POST', '/auth/v1/factors', { factor_type: 'totp', issuer: 'Forma Admin', friendly_name: 'e2e' }, X.token);
check('înregistrarea TOTP: cheia și linkul otpauth', !!enroll.body?.totp?.secret && enroll.body.totp.uri.startsWith('otpauth://totp/'), enroll.status);
const factor = enroll.body.id, secret = enroll.body.totp.secret;
const challenge = await req('POST', `/auth/v1/factors/${factor}/challenge`, {}, X.token);
const wrong = await req('POST', `/auth/v1/factors/${factor}/verify`, { challenge_id: challenge.body.id, code: totp(secret) === '000000' ? '111111' : '000000' }, X.token);
check('codul greșit e refuzat', wrong.status >= 400);
const challenge2 = await req('POST', `/auth/v1/factors/${factor}/challenge`, {}, X.token);
const verify = await req('POST', `/auth/v1/factors/${factor}/verify`, { challenge_id: challenge2.body.id, code: totp(secret) }, X.token);
const xs = verify.body.access_token;
check('sesiune aal2', claims(xs).aal === 'aal2');
const me = (await rpc('admin_me', {}, xs)).body;
check('admin_me: „TestXenia P.”', me?.display_name === 'TestXenia P.' && me.user_id === X.id, me);
const overview = (await rpc('admin_overview', {}, xs)).body;
check('admin_overview: cifrele din meniu', Number.isInteger(overview?.pending_requests) && Number.isInteger(overview?.open_reports), overview);
// Al doilea admin, tot cu TOTP.
const ye = await req('POST', '/auth/v1/factors', { factor_type: 'totp', friendly_name: 'e2e' }, Y.token);
const yc = await req('POST', `/auth/v1/factors/${ye.body.id}/challenge`, {}, Y.token);
const ys = (await req('POST', `/auth/v1/factors/${ye.body.id}/verify`, { challenge_id: yc.body.id, code: totp(ye.body.totp.secret) }, Y.token)).body.access_token;

// Utilizatorii -------------------------------------------------------------------------------------------
check('căutarea cere 2 litere', refused(await rpc('admin_search_users', { query: 'T' }, xs), 'query_too_short'));
let found = (await rpc('admin_search_users', { query: 'TestAndrei' }, xs)).body;
const andrei = found?.find((u) => u.user_id === A.id);
check('după prenume: Andrei, cu localitatea și vârsta', andrei?.display_name === 'TestAndrei P.' && andrei.age_group === '18_plus' && !!andrei.locality, found);
check('fără email și fără telefon în rezultate', found.every((u) => !('email' in u) && !('phone' in u) && !JSON.stringify(u).includes('@')), found);
found = (await rpc('admin_search_users', { query: A.email.toUpperCase() }, xs)).body;
check('după emailul scris exact (fără majuscule)', found?.length === 1 && found[0].user_id === A.id, found);
found = (await rpc('admin_search_users', { query: A.email.slice(0, 12) }, xs)).body;
check('o bucată de email nu găsește nimic', Array.isArray(found) && !found.some((u) => u.user_id === A.id), found);
check('un membru nu caută', refused(await rpc('admin_search_users', { query: 'TestAndrei' }, A.token), 'admin_required'));
const areas = (await rpc('admin_search_areas', { query: areaAName }, xs)).body;
check('zonele: după nume, cu grupuri', areas?.some((a) => a.area_id === areaA && a.has_groups === true), areas);

// Suspendarea ---------------------------------------------------------------------------------------------
// Xenia locuiește tot în zona A: mesajul ei arată dacă Andrei citește grupul.
const posted = await req('POST', '/rest/v1/messages?select=id', { group_id: groupA, kind: 'text', body: `Salut ${run}` }, X.token,
  { Prefer: 'return=representation', Accept: 'application/vnd.pgrst.object+json' });
check('un mesaj în grupul zonei A', posted.status === 201, posted);
const seesPost = async () => {
  const r = await rpc('group_messages', { target_group: groupA }, A.token);
  return r.status === 200 && (r.body ?? []).some((m) => m.id === posted.body.id);
};
check('Andrei citește grupul înainte', await seesPost());
check('motivul e obligatoriu', refused(await rpc('admin_suspend_user', { target_user: A.id, reason: '  ' }, xs), 'reason_required'));
check('finalul în trecut e refuzat', refused(await rpc('admin_suspend_user', { target_user: A.id, reason: 'x', until: '2020-01-01T00:00:00Z' }, xs), 'invalid_until'));
check('adminul nu se suspendă pe sine', refused(await rpc('admin_suspend_user', { target_user: X.id, reason: 'x' }, xs), 'cannot_suspend_self'));
check('un admin nu suspendă alt admin', refused(await rpc('admin_suspend_user', { target_user: Y.id, reason: 'x' }, xs), 'cannot_suspend_admin'));
const until = new Date(Date.now() + 7 * 864e5).toISOString();
check('suspendat 7 zile, cu motiv', (await rpc('admin_suspend_user', { target_user: A.id, reason: 'Spam repetat', until }, xs)).status === 200);
check('a doua suspendare e refuzată', refused(await rpc('admin_suspend_user', { target_user: A.id, reason: 'x' }, ys), 'already_suspended'));
let mine = (await rpc('my_suspension', {}, A.token)).body;
check('Andrei vede motivul și finalul', mine?.reason === 'Spam repetat' && Math.abs(new Date(mine.ends_at) - new Date(until)) < 1000, mine);
check('Andrei nu mai citește grupul', !(await seesPost()));
const blockedPost = await req('POST', '/rest/v1/messages', { group_id: groupA, kind: 'text', body: 'tot scriu' }, A.token);
check('Andrei nu mai scrie', blockedPost.status >= 400, blockedPost);
check('Andrei nu mai e în zonă (community_area)', (await rpc('community_area', {}, A.token)).body === null);
found = (await rpc('admin_search_users', { query: 'TestAndrei' }, xs)).body;
check('căutarea arată suspendarea', found?.find((u) => u.user_id === A.id)?.suspended === true);
check('alt membru nu vede suspendarea altuia', (await rpc('my_suspension', {}, B.token)).body === null);
check('ridicarea cere motiv', refused(await rpc('admin_lift_suspension', { target_user: A.id, reason: '' }, xs), 'reason_required'));
check('ridicată cu motiv', (await rpc('admin_lift_suspension', { target_user: A.id, reason: 'Contestație acceptată' }, ys)).status === 204);
check('Andrei citește din nou', await seesPost());
check('fără suspendare activă: ridicarea e refuzată', refused(await rpc('admin_lift_suspension', { target_user: A.id, reason: 'x' }, xs), 'suspension_not_found'));
check('definitiv', (await rpc('admin_suspend_user', { target_user: A.id, reason: 'Insulte' }, xs)).status === 200);
mine = (await rpc('my_suspension', {}, A.token)).body;
check('Andrei: definitiv (fără final)', mine?.reason === 'Insulte' && mine.ends_at === null, mine);
const history = (await rpc('admin_user_suspensions', { target_user: A.id }, xs)).body;
check('istoricul: 2, cel activ primul, cel ridicat cu motivul', history?.length === 2 && history[0].active === true && history[1].lift_reason === 'Contestație acceptată' && history[1].created_by_name === 'TestXenia P.', history);
const exported = (await rpc('export_my_data', {}, A.token)).body;
check('exportul lui Andrei are suspendările', exported?.community?.suspensions?.length === 2, exported?.community?.suspensions);
await rpc('admin_lift_suspension', { target_user: A.id, reason: 'Final de test' }, xs);

// Anunțurile ----------------------------------------------------------------------------------------------
check('titlul prea lung e refuzat', refused(await rpc('admin_create_announcement', { area: areaA, title: 'x'.repeat(81), body: 'b' }, xs), 'title_too_long'));
check('textul e obligatoriu', refused(await rpc('admin_create_announcement', { area: areaA, title: 'T', body: ' ' }, xs), 'body_required'));
check('o zonă inexistentă e refuzată', refused(await rpc('admin_create_announcement', { area: -1, title: 'T', body: 'b' }, xs), 'area_not_found'));
const zone = (await rpc('admin_create_announcement', { area: areaA, title: `Zona ${run}`, body: 'Doar zona A' }, xs)).body;
const all = (await rpc('admin_create_announcement', { area: null, title: `Toți ${run}`, body: 'Toate zonele', until: new Date(Date.now() + 30 * 864e5).toISOString() }, xs)).body;
check('două anunțuri create', Number.isInteger(zone) && Number.isInteger(all));
const titles = async (u) => ((await rpc('my_announcements', {}, u.token)).body ?? []).map((a) => a.title);
check('zona A vede ambele anunțuri', (await titles(A)).includes(`Zona ${run}`) && (await titles(A)).includes(`Toți ${run}`));
check('zona B vede doar anunțul pentru toți', !(await titles(B)).includes(`Zona ${run}`) && (await titles(B)).includes(`Toți ${run}`));
check('anunțul nu are autorul sau zona în aplicație', ((await rpc('my_announcements', {}, A.token)).body ?? []).every((a) => Object.keys(a).sort().join() === 'body,id,starts_at,title'));
check('un membru nu creează anunțuri', refused(await rpc('admin_create_announcement', { area: areaA, title: 'T', body: 'b' }, A.token), 'admin_required'));
check('oprit', (await rpc('admin_end_announcement', { announcement_id: zone }, ys)).status === 204);
check('oprit: dispare din zona A', !(await titles(A)).includes(`Zona ${run}`));
check('a doua oprire e refuzată', refused(await rpc('admin_end_announcement', { announcement_id: zone }, xs), 'announcement_already_ended'));
let adminList = (await rpc('admin_announcements', { include_ended: true }, xs)).body;
const z = adminList?.find((a) => a.id === zone);
check('lista adminului: cel oprit, cu zona și autorul', z?.active === false && z.area_id === areaA && z.created_by_name === 'TestXenia P.', z);
adminList = (await rpc('admin_announcements', { include_ended: false }, xs)).body;
check('fără cele oprite, la cerere', !adminList?.some((a) => a.id === zone) && adminList?.some((a) => a.id === all));
await rpc('admin_end_announcement', { announcement_id: all }, xs);

// Versiunea minimă ---------------------------------------------------------------------------------------
const before = (await rpc('app_requirements', {})).body;
check('app_requirements: și fără cont', before !== null && 'android' in before && 'ios' in before, before);
try {
  check('versiunea are trei numere', refused(await rpc('admin_set_min_version', { platform: 'android', version: '1.3' }, xs), 'invalid_version'));
  check('platforma necunoscută e refuzată', refused(await rpc('admin_set_min_version', { platform: 'web', version: '1.3.0' }, xs), 'invalid_platform'));
  check('un membru nu schimbă versiunea', refused(await rpc('admin_set_min_version', { platform: 'android', version: '9.9.9' }, A.token), 'admin_required'));
  check('fără al doilea pas nu schimbă versiunea', refused(await rpc('admin_set_min_version', { platform: 'android', version: '9.9.9' }, X.token), 'admin_mfa_required'));
  check('minim Android 1.3.0', (await rpc('admin_set_min_version', { platform: 'android', version: '1.3.0' }, xs)).status === 204);
  const now = (await rpc('app_requirements', {})).body;
  check('aplicația vede 1.3.0 pe Android, iOS neschimbat', now?.android === '1.3.0' && now.ios === before.ios, now);
} finally {
  await rpc('admin_set_min_version', { platform: 'android', version: before?.android ?? null }, xs);
}
check('minimul pus înapoi', (await rpc('app_requirements', {})).body?.android === (before?.android ?? null));

// Jurnalul -----------------------------------------------------------------------------------------------
const log = (await rpc('admin_audit_log', { max_results: 200 }, xs)).body ?? [];
const ours = log.filter((e) => e.actor_name === 'TestXenia P.' || e.actor_name === 'TestYolanda P.');
const actions = new Set(ours.map((e) => e.action));
for (const a of ['user.suspended', 'user.unsuspended', 'announcement.created', 'announcement.ended', 'app.min_version']) {
  check(`jurnalul: ${a}`, actions.has(a));
}
const susp = ours.find((e) => e.action === 'user.suspended' && e.details?.reason === 'Spam repetat');
check('jurnalul: cine, pe cine, motivul', susp?.actor_name === 'TestXenia P.' && susp.target_name === 'TestAndrei P.', susp);
check('jurnalul: fără emailuri', !JSON.stringify(log).includes('@example.com'));
const page1 = (await rpc('admin_audit_log', { max_results: 3 }, xs)).body;
const page2 = (await rpc('admin_audit_log', { before_id: page1.at(-1).id, max_results: 3 }, xs)).body;
check('paginile: cele mai noi întâi, fără suprapunere', page1.length === 3 && page2.every((e) => e.id < page1.at(-1).id) && page1[0].id > page1[2].id);
check('un membru nu citește jurnalul', refused(await rpc('admin_audit_log', {}, A.token), 'admin_required'));
const del = await req('DELETE', '/rest/v1/audit_log?id=gt.0', undefined, xs);
check('jurnalul nu se poate șterge prin API', del.status >= 400 || (Array.isArray(del.body) && del.body.length === 0), del);
check('jurnalul a rămas', (await rpc('admin_audit_log', { max_results: 1 }, xs)).body?.length === 1);

finish();
