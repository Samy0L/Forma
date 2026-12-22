# TODO

Sarcinile amânate ale proiectului. Orice sarcină amânată de acum încolo se trece aici.

## De făcut pe Mac

- [ ] **Textele permisiunilor iOS în engleză și română.** Acum `ios/Runner/Info.plist` are doar textele în română pentru `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSFaceIDUsageDescription` și `NSLocationWhenInUseUsageDescription` (ultimele două din Etapa 4), plus `NSCalendarsUsageDescription` și `NSCalendarsFullAccessUsageDescription` (Etapa 5, pasul 4). De adăugat din Xcode:
  - `InfoPlist.strings` localizat pentru `en` și `ro` (Runner → Info.plist strings → Localize), cu toate cele șase chei;
  - `ro` în lista de localizări a proiectului (Project → Info → Localizations).
- [ ] **Testarea fluxului pe iPhone**, cu camera reală:
  - dialogul de permisiune apare abia după ecranul cu explicația; după refuz, „Deschide Setările” duce în Setări, iar la revenire camera pornește singură;
  - pozele de start: camera frontală implicit, comutarea pe cea din spate, temporizatorul de 10 s, „Refă” și „Folosește poza”;
  - pozele nu apar în aplicația Poze și nici în alt album;
  - Scanare: blițul (doar camera din spate), „Alege din galerie”, profilul Sală / Acasă;
  - camera se închide când aplicația trece în fundal și se redeschide la revenire;
  - gestul de întoarcere (glisare din stânga) și „Reduce Motion”.
- [ ] **Pozele private pe iPhone** (Etapa 4):
  - cheia rămâne în Keychain după repornirea telefonului și după o actualizare a aplicației; pozele se deschid;
  - Comparatorul: Face ID apare singur la deschidere, „Renunță” lasă pozele blocate, codul telefonului merge ca alternativă; pe un iPhone cu Touch ID textele spun „Touch ID”;
  - în comutatorul de aplicații pozele sunt acoperite (siluetele), iar după revenirea din fundal Face ID apare din nou;
  - un iPhone fără cod: pozele se deschid, cu nota „Pune o blocare pe telefon…”;
  - folderul `Application Support/photos/` exclus din backup-ul iCloud (`isExcludedFromBackup`, cod nativ mic). Copiile din backup oricum nu pot fi deschise (cheia e `first_unlock_this_device`, nu trece pe alt telefon), dar ocupă loc și ar reveni ca fișiere ilizibile după o restaurare.
- [ ] **„Exportă datele mele” pe iOS**: „Descarcă fișierul” deschide „Salvează în Fișiere” (`file_picker`, iOS 14+; proiectul cere 15). De verificat pe un iPhone: fișierul ajunge în Fișiere și se deschide.
- [ ] **Permisiunile din `ios/Podfile`** (fișierul apare la primul build pe Mac): `permission_handler` cere permisiunile folosite în `GCC_PREPROCESSOR_DEFINITIONS`, altfel pe iOS dialogul nu apare și starea e mereu „refuzată”. De adăugat `PERMISSION_CAMERA=1` și `PERMISSION_NOTIFICATIONS=1` (și `PERMISSION_LOCATION_WHENINUSE=1` pentru Comunitate). Vezi README-ul `permission_handler`, secțiunea iOS.
- [ ] **Reminderul pentru poze pe iPhone** (Etapa 4, pasul 6):
  - explicația apare după „Salvează și începe”, apoi dialogul sistemului; după „Nu acum”, Comparatorul arată „Notificări oprite”, iar „Pornește notificările” cere dialogul;
  - după refuz, „Deschide Setările” duce în Setări, iar la revenire cu notificările pornite cardul arată din nou „Îți amintim dimineața, la 4 săptămâni”;
  - notificarea arată bine (titlu, text, cu aplicația deschisă și închisă): în build-ul de test, Profil → „Trimite notificarea pozelor acum”;
  - notificarea apare la 09:00 în ziua din „Următoarele poze” (de probat cu data telefonului mutată); după o sesiune nouă de poze, data se mută;
  - în Setări → Notificări → Forma apare doar după ce s-a cerut permisiunea (nu la pornire).

