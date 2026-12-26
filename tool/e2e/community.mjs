// Comunitatea (pasul 10): grupul zonei, mesajele prin REST și Realtime, raportările, blocările,
// filtrul de cuvinte și limitele pentru conturile noi, cu aceleași apeluri ca aplicația.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { KEY, URL, check, claims, currentConsents, finish, insert, psql, refused, req, rpc, sleep, totp } from './lib.mjs';

const run = Date.now().toString(36);
async function user(tag, siruta, age) {
  const email = `c10-e2e-${tag.toLowerCase()}-${run}@example.com`;
  const s = await req('POST', '/auth/v1/signup', {
    email, password: 'parola-test-123',
    data: { first_name: `Test${tag}`, last_name: 'Popescu', locality_siruta: siruta,
      consents: await currentConsents() },
  });
  check(`cont ${tag}`, s.status === 200, s);
  psql(`update auth.users set email_confirmed_at = now() where email = '${email}'`);
  const t = await req('POST', '/auth/v1/token?grant_type=password', { email, password: 'parola-test-123' });
  const token = t.body.access_token, id = t.body.user.id;
  if (age) {
    const p = await req('PATCH', `/rest/v1/profiles?id=eq.${id}`, { age_group: age }, token);
    check(`vârsta ${tag}: ${age}`, p.status === 204, p);
  }
  return { tag, token, id };
}

// Realtime (protocolul Phoenix, ca supabase_flutter): un canal cu postgres_changes.
function channel(name, token, changes) {
  const ws = new WebSocket(`${URL.replace('http', 'ws')}/realtime/v1/websocket?apikey=${KEY}&vsn=1.0.0`);
  const events = [];
  let ref = 0;
  const ready = new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error(`${name}: abonarea nu a reușit`)), 10000);
    ws.addEventListener('open', () => {
      ws.send(JSON.stringify({
        topic: `realtime:${name}`, event: 'phx_join', ref: String(++ref), join_ref: '1',
        payload: { config: { broadcast: { ack: false, self: false }, presence: { key: '' }, postgres_changes: changes, private: false }, access_token: token },
      }));
    });
    ws.addEventListener('message', (m) => {
      const msg = JSON.parse(m.data);
      if (msg.event === 'system' && msg.payload?.status === 'ok' && /postgres/i.test(msg.payload?.message ?? '')) {
        clearTimeout(timer);
        resolve();
      }
      if (msg.event === 'phx_reply' && msg.payload?.status === 'error') reject(new Error(JSON.stringify(msg.payload)));
      if (msg.event === 'postgres_changes') events.push(msg.payload.data);
    });
  });
  const beat = setInterval(() => ws.readyState === 1 && ws.send(JSON.stringify({ topic: 'phoenix', event: 'heartbeat', payload: {}, ref: String(++ref) })), 20000);
  return { events, ready, close: () => { clearInterval(beat); ws.close(); } };
}
async function waitFor(events, pred, ms = 5000) {
  const end = Date.now() + ms;
  while (Date.now() < end) {
    const hit = events.find(pred);
    if (hit) return hit;
    await sleep(100);
  }
  return null;
}
// Cererea „cel mai nou mesaj de la alții” a punctului de pe tab.
const latest = async (u) =>
  (await req('GET', `/rest/v1/messages?select=created_at&author_id=neq.${u.id}&order=created_at.desc&limit=1`, undefined, u.token)).body;
const sameInstant = (a, b) => a && b && new Date(a).getTime() === new Date(b).getTime();

const A = await user('A', 54984, '18_plus');
const B = await user('B', 54984, '18_plus');
const C = await user('C', 54984, 'under_16');
const D = await user('D', 57715, '18_plus'); // Florești: zonă fără grupuri

// Zona și grupurile ------------------------------------------------------------------------------
const zone = (await rpc('my_community', {}, A.token)).body;
check('A: zona Cluj-Napoca, județul Cluj', zone?.area?.name === 'Cluj-Napoca' && zone?.area?.county === 'Cluj', zone?.area);
check('A: cele 3 grupuri, în ordine', JSON.stringify(zone?.groups?.map((g) => g.kind)) === '["general","beginners","home"]', zone?.groups);
check('A: membrii, sub 10 doar „sub 10” (A și B)', zone?.members === null && zone?.members_under === 10, zone);
const general = zone.groups[0].id;
const cz = await rpc('my_community', {}, C.token);
check('C (sub 16): fără Comunitate', cz.body === null || cz.status >= 400, cz);
const cm = await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, C.token);
check('C (sub 16): nu poate citi mesajele', cm.status >= 400 || (Array.isArray(cm.body) && cm.body.length === 0), cm);
const dz = (await rpc('my_community', {}, D.token)).body;
check('D (Florești): zona fără grupuri', dz?.area && Array.isArray(dz.groups) && dz.groups.length === 0, dz);
const dm = await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, D.token);
check('D: nu citește grupul altei zone', dm.status >= 400 || (Array.isArray(dm.body) && dm.body.length === 0), dm);

