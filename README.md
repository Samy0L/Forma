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

## Verificări

```
flutter analyze
flutter test
```