- [ ] **Calendarul pe iPhone** (Etapa 5, pasul 4; după ecranele de la pasul 7): dialogul cere accesul complet (iOS 17+: „Full Access”); evenimentele „Forma · Antrenament” apar în calendarul ales (iCloud, Google adăugat în iOS), se mută la „Mută pe altă zi” și dispar la „Sari peste” și la „Oprește și șterge”; cu accesul retras din Setări, nimic nu se strică (starea „fără acces”).

## Prioritate mare

- [ ] **Verificarea ghidurilor de către un antrenor înainte de publicare**: pașii și greșelile frecvente ale celor 41 de exerciții (ro și en) au fost scrise în Etapa 3, fără verificare de specialitate. Textele sunt în `lib/l10n/app_*.arb` (cheile `guide…`); indicațiile scurte din player sunt cheile `cue…`, iar pașii încălzirii din Ghidat cheile `warmup…`.
- [ ] **Greutățile implicite după sex, verificate de un antrenor** (Etapa 4, pasul 9): pentru „Femeie” și „Prefer să nu spun” sunt valorile din catalog × 0,6 la partea de sus și × 0,8 la partea de jos, rotunjite la pas (`DefaultLoad` în `plan/domain/start_weight.dart`). Accentul („Picioare și fesieri” / „Partea de sus”) mută o serie de la un exercițiu din cealaltă zonă, cel mult 4 serii pe exercițiu și cel puțin 2 la cel care cedează (`PlanGenerator.applyFocus`).

- [ ] **„Antrenament în plus”, pragurile de oboseală verificate de un antrenor** (Etapa 5, pasul 3; `MuscleFatigue` și `ExtraWorkoutPlanner` în `workout/domain/extra_workout.dart`): fiecare serie de lucru din ultimele 72 de ore contează × 1 (până la 24 h), × 0,6 (24–48 h), × 0,3 (48–72 h); mușchii secundari primesc jumătate. O grupă cu scorul ≥ 6 pe 72 h e obosită (nu se alege); cu ≥ 6 pe 48 h a lucrat intens: niciun exercițiu cu greutăți care o solicită, nici ca mușchi secundar. Se aleg cele mai odihnite 2 grupe mari plus un exercițiu de abdomen; „a 3-a zi la rând” și peste 5 antrenamente pe săptămână dau avertisment. La recuperare: 4 exerciții de mobilitate și cardio ușor 10 / 15 / 20 de minute (la 30 / 45 / 60).

- [ ] **Documentele legale de test** (Etapa 5, pasul 5): `legal/test/termeni.md` și `confidentialitate.md` sunt marcate „TEST · nu pentru publicare”, cu versiunea `test-1` în `supabase/seed.sql`, iar linkurile duc la GitHub. Înainte de publicare: textele reale, pe o pagină publică a aplicației, cu o versiune nouă în `legal_documents`; la fel textele emailurilor din `supabase/templates/`.
- [ ] **Conturile neconfirmate** (Etapa 5, pasul 5): după „Am greșit adresa”, contul cu adresa greșită rămâne pe server, neconfirmat. De adăugat o curățare periodică pe server (ex. conturile neconfirmate mai vechi de 7 zile, cu profilul și acordurile lor).
- [ ] **Termenii și Politica de confidențialitate**, cu versiuni (de scris de tine sau de un jurist; consimțămintele din Etapa 5 se leagă de versiunea lor). Ce trebuie să conțină, din deciziile Etapei 5:
  - datele stau în UE (Supabase Frankfurt; PostHog și Sentry în regiunea UE, doar cu consimțământ);
  - planul, istoricul și accidentările ajung pe server doar cu consimțământul separat pentru datele de sănătate; fără el rămân pe telefon;
  - la ștergerea contului, mesajele din Comunitate se șterg; **excepție: mesajele raportate și aflate în moderare se păstrează cel mult 90 de zile, doar pentru moderare, apoi se șterg automat**;
  - calendarul: evenimentele au titlul neutru „Forma · Antrenament”, fără greutăți, exerciții sau accidentări; intervalele ocupate (fără titluri) se citesc doar cu bifa separată, doar pe telefon; nimic din calendar nu pleacă de pe telefon.

## Amânate

