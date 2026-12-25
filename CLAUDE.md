# Forma — aplicație de fitness pentru începători (Flutter, iOS + Android)

## Context
- Designul complet e în `design/`: citește `design/DESIGN.md` înainte de orice ecran nou.
  Valorile exacte (culori, mărimi, texte) sunt în `design/screens/*.dc.html`; capturile din `design/png/` arată rezultatul dorit.
- Implementăm UI-ul fidel designului. Nu inventa stiluri noi și nu folosi stilurile implicite Material
  (fără umbre/ripple-uri/culori Material implicite care nu sunt în design).

## Stack
- Flutter stabil, Dart 3, null safety.
- State: `flutter_riverpod`. Navigare: `go_router`. Limbi: `flutter_localizations` + `intl` cu ARB (ro implicit, en).
- Fonturi ca asset-uri: Archivo (variabil, axe wght/wdth) și Inter Tight.
- Date: deocamdată repository-uri cu interfețe și implementări mock în memorie. Backend-ul se alege mai târziu.

## Structură
```
lib/
  app/            # MaterialApp.router, temă, rute
  core/theme/     # AppColors, AppTypography, AppRadii, AppSpacing (din DESIGN.md §1)
  core/widgets/   # componentele reutilizabile (DESIGN.md §2)
  features/<feature>/{data,domain,presentation}/
  l10n/           # app_ro.arb, app_en.arb
```

## Reguli
- Toate culorile/fonturile/razele din `core/theme`, niciodată valori hex direct în ecrane.
- Toate textele din ARB.
- Ținte de atingere ≥ 44, `Semantics` pentru butoanele doar cu iconiță, respectă `MediaQuery.disableAnimations`.
- Logica de business (împărțire plan, greutate de start, progresie) în clase pure din `domain/`, cu teste unitare.
- După fiecare pas: `flutter analyze` fără erori și `flutter test` verde.
- Nu adăuga pachete în afara celor de mai sus fără să explici de ce.

## Git
- Lucrul se face pe ramura etapei; unirea în `main` doar cu aprobarea ta, de fiecare dată.
- La unire, fiecare comandă rulează doar dacă cea dinainte a reușit: `&&` între comenzi sau `|| exit 1` după fiecare
  (merge, tag, push). Tag-ul și push-ul nu pornesc dacă unirea a eșuat.
- Mesajele de commit și de unire din `-m` sau din fișier (`-F cale`), nu din heredoc (`-F -`).
- Înainte de push, verifică ce pleacă: `git log -1` pe `main` și `git rev-parse v<versiune>^{}` egal cu commit-ul unirii.
