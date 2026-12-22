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

## Verificări

```
flutter analyze
flutter test
npx supabase test db
```
