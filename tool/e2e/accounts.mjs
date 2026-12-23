// Conturile (pașii 5–6): documentele legale, căutarea localității, crearea contului cu acordurile,
// confirmarea obligatorie, tokenul minim (doar id-ul și rolul) și metadatele scoase din cont.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { check, claims, currentConsents, finish, psql, req, runId } from './lib.mjs';

const password = 'parola-test-123';

const docs = (await req('GET', '/rest/v1/current_legal_documents?select=kind,version')).body;
check('documentele în vigoare se citesc fără cont', Array.isArray(docs) && ['terms', 'privacy'].every((k) => docs.some((d) => d.kind === k)), docs);

const found = (await req('POST', '/rest/v1/rpc/search_localities', { query: 'cluj-nap', max_results: 20 })).body;
const cluj = Array.isArray(found) ? found[0] : null;
check('căutarea localității: Cluj-Napoca, municipiu, județul Cluj',
  cluj?.name === 'Cluj-Napoca' && cluj?.uat_kind === 'municipiu' && cluj?.county_name === 'Cluj', found);

const email = `acc-e2e-${runId}@forma.invalid`;
const signup = await req('POST', '/auth/v1/signup', {
  email, password,
  data: { first_name: 'Ioana', last_name: 'Pop', phone: '+40722123456', locality_siruta: cluj?.siruta ?? 54984, consents: await currentConsents() },
});
check('contul nou se creează', signup.status === 200, signup);
check('fără sesiune până la confirmarea emailului', !signup.body?.access_token);
check('profilul există, cu localitatea aleasă',
  psql(`select p.first_name || '|' || p.locality_siruta from public.profiles p join auth.users u on u.id = p.id where u.email = '${email}'`) === `Ioana|${cluj?.siruta ?? 54984}`);
check('acordurile, cu versiunea documentului',
  psql(`select string_agg(c.kind || ':' || c.version, ',' order by c.kind::text) from public.consents c join auth.users u on u.id = c.user_id where u.email = '${email}'`)
    === (await currentConsents()).map((c) => `${c.kind}:${c.version}`).sort().join(','));
check('metadatele contului nu mai păstrează prenumele, localitatea sau acordurile',
  psql(`select coalesce(raw_user_meta_data ?| array['first_name','last_name','phone','locality_siruta','consents'], false) from auth.users where email = '${email}'`) === 'f');

const noPrivacy = await req('POST', '/auth/v1/signup', {
  email: `acc-e2e-fara-${runId}@forma.invalid`, password,
  data: { first_name: 'X', locality_siruta: 54984, consents: (await currentConsents(['terms'])) },
});
check('fără Politica de confidențialitate: refuzat', noPrivacy.status >= 400, noPrivacy.status);
check('și contul nu rămâne creat', psql(`select count(*) from auth.users where email = 'acc-e2e-fara-${runId}@forma.invalid'`) === '0');

const early = await req('POST', '/auth/v1/token?grant_type=password', { email, password });
check('intrarea înainte de confirmare: refuzată', early.status === 400 && early.body?.error_code === 'email_not_confirmed', early.body?.error_code);

psql(`update auth.users set email_confirmed_at = now() where email = '${email}'`);
const login = await req('POST', '/auth/v1/token?grant_type=password', { email, password });
check('după confirmare: intrarea merge', login.status === 200, login.status);
const c = claims(login.body.access_token);
check('tokenul: rolul „user”, fără date personale',
  c.app_role === 'user' && c.email === '' && c.phone === '' && !('user_metadata' in c) && !('app_metadata' in c), Object.keys(c));

const profile = await req('GET', '/rest/v1/profiles?select=first_name,locality_siruta', undefined, login.body.access_token);
check('profilul se citește cu tokenul lui', profile.status === 200 && profile.body?.length === 1 && profile.body[0].first_name === 'Ioana', profile);
const anonymous = await req('GET', '/rest/v1/profiles?select=first_name');
check('fără cont, niciun profil', anonymous.status !== 200 || anonymous.body.length === 0, anonymous);

psql(`select private.set_role('${email}', 'admin')`);
const asAdmin = await req('POST', '/auth/v1/token?grant_type=password', { email, password });
check('rolul dat din consolă ajunge în token', claims(asAdmin.body.access_token).app_role === 'admin');
psql(`select private.set_role('${email}', null)`);
const back = await req('POST', '/auth/v1/token?grant_type=password', { email, password });
check('și se ia înapoi', claims(back.body.access_token).app_role === 'user');

psql(`delete from auth.users where email like 'acc-e2e-%-${runId}@forma.invalid' or email = '${email}'`);
check('curățenie: conturile de test șterse', psql(`select count(*) from auth.users where email like 'acc-e2e-%${runId}@forma.invalid'`) === '0');
finish();
