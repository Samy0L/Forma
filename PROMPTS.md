# Prompturi pentru Claude Code — dă-le pe rând, câte unul pe sesiune

Lucrează în etape. După fiecare etapă: rulează aplicația (`flutter run`), verifică ecranele față de capturile din
`design/png/`, cere corecturi dacă e cazul, apoi fă commit în git înainte de etapa următoare.

---

## Etapa 1 — fundația: temă și componente

```
Citește CLAUDE.md și design/DESIGN.md. Apoi uită-te la toate fișierele din design/screens/ (și la design/png/ dacă există).

Sarcina ta acum, doar fundația, fără ecrane finale:
1. Configurează proiectul Flutter existent după CLAUDE.md: pachetele din Stack, structura de foldere, go_router, Riverpod, localizare ro/en cu ARB.
2. Adaugă fonturile Archivo (variabil, cu axele wght și wdth) și Inter Tight ca asset-uri. Spune-mi exact de unde să descarc fișierele dacă nu le poți descărca tu.
3. Creează tema în lib/core/theme din DESIGN.md §1: AppColors (tema deschisă și cea închisă), AppTypography (display condensat cu FontVariation, cifre tabulare, corp, eyebrow), AppRadii, AppSpacing.
4. Creează toate componentele din DESIGN.md §2 în lib/core/widgets, copiind exact mărimile și stările din fișierele .dc.html.
5. Fă un ecran temporar „Galerie componente” care le arată pe toate, în toate stările (normal, selectat, dezactivat), pe fundal deschis și închis.

Înainte să scrii cod, spune-mi planul în câteva puncte și ce pachete adaugi. La final rulează flutter analyze și flutter test.
```

## Etapa 2 — onboarding

```
Implementează fluxul de onboarding din design/DESIGN.md §3, fidel fișierelor: Main, Chestionar, PozeCorp, Scanare, Echipament, Forta, Zile, Plan.
- Folosește doar componentele și tema din lib/core. Dacă îți lipsește o componentă, adaug-o acolo, nu în ecran.
- Starea onboarding-ului (obiectiv, nivel, timp, profil echipament, aparate, forță de start, zile) într-un provider Riverpod.
- Scanarea: deocamdată camera reală cu pachetul camera, dar recunoașterea aparatelor e un serviciu mock (EquipmentRecognizer) care returnează lista din Echipament.dc.html. Lasă interfața gata pentru un serviciu real de recunoaștere.
- Logica din DESIGN.md §5 (împărțirea pe zile, greutatea de start cu Epley și pașii pe echipament, „Nu știu încă” → set de test) în domain/, cu teste unitare.
- Generarea planului (PlanGenerator) folosește aparatele confirmate, zilele, obiectivul și greutățile de start. Rezultatul trebuie să arate ca Plan.dc.html.
- Pozele corpului: doar UI-ul și fluxul acum; stocarea criptată o facem într-o etapă separată.
Arată-mi planul înainte de cod.
```

## Etapa 3 — antrenament

```
Implementează Azi, Exercitiu (cu ExercisePlayer), Ghidat și Inlocuire, plus bara de taburi (TabBar.dc.html), după DESIGN.md.
- ExercisePlayer după DESIGN.md §4: un strat de animație abstract (ExerciseAnimation) cu o implementare temporară CustomPainter care reproduce manechinul și mișcarea din ModelExercitiu.dc.html, plus stratul de indicații (cue-uri, arc 90°, inel tempo, săgeți, serii × repetări) sincronizat cu un AnimationController de 3 s. Indicațiile vin din date (ExerciseMedia), nu sunt hardcodate. Respectă MediaQuery.disableAnimations și butonul de pauză.
- Antrenamentul ghidat ca state machine testată: serii, steppere, pauză 90 s cu numărătoare reală, sari peste, următorul exercițiu, salvarea istoricului.
- Progresia automată din DESIGN.md §5, cu teste.
- Înlocuirea arată doar variante posibile cu echipamentul profilului activ, pentru aceiași mușchi; „Doar azi” sau „Permanent în plan”.
Arată-mi planul înainte de cod.
```

## Etapa 4 — progres, poze private, comunitate

```
Implementează Progres, Comparator și Comunitate după DESIGN.md.
- Progres: calendar lunar din istoricul antrenamentelor, recorduri personale, serie de săptămâni.
- Poze private (DESIGN.md §6): stocare criptată pe dispozitiv (cheie în flutter_secure_storage), acces cu local_auth, opțiunea „doar pe acest telefon”, comparator înainte/după cu slider, reminder lunar cu notificare locală.
- Comunitate: UI complet cu date mock și interfețe pentru un backend de chat (ChatRepository). Locație doar aproximativă (oraș/cartier), cerută cu explicație înainte de dialogul sistemului; raportare și blocare.
Arată-mi planul înainte de cod.
```

