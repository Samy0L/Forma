# Forma

Aplicație de fitness pentru începători (Flutter, iOS și Android). Designul e în `design/`,
regulile proiectului în `CLAUDE.md`, sarcinile amânate în `TODO.md`.

## Rulare

Fără server, totul merge pe telefon (plan, antrenamente, poze, Comunitatea cu date de test):

```
flutter run
```

Cu serverul Supabase (Etapa 5):

1. Copiază `env/example.json` în `env/dev.json` (ignorat de git).
2. Completează din Supabase → Settings → API:
   - `FORMA_SUPABASE_URL`: Project URL, de forma `https://<proiect>.supabase.co`;
   - `FORMA_SUPABASE_PUBLISHABLE_KEY`: cheia **publishable** (`sb_publishable_…`) sau cheia veche **anon**.
3. Rulează:

```
flutter run --dart-define-from-file=env/dev.json
```

Cheia secretă (`sb_secret_…` / `service_role`) nu se pune niciodată în aplicație: e refuzată
la pornire. Datele sunt apărate de regulile de acces de pe server (RLS).

Pentru serverul local din Docker (Supabase CLI), URL-ul poate fi `http://127.0.0.1:54321`
(`http://10.0.2.2:54321` din emulatorul Android, adresa calculatorului din rețea de pe un
telefon). Adresele `http` sunt acceptate doar în debug și doar pentru servere locale.

## Serverul local (Docker)

Schema bazei de date stă în `supabase/migrations/`, iar testele regulilor de acces în
`supabase/tests/database/`. Cerințe: Docker Desktop pornit și Node.js. Supabase CLI e fixat în
`package.json` (o singură dată: `npm install`).

```
npx supabase start -x realtime,storage-api,imgproxy,studio,edge-runtime,logflare,vector,supavisor,postgres-meta
npx supabase test db      # testele SQL (pgTAP)
npx supabase db reset     # baza de la zero: migrările și supabase/seed.sql
npx supabase stop
```

`npx supabase status` arată URL-ul și cheile locale (doar pentru calculatorul tău). Lista
localităților se regenerează cu `tool/siruta/build_siruta.py` (instrucțiunile sunt în fișier).

## Panoul de administrare, local

Panoul (`lib/admin/`, după `design/screens/Admin.dc.html`) e o aplicație Flutter web din același
repo. **Rulează doar pe calculatorul tău: nu se publică nicăieri.** Nu urca `build/web` pe niciun
server și nu-l pune la dispoziție altcuiva.

1. Contul tău primește rolul de admin **doar din consola serverului** (SQL Editor în Supabase sau
   `psql` pe serverul local), niciodată din aplicație sau din panou:

   ```sql
   select private.set_role('emailul@tau.ro', 'admin');
   select private.set_role('emailul@tau.ro', null);   -- înapoi la utilizator obișnuit
   ```

   Rolul ajunge în token: dacă erai deja conectat, ieși și intră din nou.
2. Pornește panoul cu aceeași configurare ca aplicația (`env/dev.json`, doar cheia publică):

   ```
   flutter run -d chrome -t lib/admin/main.dart --dart-define-from-file=env/dev.json
   ```

   Pentru serverul local, `FORMA_SUPABASE_URL` e `http://127.0.0.1:54321` (adresele `http` merg
   doar în modul debug, adică cu `flutter run`).
3. Intri cu emailul și parola contului, apoi **autentificarea în doi pași e obligatorie**:
   - prima dată, panoul arată o cheie (și un link `otpauth://`) de adăugat într-o aplicație de
     autentificare (Google Authenticator, Aegis, 1Password etc.), apoi cere primul cod;
   - după aceea, la fiecare intrare, cere codul de 6 cifre;
   - fără cod, panoul nu arată nimic. Un cont fără rolul de admin vede doar „Contul nu are acces”.

Securitate:
- panoul primește doar cheia publică (`sb_publishable_…` / anon), ca aplicația. Cheia secretă
  (`sb_secret_…` / `service_role`) e refuzată la pornire și nu se pune niciodată în panou;
- toate acțiunile trec prin funcțiile de pe server (`admin_*`, `moderation_cases`, `moderate_*`),
  care verifică rolul de admin și autentificarea în doi pași (`aal2`) și scriu în jurnal;
- sesiunea stă doar în memoria paginii: la reîncărcare sau la închiderea paginii intri din nou,
  cu codul.

Pe serverul local, autentificarea în doi pași (TOTP) e pornită din `supabase/config.jsonc`
(`auth.mfa.totp`). Pe un proiect Supabase din cloud, verifică în Authentication → Multi-Factor
că TOTP e activ.

## Catalogul exercițiilor și clipurile

Catalogul e în aplicație (`ExerciseCatalog`). Serverul poate doar **corecta** exercițiile pe care
aplicația le cunoaște: ghidul ro/en, greutatea de start, seriile și repetările, „scos din planurile
noi” și clipul, cu datele lui. Corecturile:
- intră **doar prin migrări** (tabelul `public.exercise_catalog`), deci se văd în git;
- sunt validate din nou pe telefon; ce nu e valid se ignoră și rămâne valoarea din aplicație;
- se descarcă la pornire, chiar și fără cont, și se aplică la **pornirea următoare**;
- nu schimbă istoricul, iar un exercițiu scos rămâne în planurile create înainte.

Clipurile (MP4, cel mult 2 MB) se urcă din consola Supabase în bucket-ul `exercise-clips`, care se
poate citi public; nimeni nu le poate urca din aplicație sau din panou. Specificațiile, exemplul de
migrare și lista de corespondență cu prompturile sunt în `design/animatii/CLIPURI.md`. Clipul de
probă și datele lui pentru forma-dev sunt în `tool/clips/`.

Linkurile spre magazine, după publicare, din SQL Editor:

```sql
insert into private.store_links (platform, url) values
  ('ios', 'https://apps.apple.com/ro/app/forma/id…'),
  ('android', 'https://play.google.com/store/apps/details?id=…')
on conflict (platform) do update set url = excluded.url, updated_at = now();
```

Linkul trebuie să fie `https`, pe `apps.apple.com` sau pe `play.google.com`. Altfel serverul îl
refuză, iar telefonul îl ignoră. Butonul „Deschide magazinul” apare pe „Actualizează aplicația”
doar când există un link valid.

## Verificări

```
flutter analyze
flutter test
npx supabase test db
```