- [x] **Testarea pe un telefon Android** cu camera reală: fluxul Bun venit → Plan merge (testat pe 18.12.2026).
- [x] **Testarea Etapelor 3–4 pe un telefon Android** (20.12.2026): antrenamentul complet (încălzire, pauze, înlocuire, ieșire la jumătate), Progres, pozele criptate.
- [x] **Etapa 3: salvarea locală** a planului și a istoricului (fișiere JSON în folderul aplicației).
- [x] **Etapa 3: ecranul Azi**, în locul ecranului temporar `/today`. Numărul de exerciții vine din plan (45 min → 6, nu „5” ca în design).
- [x] **Etapa 4: cardul pozelor de pe Azi** duce la Comparator (pasul 5). Recordurile și antrenamentele duc la Progres, pe luna curentă.
- [x] **Etapa 4, pasul 11 (text mărit 1,3×)**: bara de taburi, filele zilelor din Plan și cardurile numerotate din Chestionar cresc cu textul în loc să depășească. Etichetele de tab, filele zilelor și legendele cifrelor (Azi, Plan, Progres) au acum înălțimea „normală” a rândului din design (Inter Tight 1,21, Archivo 1,088), nu 22/15 moștenit: banda de statistici din Progres și cardul din Plan au înălțimea din design.
- [x] **Etapa 4, pasul 11: testele de flux și de layout** (`test/features/stage4_flow_test.dart`, `stage4_layout_test.dart`): antrenamentul de vineri până la capăt → Progres → Comunitate (anul nașterii, locația, regulile, partajarea); Comunitatea pe 390×844, 360×640 și 320×568, în ro și en, cu foile ei și cu tastatura deschisă; ecranele principale cu text 1,3×. Cu tastatura deschisă pe ecranele mici, chatul ascunde titlul și nota de moderare (altfel conversația scădea la 67 px pe 360×640 și dispărea pe 320×568).
- [ ] **Text mărit peste 1,3×** (ex. 2× din Accesibilitate): netestat. La 1,3× totul încape; la valori mai mari, rândurile cu înălțime fixă din design (ex. butoanele de 44) pot tăia textul.
- [ ] **Azi la schimbarea zilei**: dacă aplicația stă deschisă peste miezul nopții, ziua de azi se actualizează abia la următoarea schimbare în plan sau istoric (ori la repornire).
- [x] **Etapa 3: ecranul Exercițiu** cu playerul construit din `ExerciseMedia` (mușchii principali/secundari și tempo-ul vin din `ExerciseCatalog`).
- [x] **Etapa 3: antrenamentul ghidat**: încălzirea, seriile cu steppere, pauza de 90 s, setul de test, X care lasă antrenamentul deschis; ecranul rămâne aprins (`wakelock_plus`) doar cât e deschis.
- [x] **Etapa 3: Înlocuire**: din Ghidat („Doar azi” doar în antrenamentul curent) și din Exercițiu („Doar azi” / „Doar data viitoare” pentru următorul antrenament cu sesiunea respectivă), plus „Permanent în plan”.
- [ ] **Design pentru ecranul de final** („Antrenament terminat”): nu există în `design/`; acum e compus din elementele existente (banda de statistici și lista de recorduri din Progres, rândul de program din Zile). De revăzut cu designerul. Volumul numără ambele mâini la gantere și ambele părți la exercițiile pe o parte; plank-ul și setul de test nu intră.
- [ ] **Nume scurte pentru toate exercițiile** (ro și en): acum doar 4 au, iar butonul din Înlocuire spune doar „Înlocuiește” când numele întreg nu încape.
- [x] **Etapa 4: stocarea criptată a pozelor** (pasul 4): AES-256-GCM, cheia în Keychain / Keystore, micșorate și fără EXIF; pozele de start se salvează la „Salvează și începe”.
- [x] **Etapa 4, pasul 5: deblocarea pozelor** cu Face ID sau amprentă (codul telefonului ca alternativă) și Comparatorul, cu sesiunile foto din „Fă pozele acum”.
- [x] **Etapa 4: sesiunile foto**: pozele se grupează după zi; o sesiune nouă la mai puțin de 7 zile o înlocuiește pe precedenta. Comparatorul compară sesiunile după dată (implicit prima cu ultima).
- [x] **Etapa 4, pasul 6: reminderul pentru poze** la 4 săptămâni de la ultima sesiune (sau la 2, din „Setări reminder”), în ziua săptămânii aleasă (implicit ziua ultimei sesiuni sau a startului), la 09:00 (ora nu se afișează): următoarele 12 notificări, refăcute la pornire, la o sesiune nouă și la orice schimbare; cardurile din Comparator și Azi („Următoarele poze: duminică, 3 ianuarie”); „Setări reminder” (pornit / oprit, „La fiecare 2 săptămâni”, ziua, „Doar pe acest telefon”, „Șterge toate pozele”); explicația dinaintea dialogului de notificări, o dată, după „Salvează și începe”. Planurile salvate trec la schema 4 (4 săptămâni și ziua de start).
- [ ] **Pozele corpului din galerie, pe telefon (Android și iPhone)**: „Alege din galerie” deschide selectorul sistemului fără să ceară acces la toate pozele; o poză făcută în portret apare dreaptă și după salvare; „Alege alta” redeschide galeria; cu camera refuzată, linkul „Alege din galerie” merge.
- [x] **Notificarea pozelor pe un telefon Android** (20.12.2026): din Profil → „Trimite notificarea pozelor acum” (build-ul de test).
- [ ] **Reminderul programat pe un telefon Android**: notificarea apare la 09:00 în ziua din „Următoarele poze” (de probat cu data telefonului mutată), cu clopoțelul în bara de stare; rămâne programată după repornirea telefonului; fără alarme exacte poate întârzia câteva minute. În Setări → Aplicații → Forma → Notificări canalul se numește „Reminderul pentru poze”.
- [ ] **Atingerea notificării deschide Comparatorul** (acum deschide aplicația pe ecranul de pornire, adică Azi, de unde cardul pozelor duce la Comparator).
- [x] **Testarea deblocării pe un telefon Android** (20.12.2026): amprenta și codul (PIN, model); codul deschis peste aplicație nu trebuie s-o blocheze din nou; după prea multe încercări apare mesajul lor; un telefon fără blocare deschide pozele cu nota. Tot acolo: captura de ecran e refuzată în Comparator și în captura pozelor, dar merge pe Azi și în Progres; în lista aplicațiilor recente Comparatorul apare gol.
- [x] **Capturile de ecran în Comparator și în captura pozelor corpului (Android)**: blocate cu `FLAG_SECURE` (și imaginea din lista aplicațiilor recente) doar cât e deschis unul dintre aceste ecrane; restul aplicației rămâne normal. Pe iOS capturile nu pot fi blocate; acolo pozele se acoperă cât aplicația nu e în prim-plan.
- [ ] **Etapa 6: sincronizarea pozelor în cloud** (mutată din Etapa 5, decizia din 22.12.2026) (criptate, cu cheia rămasă pe telefon; nu pentru cine a ales „doar pe acest telefon”). Abia atunci textul de pe Poze poate spune din nou „Criptate pe telefon și în cloud”; acum spune „Criptate pe telefon”.
- [x] **Etapa 4: permisiunea de locație** pentru Comunitate (pasul 8): `permission_handler` cere „cât folosești aplicația”, `geolocator` dă poziția cu precizie redusă, iar poziția devine pe loc cod de zonă (`core/device/approximate_location.dart`). Dialogul apare abia după „Folosește locația aproximativă”.
- [ ] **Comunitatea pe un telefon Android**: dialogul de locație (doar „aproximativă”), refuzul și „Deschide Setările”, localizarea oprită; tastatura (bara de taburi se ascunde, câmpul rămâne deasupra); lipirea textului în câmp (meniul nostru, cu „Lipește”); apăsarea lungă pe mesaje.
- [ ] **Câmpul de mesaj: mânerele de selecție.** E construit pe `EditableText` (fără Material) și are meniul copiere / lipire, dar nu are mânerele care se trag pentru a mări selecția. Pe iOS meniul e cel al sistemului.
- [ ] **Serviciul real de recunoaștere a aparatelor**, care înlocuiește `MockEquipmentRecognizer` prin `equipmentRecognizerProvider`.
- [ ] **„+ Profil nou”** pentru profilurile de echipament (acum doar Sală și Acasă).
- [ ] **Animații reale pentru toate exercițiile** (video cu fundal transparent sau Rive), prin `ExerciseAnimation`. Acum doar împinsul de umeri are manechin animat; celelalte 40 de exerciții au silueta cu mușchii evidențiați (`MuscleSilhouette`). Un clip nou se leagă în `animationFor` din `exercise_player_view.dart` și în `AnimationSource` din `ExerciseMediaCatalog`.
- [ ] **Indicațiile vocale în Ghidat** (butonul din design e ascuns; ar cere un pachet text-to-speech, de ex. `flutter_tts`).
- [ ] **Favoritele** („Salvează la favorite” pe ecranul Exercițiu e ascuns până există un loc unde se văd favoritele).
- [x] **Etapa 4, pasul 10: notificarea la finalul pauzei** dintre serii: se programează doar când aplicația iese din prim-plan în timpul pauzei (sau se stinge ecranul) și se anulează la revenire, la „Sari peste” sau la ieșirea din antrenament. Cu aplicația deschisă, telefonul vibrează scurt la final. Fără permisiunea de alarme exacte; folosește permisiunea de notificări cerută după „Salvează și începe” (fără ea nu apare nimic).
- [ ] **Notificarea pauzei pe telefon (Android și iPhone)**: ieși din aplicație în timpul pauzei → „Pauza s-a terminat · Urmează seria 2 din 3: …” apare la final (pe Android poate întârzia puțin, mai ales cu ecranul stins); revenind în aplicație, notificarea dispare; cu aplicația deschisă, vibrația se simte (pe Android depinde de setarea „Vibrații la atingere”). În Setări → Aplicații → Forma → Notificări canalul se numește „Pauza dintre serii”.
- [ ] **Ștergerea contului și mesajele din Comunitate** (odată cu tabelele lor): la ștergerea contului, mesajele utilizatorului se șterg; cele raportate și aflate în moderare se păstrează cel mult 90 de zile, doar pentru moderare, apoi se șterg automat (job programat, de ex. `pg_cron`). Textul e deja pe ecranul „Șterge contul”.
- [ ] **Etapa 5: serverul Comunității**: mesajele, grupurile și zonele vin de pe server în locul datelor de test (`CommunityTestData`, `InMemoryChatRepository`, `TestCommunityDirectory`). Serverul primește doar codul de zonă (geohash cu 5 caractere), niciodată coordonatele; numele zonei („Cluj-Napoca · Mărăști”) vine tot de la el. Numele afișat al utilizatorului în grup (acum mesajele lui apar doar ca „ale tale”).
- [ ] **Etapa 5: raportările la moderare**: acum un mesaj raportat dispare doar pe telefonul celui care l-a raportat (`ChatRepository.report` doar îl reține). De făcut: coada de moderare pe server, ascunderea automată a unui mesaj după mai multe raportări, blocările transmise serverului (acum se aplică doar local).
- [ ] **Etapa 5: criteriile insignei „Mentor”** (acum vine din datele de test).
- [ ] **Etapa 5: verificarea reală a vârstei la publicare** trebuie decisă. Acum Comunitatea cere anul nașterii (fără să arate pragul), calculează pe telefon și păstrează doar rezultatul (16+ / sub 16) în `community.json`; cu anul singur contează vârsta cea mai mică posibilă. Corectura „Am greșit anul nașterii” din Profil se poate folosi o dată. De verificat ce cer Apple / Google și ce clasificare de vârstă primește aplicația din cauza chatului.
- [x] **Etapa 5: „Am deja cont”** pe Bun venit (pasul 5): apare doar când aplicația are server; duce la Autentificare.
- [ ] **Etapa 5: proiectul din cloud** (după pasul 0): `npx supabase link` și `npx supabase db push` (doar cu acordul tău, de fiecare dată); apoi, din consolă:
  - Authentication → Hooks → Custom Access Token: funcția `private.custom_access_token_hook` (rolul `app_role` în token);
  - versiunile reale ale Termenilor, Politicii și textelor de consimțământ în `legal_documents` (fără ele nu se pot crea conturi);
  - contul tău de admin: `select private.set_role('emailul@tau.ro', 'admin');` în SQL Editor, după ce îți faci cont din aplicație;
  - Authentication → Sign In / Providers → Email (ca în `supabase/config.jsonc`, pasul 5): „Confirm email” pornit, parola de minimum 8 caractere, „Secure password change” pornit, intervalul minim între emailuri 60 s, linkurile valabile o oră (3600 s);
  - Authentication → URL Configuration → Redirect URLs: `forma://auth-callback` (fără el, linkurile din emailuri nu deschid aplicația);
  - Authentication → Emails: șabloanele în română din `supabase/templates/` (confirmare și parolă uitată, cu subiectele din `config.jsonc`) și un SMTP propriu (serverul de email implicit al Supabase trimite doar câteva emailuri pe oră și doar către membrii echipei).
