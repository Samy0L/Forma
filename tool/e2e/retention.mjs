// Curățarea zilnică (pasul 16): un cont creat din aplicație și lăsat neconfirmat dispare după 7 zile
// (cu profilul și acordurile), unul nou rămâne, iar unul confirmat nu se atinge. Datele se
// „îmbătrânesc” direct în bază, apoi se rulează funcția jobului.
// Doar pe serverul local: cheile și garda vin din lib.mjs. Rulare: `node tool/e2e/run_all.mjs`.
import { check, confirmedUser, currentConsents, finish, psql, req, runId } from './lib.mjs';

const signUp = async (email) => {
  const r = await req('POST', '/auth/v1/signup', {
    email, password: 'parola-test-123', data: { first_name: 'Test', locality_siruta: 54984, consents: await currentConsents() },
  });
  check(`cont neconfirmat ${email.split('@')[0]}`, r.status === 200 && !r.body?.access_token, r.status);
};
const exists = (email) => psql(`select count(*) from auth.users where email = '${email}'`) === '1';

const old = `ret-e2e-vechi-${runId}@forma.invalid`;
const resent = `ret-e2e-retrimis-${runId}@forma.invalid`;
const fresh = `ret-e2e-nou-${runId}@forma.invalid`;
await signUp(old);
await signUp(resent);
await signUp(fresh);
const confirmed = await confirmedUser(`ret-e2e-confirmat-${runId}@forma.invalid`);

psql(`update auth.users set created_at = now() - interval '8 days', confirmation_sent_at = now() - interval '8 days' where email in ('${old}', '${resent}')`);
psql(`update auth.users set created_at = now() - interval '30 days' where id = '${confirmed.id}'`);
// „Retrimite emailul” din aplicație: confirmation_sent_at se mută acum.
const again = await req('POST', '/auth/v1/resend', { type: 'signup', email: resent });
check('„Retrimite emailul” merge pentru contul neconfirmat', again.status === 200, again);
check('retrimiterea mută data ultimului email',
  psql(`select confirmation_sent_at > now() - interval '1 minute' from auth.users where email = '${resent}'`) === 't');

const oldId = psql(`select id from auth.users where email = '${old}'`);
const result = JSON.parse(psql('select private.purge_retention()'));
check('jobul numără conturile șterse', result.unconfirmed_accounts >= 1, result);
check('neconfirmat de 8 zile: șters', !exists(old));
check('profilul și acordurile lui: șterse',
  psql(`select (select count(*) from public.profiles where id = '${oldId}') + (select count(*) from public.consents where user_id = '${oldId}')`) === '0');
check('emailul retrimis acum: contul rămâne', exists(resent));
check('neconfirmat de azi: rămâne', exists(fresh));
check('confirmat de 30 de zile: rămâne', exists(confirmed.email));
check('în jurnal: doar numerele, fără cont', psql(
  "select (details ? 'unconfirmed_accounts') and actor_id is null and target_user_id is null from private.audit_log where action = 'retention.purged' order by id desc limit 1") === 't');
check('jurnalul nu conține emailul', psql(`select count(*) from private.audit_log where details::text like '%${old}%'`) === '0');

const again2 = await req('POST', '/auth/v1/token?grant_type=password', { email: old, password: 'parola-test-123' });
check('contul șters nu mai poate intra', again2.status === 400, again2.status);
const recreated = await req('POST', '/auth/v1/signup', {
  email: old, password: 'parola-test-123', data: { first_name: 'Test', locality_siruta: 54984, consents: await currentConsents() },
});
check('„Creează contul din nou” cu același email: cont nou, de la zero', recreated.status === 200 && exists(old) &&
  psql(`select id from auth.users where email = '${old}'`) !== oldId, recreated.status);

psql(`delete from auth.users where email like 'ret-e2e-%-${runId}@forma.invalid'`);
check('curățenie: conturile de test șterse', psql(`select count(*) from auth.users where email like 'ret-e2e-%-${runId}@forma.invalid'`) === '0');
finish();
