// Ajutoarele comune ale verificărilor cap-coadă. Rulează DOAR pe serverul Supabase local (Docker).
//
// Cheile nu stau în niciun fișier: se citesc la pornire din `npx supabase status -o env`, se țin doar
// în memorie și nu se afișează niciodată. Garda refuză orice adresă care nu e 127.0.0.1 / localhost.
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');

function localStatus() {
  // Pe Windows `npx` e un `.cmd`, deci are nevoie de shell; argumentele sunt fixe.
  const out = execFileSync('npx', ['supabase', 'status', '-o', 'env'], {
    cwd: repoRoot,
    encoding: 'utf8',
    shell: process.platform === 'win32',
    stdio: ['ignore', 'pipe', 'ignore'],
  });
  return Object.fromEntries(
    out
      .split(/\r?\n/)
      .filter((line) => /^[A-Z_]+=/.test(line))
      .map((line) => {
        const i = line.indexOf('=');
        return [line.slice(0, i), line.slice(i + 1).replace(/^"|"$/g, '')];
      }),
  );
}

const status = localStatus();

/** Adresa API-ului local. */
export const URL = status.API_URL ?? '';
if (!/^http:\/\/(127\.0\.0\.1|localhost):\d+$/.test(URL)) {
  console.error('Oprit: verificările cap-coadă rulează doar pe serverul local (http://127.0.0.1 sau http://localhost).');
  process.exit(2);
}

/** Cheia publică locală (aceeași pe care o are aplicația). */
export const KEY = status.PUBLISHABLE_KEY || status.ANON_KEY;
if (!KEY) {
  console.error('Oprit: `npx supabase status` nu a dat cheia publică. Serverul local e pornit?');
  process.exit(2);
}

/**
 * Cheia de serviciu a serverului LOCAL (cea de demonstrație din Supabase CLI), doar pentru ce face
 * în mod normal consola (de ex. urcarea unui clip). Nu e niciodată cheia unui proiect din cloud:
 * garda de mai sus a oprit deja orice altă adresă.
 */
export const localServiceKey = () => status.SECRET_KEY || status.SERVICE_ROLE_KEY;

let failures = 0;
let passes = 0;

/** O verificare: `OK` sau `FAIL`, cu detalii doar la eșec. */
export function check(name, cond, extra = '') {
  if (cond) passes++;
  else failures++;
  const detail = cond ? '' : `  ${typeof extra === 'string' ? extra : JSON.stringify(extra)}`;
  console.log(`${cond ? 'OK  ' : 'FAIL'} ${name}${detail}`);
}

/** Încheie scriptul: codul 0 doar dacă toate verificările au trecut. */
export function finish() {
  console.log(`\n${passes} verificări trecute, ${failures} eșuate`);
  process.exit(failures ? 1 : 0);
}

export const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

/** O comandă SQL pe baza locală (containerul Docker), ca `postgres`. */
export const psql = (sql) =>
  execFileSync('docker', ['exec', 'supabase_db_forma', 'psql', '-U', 'postgres', '-tAc', sql], {
    encoding: 'utf8',
  }).trim();

export async function req(method, urlPath, body, token, extraHeaders = {}) {
  const response = await fetch(URL + urlPath, {
    method,
    headers: { apikey: KEY, Authorization: `Bearer ${token || KEY}`, 'Content-Type': 'application/json', ...extraHeaders },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    json = text;
  }
  return { status: response.status, body: json };
}

export const rpc = (name, params, token) => req('POST', `/rest/v1/rpc/${name}`, params, token);

export const insert = (table, values, token, select) =>
  req('POST', `/rest/v1/${table}${select ? `?select=${select}` : ''}`, values, token, {
    Prefer: 'return=representation',
    ...(select ? { Accept: 'application/vnd.pgrst.object+json' } : {}),
  });

/** Refuzul unei funcții de pe server, cu mesajul ei (de ex. `admin_required`). */
export const refused = (response, message) => response.status >= 400 && response.body?.message === message;

/** Conținutul unui token (fără verificarea semnăturii; doar pentru verificări). */
export const claims = (token) => JSON.parse(Buffer.from(token.split('.')[1], 'base64url').toString());

function base32(secret) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  let bits = '';
  for (const c of secret.replace(/=+$/, '').toUpperCase()) bits += alphabet.indexOf(c).toString(2).padStart(5, '0');
  const out = [];
  for (let i = 0; i + 8 <= bits.length; i += 8) out.push(parseInt(bits.slice(i, i + 8), 2));
  return Buffer.from(out);
}

/** Codul TOTP (RFC 6238, SHA-1, 6 cifre, 30 s), ca o aplicație de autentificare. */
export function totp(secret, at = Date.now()) {
  const counter = Buffer.alloc(8);
  counter.writeBigUInt64BE(BigInt(Math.floor(at / 30000)));
  const h = crypto.createHmac('sha1', base32(secret)).update(counter).digest();
  const o = h[h.length - 1] & 15;
  return String((h.readUInt32BE(o) & 0x7fffffff) % 1e6).padStart(6, '0');
}

/** Un sufix unic pentru adresele conturilor de test ale unei rulări. */
export const runId = Date.now().toString(36);

/** Versiunile documentelor legale în vigoare (din `supabase/seed.sql`). */
export async function currentConsents(kinds = ['terms', 'privacy']) {
  const docs = (await req('GET', '/rest/v1/current_legal_documents?select=kind,version')).body;
  return kinds.map((kind) => ({ kind, version: docs.find((d) => d.kind === kind)?.version }));
}

/**
 * Un cont de test creat ca din aplicație, confirmat direct în bază (fără email), apoi autentificat.
 * Întoarce `{ email, token, id }`.
 */
export async function confirmedUser(email, { siruta = 54984, firstName = 'Test', password = 'parola-test-123' } = {}) {
  const signup = await req('POST', '/auth/v1/signup', {
    email,
    password,
    data: { first_name: firstName, locality_siruta: siruta, consents: await currentConsents() },
  });
  check(`cont nou ${email.split('@')[0]}`, signup.status === 200, signup);
  psql(`update auth.users set email_confirmed_at = now() where email = '${email}'`);
  const login = await req('POST', '/auth/v1/token?grant_type=password', { email, password });
  check(`intrare ${email.split('@')[0]}`, login.status === 200, login.status);
  return { email, token: login.body?.access_token, id: login.body?.user?.id };
}