// Realtime ---------------------------------------------------------------------------------------
const bLatest = channel(`forma-community-latest-b-${run}`, B.token, [{ event: 'INSERT', schema: 'public', table: 'messages' }]);
const bGroup = channel(`forma-group-b-${run}`, B.token, [
  { event: '*', schema: 'public', table: 'messages', filter: `group_id=eq.${general}` },
  { event: '*', schema: 'public', table: 'message_reactions' },
]);
const aGroup = channel(`forma-group-a-${run}`, A.token, [{ event: '*', schema: 'public', table: 'message_reactions' }]);
const dLatest = channel(`forma-community-latest-d-${run}`, D.token, [{ event: 'INSERT', schema: 'public', table: 'messages' }]);
const cLatest = channel(`forma-community-latest-c-${run}`, C.token, [{ event: 'INSERT', schema: 'public', table: 'messages' }]);
await Promise.all([bLatest.ready, bGroup.ready, aGroup.ready, dLatest.ready, cLatest.ready]);
check('Realtime: abonările (B, A, C, D)', true);

const m1 = await insert('messages', { group_id: general, kind: 'text', body: 'Salut din Cluj' }, A.token, 'id,created_at,hidden_at');
check('A trimite: id, ora, nu e ascuns', m1.status === 201 && m1.body.id && m1.body.hidden_at === null, m1);
const ev = await waitFor(bLatest.events, (e) => e.record?.id === m1.body.id);
check('B primește mesajul prin Realtime (punctul)', ev && ev.record.author_id === A.id && sameInstant(ev.record.created_at, m1.body.created_at), ev);
check('B primește mesajul și pe canalul grupului', !!(await waitFor(bGroup.events, (e) => e.record?.id === m1.body.id)));
await sleep(1500);
check('D (altă zonă) nu primește nimic', !dLatest.events.some((e) => e.record?.id === m1.body.id), dLatest.events.length);
check('C (sub 16) nu primește nimic', !cLatest.events.some((e) => e.record?.id === m1.body.id), cLatest.events.length);
let l = await latest(B);
check('B: cel mai nou mesaj de la alții = al lui A', l.length === 1 && sameInstant(l[0].created_at, m1.body.created_at), l);
l = await latest(A);
check('A: mesajul propriu nu contează', l.length === 0 || !sameInstant(l[0].created_at, m1.body.created_at), l);
const bm = (await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, B.token)).body;
check('B: group_messages are mesajul', bm.some((r) => r.id === m1.body.id && r.author_id === A.id && r.kind === 'text'), bm);
const prof = (await rpc('community_profiles', { ids: [A.id] }, B.token)).body;
check('B: numele scurt al lui A', JSON.stringify(prof).includes('TestA P.'), prof);

// Mesajul ascuns de filtrul de cuvinte -----------------------------------------------------------
psql(`select private.add_blocked_term('cuvantinterzis${run}')`);
const m2 = await insert('messages', { group_id: general, kind: 'text', body: `Un cuvântinterzis${run} aici` }, A.token, 'id,created_at,hidden_at');
check('cuvânt din listă: mesajul e ascuns la trimitere', m2.status === 201 && m2.body.hidden_at !== null, m2);
await sleep(2000);
check('B nu primește mesajul ascuns prin Realtime', !bLatest.events.some((e) => e.record?.id === m2.body.id));
l = await latest(B);
check('B: mesajul ascuns nu e „cel mai nou”', sameInstant(l[0]?.created_at, m1.body.created_at), l);
const am = (await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, A.token)).body;
check('A își vede mesajul, marcat ascuns', am.some((r) => r.id === m2.body.id && r.hidden === true), am.find((r) => r.id === m2.body.id));
const bm2 = (await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, B.token)).body;
check('B nu vede mesajul ascuns', !bm2.some((r) => r.id === m2.body.id));
psql(`delete from private.blocked_terms where term = 'cuvantinterzis${run}'`);

// Refuzurile -------------------------------------------------------------------------------------
const dup = await insert('messages', { group_id: general, kind: 'text', body: '  salut   DIN cluj ' }, A.token, 'id');
check('repetarea (fără majuscule și spații): community_duplicate_message', dup.status >= 400 && dup.body?.message === 'community_duplicate_message', dup);
const link = await insert('messages', { group_id: general, kind: 'text', body: 'vezi https://exemplu.ro' }, A.token, 'id');
check('link din cont nou: community_links_not_allowed', link.status >= 400 && link.body?.message === 'community_links_not_allowed', link);