- [ ] **Atribuirea SIRUTA în aplicație** (licența CC BY 4.0 o cere): „Lista localităților: INS, registrul SIRUTA 2025, data.gov.ro, CC BY 4.0”, de pus în ecranul cu licențele / Despre. Lista se actualizează când INS publică o versiune nouă (`tool/siruta/build_siruta.py` + o migrare nouă; localitățile noi primesc zona UAT-ului lor).
- [x] **Metadatele contului în token** (migrarea `20261222130000_minimal_token.sql`): tokenul are doar id-ul (`sub`), `app_role` și cheile tehnice cerute de Supabase (`email` și `phone` sunt obligatorii, deci rămân goale; `amr` rămâne pentru MFA). Prenumele, localitatea și consimțămintele se scot și din metadatele contului după crearea profilului; aplicația le citește din `profiles` și `my_consents`.
- [ ] **Notificările push** (Firebase Cloud Messaging / APNs). În Etapa 5, răspunsul la o cerere de grup (aprobare sau respingere, cu motiv) se anunță în aplicație și pe email, fără push (decizia din 22.12.2026). Push-ul ar cere `firebase_messaging` și configurarea Firebase și APNs.
- [x] **Etapa 5, pasul 7: ecranele pentru programul flexibil și calendar**: Opțiuni sesiune (din Azi și Plan), MutaZi, Antrenament în plus (pornește în Ghidat), Setări calendar (din Profil), Permisiune calendar, „Pauză folosită” pe Azi și ziua sărită din banda săptămânii.
- [ ] **„Anulează” la „Sari peste”**: acum săritura nu se poate anula (o mutare se poate schimba din nou din MutaZi).
- [ ] **Durata antrenamentului în plus**: acum e durata planului; designul arată 40 min, deci poate o alegere 30 / 45 / 60 înainte de „Începe”.
- [ ] **Zilele libere la alegerea zilelor** (planul B, „și la alegerea zilelor”): la Zile din chestionar nu există încă acces la calendar. De pus când zilele se pot schimba din Profil.
- [ ] **Calendarul pe un telefon Android**: Google Calendar și calendarul local; evenimentele apar, se mută, dispar; ora schimbată mută toate evenimentele viitoare; „Resetează datele” le șterge; permisiunea retrasă din Setări.
- [ ] **Textul despre dezinstalare** (Etapa 5, pasul 4, cerut pe 22.12.2026): „Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar, ca să ștergem evenimentele Forma.” Pus la ștergerea contului (pasul 6) și sub „Oprește și șterge evenimentele Forma” din Setări calendar (pasul 7); rămâne de pus în viitoarele Întrebări frecvente.
- [ ] **Calendarul: limitele de acum.**
  - evenimentele se refac la pornirea aplicației și la orice schimbare de plan sau program; dacă aplicația nu e deschisă câteva săptămâni, calendarul nu se mai prelungește (rămân evenimentele puse până atunci);
  - Forma ține minte id-urile evenimentelor în `calendar.json`: după o reinstalare (sau un `calendar.json` stricat), evenimentele vechi rămân în calendar și trebuie șterse de mână (Forma nu caută evenimente după titlu, ca să nu citească titlurile altor evenimente);
  - ora e locală: la o călătorie în alt fus orar, evenimentele rămân la ora locului unde au fost puse.
