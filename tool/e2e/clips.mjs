// Catalogul și clipurile (pasul 14): clipul de probă urcat ca din consolă, catalogul citit fără cont,
// descărcarea publică (ca ClipCache), refuzurile bucket-ului și linkul spre magazin.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { KEY, URL, check, finish, localServiceKey, psql, repoRoot, rpc } from './lib.mjs';

const clip = readFileSync(path.join(repoRoot, 'tool', 'clips', 'dumbbell_shoulder_press.mp4'));
const service = localServiceKey();
const anonHeaders = (extra = {}) => ({ apikey: KEY, ...(KEY.startsWith('sb_') ? {} : { Authorization: `Bearer ${KEY}` }), ...extra });
const consoleHeaders = (extra = {}) => ({ apikey: service, Authorization: `Bearer ${service}`, ...extra });
const object = (name) => `${URL}/storage/v1/object/exercise-clips/${name}`;

// Pregătirea, ca din consolă: rândul clipului și linkul spre Google Play.
psql(readFileSync(path.join(repoRoot, 'tool', 'clips', 'forma_dev_test_clip.sql'), 'utf8'));
psql("insert into private.store_links (platform, url) values ('android', 'https://play.google.com/store/apps/details?id=ro.forma.app') on conflict (platform) do update set url = excluded.url");
psql("delete from private.store_links where platform = 'ios'");

try {
  let r = await fetch(object('dumbbell_shoulder_press.mp4'), {
    method: 'POST', headers: consoleHeaders({ 'Content-Type': 'video/mp4', 'x-upsert': 'true' }), body: clip,
  });
  check(`consola urcă clipul de probă (${r.status})`, r.ok);

  r = await rpc('exercise_catalog', { known_version: 0 });
  const catalog = r.body;
  const row = (catalog?.exercises ?? []).find((e) => e.id === 'dumbbell_shoulder_press');
  check('fără cont: catalogul are rândul clipului de probă', r.status === 200 && row?.clip?.revision === 1 && row.clip.cues.length === 4, row);
  check('cu versiunea la zi: nimic nou', (await rpc('exercise_catalog', { known_version: catalog?.version })).body?.unchanged === true);

  r = await fetch(`${URL}/storage/v1/object/public/exercise-clips/dumbbell_shoulder_press.mp4?v=1`);
  const body = Buffer.from(await r.arrayBuffer());
  check(`clipul public se descarcă fără cont (${r.status})`, r.status === 200);
  check(`tipul e video/mp4 (${r.headers.get('content-type')})`, (r.headers.get('content-type') || '').split(';')[0] === 'video/mp4');
  check(`același conținut (${body.length} B)`, body.equals(clip));
  r = await fetch(`${URL}/storage/v1/object/public/exercise-clips/nu_exista.mp4`);
  check(`un clip lipsă dă eroare (${r.status})`, r.status >= 400);

  r = await fetch(object('anon.mp4'), { method: 'POST', headers: anonHeaders({ 'Content-Type': 'video/mp4' }), body: clip });
  check(`fără cont nu se urcă nimic (${r.status})`, !r.ok);
  r = await fetch(`${URL}/storage/v1/object/list/exercise-clips`, {
    method: 'POST', headers: anonHeaders({ 'Content-Type': 'application/json' }), body: JSON.stringify({ prefix: '' }),
  });
  const listed = r.ok ? await r.json() : [];
  check(`fără cont nu se listează bucket-ul (${r.status}, ${listed.length})`, Array.isArray(listed) && listed.length === 0);
  r = await fetch(object('text.mp4'), { method: 'POST', headers: consoleHeaders({ 'Content-Type': 'text/plain' }), body: 'nu e video' });
  check(`nici consola nu urcă alt tip decât MP4 (${r.status})`, !r.ok);
  r = await fetch(object('mare.mp4'), {
    method: 'POST', headers: consoleHeaders({ 'Content-Type': 'video/mp4' }), body: Buffer.alloc(2 * 1024 * 1024 + 1),
  });
  check(`nici consola nu urcă peste 2 MB (${r.status})`, !r.ok);
  r = await fetch(`${URL}/rest/v1/exercise_catalog?select=*`, { headers: anonHeaders() });
  check(`fără cont tabelul nu se citește direct (${r.status})`, !r.ok || (await r.json()).length === 0);

  const requirements = (await rpc('app_requirements', {})).body;
  check('app_requirements dă linkul spre Google Play',
    requirements?.android_store === 'https://play.google.com/store/apps/details?id=ro.forma.app' && requirements?.ios_store === null, requirements);
} finally {
  // Curățenie: clipul scos din bucket, rândul lui și linkul spre magazin.
  const r = await fetch(`${URL}/storage/v1/object/exercise-clips`, {
    method: 'DELETE', headers: consoleHeaders({ 'Content-Type': 'application/json' }), body: JSON.stringify({ prefixes: ['dumbbell_shoulder_press.mp4'] }),
  });
  check(`curățenie: clipul de probă șters din bucket (${r.status})`, r.ok);
  psql("delete from public.exercise_catalog where exercise_id = 'dumbbell_shoulder_press'");
  psql("delete from private.store_links where platform = 'android'");
}
finish();
