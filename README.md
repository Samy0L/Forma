# Forma

Aplicație de fitness pentru începători (Flutter, iOS și Android). Designul e în `design/`,
regulile proiectului în `CLAUDE.md`, sarcinile amânate în `TODO.md`, lista pentru lansare
în `LANSARE.md`.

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

**„Ajutor și contact” din Profil** (Etapa 6), tot din `env/<mediu>.json`. Fiecare rând apare doar
cu valoarea lui validă; fără niciuna, grupul lipsește:

| Variabila | Ce e | Implicit |
|---|---|---|
| `FORMA_SUPPORT_EMAIL` | adresa de suport, de forma `nume@domeniu.tld` („Scrie-ne” deschide aplicația de email) | gol = fără rând |
| `FORMA_SUPPORT_URL` | pagina de suport, doar `https://` („Pagina de suport” deschide browserul) | gol = fără rând |

## Serverul local (Docker)

Schema bazei de date stă în `supabase/migrations/`, iar testele regulilor de acces în
`supabase/tests/database/`. Cerințe: Docker Desktop pornit și Node.js. Supabase CLI e fixat în
`package.json` (o singură dată: `npm install`).

```
npx supabase start -x realtime,storage-api,imgproxy,studio,edge-runtime,logflare,vector,supavisor,postgres-meta
npm run test:db           # baza de la zero, apoi testele SQL (pgTAP); merg și după scripturile e2e
npx supabase db reset     # baza de la zero: migrările și supabase/seed.sql
npx supabase stop
```

Două joburi `pg_cron` zilnice curăță datele vechi:
- `forma-purge-moderation` (03:17 UTC) șterge mesajele păstrate pentru moderare după 90 de zile;
- `forma-retention` (03:47 UTC) șterge jurnalul de administrare mai vechi de 2 ani, suspendările încheiate de peste 2 ani și conturile neconfirmate de peste 7 zile;
- `forma-recognition-usage` (04:07 UTC) șterge contorul scanărilor mai vechi de ieri.

Le poți rula și de mână pe serverul local: `select private.purge_retention();`.

`npx supabase status` arată URL-ul și cheile locale (doar pentru calculatorul tău). Lista
localităților se regenerează cu `tool/siruta/build_siruta.py` (instrucțiunile sunt în fișier).

### Verificările cap-coadă (`tool/e2e/`)

Scripturi Node care fac aceleași apeluri ca aplicația și panoul (REST, Realtime, Storage, TOTP) pe
**serverul local**: conturile, sincronizarea, ștergerea și exportul, Comunitatea, cererile de grup,
moderarea, panoul, clipurile și curățarea zilnică. Nu intră în `flutter test`, pentru că cer Docker.

```
npx supabase start -x imgproxy,studio,edge-runtime,logflare,vector,supavisor,postgres-meta
node tool/e2e/run_all.mjs            # toate, cu rezumatul la final
node tool/e2e/run_all.mjs community  # doar cele care conțin „community” în nume
```

- **Rulează doar pe serverul local.** `tool/e2e/lib.mjs` refuză orice adresă care nu e
  `http://127.0.0.1` sau `http://localhost` și se oprește.
- **Cheile nu stau în niciun fișier.** Se citesc la fiecare rulare din `npx supabase status`, se țin
  doar în memorie și nu se afișează. `clips.mjs` folosește cheia de serviciu a serverului local (cea
  de demonstrație din Supabase CLI) doar ca să urce clipul de probă, cum ar face consola.
- Serverul trebuie pornit cu Realtime și Storage (comanda de mai sus, nu cea scurtă de la început).
- Fiecare script își șterge conturile la final. Dacă unul se oprește la jumătate, conturile lui
  (`…@forma.invalid`, `…@example.com`) rămân; `npx supabase db reset` le șterge.

### Măsurătoarea recunoașterii aparatelor (`tool/vision_eval/`)