// „Bravo” ----------------------------------------------------------------------------------------
const w = await insert('messages', { group_id: general, kind: 'workout', workout_title: 'Antrenament A', exercise_count: 5, new_records: 1 }, A.token, 'id,created_at,hidden_at');
check('A partajează un antrenament', w.status === 201, w);
const bravo = await insert('message_reactions', { message_id: w.body.id }, B.token);
check('B: „Bravo”', bravo.status === 201, bravo);
check('A primește „Bravo” prin Realtime', !!(await waitFor(aGroup.events, (e) => e.table === 'message_reactions' && e.record?.message_id === w.body.id)));
const self = await insert('message_reactions', { message_id: w.body.id }, A.token);
check('A nu-și poate da „Bravo”', self.status >= 400, self);
const bw = (await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, B.token)).body.find((r) => r.id === w.body.id);
check('group_messages: 1 Bravo, dat de B', bw?.bravo_count === 1 && bw?.bravo_by_me === true, bw);
const un = await req('DELETE', `/rest/v1/message_reactions?message_id=eq.${w.body.id}&user_id=eq.${B.id}&select=message_id`, undefined, B.token, { Prefer: 'return=representation' });
check('B retrage „Bravo”', un.status === 200 && un.body.length === 1, un);

// Blocarea ---------------------------------------------------------------------------------------
const bl = await insert('blocks', { blocked_id: A.id }, B.token);
check('B îl blochează pe A', bl.status === 201, bl);
const m3 = await insert('messages', { group_id: general, kind: 'text', body: 'Cine vine la sală?' }, A.token, 'id,created_at');
await sleep(2000);
check('B nu mai primește mesajele lui A prin Realtime', !bLatest.events.some((e) => e.record?.id === m3.body.id));
l = await latest(B);
check('B: mesajele lui A nu mai sunt „cel mai nou”', l.length === 0, l);
const bm3 = (await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, B.token)).body;
check('B: group_messages fără mesajele lui A', !bm3.some((r) => r.author_id === A.id), bm3.length);
const blist = (await req('GET', '/rest/v1/blocks?select=blocked_id&order=created_at', undefined, B.token)).body;
check('B: lista blocărilor de pe server', blist.length === 1 && blist[0].blocked_id === A.id, blist);
const ub = await req('DELETE', `/rest/v1/blocks?blocked_id=eq.${A.id}`, undefined, B.token);
check('B îl deblochează pe A', ub.status === 204, ub);
const m4 = await insert('messages', { group_id: general, kind: 'text', body: 'Mâine la 18?' }, A.token, 'id,created_at');
check('după deblocare, B primește din nou', !!(await waitFor(bLatest.events, (e) => e.record?.id === m4.body.id)));

// Raportarea -------------------------------------------------------------------------------------
const rep = await insert('message_reports', { message_id: m4.body.id, reason: 'spam' }, B.token);
check('B raportează un mesaj', rep.status === 201, rep);
const bm4 = (await rpc('group_messages', { target_group: general, older_than: null, max_results: 100 }, B.token)).body;
check('B nu mai vede mesajul raportat', !bm4.some((r) => r.id === m4.body.id));
l = await latest(B);
check('B: mesajul raportat nu mai e „cel mai nou”', !sameInstant(l[0]?.created_at, m4.body.created_at), l);

// „Blochează” dintr-un mesaj (Etapa 6): raportarea „blocked”, apoi blocarea ----------------------
const m5 = await insert('messages', { group_id: general, kind: 'text', body: 'Vine cineva sâmbătă?' }, A.token, 'id');
const direct = await insert('message_reports', { message_id: m5.body.id, reason: 'blocked' }, B.token);
check('motivul „blocked” nu se pune direct: report_reason_reserved', direct.status >= 400 && direct.body?.message === 'report_reason_reserved', direct);
const own = await rpc('block_message_author', { message_id: m5.body.id }, A.token);
check('A nu se poate bloca din propriul mesaj: block_own_message', own.status >= 400 && own.body?.message === 'block_own_message', own);
const bb = await rpc('block_message_author', { message_id: m5.body.id }, B.token);
check('B îl blochează pe A din mesaj', bb.status === 200 || bb.status === 204, bb);
check('mesajul ajunge la moderare, cu motivul „blocked”', psql(`select reason from public.message_reports where message_id = '${m5.body.id}' and reporter_id = '${B.id}'`) === 'blocked');
check('și A e blocat de B', psql(`select count(*) from public.blocks where blocker_id = '${B.id}' and blocked_id = '${A.id}'`) === '1');
const again = await rpc('block_message_author', { message_id: m5.body.id }, B.token);
check('a doua oară: mesajul nu mai e vizibil (message_not_found), fără a doua raportare', again.status >= 400 && again.body?.message === 'message_not_found' && psql(`select count(*) from public.message_reports where message_id = '${m5.body.id}'`) === '1', again);
await req('DELETE', `/rest/v1/blocks?blocked_id=eq.${A.id}`, undefined, B.token);