- [x] **Etapa 5, pasul 8: sincronizarea** planului, programului flexibil (mutări, sărituri) și antrenamentelor terminate (și cele în plus), doar cu acordul pentru sănătate; la retragere copia din cont se șterge. Vezi DECIZII-AUTONOM.md, pasul 8.
- [x] **Sincronizarea: alt cont pe același telefon** (decizia din 22.12.2026): întrebarea de la deconectare și ecranul „Alt cont pe acest telefon”, fără îmbinare.
- [x] **Contul întâi la prima pornire** (cerut pe 22.12.2026): Bun venit cu „Creează cont” / „Am deja cont” / „Continuă fără cont”, planul fără să aștepte confirmarea, bannerul „Confirmă-ți emailul” pe Azi, Comunitatea cu cont. Vezi DECIZII-AUTONOM.md.
- [ ] **Contul întâi, de testat pe telefon**: instalare curată → „Creează cont” → „Continuă cu planul” → linkul din email deschis pe telefon după ce planul e gata (bannerul dispare, datele ajung în cont); „Am deja cont” pe un telefon nou; „Continuă fără cont” → Comunitatea → „Creează cont”.
- [ ] **Alt cont pe telefon, de testat pe telefon**: deconectare cu „Păstrează” → intră alt cont → „Renunță” / „Folosește contul nou” (pozele și evenimentele din calendar dispar); deconectare cu „Șterge de pe telefon”.
- [ ] **Sincronizarea: două telefoane cu același cont, ambele cu plan**: fiecare își trimite planul („telefonul e sursa principală”), deci câștigă ultimul care sincronizează. Antrenamentele se unesc corect. Poate un „Adu planul din cont” în Profil.
- [ ] **Sincronizarea: ștergeri.** Un antrenament nu se poate șterge acum din aplicație; când va putea, ștergerea trebuie trimisă și în cont (acum unirea după id l-ar aduce înapoi).
- [ ] **Sincronizarea pe telefon**: cont nou cu acord, antrenament terminat, apoi aplicația reinstalată și „Intră” (planul și istoricul revin); acordul retras din „Acordurile tale” (copia din cont dispare: verifică în tabelele `health_documents` / `workouts`).
- [x] **Profil** (Etapa 5, pasul 6): ecranul din design, cu Avatar, Date personale, Localitate, Acorduri, „Deconectează-te” și „Șterge contul” (cu nota despre calendar). Butoanele de test rămân doar în build-urile debug.
- [x] **„Exportă datele mele”** (Etapa 5, pasul 9): Profil › Confidențialitate, fișierul JSON cu secțiunile „din cont” (`export_my_data`) și „de pe telefon”, fără poze; salvat prin „Salvează ca” al sistemului.
- [ ] **Ștergerea contului și exportul, de testat pe telefon** (pasul 9): lista din DECIZII-AUTONOM.md, „Rezumat pasul 9”.
- [ ] **Pagina web pentru ștergerea contului** (cerută de Google Play): Cloudflare Pages, cu verificare prin linkul din email (Supabase Auth, `shouldCreateUser: false`, răspuns neutru; pagina de confirmare apelează `delete_my_account()`). Decisă pe 22.12.2026; se face după pașii 10–11.
- [ ] **Schimbarea emailului** din „Date personale” (acum doar de citit): cere confirmarea noii adrese prin email (`updateUser(email:)` + șablonul „Change email” în română).
- [ ] **Schimbarea echipamentului din Profil** (rândul „Profil echipament” arată doar valoarea): ar cere și refacerea planului.
- [x] **Migrările pe forma-dev** (proiectul de dezvoltare, 22.12.2026, aprobat): toate cele 7 (`20261222120000` … `20261222160000`) + documentele legale de TEST din `seed.sql`. Verificat după aplicare: RLS pe toate tabelele din `public`, 13 755 de localități, drepturile funcției pentru rol.
- [ ] **Hook-ul pentru rol pe forma-dev**: Authentication › Hooks › Custom Access Token → `private.custom_access_token_hook` (de activat de utilizator în consolă).
- [ ] **Migrarea `20261222170000_account_deletion_log_and_export.sql` pe forma-dev** (ștergerea cu jurnal, exportul): doar după aprobare.
- [ ] **Proiectul de producție**: migrările și documentele legale reale (nu cele de test), doar după aprobare, înainte de lansare.
- [ ] **„Refă planul” în Profil**, cu confirmare: pentru când utilizatorul își schimbă sala sau termină cele 8 săptămâni (tabul Plan nu are „Generează alt plan”).

## Idei pentru versiuni viitoare

- [ ] **Mesajele private** între membrii aceluiași grup (cu blocare, raportare și moderare ca în grupuri; doar între persoane de 16+).
- [ ] **Poza reală de profil**: doar cu moderare automată a imaginilor și raportare; până atunci, avatarul se alege din setul predefinit. Pozele de progres nu pot fi folosite niciodată ca poză de profil.