## Etapa 5 — backend (când ești gata)

```
Propune-mi 2 variante de backend pentru: conturi, sincronizarea planurilor și a istoricului, chat de grup pe zone aproximative cu moderare, recunoașterea aparatelor din poze și stocarea opțională în cloud a pozelor criptate. Compară costuri, complexitate și confidențialitate, apoi așteaptă alegerea mea înainte de implementare.
```





Etapa 4: o testez pe telefon, apoi fă merge la etapa-4 în main și push. Etapa 5 o începi pe ramura etapa-5, din main.

Planul Etapei 5 e aprobat. Răspunsuri:
1. Grupuri pe localitate SIRUTA: da. Excepție: în București, grupurile sunt pe sector (sectoarele au coduri SIRUTA proprii). Lasă posibilitatea ca un admin să împartă mai târziu și alte orașe mari.
2. Da.
3. Da, push-ul în TODO.
4. Da, cu condiția ca panoul să nu conțină niciodată cheia service_role: toate acțiunile adminului trec prin funcții pe server care verifică rolul și scriu în jurnal.
5. Da.
6. Ștergere, cu o excepție: mesajele raportate și aflate în moderare se păstrează maximum 90 de zile, doar pentru moderare, apoi se șterg automat. Notează asta pentru Politica de confidențialitate.
7. Da, instalez Docker Desktop.

Funcții noi pentru Etapa 5 (logica acum, ecranele după ce primești designul):

A. Plan flexibil (doar pe telefon, fără server):
1. La o sesiune planificată, pe Azi și în Plan: „Mută pe altă zi” (o zi din săptămâna curentă fără altă sesiune) sau „Sari peste” (sesiune marcată sărită, nu ratată; seria de săptămâni și progresia nu se strică). Ordinea sesiunilor se păstrează: sesiunea sărită devine următoarea.
2. „Antrenament în plus”, o sesiune adaptată:
   - numără seriile efective pe fiecare grupă musculară din ultimele 72 de ore, ponderate după cât de recente sunt;
   - alege grupele cele mai odihnite și construiește sesiunea din catalog, cu echipamentul profilului activ, accidentările, accentul, greutățile după sex și durata aleasă;
   - grupele lucrate intens în ultimele 48 de ore nu primesc exerciții grele;
   - dacă toate grupele sunt obosite, propune mobilitate și cardio ușor, cu explicație;
   - afișează motivul alegerii (ex. „Ai lucrat picioarele ieri și pieptul alaltăieri, azi: spate și umeri.”);
   - avertisment la a 3-a zi la rând sau peste 5 antrenamente pe săptămână;
   - sesiunea intră în istoric, contează la recorduri și progresie, dar nu schimbă programul planificat.
   Logica în domain/, clase pure, cu teste: nimic făcut în ultimele 3 zile, totul obosit, doar gantere, accidentare la umăr, a 3-a zi la rând.

B. Sincronizare cu calendarul:
- Prin calendarul telefonului (EventKit pe iOS, Calendar Provider pe Android), nu prin API-ul Google.
- Opțional, din Profil: utilizatorul alege calendarul (Google, iCloud, Outlook...) și ora preferată de antrenament. Permisiunea se cere cu explicație; pe iOS, doar acces de scriere, dacă nu e pornită citirea.
- Scrie antrenamentele planificate pe următoarele 4 săptămâni, cu durata sesiunii. Le actualizează la orice schimbare (mutare, sărire, zi în plus, plan nou) și le șterge la dezactivare, doar pe cele create de aplicație.
- Titlu neutru: „Forma · Antrenament”, fără greutăți, exerciții sau accidentări.
- Opțional, cu bifă separată: citește doar intervalele ocupate (nu titlurile), pe telefon, ca să sugereze zile libere la „Mută pe altă zi” și la alegerea zilelor. Nimic din calendar nu pleacă de pe telefon.
- Propune-mi pachetul (ex. device_calendar): verifică dacă e întreținut și ce permisiuni adaugă în manifest și în Info.plist.

Pune A și B în planul Etapei 5 ca pași separați, cu logica înaintea ecranelor, și arată-mi numerotarea nouă.

Ecranele noi (cont, consimțăminte, cererea unui grup, profil, avatare, panoul de admin): nu le compune singur. Le primești din design înainte de pasul 3. Până atunci lucrează la pașii 1 și 2, care nu au interfață.