Script Python care compară Claude Haiku 5.5, Claude Sonnet 5.6 și Gemini 3.8 Flash pe poze reale cu
aparate, pe Vertex AI, doar pe endpoint-ul „eu” și doar cu autentificarea gcloud. Pozele stau în afara
repo-ului. Pașii (proiectul Google Cloud, modelele, alerta de buget, rularea) sunt în
`tool/vision_eval/README.md`. Testele, cu un client fals:
`python -m unittest discover -s tool/vision_eval/tests`.

### Funcția `recognize-equipment` (`supabase/functions/`)

Edge Function (Deno/TypeScript, fără dependențe) care primește poza pregătită pe telefon și întoarce
tipul aparatului. Verifică configurarea (doar regiunea „eu”), sesiunea, poza (JPEG ≤ 1024 px, fără
metadate), apoi acordul și limita de 30 pe zi prin `begin_equipment_recognition()`, cu tokenul
utilizatorului. Abia apoi cheamă modelul pe Vertex AI și verifică răspunsul. Promptul și regulile stau
în `supabase/functions/_shared/equipment_recognition.json`, împreună cu `tool/vision_eval`.

```
npm run test:functions   # testele Deno, cu model și fetch false, fără rețea
npm run lint:functions   # deno lint și deno fmt --check
```

Deno e în `package.json`, doar pentru teste. **Funcția nu e publicată** (nici pe forma-dev): secretele
(`RECOGNITION_MODEL`, `RECOGNITION_REGION=eu`, `RECOGNITION_EFFORT`, `GOOGLE_CLOUD_PROJECT`,
`GOOGLE_SERVICE_ACCOUNT_JSON`) și publicarea sunt în LANSARE.md. Fără configurare răspunde
`not_configured`, iar aplicația trece la alegerea din listă.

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
  cu codul;
- după 30 de minute fără activitate (clic, tastă, derulare), panoul închide singur sesiunea; cu un
  minut înainte apare o bandă cu numărătoarea inversă și „Rămân conectat”.

Pe serverul local, autentificarea în doi pași (TOTP) e pornită din `supabase/config.jsonc`
(`auth.mfa.totp`). Pe un proiect Supabase din cloud, verifică în Authentication → Multi-Factor
că TOTP e activ.

## Alimentele (`tool/foods/`)

Setul de bază pentru jurnalul alimentar (`assets/data/foods.json`) se construiește din USDA FoodData Central (CC0).
Descarci două arhive și le lași ca .zip, în afara proiectului:

- https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_sr_legacy_food_csv_2018-04.zip
- https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_survey_food_json_2024-10-31.zip

```
python -I tool/foods/build_foods.py <sr_legacy.zip> <survey.zip> assets/data/foods.json
python -I tool/foods/build_foods.py <sr_legacy.zip> <survey.zip> --search "rice, white"   # caută în USDA
```

Ce alimente intră, cu numele și unitățile lor, scrie în `tool/foods/foods.txt`. Scriptul verifică fiecare
aliment (calorii față de macronutrienți, gramele unităților, nume, id-uri) și nu scrie nimic dacă găsește o problemă.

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

## Statistici și rapoarte de erori (PostHog, Sentry)

Ambele merg **doar cu găzduire în UE** și **doar cu bifa „Statistici anonime”**, citită de pe
server la fiecare pornire. Fără cont, fără server, fără internet la pornire sau fără chei, nu
pornește nimic, iar aplicația merge normal. Codul e în `lib/features/telemetry/`, iar deciziile
în `DECIZII-AUTONOM.md`, „Plan pas 15”.

Cheile se pun în `env/dev.json` (ignorat de git), lângă cele Supabase:

| Variabila | Ce e | Implicit |
|---|---|---|
| `FORMA_POSTHOG_KEY` | cheia **de proiect** PostHog (`phc_…`), publică. Cheia personală (`phx_…`) e refuzată | gol = fără statistici |
| `FORMA_POSTHOG_HOST` | doar `https://eu.i.posthog.com` | gol = UE |
| `FORMA_SENTRY_DSN` | DSN-ul proiectului Sentry din UE: `https://<cheie>@o<nr>.ingest.de.sentry.io/<proiect>` | gol = fără rapoarte de erori |
| `FORMA_TELEMETRY_IN_DEBUG` | `true` pornește telemetria și într-un build de debug (pentru testul pe telefon) | oprită în debug |
| `FORMA_ENVIRONMENT` | `prod` sau `dev`, eticheta din Sentry | `dev` |

O valoare greșită (altă regiune, cheie personală, DSN fără `.de.`) oprește doar serviciul ei; în
debug, consola spune de ce. Nu se pune niciodată în aplicație o cheie personală PostHog sau un
token Sentry.

**Ce pleacă la PostHog.** Doar evenimentele de mai jos, fiecare cu `app_language` (`ro` / `en`),
plus sistemul, versiunea aplicației și tipul dispozitivului. Fără profil de persoană, fără IP
(GeoIP oprit), fără capturi automate (ecrane, atingeri, replay, sondaje, erori) și fără niciun
text scris de utilizator. Un filtru din aplicație aruncă orice alt eveniment sau proprietate.

| Eveniment | Proprietăți |
|---|---|
| `app_opened` | `has_plan` |
| `account_created` | (niciuna) |
| `plan_created` | `first_plan`, `goal`, `level`, `session_length` (minute), `days_per_week`, `split`, `profile`, `equipment_count`, `focus` (grupa musculară preferată) |
| `workout_started` | `session_kind`, `exercise_count`, `rescheduled` |
| `workout_completed` | `session_kind`, `duration_bucket` (`under_20` / `20_40` / `40_60` / `60_plus`), `exercises_done`, `exercises_planned`, `sets_done`, `replacements_count`, `warmup` |
| `exercise_replaced` | `from_exercise`, `to_exercise` (cheile catalogului), `option_rank` (fără motiv) |
| `session_rescheduled` | `action` (`skip` / `move`), `session_kind` |
| `extra_workout_started` | `kind`, `warning_shown` |
| `exercise_guide_opened` | `exercise`, `media` (`clip` / `mannequin` / `silhouette`) |
| `progress_opened` | `section` (`overview` / `records` / `comparator`) |
| `calendar_sync_changed` | `enabled` |
| `community_opened` | `has_group` |
| `community_message_sent` | (niciuna; fără text) |
| `community_message_reported` | `reason` (categoria) |
| `group_requested` | (niciuna) |
| `data_exported` | (niciuna) |
| `update_required_shown` | `store_link` |

Nu există evenimente despre pozele corporale, sex, vârstă, greutăți, accidentări, localitate sau
email.

**Ce pleacă la Sentry.** Erorile din aplicație, cu modelul telefonului și versiunea sistemului.
Fără utilizator, IP, numele dispozitivului, fusul orar, capturi de ecran sau măsurători de
performanță. Erorile Supabase rămân doar cu tipul și codul. Emailurile, telefoanele, id-urile și
tokenurile din mesaje se înlocuiesc, iar adresele din urme rămân fără parametri. Crash-urile
native (Java, Kotlin, Swift) nu trec prin filtrul din Dart: pentru ele există regula din consola
Sentry (vezi `TODO.md`).

**La retragerea acordului, la deconectare și la ștergerea contului** se opresc amândouă, iar
fișierele lor de pe telefon (id-ul de instalare, cozile) se șterg. Telemetria nu mai pornește
până la următoarea pornire a aplicației, iar atunci are id-uri noi.

## Verificări

```
flutter analyze
flutter test
npm run test:db
npm run test:functions
python -m unittest discover -s tool/vision_eval/tests
python tool/foods/test_build_foods.py
```