// Limita pe oră (cont nou: 10) -------------------------------------------------------------------
let sent = Number(psql(`select count(*) from public.messages where author_id = '${A.id}' and created_at > now() - interval '1 hour'`));
while (sent < 10) {
  const r = await insert('messages', { group_id: general, kind: 'text', body: `Mesajul ${sent}` }, A.token, 'id');
  if (r.status !== 201) { check('mesaje până la limită', false, r); break; }
  sent++;
}
const lim = await insert('messages', { group_id: general, kind: 'text', body: 'Încă unul' }, A.token, 'id');
check('al 11-lea în oră: community_rate_limited, cu ora în detail', lim.status >= 400 && lim.body?.message === 'community_rate_limited' && /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$/.test(lim.body?.details ?? ''), lim);

// Localitatea (Etapa 14): liberă în primele 7 zile de la prima intrare, apoi o schimbare la 30 de zile ----
let p = await req('PATCH', `/rest/v1/profiles?id=eq.${B.id}`, { locality_siruta: 57715 }, B.token);
check('B (în primele 7 zile) își schimbă localitatea', p.status === 204, p);
p = await req('PATCH', `/rest/v1/profiles?id=eq.${B.id}`, { locality_siruta: 54984 }, B.token);
check('B o schimbă înapoi, tot liber', p.status === 204, p);
psql(`update public.profiles set community_started_at = now() - interval '10 days' where id = '${B.id}'`);
p = await req('PATCH', `/rest/v1/profiles?id=eq.${B.id}`, { locality_siruta: 57715 }, B.token);
check('după perioada liberă: prima schimbare trece și pornește cele 30 de zile', p.status === 204, p);
p = await req('PATCH', `/rest/v1/profiles?id=eq.${B.id}`, { locality_siruta: 54984 }, B.token);
const until = new Date(p.body?.details ?? '');
const days = (until - Date.now()) / 86400000;
check('a doua: locality_change_too_soon, cu data (≈ 30 de zile)', p.status >= 400 && p.body?.message === 'locality_change_too_soon' && days > 29 && days <= 30, p);
const bp = (await req('GET', `/rest/v1/profiles?id=eq.${B.id}&select=locality_siruta,community_changed_at`, undefined, B.token)).body[0];
check('B rămâne în Florești', bp.locality_siruta === 57715, bp);
const mine = (await rpc('my_communities', {}, B.token)).body;
check('Comunitățile lui B: doar „Acasă”, mutată în Florești', mine?.communities?.length === 1 && mine.communities[0].home === true && mine.home?.area?.name === 'Florești', mine);
const join = await rpc('join_community', { locality_siruta: 54984 }, B.token);
check('intrarea înapoi în Cluj-Napoca: community_change_too_soon, cu data', join.status >= 400 && join.body?.message === 'community_change_too_soon' && !!join.body?.details, join);

// Vârsta: corectura de la „sub 16” o singură dată ------------------------------------------------
p = await req('PATCH', `/rest/v1/profiles?id=eq.${C.id}`, { age_group: '18_plus' }, C.token);
check('C: corectura unică sub 16 → 18+', p.status === 204, p);
check('C: acum vede Comunitatea', (await rpc('my_community', {}, C.token)).body?.groups?.length === 3);
p = await req('PATCH', `/rest/v1/profiles?id=eq.${C.id}`, { age_group: 'under_16' }, C.token);
check('C: în jos oricând', p.status === 204, p);
p = await req('PATCH', `/rest/v1/profiles?id=eq.${C.id}`, { age_group: '18_plus' }, C.token);
check('C: a doua corectură: age_group_locked', p.status >= 400 && p.body?.message === 'age_group_locked', p);

for (const c of [bLatest, bGroup, aGroup, dLatest, cLatest]) c.close();
psql(`delete from auth.users where email like 'c10-e2e-%-${run}@example.com'`);
check('curățenie: conturile de test șterse', psql(`select count(*) from auth.users where email like 'c10-e2e-%-${run}@example.com'`) === '0');
finish();
