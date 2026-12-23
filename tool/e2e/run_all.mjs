// Rulează toate verificările cap-coadă, pe rând, DOAR pe serverul Supabase local.
//
//   npx supabase start -x imgproxy,studio,edge-runtime,logflare,vector,supavisor,postgres-meta
//   node tool/e2e/run_all.mjs            # toate
//   node tool/e2e/run_all.mjs sync       # doar cele care conțin „sync” în nume
//
// Cer Realtime (Comunitatea) și Storage (clipurile), deci serverul pornește fără să le excludă.
// Cheile se citesc din `npx supabase status` la fiecare rulare și nu se afișează.
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const scripts = [
  'accounts.mjs',
  'sync.mjs',
  'account_deletion.mjs',
  'community.mjs',
  'group_requests.mjs',
  'moderation.mjs',
  'admin_panel.mjs',
  'clips.mjs',
  'retention.mjs',
];
const filter = process.argv[2];
const chosen = filter ? scripts.filter((s) => s.includes(filter)) : scripts;
if (chosen.length === 0) {
  console.error(`Niciun script nu conține „${filter}”. Scripturile: ${scripts.join(', ')}`);
  process.exit(2);
}

const results = [];
for (const script of chosen) {
  console.log(`\n=== ${script}`);
  const run = spawnSync(process.execPath, [path.join(here, script)], { stdio: 'inherit' });
  results.push([script, run.status]);
  // Garda din lib.mjs (2): serverul nu e local sau nu e pornit; nu are rost să continuăm.
  if (run.status === 2) break;
}

console.log('\n=== Rezumat');
for (const [script, status] of results) console.log(`${status === 0 ? 'OK  ' : 'FAIL'} ${script}`);
const failed = results.filter(([, status]) => status !== 0).length;
console.log(failed ? `\n${failed} din ${results.length} scripturi au eșuat.` : `\nToate cele ${results.length} scripturi au trecut.`);
process.exit(failed ? 1 : 0);
