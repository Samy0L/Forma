# Decizii luate în lucrul autonom (Etapa 5)

Început pe 22.12.2026. Fiecare decizie are pasul și motivul. Întrebările la care m-am oprit sunt la secțiunea „Întrebări”. Rezumatele pașilor stau după planul fiecărui pas, iar rezumatul ultimei sesiuni e chiar mai jos.

## Rezumatul sesiunii 23.12.2026 (pașii 11–13, lucru autonom)

**Gata**, pe `etapa-5`, cu push după fiecare sub-pas (13 commituri: 11A–11D, 12A–12D, 13A–13E). Analiza e curată, cele 1140 de teste Flutter și cele 485 de teste pgTAP trec. Cele trei verificări cap-coadă pe serverul local au trecut toate: cererile de grup (53 de verificări), moderatorii locali (57) și panoul (73). Nimic nu s-a aplicat pe forma-dev sau în cloud. Serverul local e oprit.

- **Pasul 11, cererile de grup:** `CerereGrup` și `CerereTrimisa`, cererea și retragerea ei, aprobarea care creează cele 3 grupuri și răspunsul (cu motiv) în aplicație. Detalii la „Rezumat pasul 11”.
- **Pasul 12, moderatorii locali:** rolul pe zonă, dat de admin cu TOTP; ecranul „Moderare” din foaia ⓘ, cu „De verificat” și „Ascunse”. Detalii la „Rezumat pasul 12”.
- **Pasul 13, panoul web și ce vede telefonul:** panoul cu TOTP obligatoriu și cele 7 secțiuni, rulat doar local (README, „Panoul de administrare, local”); pe telefon, suspendarea, anunțurile pe zone și „Actualizează aplicația”. Detalii la „Rezumat pasul 13”.

**De aprobat** (nimic nu e aplicat):
1. ~~Cele trei migrări noi pe forma-dev~~: **aplicate pe 23.12.2026, cu aprobarea ta** (`group_requests`, `local_moderators`, `admin_panel`). Rularea de probă a arătat exact aceste trei, fără seed și fără roluri; aplicate cu `db push --remote --yes`. Verificări după aplicare, doar cu citire (`db query --remote --read-only`):
   - istoricul forma-dev se termină cu cele trei migrări;
   - RLS e pornit pe tabelele noi din `public` (`group_requests`, `announcements`), fără politici și fără drepturi directe pentru `anon` și `authenticated`: le citesc doar funcțiile. Niciun tabel din `public` nu e fără RLS;
   - tabelele noi din `private` (`suspensions`, `local_moderators`, `app_config`) nu au RLS, ca `audit_log` și `user_roles`: `anon` și `authenticated` nu au acces la schema `private`;
   - cele 22 de funcții de admin și de moderare sunt `security definer`, `anon` nu le poate apela, și toate verifică rolul înaintea oricărei scrieri;
   - pe forma-dev, rolul folosit de `--read-only` nu poate lua identitatea unui utilizator, deci apelurile ca membru obișnuit nu se pot face acolo fără scriere. În schimb, codul celor 29 de funcții implicate (md5) e identic pe forma-dev și pe serverul local, iar pe serverul local, într-o tranzacție doar de citire, toate cele 22 de funcții au refuzat un membru obișnuit (cu `aal1` și cu `aal2`: `admin_required` sau `moderator_required`) și un vizitator fără cont (`permission denied`).
2. **TOTP pe forma-dev:** verifică în consolă, la Authentication → Multi-Factor, că TOTP e activ. Panoul nu arată nimic fără el.
3. **Rolul de admin pentru contul tău**, din SQL Editor: `select private.set_role('emailul@tau.ro', 'admin');`. Nu există niciun cont de admin în cod.
4. ~~Întrebarea de la pasul 11~~ (legătura spre grupul cel mai apropiat): ai hotărât pe 23.12.2026 că nu există legătura.

**De testat, după migrări** (pașii detaliați sunt în `TODO.md`, la „Amânate”):
- **pe telefon:**
  - cererea de grup, inclusiv testul cu două conturi din aceeași localitate („În curs de aprobare”) și răspunsul adminului;
  - moderarea: un al doilea cont raportează, moderatorul ascunde, apoi restabilește;
  - suspendarea (temporară și definitivă) și ridicarea ei;
  - anunțul zonei, cu „×”;
  - versiunea minimă pusă mai sus decât cea instalată, apoi scoasă;
- **în panou** (`flutter run -d chrome -t lib/admin/main.dart --dart-define-from-file=env/dev.json`):
  - intrarea și înregistrarea TOTP cu aplicația ta de autentificare, apoi un cod greșit;
  - fiecare secțiune: aprobă și respinge o cerere, ascunde și restabilește o raportare, suspendă și ridică suspendarea, creează și oprește un anunț, dă și ia rolul de moderator, citește jurnalul, pune și scoate versiunea minimă;
  - cu un cont fără rol: „Contul nu are acces”.

**Pasul 14 nu e început.** Planul pașilor 14–16 e la „Plan pașii 14–16”, doar planul, fără cod.

## Decizii

### Pasul 5 (conturi)

1. **Numele de familie și telefonul vin în cererea de creare a contului**, ca prenumele (migrarea `20261222140000_signup_fields_and_locality_search.sql`). Motiv: până la confirmarea emailului nu există sesiune, deci aplicația n-ar putea scrie profilul după creare. Ca prenumele, se scot din metadatele contului imediat după crearea profilului (nu ajung în token și nu rămân în `auth.users`).
2. **Căutarea localităților pe server** (`public.search_localities`, fără diacritice, cel mult 50 de rezultate; merge și fără cont). Sectoarele Bucureștiului apar și la căutarea „București”. Textul scris nu e tratat ca tipar (%, _ se caută ca atare).
3. **Configurarea locală a autentificării** (`supabase/config.jsonc`): confirmarea emailului pornită, parola de minimum 8 caractere, „Retrimite” la cel mult 60 s, schimbarea parolei cere o autentificare recentă, redirecționarea `forma://auth-callback`. **În cloud nu am schimbat nimic**: aceleași setări trebuie puse din consolă (am trecut pașii în TODO.md, la proiectul din cloud).
4. **Documentele legale de test** sunt în `legal/test/` (marcate „TEST · nu pentru publicare”), cu versiunea `test-1` în `supabase/seed.sql`. Linkurile duc la fișierele de pe GitHub (ramura `etapa-5`): se deschid doar dacă depozitul îți e vizibil în browser. Pentru publicare trebuie înlocuite cu textele reale, pe un site al aplicației.
5. **Linkurile din emailuri deschid aplicația** prin schema `forma://auth-callback` (Android: intent-filter, iOS: URL types), cu PKCE: codul din link se poate folosi doar pe telefonul care a cerut emailul.
6. **`url_launcher`** (pachet oficial flutter.dev, venea deja cu supabase_flutter) devine dependență directă: deschide Termenii și Politica în browser și aplicația Mail pe iPhone („Deschide aplicația de email”). Pe Android, aplicația de email se deschide printr-un canal nativ mic în `MainActivity` (Intent `CATEGORY_APP_EMAIL`), fiindcă `mailto:` ar deschide un email nou, nu căsuța.
7. **Localitatea se alege dintr-o foaie de căutare** (designul arată doar câmpul „Caută, ex. Cluj-Napoca”): atingerea câmpului deschide o foaie cu căutarea și rezultatele, ca lista să aibă loc deasupra tastaturii. Fiecare rezultat arată și comuna / orașul și județul („Florești · Comună · Cluj”), fiindcă multe sate au același nume. Căutarea pornește după 2 litere și 0,3 s de pauză.
8. **Telefonul**: doar numere românești (9 cifre după +40, începând cu 2, 3 sau 7; „0722…” e acceptat și fără 0). Câmpul are deja prefixul „+40” în design, deci nu am adăugat alte țări.
9. **Erorile din formular apar după primul „Continuă”**, sub fiecare câmp, în roșul din temă (`danger`); apoi se actualizează pe loc. Designul nu arată erorile. Câmpul activ are conturul în culoarea textului (designul nu arată starea activă).
10. **„În comunitate apari ca …”** arată numele scris („Maria I.”); cât prenumele e gol, exemplul din design („Andrei P.”).
11. **Parola stă în memorie doar între ContNou și „Acordurile tale”**: după crearea contului se uită (la „Am greșit adresa” trebuie scrisă din nou). „Înapoi” din ContNou uită tot formularul.
12. **ConfirmaEmail: „Înapoi” duce la Profil**, nu la „Acordurile tale”: contul e deja creat, iar acordurile nu se mai pot trimite a doua oară. Când linkul din email confirmă contul, aplicația trece singură la Azi.
13. **„Retrimite emailul” așteaptă 60 s** (ca limita serverului), cu numărătoarea „· 0:45” din design. Mesajele după retrimitere sau când telefonul n-are aplicație de email apar deasupra butoanelor.
14. **„Am greșit adresa”** revine la ContNou cu datele completate (fără parolă). Contul cu adresa greșită rămâne pe server neconfirmat (curățarea lui e în TODO.md).
15. **Autentificare**: „Ai uitat parola?” are zona de atingere de 44 (în design 32 cu margin -8); rândul etichetei „Parolă” crește cu câțiva pixeli în locul spațiilor din jur. După „Trimite linkul”, textul cardului devine „Dacă există un cont cu …, linkul e pe drum” (nu spune dacă emailul are cont). Un link expirat duce la Autentificare, cu explicația și cardul de resetare deschis.
16. **„Parolă nouă”** (după linkul de resetare) nu e în design: l-am făcut ca Autentificare (antet cu sigla, titlu 44, un câmp „Parola nouă”, „Salvează parola” jos). După salvare, aplicația merge la Azi.
17. **După „Intră”**, aplicația merge la Azi dacă are plan pe telefon, altfel la Bun venit. Planul din cont se aduce abia la pasul 8 (sincronizarea).
18. **Profil, temporar (până la pasul 6)**: „Creează-ți contul” și „Intră în cont” (fără cont), apoi emailul și „Deconectează-te” (cu cont).
19. **Emailurile contului în română** (doar local, `supabase/templates/`): „Confirmă contul” și „Alege o parolă nouă”, ca textele din ConfirmaEmail și Autentificare. În cloud se pun din consolă (în TODO.md); textele sunt de test.
20. **Deep linking-ul Flutter e oprit** (`flutter_deeplinking_enabled` / `FlutterDeepLinkingEnabled` = false): altfel linkul `forma://auth-callback` ar ajunge și la router și ar deschide o rută inexistentă. Linkul îl preia doar supabase_flutter.
21. **Erorile serverului la crearea contului**: un refuz din regulile bazei de date (ex. acordurile obligatorii lipsă) apare ca „Serverul n-a acceptat datele. Verifică formularul și încearcă din nou.”; verificat capăt la capăt pe serverul local (contul creat, profilul cu nume, telefon și localitate, acordurile cu versiunea `test-1`, metadatele contului curățate, autentificarea refuzată până la confirmare, linkul din email cu `forma://auth-callback`).

### Pasul 6 (Profil, Avatar)

1. **Profil fără cont** (designul arată doar varianta cu cont): avatarul `silhouette-6`, titlul „PROFIL”, sub el „Fără cont · totul rămâne pe acest telefon”. Grupul Cont are „Creează-ți contul” și „Intră în cont”, apoi aceleași grupuri Antrenament și Confidențialitate (fără Acorduri, care țin de cont). Fără server, rândurile spre cont lipsesc.
2. **„Profil echipament”** arată doar valoarea (Sală / Acasă…), fără săgeată și fără acțiune: schimbarea echipamentului din Profil nu e în plan (o trec în TODO.md).
3. **„Calendar”** arată „Pornit · 18:00” sau „Oprit” (ora reală a mementoului, nu „Google · 18:00”: aplicația nu știe ce cont are calendarul ales). Rândul se leagă de „Setări calendar” la pasul 7.
4. **„Exportă datele mele” lipsește**: exportul (GDPR) nu e în planul pașilor 5–8. Nu am pus un rând care nu face nimic; l-am trecut în TODO.md.
5. **„Am greșit anul nașterii”** apare doar cât corectura e încă posibilă (o singură dată, ca în Etapa 4), cu valoarea „o singură dată”.
6. **„Date personale”** (ecranul nu e în design): prenume, nume, telefon, cu aceleași reguli ca ContNou, și emailul doar de citit. Schimbarea emailului cere o confirmare nouă prin email; o trec în TODO.md. Valoarea rândului e emailul, ca în design, scurtat cu „…” dacă nu încape.
7. **„Localitate”** deschide aceeași căutare din lista oficială ca în ContNou și salvează pe loc.
8. **„Acorduri”** deschide „Acordurile tale” în modul de gestionare: buton Înapoi în locul pașilor, Termenii și Politica rămân bifați și blocați, cu nota „Acceptate la crearea contului. Le retragi doar ștergând contul.” Celelalte trei se pot schimba. „Salvează acordurile” e activ doar dacă s-a schimbat ceva și trimite doar ce s-a schimbat (rânduri noi în istoricul acordurilor, cu versiunea documentului).
9. **„Șterge contul”** cere confirmare într-o foaie modală („ȘTERGI CONTUL?”, ce se șterge, nota despre calendar din TODO: „Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar…”, „Șterge definitiv” / „Renunță”). Ștergerea trece prin funcția de server `delete_my_account()`, care șterge doar contul celui autentificat (profilul și acordurile se șterg în cascadă; testată în pgTAP). Datele de pe telefon rămân: aplicația merge în continuare fără cont.
10. **„Deconectează-te” fără confirmare**: nu se pierde nimic, iar planul rămâne pe telefon.
11. **Avatarele** au id-urile `silhouette-1…9` și `initials-1…3`, verificate și de baza de date (migrarea `20261222150000`, care înlocuiește regula veche). Avatarul implicit al unui cont nou e `initials-1`. Desenul e decupat în cerc (în design, umerii ies puțin din cerc în unele fișiere).
12. **Butoanele de jos**: „Deconectează-te” și „Șterge contul” sunt butoane secundare de 48, unul lângă altul, cu textul al doilea în culoarea danger, ca în design. Butoanele de test (notificare, resetare) au rămas sub ele, doar în modul debug.

### Pasul 7 (programul flexibil și calendarul)

1. **Intrarea spre „Opțiuni sesiune”** (designul nu arată de unde se deschide): pe cardul de pe Azi, linkul „Mută sau sari peste” lângă „Vezi exercițiile”; în tabul Plan, sub zile, pentru ziua aleasă, cât timp se mai poate schimba. Plan arată și „Săptămâna asta: mutat pe sâmbătă” / „Săptămâna asta: sărit”.
2. **Foaia „Opțiuni sesiune”**: „Mută” și „Sari peste” apar doar dacă ziua se mai poate schimba (săptămâna curentă, de azi încolo, nefăcută); altfel rămân nota despre serie și „Antrenament în plus”. Efectul lui „Sari peste” e calculat din program: „… trece pe luni” sau „… nu mai încape săptămâna asta”. Designul scrie „trece pe luni” pentru vineri, dar regula aprobată la pasul 3 e alta: săptămâna nouă începe din nou cu prima sesiune.
3. **„Sari peste” se aplică pe loc**, fără confirmare (ca în design). Nu se poate anula, pentru că logica din pasul 3 nu are „anulează”; am trecut asta în TODO.md. O mutare se poate schimba din nou din MutaZi.
4. **Nota despre serie** are trei variante: cu serie („Seria ta: 4 săpt. la rând. O săptămână fără antrenament…”), fără serie (doar regula) și cu pauza folosită („Pauza e folosită; următoarea e disponibilă din …”).
5. **MutaZi**:
   - Ziua aleasă implicit e cea RECOMANDATĂ, ca în design; fără recomandare, ziua de acum.
   - Fără citirea orelor ocupate, stările sunt „Ziua planificată” / „Zi fără antrenament” și nu se recomandă nimic.
   - Cu orele ocupate: „liber toată ziua”, „liber toată după-amiaza” (partea zilei cu ora antrenamentului), „liber la 18:00”, „Ocupat 17:30–19:00 · liber dimineața”.
   - Previzualizarea spune ce sesiune ajunge în ziua aleasă (ordinea sesiunilor se păstrează). Pomenește calendarul doar dacă sincronizarea e pornită.
   - Nota „Din calendarul tău citim doar orele ocupate…” apare doar când se citesc.
   - După „Mută” / „Rămâne”, aplicația revine de unde a venit (Azi sau Plan).
6. **Azi**:
   - Ziua sărită are în bulină semnul „Sari peste” (gri), iar cititorul de ecran spune „sărit”.
   - „Pauză folosită · următoarea disponibilă din 11 ianuarie” apare sub banda săptămânii, doar cât pauza e folosită.
7. **Antrenament în plus**:
   - Durata e cea din plan. Designul arată 40 min, care nu există în plan; n-am adăugat o alegere de durată (e în TODO.md).
   - Titlul vine din grupele alese: logica aprobată alege 2 grupe plus un exercițiu de abdomen, deci „Spate și umeri”, nu trei grupe ca în design.
   - Motivul vine din ce s-a lucrat în ultimele 3 zile („Ai lucrat picioarele ieri și pieptul alaltăieri. Azi: spate și umeri.”).
   - Grupele sunt „odihnit” (nimic în 72 h), „parțial” (sub pragul de oboseală) sau „obosit · ieri” (peste prag), cu text, nu doar culoare.
   - Nota arată avertismentul: a 2-a zi la rând (textul din design), a 3-a zi la rând sau peste 5 antrenamente pe săptămână. Se termină mereu cu „Programul planificat nu se schimbă.”
   - La recuperare, primul rând din listă e cardio ușor.
   - Rândurile au 56 px, nu 52: pe 320 px cu text mărit, 52 tăia textul.
8. **„Altă variantă”**: aceleași grupe și locuri, dar alte exerciții acolo unde un loc are alternative (prin rotație; după toate alternativele revine la prima). Logica e în `ExtraWorkoutPlanner` (`variant`) și are test. Butonul din antet și cel de jos fac același lucru, ca în design.
9. **Pornirea antrenamentului în plus**:
   - Deschide Ghidat (`/workout?extra=1`). Dacă a fost lăsat deschis azi, „Începe” îl continuă.
   - La „Aparat ocupat?” lipsește „Permanent în plan”, pentru că sesiunea nu e în plan.
   - Exercițiile din listă deschid ecranul Exercițiu fără „Începe seria”.
10. **Setări calendar**:
    - −/+ au 44×44 (36 în design), ca zonele de atingere.
    - Calendarele sunt cele de pe telefon în care se poate scrie, cu numele, contul și culoarea date de telefon, nu o listă fixă Google / iCloud / Outlook. Lista apare doar cu sincronizarea pornită și cu acces; implicit se alege calendarul principal.
    - Pornirea unui switch deschide întâi „Permisiune calendar” (doar cât accesul n-a fost cerut), apoi dialogul sistemului. La refuz apare nota „Forma nu are acces…” cu „Deschide Setările”.
    - Oprirea switch-ului face același lucru ca „Oprește și șterge evenimentele Forma”: șterge evenimentele, cum cere planul.
    - Sub butonul de oprire stă nota despre dezinstalare din TODO.md.
    - Ora și durata se văd și cu sincronizarea oprită, pentru că ora contează și la „Sugerează zile libere”.
    - Previzualizarea folosește următoarea zi de antrenament.
11. **„Sugerează zile libere”** cere același acces complet la calendar: pachetul ales la pasul 4 nu are un acces separat doar pentru citire.
12. **„Permisiune calendar”**: cardul de sus arată săptămâna reală (zilele de antrenament, numărul săptămânii, următorul eveniment), nu datele fixe din design.
13. **Profil › Calendar** deschide „Setări calendar”.

### Pasul 8 (sincronizarea)

1. **Ce se sincronizează**: planul salvat, programul flexibil (mutări și sărituri, de care seria are nevoie pentru pauze) și antrenamentele terminate, cu tot cu antrenamentele în plus. Antrenamentul în curs pleacă abia după ce e terminat.
2. **Ce nu se sincronizează**:
   - setările calendarului și id-urile evenimentelor (planul cere ca datele de calendar să rămână pe telefon);
   - setările Comunității (zona, anul nașterii pentru vârstă: nu sunt date de sănătate și au deja tabelele lor de server);
   - pozele, care vin în Etapa 6.
3. **Doar cu acordul pentru sănătate.** Acordul se citește proaspăt de pe server la fiecare sincronizare, fiindcă poate fi retras de pe alt telefon. Pe server, RLS cere același acord la citire și scriere (`health_sync_allowed()`), așa că o aplicație veche sau modificată nu poate ocoli regula.
4. **Telefonul rămâne sursa principală** (cum cere planul):
   - planul și programul de pe telefon înlocuiesc copia din cont;
   - din cont se aduc doar pe un telefon fără plan (telefon nou sau după reinstalare);
   - antrenamentele se unesc după id;
   - nu se șterge nimic automat, nici pe telefon, nici în cont. Copia din cont dispare doar la retragerea acordului sau odată cu contul (`on delete cascade`).
5. **La retragerea acordului**, un trigger pe `consents` (`private.purge_health_data`) șterge imediat documentele și antrenamentele contului, în aceeași tranzacție cu acordul retras. În „Acordurile tale”, când debifezi datele de sănătate apare nota „Când salvezi, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.” Designul n-o are; am pus-o ca să nu fie o surpriză.
6. **Când se sincronizează**:
   - la 3 secunde după ultima schimbare (pornire, intrare în cont, acord, plan, program, antrenament terminat), nu după fiecare serie;
   - sincronizările merg pe rând;
   - dacă serverul nu răspunde, datele rămân pe telefon și se reîncearcă la următoarea schimbare (fără reîncercări în buclă).
7. **„Intră” pe un telefon fără plan** așteaptă sincronizarea (cel mult 15 secunde), apoi merge la Azi dacă planul a venit din cont, altfel la Bun venit.
8. **Formatul de pe server**:
   - același JSON ca fișierele de pe telefon, cu `schema_version`;
   - un plan scris de o versiune mai nouă a aplicației, sau stricat, nu se restaurează (telefonul rămâne fără plan, nu cu unul greșit);
   - limite pe server: 256 KB pentru un document, 64 KB pentru un antrenament, id de 1–64 de caractere.
9. **Ce s-a schimbat** se află comparând conținutul: planul și programul după JSON-ul cu cheile ordonate, antrenamentele după o amprentă (FNV-1a pe 32 de biți, păstrată în `payload_hash`). Amprenta nu e o protecție, doar o comparație. Numerele întregi se compară la fel, fie că vin scrise „12”, fie „12.0”.
10. **⚠️ Alt cont pe același telefon (decizie prudentă, vezi Întrebări).**
    - Telefonul ține minte în `sync.json` contul cu care s-a sincronizat prima dată.
    - Dacă intră alt cont, nu se mai sincronizează nimic, nici încolo, nici încoace, și Profil arată „Legate de alt cont”. Altfel antrenamentele primei persoane ar ajunge în contul celei de-a doua.
    - „Resetează datele” și „Șterge contul” uită contul ținut minte.
    - „Resetează datele” (doar în build-urile debug) cu un cont care are acordul dat lasă telefonul fără plan, deci la următoarea sincronizare planul revine din cont. Pentru o pornire de la zero în teste: întâi „Deconectează-te”.
    - Un `sync.json` stricat se citește ca „niciun cont”, deci se leagă de contul care intră atunci. Riscul e foarte mic.
11. **Profil › „Datele de antrenament”**, rând nou sub Acorduri, ca să se vadă unde sunt datele. Valorile:
    - „Copie în cont”;
    - „Doar pe telefon” (fără acord);
    - „Se sincronizează…”;
    - „Nesincronizate încă” (serverul n-a răspuns);
    - „Legate de alt cont”.

    Rândul deschide „Acordurile tale”. Designul Profil nu are acest rând.
12. **Verificat pe serverul local**:
    - pgTAP: 16 teste noi în `health_sync.test.sql`;
    - un test REST cu un utilizator de test, creat și șters de mine: fără acord scrierea e refuzată, upsert-ul merge peste același id, iar după retragerea acordului copia din cont e ștearsă.

### Pasul 8, completare: alt cont pe același telefon (decizia ta din 22.12.2026)

Varianta cea mai apropiată dintre cele trei: **(b)**, ecranul de la intrarea altui cont, care șterge datele de pe telefon și le aduce pe ale contului nou. Peste ea vine întrebarea de la deconectare, care e varianta **(a)**. Datele nu se îmbină niciodată.

1. **Legătura cu contul se face la prima intrare în cont**, nu la prima sincronizare, și indiferent de acordul pentru sănătate. Altfel datele unui cont fără acord ar fi putut trece în alt cont. Excepție: pe un telefon fără date (fără plan, antrenamente sau poze), orice cont le ia fără întrebări.
2. **Verificarea rulează la orice intrare**: „Intră”, ContNou, linkul de confirmare și pornirea aplicației cu o sesiune deschisă. Până la o alegere, ecranul „Alt cont pe acest telefon” nu se poate părăsi și nu se sincronizează nimic.
3. **„Renunță”** iese din contul nou și duce la Profil. Datele rămân, legate de contul vechi.
4. **„Folosește contul nou”** deschide întâi avertismentul:
   - câte antrenamente și câte poze se șterg;
   - „Pozele de progres nu sunt în cont: după ștergere nu mai pot fi recuperate.”;
   - „Ce era sincronizat rămâne în contul vechi.”

   După confirmare se șterg de pe telefon planul, programul, istoricul, pozele (și cheia lor), evenimentele Forma din calendar, setările Comunității și răspunsurile din onboarding. Apoi vin datele contului nou (doar cu acordul lui pentru sănătate; cel mult 15 secunde). Ce rămâne după ștergere e la fel ca după „Resetează datele”, ca să nu rămână nimic din contul vechi.
5. **La „Deconectează-te”**:
   - întrebarea „Ștergi datele de antrenament de pe acest telefon?” arată numărul de antrenamente și de poze;
   - „Păstrează” e butonul principal, sus;
   - „Șterge de pe telefon” șterge tot ce e la punctul 4, inclusiv pozele. Altfel pozele unui cont ar rămâne lângă datele altuia. Nota despre poze apare și aici;
   - nota de jos spune ce rămâne în cont: „Ce e sincronizat rămâne în cont…” cu acord, sau „…nimic nu e în cont: ștergerea e definitivă” fără acord;
   - înainte de ștergere, ultimele schimbări pleacă în cont (doar cu acord; cel mult 10 secunde);
   - foaia închisă fără alegere nu face nimic: nici deconectare, nici ștergere;
   - fără date pe telefon, deconectarea se face direct, fără întrebare.
6. **Rândurile cu numere se citesc dintr-o bucată** de cititorul de ecran („Antrenamente, 2”). Dacă pozele nu se pot număra, apare „—” și telefonul e tratat ca având date.
7. Valoarea **„Legate de alt cont”** din Profil rămâne doar ca rezervă: în mod normal se vede ecranul de alegere.
8. **Designul** nu are aceste ecrane. Am folosit componentele existente: titlu cu eticheta de secțiune, card de listă, note, butonul principal plus cel secundar, și foaia ca la „Șterge contul”.

### Fluxul cu contul întâi (cerut pe 22.12.2026, după testul pe telefon)

1. **Bun venit**, cu server și fără cont:
   - „Creează cont” e butonul principal, cu săgeată, ca vechiul „Începe”;
   - „Am deja cont” e buton secundar;
   - „Continuă fără cont” e un link text mic, sub ele.

   Fără server (build fără `env/dev.json`), ecranul rămâne cum era, cu „Începe · durează 2 minute”, pentru că nu există conturi. Același buton apare și cu un cont deschis sau cu unul care așteaptă confirmarea.
2. **Bara de progres**: chestionarul are acum 5 pași: Obiectiv 1/5, Poze 2/5, Scanare (fără bară) 3, Forță 4/5, Zile 5/5. Bun venit nu mai e pasul 1, fiindcă acolo se alege contul. Crearea contului își păstrează numărătoarea 1/3–3/3: sunt două fluxuri separate, fiecare cu bara lui.
3. **ConfirmaEmail la prima pornire**, adică fără plan:
   - „Continuă cu planul” e butonul principal;
   - „Deschide aplicația de email” devine buton secundar;
   - „Retrimite” și „Am greșit adresa” rămân;
   - „Înapoi” duce la Bun venit.

   Cu plan (deschis din Profil sau din bannerul de pe Azi), ecranul e cel din design. Dacă emailul se confirmă cât ecranul e deschis, urmează chestionarul, respectiv Azi.
4. **Emailul neconfirmat se ține minte** în `account.json`, ca bannerul și ConfirmaEmail să meargă și după o repornire. Așteptarea se termină când intră un cont confirmat, oricare ar fi.
5. **Bannerul de pe Azi** e un rând de card sub banda săptămânii: „Confirmă-ți emailul · Sincronizarea pornește după confirmare.” Deschide ConfirmaEmail. Nu se poate închide; dispare la confirmare.
6. **Comunitatea cere un cont confirmat**, dar doar cu server.
   - Fără cont arată de ce, cu „Creează cont” și „Am deja cont”.
   - Cu contul neconfirmat, butonul principal e „Confirmă-ți emailul”.
   - Fără server, Comunitatea rămâne cu datele de test, ca până acum.
   - Designul nu are acest ecran: titlul „Comunitate”, un text și două butoane, ca ecranul „închis” existent.
7. **„Am deja cont”**: planul vine din cont doar dacă acordul pentru sănătate e dat (fără acord, contul n-are plan), apoi Azi. Altfel urmează chestionarul. „Înapoi” de acolo duce la Bun venit.
8. **„Creează-ți contul” din Profil** leagă datele de pe telefon de contul nou după regula de la pasul 8: datele fără cont le ia primul cont care intră.

### Pasul 9 (ștergerea contului și exportul), început pe 22.12.2026

Plan aprobat, cu variantele recomandate:
- exportul are două secțiuni, „din cont” și „de pe telefon”;
- jurnalul de acorduri se șterge odată cu contul;
- dacă evenimentele din calendar nu se pot șterge, contul se șterge oricum și apare un mesaj;
- pentru salvarea fișierului se folosește `file_picker`;
- pagina web vine după pașii 10–11.

**A. Serverul** (migrarea `20261222170000_account_deletion_log_and_export.sql`, aplicată doar local)

1. **`delete_my_account()`**:
   - ia identitatea doar din tokenul sesiunii și nu primește niciun id, deci cererea pentru alt cont nici nu există ca apel;
   - în `private.audit_log` scrie `account.deleted`, cu ora în `at`, fără id, fără email și fără detalii;
   - cu tokenul unui cont deja șters răspunde „contul nu există” (P0002), ca aplicația să nu raporteze o a doua ștergere ca reușită.
2. **Intrările mai vechi din jurnal** rămân, iar jurnalul nu se poate modifica. Doar „rol dat / luat” poate conține id-ul unui cont, și doar pentru moderatori și admini. După ștergere, id-ul nu mai e legat de niciun nume, email sau profil. Pentru Politica de confidențialitate: jurnalul de administrare păstrează id-ul fără nume (notat în TODO pe 22.12.2026, la cererea ta).
3. **`export_my_data()`** întoarce doar datele celui care o apelează:
   - profilul, cu emailul din cont și localitatea cu numele ei, comuna sau orașul, județul;
   - tot jurnalul de acorduri, cu versiunea și data fiecăruia;
   - planul, programul și antrenamentele, cu `schema_version`.

   Dacă acordul pentru sănătate a fost retras, aceste date nu mai sunt pe server, deci nici în export.
4. **Mesajele din Comunitate** nu există încă pe server. Textul de pe ecran descrie regula, iar codul vine odată cu tabelele lor (în TODO).
5. **Testele pgTAP** (24 noi):
   - exportul conține doar datele proprii, iar B nu vede nimic de la A;
   - ștergerea șterge tot ce ține de A și nimic de la B sau C;
   - jurnalul nu are id sau email și nu se citește și nu se scrie prin API;
   - fără cont, nici ștergerea, nici exportul nu se pot apela.

**B. Ecranul „Șterge contul”** (Profil › „Șterge contul”, ruta `/profile/delete-account`; înlocuiește foaia „Ștergi contul?”)

1. **Ordinea la apăsare.** Am schimbat ordinea din plan, ca să fie mai prudentă: **întâi serverul, apoi calendarul, apoi telefonul**. Planul punea calendarul primul. Așa, dacă serverul refuză (fără internet, parolă greșită), pe telefon nu se schimbă nimic, nici sincronizarea cu calendarul. Dacă evenimentele nu se pot șterge, contul e deja șters și apare mesajul „Șterge-le din aplicația Calendar”, cum ai cerut.
2. **Calendarul, când păstrezi datele pe telefon.** Evenimentele Forma se șterg și sincronizarea se oprește, dacă era pornită sau dacă au rămas evenimente de la o încercare mai veche. O poți porni din nou din Profil › Calendar, fără cont.
3. **Probleme pe telefon după ștergere** (evenimente care nu se pot șterge, date care nu se șterg toate): contul rămâne șters. Apare foaia „Contul a fost șters” cu ce n-a mers, apoi aplicația merge mai departe.
4. **„Scrie ȘTERGE”** e acceptat cu litere mici sau mari, fără diacritice („STERGE”) și cu „Ş” cu sedilă, de pe tastaturile vechi. Alt cuvânt sau „ȘTERGE CONTUL” lasă butonul dezactivat. În engleză, cuvântul e „DELETE”. Câmpul nu are textul gri „ȘTERGE”, ca să nu pară deja completat.
5. **„Confirm cu parola”** face o autentificare nouă cu emailul contului, fără să schimbe contul. Cu parola greșită apare „Parola nu e corectă. Contul nu s-a șters.” și nu se apelează ștergerea. Numărul de încercări e limitat de Supabase Auth.
6. **Butonul roșu** nu are un stil nou: e butonul secundar cu text roșu, ca „Șterge contul” din Profil. Până la confirmare e dezactivat (estompat).
7. **Lista „Ce rămâne”** are și o linie despre jurnalul de administrare („doar faptul că un cont a fost șters și când, fără date despre tine”), pentru transparență.
8. **Avertismentul despre poze** („nu mai pot fi recuperate”) apare când bifezi. Nebifat, apare nota că datele rămân pe telefon.
9. **Navigarea după ștergere:**
   - cu bifa: Bun venit;
   - fără bifă: Profil, fără cont, cu datele păstrate. Legătura cu contul se șterge, deci datele pot merge într-un cont nou.
10. **Testele** (`delete_account_test.dart`, 9):
    - ecranul complet, cu nota despre calendar;
    - ștergerea completă: contul, planul, istoricul, pozele, evenimentele din calendar, apoi Bun venit;
    - ștergerea cu datele păstrate;
    - eșecul calendarului;
    - refuzul: fără cuvânt sau cu alt cuvânt; parola greșită; eroare de server, cu bifa pusă, după care nimic nu s-a atins;
    - 320×568 la text 1.3, în ro și en.

**C. „Exportă datele mele”** (Profil › Confidențialitate, ruta `/profile/export`; și linkul „Exportă-ți întâi datele” de pe „Șterge contul”)

1. **Pachetul `file_picker` 13.6.3** (aprobat). Folosește doar `FilePicker.saveFile`, adică „Salvează ca” al sistemului:
   - pe Android: „Creează document”, fără permisiuni noi (pachetul adaugă doar `<queries>` pentru dialog);
   - pe iOS: „Salvează în Fișiere”, de verificat pe Mac (în TODO).

   Salvarea trece printr-un `FileSaver` (`core/device/file_saver.dart`), ca testele să nu deschidă niciodată dialogul adevărat.
2. **Fișierul** `forma-export-AAAA-LL-ZZ.json` (data de pe telefon), JSON indentat, UTF-8:
   - `format`, `version: 1`, `exported_at`;
   - **`account`**: exact ce întoarce `export_my_data()`;
   - **`phone`**: planul, programul și istoricul de pe telefon, cu `schema_version`, plus `progress_photos_included: false`.

   Logica e pură (`sync/domain/data_export.dart`) și are teste unitare.
3. **Fără datele din cont** (de ex. fără internet) fișierul nu se face, ca să nu pară complet un export pe jumătate. Apare eroarea „Fișierul nu s-a creat.” și se poate încerca din nou.
4. **Dialogul închis fără salvare**: niciun mesaj. Salvat: „Am salvat forma-export-….json.”
5. **Rândul „Exportă datele mele”** apare doar cu cont; ruta e închisă fără cont.
6. **Testele** (`export_data_test.dart`, 8, și `data_export_test.dart`, 3):
   - conținutul ecranului;
   - salvarea, cu numele, tipul și cele două secțiuni, fără poze;
   - anularea;
   - eroarea serverului, apoi o nouă încercare;
   - eroarea la salvare;
   - fără cont;
   - 320×568 la text 1.3, în ro și en.
7. **Două teste mai vechi din Profil** căutau antetul după derulare. Lista e acum mai lungă, deci antetul iese din ecran: le-am pus `skipOffstage: false`. Comportamentul nu s-a schimbat.

**D. Testele**

1. **Testele Flutter** au intrat odată cu ecranele, în commiturile B și C. Toată suita: 963 de teste, verde.
   - `delete_account_test.dart`: ștergerea completă, ștergerea cu datele păstrate, refuzul (fără cuvânt sau cu alt cuvânt, parola greșită, eroare de server), eșecul calendarului, 320×568 la text 1.3 în ro și en;
   - `export_data_test.dart` și `data_export_test.dart`: secțiunile JSON, fără poze, salvarea, anularea, erorile, ecranul mic în ro și en;
   - regula „ȘTERGE” în `account_rules_test.dart`.
2. **Testele pgTAP**: 7 fișiere, 142 de teste, verde (24 noi, din partea A).
3. **Testul cap-coadă pe serverul local**, prin REST, ca aplicația: 23 de verificări OK.
   - exportul conține doar datele proprii, cu emailul, localitatea și cele 3 acorduri, fără id-uri interne;
   - fără cont, nici exportul, nici ștergerea nu se pot apela; `delete_my_account` cu un id nu există;
   - „Confirm cu parola”: parola greșită dă `invalid_credentials`, iar cea bună, același cont;
   - după ștergere, A și datele lui au dispărut, iar B e neatins;
   - jurnalul are un rând `account.deleted`, cu `null`/`null`/`{}` și fără email;
   - o a doua ștergere cu tokenul vechi dă eroare.

### Pasul 10 (Comunitatea pe server), început pe 22.12.2026

**Aprobat pe 22.12.2026:**
- planul pe sub-pași A–E (A serverul, B ștergerea și cele 90 de zile, C locația și „Surse de date”, D aplicația, E verificarea);
- cele 8 puncte, în varianta recomandată (vezi „Plan pas 10” mai jos);
- ajustările tale:
  1. **Punctul de pe iconița Comunității** are 8 px, culoarea #141518 și un contur de 1,5 px #D6F84A. Lime singur avea contrast prea mic pe fundalul barei.
  2. **„Văzut” se scoate din chatul de grup**: sub mesaj rămâne doar ora. DESIGN-etapa5.md nu-l menționa, așa că am adăugat o notă, ca să nu revină din `Comunitate.dc.html`.
  3. **La mesajul tău ascuns**, lângă „Ascuns până la verificare”, apare linkul „Ce înseamnă?”. El deschide o foaie scurtă: mesajul e verificat de un moderator și, dacă respectă regulile, devine vizibil pentru toți.
  4. **Localitatea din profil se schimbă cel mult o dată la 30 de zile**, verificat pe server. Excepție fac primele 24 de ore după crearea contului. În foaie apare data de la care se poate schimba din nou.
  5. **Lista de cuvinte filtrate pornește goală** și se completează din consolă, cu o funcție de admin.

**Cum am interpretat (prudent) ajustarea 4:**
- în primele 24 de ore după crearea contului, localitatea se poate schimba oricât;
- ultima schimbare din acest interval pornește totuși cele 30 de zile;
- altfel, cine își corectează localitatea în prima zi ar mai putea s-o schimbe o dată imediat după cele 24 de ore.

Se poate inversa ușor, dacă vrei varianta mai largă.

#### A. Serverul (migrarea `20261222180000_community.sql`, doar local)

1. **Profilul** primește `age_group` (`under_16` / `16_17` / `18_plus`), plus trei câmpuri ținute doar de server: data categoriei, corectura folosită și data schimbării localității.
   - Din aplicație se scrie doar categoria.
   - Regulile pentru categorie și localitate sunt cele aprobate.
   - Erorile au coduri pe care aplicația le traduce: `age_group_locked`, `age_group_required`, `locality_change_too_soon` (cu data de la care se poate schimba din nou).
2. **Grupurile**:
   - se creează din SQL Editor cu `select * from private.create_groups_for(<siruta localității>);`;
   - funcția creează cele 3 grupuri ale zonei din care face parte localitatea;
   - rularea se scrie în jurnal, iar o a doua rulare nu dublează nimic;
   - seed-ul local creează grupurile pentru Cluj-Napoca direct în tabelă, fără rând în jurnal.
3. **Mesajele**:
   - text de cel mult 500 de caractere, sau cardul de antrenament: titlul de cel mult 60 de caractere, 1–30 de exerciții, 0–30 de recorduri;
   - autorul și ora le pune serverul;
   - din aplicație mesajele nu se modifică și nu se șterg.
4. **Anti-spam**, cu valorile aprobate:
   - **„mesaj identic”** se aplică doar mesajelor text, nu cardurilor de antrenament;
   - **„link”** înseamnă `http(s)://`, `www.` sau un domeniu cu o terminație obișnuită (`.ro`, `.com`, `.net`, `t.me` …); „3.5 km” sau „ora 7.30” nu sunt linkuri;
   - **refuzurile** au coduri pentru aplicație: `community_rate_limited` (cu ora de la care se poate scrie din nou), `community_links_not_allowed`, `community_duplicate_message`.
5. **Filtrul de cuvinte**:
   - prinde doar cuvântul întreg, fără diferențe de majuscule și de diacritice: „cuvântrău” prinde și „CUVANTRAU”, dar nu și „cuvântrăului”;
   - mesajul intră ascuns și ajunge la moderare ca o raportare a serverului (motivul `word_filter`, fără autor);
   - adăugarea și scoaterea unui cuvânt (`private.add_blocked_term` / `private.remove_blocked_term`) se scriu în jurnal.
6. **Raportările**:
   - la ascunderea automată contează doar raportările deschise ale conturilor care aveau peste 7 zile în momentul raportării;
   - raportarea unui cont nou ajunge totuși la moderare;
   - după raportare, mesajul nu i se mai arată celui care l-a raportat, deci a doua raportare e refuzată;
   - autorul nu vede cine l-a raportat.
7. **Numele afișate** („Andrei P.”) și avatarele le dă doar `community_profiles`, și doar pentru: tine, autorii mesajelor din grupurile zonei tale și oamenii pe care i-ai blocat. Niciodată emailul, telefonul sau localitatea.
8. **Realtime**:
   - mesajele și reacțiile sunt în publicația `supabase_realtime`, cu aceleași reguli de acces;
   - **limită:** când un mesaj se ascunde, ceilalți nu primesc evenimentul, pentru că regula de acces îl ascunde. Mesajul dispare la următoarea reîncărcare a chatului. În D, aplicația reîncarcă lista la fiecare eveniment și la deschidere.
9. **Până la B**, ștergerea unui cont ar lăsa mesajele lui pe server, fără autor. B schimbă asta, iar cele două migrări ajung pe forma-dev împreună.
10. **Teste**: 117 teste pgTAP noi; toate cele 8 fișiere trec (259 de teste). Testele Flutter (963) și `flutter analyze` sunt neschimbate și verzi.

#### B. Ștergerea contului și cele 90 de zile (migrarea `20261222190000_community_deletion_retention.sql`, doar local)

1. **Triggerul pe `auth.users`** se aplică la orice ștergere de cont: din aplicație (`delete_my_account`) sau din consolă.
2. **Ce se șterge:**
   - mesajele fără raportare deschisă (și cele cu raportările deja închise);
   - cardurile de antrenament, cu „Bravo” primite;
   - „Bravo” date;
   - blocările lui și ale altora față de el.
3. **Ce rămâne:**
   - mesajele cu raportare deschisă, ascunse pentru toți și fără autor, până la prima raportare + 90 de zile (`retain_until`); unde termenul a trecut deja, mesajul se șterge pe loc;
   - raportările făcute de el, fără numele lui.
4. **La închiderea cazului** (când nu mai rămâne nicio raportare deschisă):
   - mesajul unui cont șters se șterge pe loc;
   - la un cont activ, dacă toate raportările au fost respinse, mesajul devine din nou vizibil;
   - decizia „removed” îl lasă ascuns. Ce mai face „removed” (ștergerea, cu rând în jurnal) hotărâm la pasul 13, cu panoul.
5. **Jobul zilnic** `forma-purge-moderation` (pg_cron, 03:17 UTC) șterge mesajele păstrate al căror termen a trecut. Migrarea pornește extensia `pg_cron`, pe forma-dev la fel.
6. **Exportul** primește:
   - categoria de vârstă de azi și data schimbării localității;
   - partea „community”:
     - mesajele (textul sau cardul, grupul, ora, dacă e ascuns);
     - „Bravo” date (doar ora);
     - raportările (motivul, ora, starea, fără textul mesajului raportat, care e al altcuiva);
     - blocările (numele afișat și data).
   - Fără id-uri interne.
7. **Teste**: 35 de teste pgTAP noi; toate cele 9 fișiere trec (294 de teste), și după un `db reset` de la zero.

#### C. Localitățile din apropiere, pe telefon, și „Surse de date”

1. **Fișierul cu localitățile** e `assets/data/localities.tsv`:
   - 639 KB în aplicație, aproximativ 246 KB comprimat în pachet;
   - județele, UAT-urile (comune, orașe, municipii) și 13.753 de localități, cu nume și coordonate;
   - numele vin din SIRUTA, la fel ca pe server, iar coordonatele din Wikidata (CC0).
   - Îl reface `tool/siruta/add_coordinates.py`, doar cu biblioteca standard Python, din migrarea cu datele SIRUTA și dintr-un CSV cerut de la serviciul SPARQL Wikidata. Comanda e în antetul scriptului.
2. **Lipsesc 2 sate fără coordonate în Wikidata:** Calea Mare (29840) și Pătroaia-Vale (67210).
   - Ele apar în căutarea după nume, dar nu printre „Lângă tine”.
3. **Coduri cu mai multe puncte în Wikidata:** sunt 18.
   - Scriptul păstrează punctul cel mai apropiat de punctul UAT-ului.
   - De exemplu, Pielești (16070, Argeș) avea și un punct al satului cu același nume din Dolj, la 47 km.
   - După alegere, nicio localitate nu e la mai mult de 30 km de UAT-ul ei și niciuna nu e în afara României. Scriptul verifică asta la fiecare rulare.
4. **Sectoarele Bucureștiului** au în Wikidata aceleași coordonate (sectoarele 1, 3, 4, 5 și 6).
   - Când cea mai apropiată localitate e în București, „Lângă tine” arată toate cele 6 sectoare, în ordine.
   - Altfel, arată cele mai apropiate 5 localități (distanța în linie dreaptă).
5. **Ce pleacă de pe telefon:**
   - Coordonatele nu pleacă: telefonul calculează pe loc lista, iar fișierul se încarcă doar la prima apăsare pe rând.
   - Serverul primește, ca până acum, doar codul localității alese.
6. **Foaia de căutare a localității:**
   - primul rând e „Folosește locația aproximativă”;
   - înaintea dialogului sistemului apare explicația (de ce, ce rămâne pe telefon), cu „Continuă” și „Nu acum”, ca în Comunitate;
   - cu permisiunea dată deja, lista apare direct;
   - refuz, locația oprită din Setări (cu „Deschide Setările”), localizarea oprită sau fără poziție: câte un mesaj, iar căutarea după nume merge mai departe.
   - Pe un ecran mic cu text mărit, lista se derulează în spațiul rămas sub câmp. Înainte, foaia ieșea din ecran cu aproape 80 px.
7. **„Surse de date” în Profil** apare și fără cont.
   - Conține sursa, licența și linkul pentru fiecare set: SIRUTA cu CC BY 4.0 și Wikidata cu CC0 1.0.
   - E construit din componentele existente (rânduri cu link, notă).
8. **Teste:** 7 teste unitare (formatul, fișierul real, distanța, cele mai apropiate, Bucureștiul) și 10 teste de ecran. Toată suita trece (980 de teste).

#### D1. Vârsta în trei categorii, în profil

1. **Pe telefon, răspunsul are trei categorii:** sub 16, 16–17 și 18+.
   - Se calculează din anul nașterii, cu vârsta cea mai mică posibilă, ca până acum. Anul nu se păstrează.
   - Comunitatea e deschisă pentru 16–17 și 18+.
2. **`community.json` trece la schema 3.** Vechiul „16+” devine 16–17, varianta prudentă. Peste 2 ani, serverul o trece singur la 18+.
3. **Cu cont, categoria e a contului, nu a telefonului:**
   - răspunsul pleacă întâi în profil (`age_group`) și abia apoi se salvează pe telefon;
   - fără internet, ecranul arată eroarea și rămâne la întrebare, iar pe telefon nu se schimbă nimic;
   - la fiecare încărcare a profilului, telefonul preia categoria și corectura de pe server, de exemplu pe un telefon nou.
4. **Un răspuns rămas pe telefon nu urcă singur pe server.** Putea fi dat în alt cont, pe același telefon.
   - Dacă profilul n-are categorie, întrebarea apare o dată, chiar dacă telefonul avea răspunsul vechi „16+”.
5. **„Am greșit anul nașterii”** rămâne o singură dată, ca pe server.
   - Dacă s-a folosit pe alt telefon, rândul dispare din Profil.
   - Dacă serverul refuză urcarea (`age_group_locked`), rămâne categoria din profil.
   - Corectura începută pe telefon așteaptă noul răspuns, chiar dacă profilul spune încă „sub 16”.
6. **Trecerea de la 16–17 la 18+ după 2 ani** se calculează și pe telefon, la citirea profilului, la fel ca `public.current_age_group`.

#### D2. Grupul vine din localitatea profilului

1. **Zona e cea a localității din profil**, adusă de `my_community()`: comuna, orașul sau, în București, sectorul.
   - Au dispărut codul de zonă (geohash), lista „Aleg orașul”, potrivirea zonelor și `currentZone()`.
   - Locația telefonului mai servește doar pentru „Lângă tine” din foaia de localitate. Excepția se numește acum `LocationException`.
2. **Ecranul „Grupul localității tale” apare o singură dată**, după vârstă. Conține:
   - localitatea și numărul de membri;
   - trei note: grupul e al localității din profil, fără locația telefonului; ceilalți văd doar numele scurt și avatarul; pozele nu apar;
   - regulile;
   - butoanele „Intră în grup” și „Schimbă localitatea”. Al doilea apare doar cu cont, pentru că fără server nu există profil.
3. **Stările ecranului:**
   - fără grupuri în zonă: mesajul „Încă nu există un grup pentru localitatea ta.”, fără „Intră în grup”, până la pasul 11;
   - grupul nu se încarcă (fără internet sau fără acces): mesajul și „Încearcă din nou”;
   - fără server: zona din datele de test (Cluj-Napoca).
4. **`community.json` trece la schema 4:**
   - codul de zonă și sursa lui ies din fișier, iar în locul lor rămâne `joined`;
   - ecranul nou apare o dată și celor care aveau deja o zonă, pentru că s-a schimbat temeiul (profilul, nu locația);
   - regulile acceptate rămân.
5. **Numele grupurilor:**
   - grupul zonei poartă numele ei: „Cluj-Napoca” sau „Sectorul 3”;
   - celelalte se numesc „Începători” și „Antrenament acasă”;
   - antetul arată „București · Sectorul 3” în sectoare.
6. **Foaia ⓘ:**
   - primul rând e „Localitatea: Cluj-Napoca”, cu numărul de membri și „Schimbă” (doar cu cont);
   - „Schimbă zona” și „Oprește locația” au dispărut.
7. **Limita de 30 de zile pe telefon**: `LocalityChangeRule` urmează aceeași regulă ca serverul.
   - Dacă localitatea s-a schimbat de curând, înaintea căutării apare foaia cu data: „Poți schimba localitatea din nou de pe 12 ianuarie 2027.”, plus de ce există limita.
   - Dacă serverul refuză totuși (`locality_change_too_soon`), apare aceeași foaie, cu data trimisă de server.
   - În foaia de căutare, subtitlul amintește limita.
   - Fluxul e același în Profil și în Comunitate.
8. **„Văzut” și insigna Mentor au ieșit din chat.**
   - Sub mesajele tale rămâne doar ora.
   - Insigna rămâne doar în galeria de componente, până se hotărăsc criteriile.
9. **Teste:** testele vechi pentru coduri de zonă și alegerea orașului au fost înlocuite cu teste pentru:
   - ecranul unic și starea fără grupuri;
   - starea fără internet;
   - schimbarea localității, inclusiv limita afișată și refuzul serverului;
   - migrarea la schema 4 și răspunsul `my_community` (cu sectoarele);
   - regula de 30 de zile.

#### D3. Chatul pe server

1. **`SupabaseChatRepository` ia locul chatului din memorie** când aplicația are server. Chatul din memorie rămâne pentru varianta fără server și pentru teste.
2. **De unde vin datele:**
   - mesajele vin din `group_messages`, cele mai noi 100. Cele mai vechi vin într-un pas următor (notat în TODO);
   - numele scurte („Radu T.”) vin din `community_profiles` și se țin minte cât e deschisă aplicația.
3. **Schimbările vin prin Realtime:**
   - abonarea e pe `messages`, filtrat pe grup, și pe `message_reactions`;
   - la orice eveniment, lista se reîncarcă de pe server, ca blocările, raportările și ascunderile să rămână ale serverului;
   - evenimentele apropiate dau o singură reîncărcare (250 ms);
   - la (re)conectare se reîncarcă tot ce s-a pierdut între timp.
4. **Refuzurile serverului apar sub bara de scriere, iar textul rămâne în câmp:**
   - „Ai trimis multe mesaje în ultima oră. Poți scrie din nou de la 10:12.”;
   - „În primele 7 zile de la crearea contului, mesajele nu pot avea linkuri.”;
   - „Ai trimis deja același mesaj în ultimele 24 de ore.”;
   - „Mesajul n-a plecat…”, fără internet.

   Un text nou șterge motivul vechi.
5. **Mesajul tău ascuns** (filtrul de cuvinte sau 3 raportări):
   - sub el apar „Ascuns până la verificare” și „Ce înseamnă?”, o zonă de atingere de 44;
   - foaia „Mesaj ascuns” spune că un moderator îl verifică și că, dacă respectă regulile, devine vizibil pentru toți;
   - la fel și pentru cardul de antrenament.
6. **Raportările, blocările și „Bravo” merg la server.**
   - La deschiderea chatului, lista de blocări se ia de pe server, cu nume. Așa apar și blocările făcute pe alt telefon.
   - Raportările ținute pe telefon se șterg atunci, pentru că serverul nu mai trimite mesajele raportate. Odată cu ele dispar și id-urile rămase din datele de test.
   - Fără server, lista de pe telefon rămâne singura.
7. **Grupul sau mesajele nu se încarcă:**
   - apar mesajul și „Încearcă din nou”;
   - eroarea rămâne pe ecran și cât timp Riverpod reîncearcă singur. Înainte, ecranul rămânea gol în acest timp.
8. **Teste:**
   - teste de ecran pentru refuzuri, mesajul ascuns și erorile de încărcare;
   - teste fără rețea pentru citirea rândurilor de pe server, maparea erorilor, motivele raportării și preluarea blocărilor.

   Testul cap-coadă prin REST și Realtime pe serverul local vine în sub-pasul E.

#### D4. Punctul pentru mesaje noi pe tabul Comunității

1. **Cum arată:** 8 px, `ink` (#141518), cu un contur de 1,5 px `volt` (#D6F84A), în colțul din dreapta sus al iconiței de mesaje. Notat și în DESIGN-etapa5.md.
2. **Când apare:**
   - există un mesaj de la alt membru, din grupurile zonei, mai nou decât ultimul văzut;
   - utilizatorul e pe alt tab decât Comunitatea;
   - utilizatorul a trecut de vârstă și de ecranul „Grupul localității tale”. Înainte de asta nu apare.
3. **Ce nu contează:**
   - mesajele proprii;
   - mesajele ascunse ale altora, ale oamenilor blocați și cele raportate. Serverul nu le trimite nici aici: aceeași regulă RLS ca în chat, valabilă și pentru Realtime.
4. **De unde se știe:**
   - la pornire, serverul dă ora celui mai nou mesaj de la alții;
   - apoi Realtime anunță fiecare mesaj nou, cât timp aplicația e deschisă;
   - la reconectare se întreabă din nou;
   - după o schimbare de localitate, se întreabă din nou pentru noua zonă.
5. **„Văzut”:**
   - deschiderea tabului Comunității șterge punctul;
   - mesajele care sosesc cât timp ești pe tab sunt văzute pe loc.
6. **Ce se ține pe telefon:**
   - în `community.json` (schema 5) se ține ora de pe server a celui mai nou mesaj văzut, `lastSeen`. Ora telefonului nu intră în comparație;
   - documentele vechi (schema 4) nu au încă ora: primul mesaj de la alții pune punctul.
7. **Cititorul de ecran** spune „Comunitate, mesaje noi” (en: „Community, new messages”).
8. **O eroare de rețea doar se scrie în jurnal.** Punctul e o noutate, nu oprește aplicația.
9. **Nu e notificare push:** în afara aplicației nu apare nimic. Notificările push nu fac parte din pasul 10.
10. **Teste:**
    - regula „mai nou decât ce s-a văzut”;
    - salvarea în schema 5;
    - pe ecran: punctul apare și dispare, mărimea și culorile, mesajele proprii nu contează, nu apare înainte de chat;
    - cererea către server se verifică cap-coadă în sub-pasul E.

#### E. Verificarea completă (23.12.2026)

1. **O greșeală găsită și reparată: vârsta nu se putea salva în profil prin API.**
   - Funcția trigger `private.check_profile_change` rula cu drepturile utilizatorului. Ea apelează `private.age_rank`, iar rolul `authenticated` nu are acces la schema `private`. Prin REST, orice `update` al vârstei dădea „permission denied for schema private”. Pe telefon, „Continuă” de la anul nașterii ar fi arătat o eroare.
   - Reparația: funcția are acum `security definer`, ca celelalte triggere care folosesc `private`. Migrarea `20261222180000` e doar locală, așa că s-a corectat pe loc, fără migrare nouă.
   - De ce n-a prins-o pgTAP: testul face întâi un `update` ca `postgres`. PL/pgSQL păstrează planul deja verificat, iar `update`-ul următor, ca `authenticated`, nu mai verifică drepturile.
   - Test nou în `community.test.sql`: verifică din catalog că orice trigger care folosește `private.` are `security definer`. Testul a picat înainte de reparație și trece după.
2. **pgTAP:** 9 fișiere, 295 de teste, toate trec după `db reset` local.
3. **Testul cap-coadă pe serverul local (REST + Realtime), cu aceleași apeluri ca aplicația:** 61 de verificări, toate trec.
   - Zona și grupurile din `my_community`. Sub 16 ani nu se vede nimic; zona fără grupuri apare goală; grupul altei zone nu se poate citi.
   - Un mesaj nou ajunge prin Realtime la membrii zonei, nu și la cei din altă zonă sau sub 16 ani. Cererea „cel mai nou mesaj de la alții” (punctul de pe tab) dă ora corectă și ignoră mesajele proprii.
   - Mesajul ascuns de filtrul de cuvinte: îl vede doar autorul (`hidden`); nu ajunge prin Realtime și nu pune punctul.
   - Refuzurile: repetarea (fără majuscule și spații), linkurile din conturile noi, al 11-lea mesaj în oră (cu ora în `detail`).
   - „Bravo”: se dă, ajunge prin Realtime, se retrage. Nu ți-l poți da singur.
   - Blocarea: mesajele celui blocat nu mai ajung, nici prin Realtime, nici ca „cel mai nou”. Deblocarea le aduce înapoi.
   - Raportarea: mesajul raportat dispare pentru cel care l-a raportat.
   - Localitatea se schimbă liber în primele 24 de ore. După aceea, refuzul vine cu data, la 30 de zile de la ultima schimbare.
   - Vârsta: corectura de la „sub 16” în sus merge o dată; în jos, oricând; a doua corectură e refuzată.
   - Cheile locale au fost citite dintr-un fișier temporar, șters după rulare. Conturile de test se șterg la final.
4. **Flutter:**
   - `test/features/stage5_layout_test.dart` (nou, 24 de teste) verifică stările noi din pasul 10 în ro și en, la 320×568, la 390×844 cu text 1,3× și la 320×568 cu text 1,3×. Stările sunt: grupul localității cu cont, căutarea localității, ⓘ cu localitatea, localitatea blocată, mesajul ascuns și foaia lui, refuzul serverului, erorile de încărcare și punctul de pe tab;
   - o problemă găsită aici: pe 320×568, cu text 1,3×, în engleză, eroarea „mesajele nu se încarcă” depășea zona cu 6 px. Acum zona se derulează;
   - `flutter analyze` e curat și toate cele 1029 de teste trec;
   - verificarea vizuală (randare temporară, ștearsă): grupul localității, mesajul ascuns, „Mesaj ascuns”, ⓘ, „Localitatea ta”, punctul de pe tab.
5. **De aplicat pe forma-dev, doar după aprobare.** forma-dev are migrările până la `20261222170000`. Mai lipsesc:
   - `20261222180000_community.sql`: Comunitatea pe server (zone, grupuri, mesaje, „Bravo”, raportări, blocări, filtrul de cuvinte, regulile profilului, Realtime);
   - `20261222190000_community_deletion_retention.sql`: ștergerea contului în Comunitate, cele 90 de zile și exportul. Pornește `pg_cron`, cu un job zilnic la 03:17 UTC.

   După migrări, grupurile se creează din SQL Editor, de exemplu pentru Cluj-Napoca: `select * from private.create_groups_for(54984);`. Lista de cuvinte pornește goală; se completează cu `private.add_blocked_term('…')`.
6. **Aplicate pe forma-dev pe 23.12.2026**, cu aprobarea ta. Simularea a arătat doar aceste două migrări, fără seed și fără roluri. Verificări după aplicare, doar cu citire:
   - `pg_cron` 1.6.4 e activ, iar jobul `forma-purge-moderation` (`17 3 * * *`, `select private.purge_expired_moderation()`) e activ;
   - publicația `supabase_realtime` conține `messages` și `message_reactions`;
   - RLS e pornit pe toate tabelele noi din `public`: `groups`, `messages`, `message_reactions`, `message_reports`, `blocks`. `private.blocked_terms` nu are RLS, ca `private.audit_log` și `private.user_roles`. Rolurile `anon` și `authenticated` nu au acces la schema `private`, deci lista nu se poate citi prin API;
   - pe forma-dev nu există încă grupuri: le creezi tu din SQL Editor (`private.create_groups_for`).

## Plan pas 10 (Comunitatea pe server). Doar planul, fără cod

În planul aprobat, pasul 10 e „Comunitatea pe server”, inclusiv ștergerea automată, după cel mult 90 de zile, a mesajelor raportate aflate în moderare. Nu e nevoie de design nou: ecranele Comunității există din Etapa 4. Excepție poate face sugestia de localitate, vezi întrebarea 1.

### 1. Localitatea sugerată din locația aproximativă

- **Datele noastre SIRUTA nu au coordonate.** Tabela `localities` are doar `siruta`, `uat_siruta`, `name`, `tip` și `group_area_id`. Nici fișierul INS (CC BY 4.0) nu are coordonate.
- **Sursa propusă: Wikidata**, proprietatea P843 „SIRUTA code”, cu coordonatele din P625.
  - Licența datelor structurate e **CC0** (domeniu public): fără atribuire obligatorie și fără „share-alike”.
  - Am verificat pe 22.12.2026, cu o interogare SPARQL publică:
    - Wikidata are 16 976 de coduri SIRUTA (sate, orașe, UAT-uri, județe), din care 16 975 au coordonate;
    - din cele 13 755 de localități ale noastre, **13 753 au coordonate (99,99 %)**;
    - lipsesc două sate, Calea Mare (29840) și Pătroaia-Vale (67210): primesc punctul UAT-ului lor sau rămân fără sugestie (se aleg manual);
    - 18 coduri au mai multe puncte: luăm primul sau media;
    - niciun punct nu cade în afara României.
- **Alternative**, dacă nu vrei Wikidata:
  - **OpenStreetMap** are eticheta `ref:siruta`, dar licența ODbL cere atribuire și „share-alike” pentru baza derivată;
  - **GeoNames** e sub CC BY 4.0, dar n-are coduri SIRUTA, deci potrivirea s-ar face după nume și județ, nesigur.
- **Cum ar arăta în aplicație:**
  - un script, `tool/siruta/add_coordinates.py`, descarcă lista CC0 și scrie o migrare care adaugă coordonatele la `localities` (lat/lon cu 4 zecimale, adică vreo 10 m);
  - în ContNou și în Profil › Localitate apare butonul „Folosește locația aproximativă”;
  - locația se cere doar la apăsare, „aproximativă”, cu `geolocator` și `permission_handler`, pe care le avem deja;
  - **căutarea manuală merge oricum**: la refuz sau fără locație se întâmplă doar că sugestia nu apare.
- **Confidențialitatea, două variante:**
  - **A (recomandată):** telefonul trimite doar codul de zonă (geohash cu 5 caractere, vreo 5 × 5 km), ca în regula deja aprobată pentru Comunitate. Funcția `suggest_localities(zone)` întoarce cele mai apropiate 3–5 localități. Merge și fără cont, la înregistrare, și nu păstrează nimic.
  - **B:** nimic nu pleacă de pe telefon. Aplicația conține o listă siruta → coordonate (vreo 160 KB) și caută local. Costul: lista se actualizează doar odată cu aplicația.

### 2. Serverul Comunității

Tabelele noi, toate cu RLS:
- **`groups`**: cele 3 grupuri pe zonă (General, Începători, Antrenament acasă), legate de `group_areas`. Le creează doar o funcție de admin, iar pasul 11 vine cu cererile de grup. Pentru teste, un grup de test în `seed.sql`.
- **Membrii**: un utilizator citește și scrie doar în grupurile zonei localității lui din profil, plus regula 16+ (întrebarea 4). Fără tabelă separată, cât timp regula rămâne „zona din profil”.
- **`messages`**: text, distribuirea unui antrenament (`workout_share`), autorul, ora, `hidden_at`. Numele afișat („Andrei P.”) și avatarul vin dintr-o funcție, niciodată emailul sau telefonul.
- **`message_reactions`**: „Bravo”, câte una pe om și mesaj.
- **`message_reports`**: mesajul, cine a raportat, motivul, ora, starea (deschisă / mesaj șters / respinsă). **Un mesaj se ascunde automat** la 3 raportări de la oameni diferiți; pragul e o constantă de server, ușor de schimbat.
- **`blocks`**: cine pe cine. Mesajele celor blocați nu mai ajung la cel care a blocat, acum și de pe server; azi blocarea se aplică doar local.
- **Anti-spam, într-un trigger la scriere:**
  - conturile mai noi de 24 h: cel mult 5 mesaje pe oră; celelalte, 30 pe oră;
  - un mesaj cu un cuvânt din lista de filtrare intră ascuns, la moderare, nu dispare. Lista stă într-o tabelă `private`, editabilă doar din funcțiile de admin.
- **Mesajele noi** vin prin Supabase Realtime, cu RLS, plus o reîncărcare la deschidere. Local va trebui pornit și containerul `realtime`, oprit acum.
- **În aplicație:**
  - `SupabaseChatRepository` și directorul de grupuri de pe server înlocuiesc `InMemoryChatRepository`, `TestCommunityDirectory` și `CommunityTestData`, care rămân doar pentru teste;
  - raportările și blocările merg la server;
  - zona și numele ei vin din localitatea profilului (UAT sau sector), cum ai confirmat.

### 3. Ștergerea contului și cele 90 de zile

1. **La ștergerea contului**, un trigger pe `auth.users` șterge toate mesajele, reacțiile și blocările utilizatorului. **Excepție: mesajele cu o raportare deschisă** rămân doar pentru moderare, cu autorul anonimizat (`author_id` = null, „cont șters”) și cu `retain_until` = cel mult 90 de zile.
2. **Raportările făcute de cel șters** rămân valabile, dar fără numele lui (`reporter_id` = null).
3. **Un job `pg_cron` zilnic** șterge mesajele din moderare mai vechi de 90 de zile și raportările lor. Extensia `pg_cron` 1.6.4 e disponibilă și local, și în Supabase.
   - Mesajele cu raportarea respinsă revin vizibile.
   - Dacă autorul nu mai are cont, mesajul se șterge pe loc.
4. **Exportul** (`export_my_data`) primește și mesajele utilizatorului, cu reacțiile, raportările și blocările lui: dreptul de acces se aplică și acestor date.
5. **Testele pgTAP:**
   - doar membrii zonei citesc și scriu, nimeni nu scrie în numele altuia;
   - blocările;
   - limita de mesaje și filtrul de cuvinte;
   - ascunderea la 3 raportări;
   - ștergerea contului păstrează doar mesajele raportate, anonimizate, iar jobul le șterge după 90 de zile (testat cu date în trecut);
   - exportul conține mesajele.

   Plus teste Flutter cu un depozit fals, un test cap-coadă prin REST pe serverul local și Realtime cu RLS.

### Întrebări pentru pasul 10, de hotărât înainte de cod

1. **Sugestia de localitate**:
   - Wikidata (CC0) e în regulă?
   - Varianta A (trimite doar codul de zonă) sau B (nimic nu pleacă de pe telefon)?
   - Butonul „Folosește locația aproximativă” are nevoie de design în ContNou și în Localitate, sau îl pun în foaia de căutare cu componentele existente?
2. **Cele 90 de zile**: de la prima raportare (propunerea mea, varianta mai scurtă) sau de la ștergerea contului? Textul de pe ecranul „Șterge contul” se potrivește cu ambele.
3. **Pragurile**: ascundere la 3 raportări; 5 mesaje pe oră în primele 24 h, apoi 30. Rămân așa?
4. **Vârsta 16+ pe server**: acum doar telefonul știe rezultatul (`community.json`). Îl trimitem în profil, ca serverul să refuze mesajele celor sub 16? E deja întrebare deschisă în TODO.
5. **Notificările** (mesaje noi, mesaj ascuns): în pasul 10 sau mai târziu? Push e deja în TODO.

### Răspunsurile tale (22.12.2026)

1. **Sugestia de localitate: Wikidata (CC0), varianta B.**
   - Coordonatele stau în aplicație, iar telefonul calculează localitatea cea mai apropiată.
   - Pe server ajunge doar codul localității alese, niciodată coordonatele.
   - Cele două sate fără coordonate (Calea Mare, Pătroaia-Vale) nu apar ca sugestie; se aleg manual.
   - Atribuirea surselor (SIRUTA, Wikidata) se face într-un ecran „Surse de date” din Profil.
2. **Cele 90 de zile se numără de la prima raportare a mesajului.** Dacă moderarea se închide mai devreme și autorul și-a șters contul, mesajul se șterge la închiderea cazului.
3. **Pragurile:**
   - ascundere automată la 3 raportări de la persoane diferite, cu conturi mai vechi de 7 zile;
   - conturile mai noi de 7 zile: cel mult 10 mesaje pe oră, fără linkuri, fără mesaje identice repetate.
4. **Vârsta:** aplicația trimite doar categoria (sub 16 / 16–17 / 18+), iar regulile serverului permit scrierea în Comunitate doar cu 16+. Verificarea reală rămâne în TODO.
5. **Notificările:** doar în aplicație, plus email pentru rezultatul cererii de grup (pasul 11). Push rămâne în TODO.

**Ce se schimbă în planul de mai sus:**

- **Secțiunea 1:**
  - funcția `suggest_localities(zone)` și coordonatele din tabela `localities` nu mai sunt necesare;
  - scriptul `tool/siruta/add_coordinates.py` scrie un asset al aplicației, lista siruta → coordonate (vreo 160 KB), nu o migrare.
- **Secțiunea 2:**
  - pragul de 3 raportări numără doar conturile mai vechi de 7 zile;
  - raportările conturilor noi intră totuși în coada de moderare: un mesaj raportat nu se ignoră, doar nu se ascunde automat (decizie prudentă, a mea);
  - anti-spam: limitele noi pentru conturile sub 7 zile; filtrul de cuvinte rămâne ca în plan;
  - profilul primește categoria de vârstă; pe telefon, `community.json` trece de la două valori (16+ / sub 16) la trei.
- **Secțiunea 3:**
  - `retain_until` = data primei raportări + 90 de zile;
  - la închiderea cazului, mesajul unui cont șters se șterge pe loc.
- **Notificările:** doar în aplicație, fără tabelă de push.

### Rămase fără răspuns, rezolvate pe 22.12.2026

Toate cele patru au primit răspuns; nu mai e nicio întrebare deschisă pentru pasul 10.

1. **„Folosește locația aproximativă”**:
   - e primul rând în foaia de căutare a localității (ContNou și Profil › Localitate), cu componentele existente, fără design nou;
   - înainte de permisiune vine explicația, ca în Comunitate.
2. **Conturile mai vechi de 7 zile**:
   - cel mult 30 de mesaje pe oră;
   - linkurile sunt permise.

   **Mesajele identice repetate se refuză pentru toți**, indiferent de vechimea contului.
3. **Ecranul „Surse de date”** din Profil se compune din componentele existente: pentru fiecare sursă, numele, licența și linkul.
4. **Sub 16 ani**: serverul refuză și citirea Comunității, nu doar scrierea, la fel ca pe telefon (`CommunityStep.closed`).

**Pasul 10 începe abia după testul tău pe telefon pentru pasul 9.**

## Plan pas 11 (cererile de grup), lucru autonom, 23.12.2026

Ecranele: `CerereGrup` și `CerereTrimisa` (design/screens), cu notele din DESIGN-etapa5.md. Migrarea nouă rămâne doar locală.

**11A. Serverul** (migrarea `20261223100000_group_requests.sql`, cu teste pgTAP):
- tabelul `public.group_requests`: zona, autorul (`on delete set null`), bifa „Vreau să fiu moderator local”, starea (`pending` / `approved` / `rejected` / `withdrawn`), data, decizia (cine, când, motivul) și `seen_at`, când autorul a văzut răspunsul;
- **o singură cerere în așteptare pe zonă**, păzită de un index unic parțial;
- `request_group(wants_moderator)`. Merge doar cu acces la Comunitate (16+) și doar pentru zona din profil, dacă zona nu are grupuri și nu are deja o cerere în așteptare;
  - refuzuri cu cod: `group_request_pending`, `group_exists`, `group_request_too_soon` (după o respingere, același om mai cere pentru aceeași zonă abia după 7 zile), `group_request_limit` (cel mult 3 cereri în 24 de ore, ca retragerile repetate să nu încarce adminii);
- `withdraw_group_request()`: doar cererea proprie aflată în așteptare;
- `my_group_request()`: pentru zona din profil, cererea mea cea mai nouă (fără cele retrase) și dacă altcineva are o cerere în așteptare. Autorul acelei cereri nu se vede niciodată;
- `mark_group_request_seen()`;
- **funcțiile de admin** `admin_group_requests`, `admin_group_request_counts`, `admin_approve_group_request` și `admin_reject_group_request` (motiv obligatoriu, cel mult 300 de caractere):
  - toate cer rolul `admin` din tabel și sesiune cu doi pași (`aal2` în token), pentru că panoul de la pasul 13 cere TOTP;
  - fiecare decizie scrie în jurnal;
  - la aprobare se creează cele 3 grupuri. Dacă autorul a bifat și contul încă există, devine moderator local al zonei (tabelul `private.local_moderators`, creat acum și folosit la pasul 12);
- **ștergerea contului** șterge cererile lui în așteptare. Cele decise rămân fără autor, pentru istoricul adminilor;
- exportul datelor primește cererile la pasul 13, într-o singură rescriere a funcției `export_my_data`, odată cu moderarea și suspendările.

**11B. Aplicația, datele:**
- modelul cererii și starea zonei;
- `GroupRequestRepository`, cu varianta pe server (Supabase) și una în memorie pentru teste;
- providerele și maparea refuzurilor;
- teste.

**11C. Aplicația, ecranele** (din componentele existente, după design):
- **zona fără grupuri → `CerereGrup`.**
  - Sus: titlul și pastila cu localitatea, „Florești, jud. Cluj”.
  - Cardul închis, cu cele 3 subgrupuri, apoi bifa de moderator local și cele două note.
  - Butonul „Cere grupul X”.
- **cererea mea în așteptare → `CerereTrimisa`**: pașii, „Retrage cererea” (cu confirmare) și „Cum arată răspunsul”;
- **cererea altcuiva în așteptare → „În curs de aprobare”**: același card închis, fără bifă și fără buton;
- **răspunsul:**
  - punctul de pe tab, cu textul „Comunitate, răspuns la cererea de grup”;
  - la deschiderea Comunității, o foaie „Grupul X a fost aprobat” sau „Cererea nu a fost aprobată · Motiv: …”, apoi răspunsul se marchează văzut;
  - după o respingere, cardul cu motivul rămâne deasupra lui `CerereGrup` timp de 30 de zile;
- **emailul**: nu se poate trimite fără SMTP propriu. Serverul de email inclus în Supabase trimite doar emailurile de autentificare, așa că emailul merge în TODO. Textul din design, „Te anunțăm în aplicație și pe email”, devine „Te anunțăm în aplicație”;
- teste de ecran, teste de așezare la 320×568 și text 1,3×, ro și en.

**11D. Verificarea:**
- test cap-coadă prin REST pe serverul local, inclusiv aprobarea ca admin cu TOTP (factorul se înregistrează prin API-ul de autentificare, iar codul se calculează în script);
- rezumatul în DECIZII.

**Decizii mici, cu varianta prudentă:**
- **Linkul „Între timp, vezi grupul Cluj-Napoca · 8 km” nu se face acum.** Ar însemna ca cineva să citească grupul altei zone, deci o schimbare a regulilor de acces. Întrebarea e la „Întrebări”;
- motivul din exemplul de respingere al designului, „Te-am adăugat acolo”, nu se poate face: un admin nu poate muta un om în grupul altei zone;
- „Cum arată răspunsul” rămâne pe ecranul cererii trimise, cu texte generale, fără motivul din exemplu.

### Rezumat pasul 11 (23.12.2026, lucru autonom)

Gata, pe `etapa-5`, în 4 commituri (11A–11D). Analiza e curată, cele 1054 de teste Flutter și cele 349 de teste pgTAP trec.

- **Serverul** (doar local): migrarea `20261223100000_group_requests.sql`, descrisă mai sus la 11A.
- **Aplicația:**
  - zona fără grupuri arată `CerereGrup`;
  - cererea mea arată `CerereTrimisa`;
  - cererea altcuiva arată „În curs de aprobare”;
  - răspunsul adminului: punctul de pe tab, foaia la deschiderea Comunității și cardul respingerii timp de 30 de zile.
- **Verificarea cap-coadă**, pe serverul local: 53 de verificări, toate trecute. Scriptul `group_requests_e2e.mjs` din scratchpad face aceleași apeluri ca aplicația și ca panoul și a verificat:
  - cererea și bifa de moderator;
  - a doua cerere pe zonă (refuzată) și retragerea;
  - adminul cu `aal1`, refuzat. Apoi adminul își adaugă TOTP; codul greșit e refuzat, iar cel corect dă `aal2`;
  - lista din panou nu conține emailuri;
  - respingerea: fără motiv e refuzată; cu motiv, răspunsul apare nevăzut, apoi văzut; o cerere nouă e refuzată 7 zile;
  - aprobarea: se creează cele 3 grupuri, iar autorul devine moderator local;
  - jurnalul, cu cele trei rânduri (respingerea cu motivul, aprobarea, moderatorul local); prin REST nu se poate șterge;
  - ștergerea contului șterge cererea în așteptare și lasă cererea aprobată.
- **Decizii mici, luate pe parcurs:**
  - **„Schimbă localitatea”** apare sub butonul din `CerereGrup` și în „În curs de aprobare”, ca legătură (doar cu cont). Ecranul vechi „Încă nu există un grup pentru localitatea ta” avea acest buton. În design, locul lui e ocupat de legătura spre cel mai apropiat grup (vezi „Întrebări”).
  - **TOTP e pornit în `supabase/config.jsonc`** (`auth.mfa.totp`: `enroll_enabled` și `verify_enabled`) pentru serverul local; pe forma-dev se verifică în consolă (vezi TODO). Funcțiile de admin cer `aal2`, deci fără TOTP niciun admin nu poate aproba.
  - Foaia cu răspunsul așteaptă încărcarea zonei, ca să scrie numele ei („București · Sectorul 3”). Fără zonă, scrie numele localității din profil.
  - Textul vechi `communityNoGroupHere` a fost scos din ARB.

## Plan pas 12 (moderatorii locali), lucru autonom, 23.12.2026

Nu există design pentru partea din aplicație: secțiunea se compune din componentele existente (ListCard, AppTag, AppBottomSheet, butoanele). Migrarea nouă rămâne doar locală.

**12A. Serverul** (migrarea `20261223110000_local_moderators.sql`, cu teste pgTAP):
- **cine moderează o zonă:**
  - un admin cu sesiune `aal2`, în orice zonă;
  - un moderator local, doar dacă are rândul în `private.local_moderators` pentru zonă, locuiește încă acolo (zona din profil e aceeași) și are 18+. Dacă se mută, drepturile se opresc singure; rândul rămâne, iar adminul îl vede „inactiv”;
- **`my_moderation()`**: `null` pentru cine nu moderează; altfel zonele lui și câte cazuri deschise are;
- **`moderation_cases(area_filter, view, max_results)`**: mesajele cu raportări deschise (`view = 'open'`) sau cele ascunse de moderare (`view = 'hidden'`), doar din zonele pe care le moderează cel care cere. Pentru fiecare: textul, grupul, numele scurt al autorului („Andrei P.”), ora, câte raportări, motivele și starea (ascuns automat / în verificare / ascuns de moderare);
  - **fără emailuri, telefoane și fără cine a raportat**;
  - `author_id` vine doar pentru admini (îl folosește suspendarea, la pasul 13);
- **`moderate_hide_message(message_id)`**: raportările deschise se închid ca „removed”, iar mesajul rămâne sau devine ascuns, cu motivul nou `moderator`. Mesajul unui cont șters se șterge (regula de la pasul 10);
- **`moderate_restore_message(message_id)`**: raportările deschise se închid ca „dismissed”, iar mesajul devine din nou vizibil. Pentru un mesaj vizibil aflat în verificare, asta înseamnă „Respinge raportul”. Mesajul unui cont șters nu se poate restabili (`message_author_deleted`);
- **fiecare acțiune scrie în jurnal** (`moderation.hidden` / `moderation.restored`), cu mesajul, zona, rolul (admin sau moderator local), câte raportări erau deschise și starea de dinainte;
- **adminul dă și ia rolul:** `admin_local_moderators(area_filter)`, `admin_grant_local_moderator(user, area)` și `admin_revoke_local_moderator(user, area)`, cu `local_moderator.granted` / `local_moderator.revoked` în jurnal. Rolul se dă doar unui cont 18+ care locuiește în zonă, într-o zonă care are grupuri;
- **un moderator local nu poate suspenda** (suspendările vin la pasul 13, doar pentru admini) și nu vede jurnalul.

**12B. Aplicația, datele:** modelul cazului de moderare, `ModerationRepository` (pe server și în memorie), providerele, apoi teste.

**12C. Aplicația, ecranele:**
- în foaia ⓘ a grupului apare rândul „Moderare · N de verificat”, **doar pentru moderatori**;
- ecranul „Moderare” are două secțiuni:
  - „De verificat”: lista cazurilor, cu textul mesajului, autorul, ora, grupul, motivele și eticheta stării;
  - „Ascunse de moderare”;
- atingerea unui caz deschide o foaie cu mesajul, motivele și numărul de raportări, cu „Ascunde mesajul” sau „Restabilește”, după stare;
- nota de sub listă: „Nu vezi cine a raportat. Fiecare decizie se scrie în jurnal.”;
- teste de ecran și de așezare (320×568, text 1,3×, ro și en).

**12D. Verificarea:**
- test cap-coadă pe serverul local:
  - moderatorul din zona A vede și moderează doar zona A;
  - un membru obișnuit primește refuz;
  - adminul cu `aal2` dă și ia rolul;
  - jurnalul;
- rezumatul în DECIZII.

**Decizii mici, cu varianta prudentă:**
- **moderatorii locali trebuie să aibă 18+.**
  - bifa „Vreau să fiu moderator local” nu apare pentru 16–17 ani, iar serverul o refuză (`moderator_requires_adult`);
  - la aprobare, rolul se dă doar dacă autorul are încă 18+;
  - motivul: raportările pot conține hărțuire sau conținut nepotrivit de la adulți;
- **cine a raportat nu se arată nimănui** (nici adminilor), ca să nu existe răzbunări; se văd doar numărul raportărilor și motivele;
- **„Ascunde” nu cere motiv**, ca în design (doar „Respinge…” și „Suspendă autorul…” au dialog cu motiv); jurnalul păstrează motivele raportărilor;
- autorul vede în continuare „Ascuns până la verificare” la mesajul ascuns de moderare (alt text ar cere design); notat în TODO;
- moderatorii nu primesc notificări pentru raportări noi (doar numărul din foaia ⓘ); notat în TODO;
- rolul global `moderator` din `private.app_role` (pasul 9) rămâne nefolosit: panoul e doar pentru admini.

### Rezumat pasul 12 (23.12.2026, lucru autonom)

Gata, pe `etapa-5`, în 4 commituri (12A–12D). Analiza e curată, cele 1078 de teste Flutter și cele 412 teste pgTAP trec.

- **Serverul** (doar local): migrarea `20261223110000_local_moderators.sql`, descrisă mai sus la 12A; 63 de teste pgTAP noi.
- **Aplicația:**
  - rândul „Moderare · N mesaje de verificat” din foaia ⓘ, doar pentru moderatorii locali;
  - ecranul „Moderare”, cu cele două liste și foaia cazului;
  - bifa de moderator din `CerereGrup` apare doar cu 18+.
- **Verificarea cap-coadă**, pe serverul local: 57 de verificări, toate trecute (scriptul `moderation_e2e.mjs` din scratchpad). A verificat:
  - adminul cu TOTP dă rolul; fără `aal2` și pentru un membru obișnuit, refuz; rolul nu se dă în altă zonă;
  - moderatoarea vede doar zona ei, fără emailuri, fără id-ul autorului și fără cine a raportat; nu poate modera altă zonă, nu dă roluri, nu citește jurnalul și nici profilul altcuiva;
  - ascunderea și restabilirea se văd imediat în grup, pentru ceilalți;
  - adminul vede toate zonele, cu id-ul autorului;
  - după mutarea în altă localitate, moderatoarea nu mai moderează, iar adminul o vede „inactivă” și îi ia rolul;
  - jurnalul are toate cele 4 acțiuni.
- **Decizii mici, luate pe parcurs:**
  - un moderator poate ascunde și un mesaj neraportat din zona lui; aplicația arată doar mesajele raportate;
  - ora din listă folosește ceasul aplicației; în altă zi, apare și data („18 dec., 09:30”);
  - numărul din rândul „Moderare” se încarcă odată cu chatul și se reîmprospătează la fiecare deschidere a foii ⓘ.

## Plan pas 13 (panoul web de administrare), lucru autonom, 23.12.2026

După `Admin.dc.html`. Panoul e o aplicație Flutter web în același repo (`lib/admin/`, cu intrarea `lib/admin/main.dart`), rulată doar local (instrucțiuni în README). Nu se publică nicăieri. Migrarea nouă rămâne doar locală.

**Securitatea panoului:**
- panoul primește doar cheia publică, ca aplicația. Configurarea trece prin `BackendSetup.parse`, care refuză cheile secrete (`sb_secret_…` / `service_role`);
- intrarea se face cu emailul și parola contului, apoi **TOTP obligatoriu**:
  - fără factor TOTP, panoul cere înregistrarea lui (cheia de introdus în aplicația de autentificare);
  - fără codul de 6 cifre (`aal2`), panoul nu arată nicio secțiune;
  - un cont fără rolul `admin` vede doar „Contul nu are acces”;
- toate acțiunile trec prin funcțiile de pe server, care verifică rolul și `aal2` (`private.assert_admin`) și scriu în jurnal;
- **sesiunea panoului nu se păstrează în browser** (fără `localStorage`). La reîncărcarea paginii, adminul intră din nou, cu TOTP.

**13A. Serverul** (migrarea `20261223120000_admin_panel.sql`, cu teste pgTAP):
- **suspendările** (`private.suspensions`):
  - temporare (cu data de final) sau definitive, cu motiv obligatoriu (cel mult 300 de caractere);
  - un cont suspendat pierde accesul la Comunitate: `community_area()` întoarce `null`, deci nu citește, nu scrie, nu raportează, nu cere grupuri și nu moderează. Restul aplicației merge;
  - `my_suspension()` îi spune aplicației până când și de ce;
  - `admin_suspend_user`, `admin_lift_suspension` (cu motiv) și `admin_user_suspensions`. Un admin nu se poate suspenda pe sine și nu poate suspenda alt admin;
- **utilizatorii:** `admin_search_users(query)` caută după prenume sau după emailul scris exact. Întoarce numele scurt, localitatea, de când are cont, categoria de vârstă, suspendarea activă și rolurile. **Fără email și fără telefon în rezultate**;
- **anunțurile pe zone** (`public.announcements`):
  - titlul, textul, zona (sau toate zonele), perioada;
  - `my_announcements()` pentru aplicație; `admin_announcements`, `admin_create_announcement` și `admin_end_announcement` pentru panou;
- **versiunea minimă a aplicației** (`private.app_config`):
  - `app_requirements()`, pe care o poate citi oricine, și fără cont;
  - `admin_set_min_version(platform, version)`;
- **jurnalul, doar de citit:** `admin_audit_log(before_id, max_results)`, cu numele scurte ale celui care a acționat și ale omului vizat;
- **cifrele din meniu:** `admin_overview()` (cereri în așteptare, raportări deschise) și `admin_me()` (numele adminului, pentru „Sami · Admin”);
- `admin_search_areas(query)` alege zona pentru anunțuri și pentru moderatori;
- **exportul datelor** (`export_my_data`) primește:
  - cererile de grup proprii;
  - zonele moderate;
  - suspendările proprii (datele și motivul);
  - acțiunile proprii de moderare;
- fiecare acțiune scrie în jurnal.

**13B. Aplicația de pe telefon:**
- suspendat: tabul Comunitate arată „Contul tău e suspendat în Comunitate până pe …”, cu motivul (sau „definitiv”);
- anunțul activ al zonei apare deasupra chatului, cu „×” (anunțurile ascunse se țin minte pe telefon);
- versiunea minimă: dacă versiunea instalată e mai mică, ecranul „Actualizează aplicația” blochează aplicația. Fără server sau fără internet, nu blochează nimic. Comparația versiunilor e o clasă pură din `domain/`, cu teste;
- teste de ecran și de așezare.

**13C. Panoul, intrarea și primele secțiuni:**
- `web/` (prin `flutter create --platforms=web .`) și `lib/admin/`;
- intrarea (email și parolă), înregistrarea TOTP, codul TOTP;
- bara de sus, cu „Nume · Admin” și „2FA ACTIV”, și meniul lateral;
- „Cereri de grupuri” (tabelul, cifrele, „Aprobă”, „Respinge…” cu motiv obligatoriu);
- „Raportări” („Ascunde”, „Restabilește”, „Respinge raportul”, „Suspendă autorul…”).

**13D. Panoul, restul secțiunilor:**
- „Utilizatori și suspendări” (căutarea, suspendarea temporară sau definitivă cu motiv, ridicarea ei);
- „Anunțuri pe zone”;
- „Moderatori locali” (lista, dat și luat rolul);
- „Jurnalul acțiunilor”, doar de citit;
- „Aplicație · versiune minimă”.

**13E. Verificarea:**
- teste de widget pentru panou (cu un depozit în memorie);
- test cap-coadă pe serverul local;
- compilarea web (`flutter build web -t lib/admin/main.dart`);
- README („Panoul de administrare, local”);
- rezumatul și lista migrărilor de aprobat.

**Decizii mici, cu varianta prudentă:**
- **codul QR pentru TOTP nu se desenează.** Supabase îl dă ca SVG, iar desenarea lui ar cere un pachet nou; panoul arată cheia (de introdus manual în aplicația de autentificare) și linkul `otpauth://`;
- **adminii nu văd emailurile și telefoanele în panou.** Căutarea după email merge doar cu adresa scrisă exact;
- căutarea din bara de sus duce la „Utilizatori și suspendări”;
- **suspendarea oprește doar Comunitatea**, nu contul. Blocarea contului ar cere cheia `service_role`, interzisă în panou;
- ștergerea contului șterge și suspendările lui. O suspendare se poate ocoli deci cu un cont nou; notat în TODO;
- jurnalul ține id-ul omului și la suspendări, nu doar la roluri: istoricul suspendărilor are nevoie de el;
- **ecranul „Actualizează aplicația” nu are design**: e compus din componentele existente, fără linkuri spre magazine (încă nu există);
- **sesiunea panoului nu expiră singură după inactivitate**: doar la închiderea sau reîncărcarea paginii; notat în TODO.

### Rezumat pasul 13 (23.12.2026, lucru autonom)

Gata, pe `etapa-5`, în 5 commituri (13A–13E). Analiza e curată, cele 1140 de teste Flutter și cele 485 de teste pgTAP trec.

- **Serverul** (doar local): migrarea `20261223120000_admin_panel.sql`, descrisă mai sus la 13A; 73 de teste pgTAP noi.
- **Aplicația de pe telefon** (13B):
  - ecranul „Contul tău e suspendat în Comunitate”, cu motivul;
  - anunțul zonei deasupra chatului, cu „×”;
  - ecranul „Actualizează aplicația” când versiunea instalată e sub minim. Fără server sau fără internet, nu blochează nimic.
- **Panoul web** (13C, 13D), în `lib/admin/`, pornit cu `flutter run -d chrome -t lib/admin/main.dart` (README, „Panoul de administrare, local”):
  - intrarea cu email și parolă, apoi TOTP obligatoriu (înregistrarea factorului la prima intrare, codul la fiecare intrare);
  - cele 7 secțiuni: cereri de grupuri, raportări, utilizatori și suspendări, anunțuri pe zone, moderatori locali, jurnalul (doar de citit) și versiunea minimă;
  - 40 de teste de widget și unitare noi pentru panou, inclusiv așezarea la 1440, 1024 (text 1,3×) și 390 px.
- **Verificarea cap-coadă** (13E), pe serverul local: 73 de verificări, toate trecute (scriptul `admin_panel_e2e.mjs` din scratchpad, cu aceleași apeluri ca panoul). A verificat:
  - fără rol: „Contul nu are acces”; fără al doilea pas, niciun apel de admin nu merge; codul TOTP greșit e refuzat;
  - căutarea: după prenume și după emailul scris exact, **fără email și fără telefon în rezultate**; o bucată de email nu găsește nimic;
  - suspendarea: motivul obligatoriu, finalul în viitor, fără suspendarea propriei persoane sau a altui admin. Cel suspendat nu mai citește și nu mai scrie în grup și își vede motivul; după ridicare (cu motiv) citește din nou. Exportul lui conține suspendările;
  - anunțurile: zona A le vede pe ale ei și pe cele pentru toți, zona B doar pe cele pentru toți; aplicația nu primește autorul anunțului; după oprire, anunțul dispare;
  - versiunea minimă: o citește și cine n-are cont, iar formatul e verificat. La final a fost pusă înapoi pe „fără minim”;
  - jurnalul: toate acțiunile noi, cu cine și pe cine, fără emailuri, cu pagini. Nu se poate șterge prin API.
- **O verificare reparată în script, nu în server:** un cont suspendat care cere mesajele grupului primește o listă goală, nu o eroare. `group_messages` rulează cu drepturile celui care cere, iar regulile de acces pe `messages` îl opresc. Comportamentul e cel dorit; scriptul verifică acum că mesajul unui membru din zonă nu se mai vede.
- **Un test pgTAP depindea de starea bazei:** după verificarea cap-coadă, testul anunțurilor număra și anunțurile lăsate de script în baza locală. Acum golește anunțurile la începutul tranzacției lui, care se anulează oricum la final. Serverul nu s-a schimbat, iar baza locală n-a fost resetată.
- **Compilarea web:** `flutter build web -t lib/admin/main.dart` merge, fără opțiuni în plus. În `build/web` nu e nicio cheie: configurarea vine doar din `--dart-define-from-file` la rulare.
- **Pachete noi:** niciunul.
- **Decizii mici, luate pe parcurs:**
  - textele panoului stau în ARB-ul aplicației, cu prefixul `admin`. `flutter gen-l10n` folosește un singur `l10n.yaml`, iar separarea ar cere un pachet Dart separat; notat în TODO;
  - câmpul de căutare din bara de sus are 44 de înălțime (designul are 40), pentru zona de atingere. Butoanele din tabele au 36 vizibili, iar zona de atingere rămâne 44;
  - sub 900 px meniul trece deasupra secțiunii, iar sub 760 px tabelele derulează pe orizontală;
  - în „Raportări”, un mesaj „în verificare” are toate trei acțiunile („Ascunde”, „Respinge raportul”, „Suspendă autorul…”), iar unul „ascuns automat” are „Restabilește” și „Suspendă autorul…”;
  - în „Utilizatori”, butonul „Suspendă…” lipsește la admini și la contul propriu (oricum le refuză serverul);
  - duratele: suspendarea o zi / 7 zile / 30 de zile / definitiv; anunțul 7 zile / 30 de zile / până la oprire. O dată aleasă din calendar ar cere un selector de dată, care nu are design;
  - versiunea minimă cere confirmare, cu avertismentul că blochează telefoanele mai vechi și că versiunea trebuie să fie deja în magazin;
  - jurnalul se încarcă câte 50. Detaliile arată doar ce înțelege un om (motivul, titlul, versiunea, termenul), fără id-uri interne; o acțiune necunoscută apare cu numele de pe server;
  - `web/index.html` are `noindex` și `no-referrer`. Iconițele web sunt cele implicite din Flutter; notat în TODO;
  - `flutter create --platforms=web` voia să actualizeze pachetele din `pubspec.lock`. Am păstrat versiunile existente;
  - câmpul de text are acum și varianta pe mai multe rânduri (`lines`), folosită la textul anunțului.

## Plan pașii 14–16, doar planul (fără cod), 23.12.2026

Din planul Etapei 5 aprobat: 14 = catalogul de pe server și actualizarea forțată, 15 = PostHog și Sentry doar cu consimțământ, 16 = teste de flux, TODO și lista pentru lansare. Cerința de la început: „catalogul și clipurile servite de pe server; actualizare forțată”. Fiecare pas începe după acordul tău pe plan, iar migrările lui merg pe forma-dev tot doar cu aprobarea ta.

### Pasul 14: catalogul și clipurile de pe server, actualizarea forțată

**Starea de acum:**
- catalogul e în cod (`ExerciseCatalog`, 41 de exerciții) și se leagă de `enum ExerciseId`. Planurile salvate și istoricul folosesc aceste id-uri;
- media: siluete cu mușchii evidențiați și un singur manechin animat (`ExerciseMedia`);
- actualizarea forțată există deja de la 13B (`app_requirements`, ecranul „Actualizează aplicația”, secțiunea din panou).

**Propunerea, varianta prudentă:** serverul poate **corecta** exercițiile pe care aplicația le cunoaște (textele ro/en, sfaturile, greutatea de start, schema de serii, clipul) și poate **scoate temporar** un exercițiu din planurile noi. Exercițiile **noi** cer în continuare o versiune nouă a aplicației, iar versiunea minimă o impune. Altfel `ExerciseId` ar trebui să devină text peste tot (planuri, istoric, sincronizare, generatorul de plan), o schimbare mare și riscantă.

- **14A. Serverul:**
  - tabelul `exercise_catalog` (id-ul exercițiului ca text, câmpurile care se pot corecta, `retired`, `min_app_version`) și versiunea catalogului (`catalog_versions`: numărul, data, cine a publicat);
  - funcția `exercise_catalog(since_version)`: o pot citi și cei fără cont, pentru că aplicația merge fără cont;
  - clipurile într-un bucket Storage `exercise-clips`, care se poate citi public. Le urci tu din consolă; panoul nu primește drept de scriere în Storage, fiindcă ar cere reguli noi pentru admin, iar varianta prudentă e fără;
  - modificările de conținut intră prin migrări, deci se văd în git. Fără editor de catalog în panou la acest pas;
  - teste pgTAP.
- **14B. Aplicația:**
  - `CatalogRepository`: catalogul din cod e versiunea 0 și rămâne rezerva;
  - la pornire, cu internet, cere versiunea nouă și o salvează atomic pe telefon (ca salvarea din Etapa 3: versiune, fișier corupt ignorat);
  - o clasă pură `CatalogMerge` aplică doar câmpurile permise, peste exercițiile cunoscute, și ignoră id-urile necunoscute și valorile în afara limitelor (de exemplu o greutate de start negativă). Are teste unitare;
  - planurile existente nu se schimbă singure: corecturile se văd la sesiunile următoare, iar un exercițiu scos rămâne în istoric.
- **14C. Clipurile:**
  - descărcate la nevoie și ținute în cache pe telefon, cu o limită de spațiu. Fără internet: silueta de acum;
  - pachet nou: `video_player` (oficial, de la echipa Flutter), pentru clipuri MP4 scurte, în buclă, fără sunet;
  - respectă `disableAnimations`: fără redare automată, cu buton.
- **14D. Actualizarea forțată, completată:**
  - linkurile spre App Store și Google Play, din configurarea serverului, cu „Deschide magazinul” (`url_launcher` există deja). Până la publicare, ecranul rămâne cum e;
  - test cap-coadă pe serverul local; README.

**De hotărât de tine, înainte de cod:**
1. Varianta prudentă de mai sus (doar corecturi la exercițiile cunoscute) sau exerciții noi direct de pe server (refactorizarea lui `ExerciseId`)?
2. Formatul clipurilor: MP4 (simplu, `video_player`) sau Rive (manechinul de acum e desenat în cod; Rive ar cere pachetul `rive`)? Cine face clipurile?
3. Clipurile se descarcă și pe date mobile sau doar pe Wi-Fi?

### Pasul 15: PostHog și Sentry, în UE, doar cu consimțământ

- **Pachete noi:** `posthog_flutter` (oficial, de la PostHog) și `sentry_flutter` (oficial, de la Sentry). Le cere cerința ta; amândouă sunt întreținute de firmele lor.
- **Conturile:** proiectul PostHog Cloud EU și organizația Sentry cu datele în UE le creezi tu. Eu nu creez nimic în contul tău.
- **Configurarea:**
  - cheile intră în `env/dev.json`, lângă cea a Supabase. Cheia de proiect PostHog și DSN-ul Sentry sunt publice prin natura lor, dar tot nu intră în git;
  - o clasă pură verifică adresele: acceptă doar gazdele din UE (`eu.i.posthog.com`, DSN Sentry din regiunea UE) și refuză restul, ca `BackendSetup` cu cheile secrete. Are teste.
- **Consimțământul:**
  - nimic nu pornește fără acordul `analytics`. Cine folosește aplicația fără cont nu are acordul, deci nu trimite nimic;
  - la retragerea acordului din „Acordurile tale”, ambele se opresc imediat, iar coada locală se șterge;
  - o clasă pură `TelemetryGate` decide, cu teste. În teste nu pleacă nimic în rețea.
- **Ce se trimite:**
  - PostHog:
    - fără autocapture și fără înregistrarea sesiunii;
    - un id anonim, aleator, nu id-ul contului, emailul sau numele;
    - o listă scurtă de evenimente, scrisă în README (de exemplu plan creat, antrenament început sau terminat, Comunitate deschisă), fără texte libere;
    - în consolă, opțiunea „Discard client IP data” pornită (o pornești tu);
  - Sentry:
    - `sendDefaultPii` oprit, fără capturi de ecran și fără arborele ecranului;
    - textele din câmpuri scoase din breadcrumbs;
    - fără tracing la început.
- **Teste:** unitare pentru poartă și pentru gazde; un test de widget care arată că fără acord nu se inițializează nimic.

**De hotărât de tine, înainte de cod:**
1. Rapoartele de erori (Sentry) intră sub același acord „statistici” sau primesc un comutator separat, „Rapoarte de erori”? Comutatorul separat schimbă ecranul `Consimtaminte`, care are design, și cere o versiune nouă a Politicii.
2. Evenimentele PostHog: lista de mai sus îți ajunge sau vrei altele?

### Pasul 16: teste de flux, TODO, lista pentru lansare

- **Teste de flux** pentru toată Etapa 5, cu depozitele din memorie: cont nou → acorduri → plan → antrenament → sincronizare → Comunitate → cerere de grup → ștergerea contului. Plus testele de așezare (320 px, text 1,3×) pentru ecranele noi care nu le au încă.
- **Verificările cap-coadă** intră în repo (de exemplu `tool/e2e/`), fără chei, cu garda „doar serverul local” și cu un singur script care le rulează pe toate. Acum stau în scratchpad.
- **TODO:** curățat, cu ce a rămas pe Mac și pe telefon.
- **`LANSARE.md`, lista pentru lansare:**
  - **proiectul de producție** (`forma-prod`, UE, plan Pro), pe care îl creezi tu: toate migrările, backup cu PITR, SMTP propriu pentru emailuri, cheile noi;
  - **adminii** de producție, cu TOTP, cu rolul dat din consolă;
  - **textele legale reale** în locul celor `test-1`. Politica de confidențialitate trebuie să acopere:
    - cele 90 de zile pentru mesajele raportate;
    - calendarul (nimic nu pleacă de pe telefon);
    - PostHog și Sentry, ca operatori din UE;
    - suspendările și jurnalul (cât timp se păstrează);
    - ștergerea contului;
  - **magazinele:** Google Play Data safety și pagina web pentru ștergerea contului (de la pasul 9), etichetele de confidențialitate Apple, textele permisiunilor iOS și în engleză (deja în TODO);
  - **push-ul** rămâne în TODO.

**De hotărât de tine, înainte de cod:**
1. Cât se păstrează jurnalul acțiunilor (`private.audit_log`)? Acum, la nesfârșit. Pentru GDPR propun un termen, de exemplu 2 ani, cu ștergere automată.
2. Cât se păstrează suspendările ridicate sau încheiate? Propun tot 2 ani.

## Plan pas 14 (catalogul și clipurile de pe server), 23.12.2026

**Răspunsurile tale (23.12.2026):** ca recomandarea la toate cele 10 puncte: doar corecturi la exercițiile cunoscute; câmpurile: ghidurile ro/en, greutatea de start, seriile și repetările, clipul, „scos din planurile noi”; conținutul prin migrări; MP4 cu `video_player`; tot drumul acum, cu un clip de probă; clipurile le urci tu din consolă; descărcare la nevoie, pe orice rețea, cache de 100 MB; catalogul și clipurile fără cont; linkurile spre magazine din server; un singur pachet nou. Cu două completări:
1. Datele clipului vin de pe server odată cu clipul: durata buclei, numărul de repetări, tempo-ul (sus/jos) și momentele indicațiilor. Textele rămân în ARB; de pe server vin doar cheia și intervalul. Telefonul validează (intervale în durată, chei existente); dacă ceva nu e valid, folosește datele din cod.
2. Specificațiile clipurilor: MP4 H.264, 8 s, 2 repetări, buclă fără tăietură vizibilă, fundal #0B0C0E, fără sunet, 720p, cel mult 2 MB, fără watermark vizibil. Numele fișierului = id-ul exercițiului, cu o listă de corespondență față de fișierul de prompturi.

### Sub-pași

- **14A. Serverul** (migrarea `20261224100000_exercise_catalog`, rămâne locală până la aprobarea ta):
  - `public.exercise_catalog`: un rând pe exercițiu corectat (id-ul, ghidul ro/en, greutatea de start, seriile, repetările sau secundele, `retired`, datele clipului, o notă). RLS pornit, fără politici: se citește doar prin funcție. Limitele sunt verificate și pe server (de exemplu 1–6 serii, 1–30 repetări, greutate 0–200 kg, clip cu toate câmpurile sau cu niciunul);
  - versiunea catalogului crește singură la orice schimbare (un trigger); `public.exercise_catalog(known_version)` întoarce versiunea și rândurile, sau doar versiunea dacă telefonul o are deja. O pot apela și cei fără cont;
  - bucket-ul Storage `exercise-clips`: citire publică, cel mult 2 MB pe fișier, doar `video/mp4`, fără nicio regulă de scriere (urcă doar consola);
  - linkurile spre magazine: `private.store_links`, completate de tine din consola SQL; `app_requirements()` le întoarce lângă versiunea minimă;
  - teste pgTAP: limitele, versiunea, accesul anonim doar la funcție, nimic scris de `anon` sau `authenticated`.
- **14B. Catalogul în aplicație:**
  - `ExerciseKey`: id-ul de pe server și numele fișierului, scrise cu `_` din `ExerciseId` (`dumbbellShoulderPress` → `dumbbell_shoulder_press`, fișierul `dumbbell_shoulder_press.mp4`);
  - `CatalogCorrections` (clasă pură, cu teste) citește răspunsul și validează fiecare grup separat: ghidul pe fiecare limbă, greutatea, schema de serii, clipul. Un grup nevalid se ignoră, restul se aplică. Id-urile necunoscute se ignoră;
  - `ExerciseCatalog` ține catalogul din cod ca rezervă și aplică peste el corecturile;
  - corecturile descărcate se salvează pe telefon (scriere atomică, ca în Etapa 3) și se aplică **la următoarea pornire**, nu în mijlocul folosirii;
  - „scos din planurile noi”: planul salvat ține lista exercițiilor scoase din ziua creării lui (`SavedPlan`, schema 6). Planurile existente rămân la fel; planurile noi, înlocuirile și antrenamentele în plus nu mai propun exercițiul. Istoricul nu se schimbă;
  - ghidurile de pe server înlocuiesc textele din ARB doar pentru limba primită.
- **14C. Clipurile:**
  - pachetul `video_player` (oficial, de la echipa Flutter);
  - `ClipCache`: descărcare la nevoie cu `HttpClient` din Dart (fără pachet nou), refuzat peste 2 MB, scris atomic, cache de cel mult 100 MB (cele mai vechi folosite se șterg întâi; regula e o clasă pură, cu teste). Un clip nou cu același nume se descarcă din nou (revizia lui face parte din cheie);
  - `ClipTiming` (clasă pură, cu teste) validează datele clipului. Dacă nu sunt valide, exercițiul folosește media din cod (silueta sau manechinul);
  - playerul, în modul clip: bucla durează cât clipul, indicațiile apar în intervalele de pe server, inelul de tempo urmează repetările, clipul rulează fără sunet și fără să oprească muzica. Cu „Reduce Motion”, clipul stă pe primul cadru, cu butonul de redare;
  - până se descarcă clipul (sau fără internet), apare silueta; când clipul e gata, playerul trece pe el.
- **14D. Magazinele, clipul de probă, documentația:**
  - „Deschide magazinul” pe ecranul de actualizare, doar când serverul dă un link valid (`https`, `apps.apple.com` sau `play.google.com`);
  - clipul de probă, făcut cu ffmpeg după specificații, și un script SQL pentru forma-dev (rândul de probă nu intră în migrări: nu e conținut real);
  - `design/animatii/CLIPURI.md`: specificațiile și lista de corespondență;
  - test cap-coadă pe serverul local, README, TODO.

### Decizii mici (varianta prudentă)

1. **Corecturile se aplică la pornirea următoare.** Planul se reface din răspunsuri la fiecare afișare; dacă s-ar aplica imediat, aceeași sesiune ar putea arăta altfel în minute diferite.
2. **Lista exercițiilor scoase se păstrează în planul salvat.** Altfel, un plan refăcut fără internet ar diferi de unul refăcut cu internet, iar un plan existent s-ar schimba singur.
3. **Un câmp în plus la clip: faza cu care începe repetarea** (`first_phase`: `up` sau `down`). În prompturi, genuflexiunile încep cu coborârea și ramatul cu tragerea; fără acest câmp, inelul SUS/JOS ar arăta faza greșită. Repetările se consideră egal distanțate în buclă (8 s, 2 repetări = câte 4 s). Mișcarea de 3 s (1 + 2) lasă o pauză, în care inelul rămâne la sfârșitul repetării. Regula: repetările × (sus + jos) ≤ durata buclei.
4. **Clipul și datele lui merg împreună.** Dacă datele de pe server nu sunt valide, nu se arată nici clipul: indicațiile din cod sunt pentru silueta sau manechinul din cod, nu ar fi sincronizate cu clipul.
5. **Indicațiile de pe server apar doar ca text**, în stânga sus, fără linie spre corp: punctele de pe corp depind de clip și nu vin de pe server.
6. **Numele fișierului urmează id-ul din cod**, scris cu `_` (`dumbbell_shoulder_press.mp4`), nu prescurtările din prompturi (`db_shoulder_press.mp4`). Lista de corespondență arată, pentru fiecare prompt, numele de fișier de urcat sau „nu e în catalog”.
7. **Fișierul de prompturi** era în `d:\Proiecte personale\`; mutat în `design/animatii/` la pasul 14E. Lista de corespondență merge în `design/animatii/CLIPURI.md`.
8. **Exercițiile din prompturi care lipsesc din catalog** (genuflexiuni cu bara, împins la piept cu bara, hiperextensii etc.) cer o versiune nouă a aplicației, deci rămân în afara pasului 14. Aplicația nu e publicată, așa că au intrat la pasul 14E.
9. **Indicațiile de pe server nu se suprapun în timp** (adăugat în timpul lucrului). Apar toate în același loc, deci două vizibile deodată s-ar suprapune pe ecran. Regula e verificată pe telefon și pe server; pe telefon, un clip cu indicații suprapuse se ignoră.
10. **Un clip care nu se poate reda** (fișier stricat) lasă locul siluetei sau manechinului, fără mesaj.

### Rezumat pasul 14 (23.12.2026)

**Gata, pe `etapa-5`:**
- 14A, `c862b6e`: migrarea `20261224100000_exercise_catalog`: tabelul corecturilor (RLS, fără politici), versiunea catalogului (crește singură), `exercise_catalog(known_version)` pentru toți, bucket-ul `exercise-clips` (public, 2 MB, doar MP4, fără reguli de scriere), `private.store_links` și `app_requirements()` cu linkurile. **Rămâne locală** până la aprobarea ta.
- 14B, `723c956`: `ExerciseKey`, `CatalogCorrections` (validare pe grupuri), `ExerciseCatalog` cu corecturile aplicate la pornire, `catalog.json`, descărcarea la pornire pentru pornirea următoare. Planul salvat (schema 6) ține lista exercițiilor scoase. Ghidul de pe server pe limbă.
- 14C, `f716218`: `video_player`, `ClipCache` (2 MB, scriere atomică, 100 MB, cele mai vechi folosite se șterg întâi), `ClipTiming`, playerul în modul clip (bucla, repetările, faza de început, indicațiile doar ca text, sincronizare cu poziția clipului, „Reduce Motion”).
- 14D: „Deschide magazinul” (`StoreLink`: doar https, pe magazinul platformei), clipul de probă `tool/clips/dumbbell_shoulder_press.mp4` (ffmpeg, 720×1280, 8 s, 28 KB), `tool/clips/forma_dev_test_clip.sql`, `design/animatii/CLIPURI.md`, README și TODO.

**Verificat:** `flutter analyze` curat; `flutter test` verde; pgTAP: 13 fișiere, 533 de teste. Pe serverul local, 14 verificări cap-coadă: catalogul fără cont, „nimic nou” cu versiunea la zi, descărcarea publică (200, `video/mp4`, același conținut), refuzurile (fără cont nu se urcă și nu se listează nimic; nici consola nu urcă alt tip sau peste 2 MB; tabelul nu se citește direct) și linkul spre magazin. Datele de probă au fost șterse după verificare.

**De aprobat:** migrarea `20261224100000_exercise_catalog` pe forma-dev (întâi `--dry-run`).

**De testat pe telefon, după migrare:** clipul de probă (pașii sunt în TODO, „Clipul de probă pe telefon”).

## Pas 14E (exercițiile din prompturi, 23.12.2026)

Cerut: fișierul de prompturi în `design/animatii/`; exercițiile și echipamentul din prompturi în catalogul din cod; prompturi pentru exercițiile fără unul și corectarea celor 4 nepotrivite.

### Decizii mici (varianta prudentă)

1. **Șase tipuri noi de echipament**: `powerRack` (rack cu bară de tracțiuni), `wallCable` (scripete de perete, sus și jos), `romanChair` (bancă romană 45°), `benchLegAttachment` (atașament pentru picioare la bancă), `abWheel`, `resistanceBands`. Folosesc iconițele apropiate din design (bara, scripetele, banca, ganterele) până le desenează designul (TODO). La confirmarea unui aparat nesigur, fiecare e o familie separată: un rack nu se confundă cu o bară.
2. **Recunoașterea simulată**: profilul „Acasă” găsește, după cele trei aparate din design, echipamentul nou, în ordinea secțiunilor din prompturi. Sala din design rămâne neschimbată.
3. **Scripetele de perete face aproape tot ce face cel de sală** (ramat, face pull, triceps cu frânghie, flexii, tras), **dar nu împinsul și fluturările la scripete**: acolo ghidul cere mânere din ambele părți, iar scripetele de perete are o singură coloană. Pentru „Tras la scripete” (așezat), scripetele de perete ajunge (o bancă sub cablul de sus).
4. **Genuflexiunile și împinsul la piept cu bara cer rackul** (cu brațele de siguranță). Cu bara fără rack, planul rămâne ca înainte (fără ele). Împinsul deasupra capului cu bara nu cere rack (bara se ia de pe sol, ca la ramat).
5. **Exercițiile noi stau după variantele de dinainte** în fiecare loc din sesiuni, ca planurile existente (și cel din design) să nu se schimbe. Excepție: locul nou `glutes` (ridicări de bazin cu bara, extensii fesieri la scripete, hiperextensii, podul de fesieri), care ia locul podului de fesieri de la sfârșitul sesiunii de picioare (apare la sesiunile mai lungi; fără bară și fără scripete rămâne podul de fesieri) și apare în antrenamentul în plus pentru picioare.
6. **Două poziții noi în player**: „pe genunchi” (pe ambii; „pe un genunchi” exista) și „atârnat” (tracțiunile).
7. **Prescripțiile și greutățile de start** sunt prudente: bara goală (20 kg) la exercițiile mari cu bara, 10 kg la bara EZ și la atașament, 5 kg la fesieri pe parte, 15 kg la scripete. Toate, împreună cu ghidurile, intră la verificarea antrenorului (TODO, „Prioritate mare”); ghidurile sunt marcate în `app_ro.arb`.
8. **Tempo-ul e cel implicit** (1 s efort, 2 s revenire), ca în prompturi.
9. **Id-ul `backExtension45`** dă fișierul `back_extension_45.mp4` (cifrele rămân împreună în nume).
10. **Prompturile pentru cele 4 nepotrivite**: fandarea înapoi a fost rescrisă ca fandare în față (`dumbbell_lunge`, ca ghidul din aplicație). Celelalte trei (tras din genunchi, extensii și flexii la bancă) descriu acum exact exercițiile noi (`cable_kneeling_pulldown`, `leg_extension_bench`, `leg_curl_bench_lying`), deci au rămas; variantele din aplicație (șezând, la aparat) au prompturi noi.
11. **Prompturile noi folosesc exact textul comun al celor existente** (personajul, scena #0B0C0E, lumina mușchilor, „fără text”), generat din același șablon. Menținerile și întinderile (plank lateral, întinderile) sunt o menținere de 8 s, cu strălucire constantă în loc de „pulsează la punctul cel mai greu al repetării”; am corectat la fel și promptul existent pentru plank. Pisică–cămilă și rotațiile toracice au 2 s + 2 s, ca tempo-ul lor din aplicație.
12. **Exercițiile pe o singură parte** se generează pe dreapta. Fișierul spunea că aplicația „poate oglindi” clipul; nu poate încă (e în TODO), așa că am corectat textul.
13. **Pasul 4 și mesajul final din fișierul de prompturi** erau din înainte de pasul 14 (clipurile în `assets/`, plan pentru player). Acum trimit la `CLIPURI.md` (bucket-ul, migrarea cu datele clipului).

### Rezumat pasul 14E (23.12.2026)

**Gata, pe `etapa-5`:**
- 14E.1, `d2203a4`: fișierul de prompturi mutat în `design/animatii/` (neschimbat); migrarea `20261224100000_exercise_catalog` bifată în TODO, cu verificarea de pe forma-dev.
- 14E.2, `f6c798f`: 6 tipuri de echipament și 13 exerciții noi în catalogul din cod (mușchi, zone, tempo, animație, ghid ro/en marcat pentru antrenor), locurile lor în sesiuni și în antrenamentul în plus, ReplacementFinder, recunoașterea simulată acasă; 16 teste noi.
- 14E.3: prompturi pentru toate cele 54 de exerciții (19 noi, fandarea corectată, 14 fișiere redenumite după id), `CLIPURI.md` cu tabelul 1:1, TODO.

**Verificat:** `flutter analyze` curat; `flutter test` verde (1229); pgTAP nerulat: pasul 14E nu schimbă nimic în SQL. Planul din design (varianta 0) e identic; planurile cu variantă > 0 trec testele existente.

**De verificat de tine:**
1. Deciziile 1–13 de mai sus, mai ales: scripetele de perete fără împins și fluturări (3), rackul obligatoriu la genuflexiuni și împins cu bara (4), locul nou pentru fesieri la sfârșitul sesiunii de picioare (5).
2. Pe telefon, profilul „Acasă”: scanarea găsește după bicicletă rackul, scripetele de perete, banca romană, atașamentul, roata și benzile (câte unul pe poză); planul folosește exercițiile noi.
3. Prompturile noi (36–54) și fandarea (15), înainte să generezi clipurile.

## Plan pas 15 (PostHog și Sentry, în UE, doar cu acord), 23.12.2026

Răspunsurile tale: ca recomandarea mea la întrebările 1–11, cu completările A–E. Lucru autonom, fără chei: fără `FORMA_POSTHOG_KEY` / `FORMA_SENTRY_DSN` în `env/dev.json`, telemetria nu pornește, iar aplicația merge ca acum.

**A. Ordinea reală la prima instalare** (verificată în cod, fluxul nu se schimbă): pe Bun venit sunt două drumuri. „Creează cont” duce la ContNou → Acorduri → ConfirmaEmail → chestionar; „Începe” duce direct la chestionar, fără cont. Pe drumul cu cont, sesiunea există abia după confirmarea emailului. „Continuă cu planul” de pe ConfirmaEmail duce la chestionar înainte de confirmare, deci fără sesiune: acordul nu se poate citi de pe server, iar primul plan nu se trimite. Primul plan se trimite (`first_plan: true`) doar dacă emailul e confirmat înainte de „Salvează și începe”.

**Sub-pașii:**
- **15A. Domeniul (clase pure, cu teste):**
  - `TelemetrySetup`: citește `FORMA_POSTHOG_KEY`, `FORMA_POSTHOG_HOST` (gol = `https://eu.i.posthog.com`), `FORMA_SENTRY_DSN`, `FORMA_TELEMETRY_IN_DEBUG`. Acceptă doar gazda PostHog din UE și DSN-uri `https://<cheie>@o<nr>.ingest.de.sentry.io/<proiect>`; refuză cheia personală PostHog (`phx_…`) și DSN-urile vechi cu parte secretă;
  - `TelemetryGate`: configurare + build (debug doar cu `FORMA_TELEMETRY_IN_DEBUG=true`) + cont conectat + acordul `analytics` confirmat de server în rularea curentă → pornit; orice necunoscut (fără internet, eroare) → oprit;
  - `TelemetryEvent`: cele 17 evenimente aprobate, cu proprietăți tipizate (enum-uri, numere, da/nu), plus lista albă a proprietăților implicite PostHog;
  - `PrivacyScrubber`: emailuri, telefoane, UUID-uri, tokenuri și query-uri din URL-uri scoase din texte; rutele fără parametri.
- **15B. Clienții și pornirea:** pachetele `posthog_flutter` și `sentry_flutter`; `AnalyticsClient` și `CrashReporter` (interfețe, implementările reale și cele din memorie pentru teste); `TelemetryController` urmărește poarta: la pornire inițializează, la oprire (retragere, deconectare, ștergerea contului) oprește și resetează id-urile; auto-init dezactivat în `AndroidManifest`/`Info.plist`; filtrele Sentry (`beforeSend`, `beforeBreadcrumb`).
- **15C. Evenimentele în aplicație și textul acordului:** apelurile din ecrane prin `telemetryProvider` (nu pleacă nimic dacă poarta e închisă); textul de sub „Statistici anonime” menționează rapoartele de erori; teste de widget (fără acord nu se inițializează nimic; la retragere totul se oprește).
- **15D. README, TODO (ce ai tu de făcut), build APK debug, rezumatul și întrebările pentru pasul 16.**

**Decizii luate singur (varianta prudentă):**
1. **Acordul se citește de pe server la fiecare pornire**, ca la sincronizarea datelor de sănătate. Fără internet la pornire, telemetria rămâne oprită în rularea aceea (inclusiv antrenamentele făcute offline nu apar). Fără copie locală a acordului.
2. **Id-urile se resetează la orice trecere din „pornit” în „oprit”**: PostHog (`reset` + `optOut` + `close`, apoi coada de pe disc ștearsă) și Sentry (`close`, apoi fișierul `INSTALLATION` și rapoartele salvate șterse). SDK-ul nativ Sentry ține id-ul în memorie până la închiderea aplicației, deci **după o oprire, telemetria repornește abia la următoarea pornire a aplicației**, chiar dacă acordul e dat din nou între timp. Așa, id-ul nou e sigur altul.
3. **Pornirea e și ea resetată dacă poarta e închisă la pornire, dar telemetria a fost pornită data trecută** (de exemplu acord retras de pe alt telefon): un semn local („a fost pornită”) declanșează ștergerea id-urilor fără să pornească nimic din rețea.
4. **Sentry pornește din Dart, după acord**; erorile de dinainte (inclusiv cele de la pornirea aplicației) se pierd.
5. **Erorile Supabase** (`PostgrestException`, `AuthException`, `StorageException`, `FunctionException`) ajung în Sentry doar cu tipul și codul; mesajul și detaliile se scot. Celelalte mesaje trec prin `PrivacyScrubber`.
6. **Sentry:** fără `user`; modelul și sistemul rămân (B); numele dispozitivului, fusul orar (din `device` și `culture`) și tipul conexiunii se scot în `beforeSend`. Crash-urile native (Java/Kotlin/Swift) nu trec prin filtrul din Dart: pentru ele, în TODO, o regulă „Advanced Data Scrubbing” în consola Sentry care scoate aceleași câmpuri.
7. **`plan_created.focus`** (D): `TrainingFocus` are doar `balanced`, `lowerBody`, `upperBody` (preferința de grupă musculară), nu zone cu durere; rămâne.
8. **Nimic în panoul web.** Telemetria e doar în aplicația de pe telefon.

**Decizii din 15B:**
9. **Fără observator de navigare Sentry** (`SentryNavigatorObserver`) deocamdată: rutele ar intra în firul de urme (breadcrumbs), iar unele au id-uri. Firul de urme păstrează doar navigarea pe care o raportează Flutter, cu rutele curățate de parametri, și cererile HTTP (metodă, cod, adresă fără query).
10. **PostHog pornește manual** (`AUTO_INIT` oprit în manifest și în `Info.plist`, plus notificările push neurmărite pe iOS). Toate capturile automate sunt oprite: ciclul de viață, ecranele, replay, sondaje, „rage click”, erori, feature flags. `personProfiles: never`, fără GeoIP. Filtrul `beforeSend` lasă să treacă doar evenimentele din listă și proprietățile lor (plus lista albă a celor de sistem), iar `$set` e golit. După `setup` se apelează `optIn()`, pentru că starea `optOut` de data trecută rămâne salvată nativ.
11. **Sentry:** fără `sendDefaultPii`, capturi de ecran, ierarhia de view-uri, măsurători de performanță, urme native automate și lista pachetelor. Release health (sesiunile) rămâne pornit, cu id-ul de instalare resetat la orice oprire (C). Mediul vine din `FORMA_ENVIRONMENT` (`prod` sau, implicit, `dev`).
12. **Fișierele șterse la oprire (Android, verificat în codul SDK-urilor):** `INSTALLATION` (în `files` și `cache`), `cache/sentry` și `cache/io.sentry` (rapoartele nesalvate), cozile PostHog `cache/posthog-disk-queue`, `posthog-disk-replay-queue` și `posthog-disk-logs-queue`. Căile pe iOS rămân de verificat pe Mac (în TODO).
13. **Semnul local** (`telemetry_state.json`: „a fost pornită”, „reset în așteptare”) și ștergerea merg și în build-urile fără chei. Un fișier stricat înseamnă „reset în așteptare”.

**Decizii din 15C (unde pleacă fiecare eveniment):**
14. **`plan_created`** pleacă din „Salvează și începe”. `first_plan` = pe telefon nu era niciun plan salvat. După schimbarea contului (planul se șterge), următorul plan e tot „primul”.
15. **`account_created`** pleacă când se încheie așteptarea confirmării pentru contul creat pe acest telefon. Fără confirmare de email (`signedIn` direct), pleacă imediat după creare. Pentru că statisticile pornesc abia după ce acordul se citește de pe server, evenimentul așteaptă în memorie (cel mult 5 evenimente, doar în rularea curentă, aruncate la oprire): `trackWhenOn`. La fel și `update_required_shown`, care apare de obicei la pornire. Limită cunoscută: dacă cineva creează un cont, nu-l confirmă și intră apoi în alt cont deja confirmat, evenimentul se trimite o dată în plus (fără nicio dată despre cont).
16. **`workout_started`** pleacă la începutul unei sesiuni din plan (nu la reluare). `rescheduled` = făcută în altă zi a săptămânii decât cea din plan (mutată sau pornită din tabul Plan). Antrenamentul în plus are doar `extra_workout_started`, la alegerea lui.
17. **`workout_completed`** pleacă la „Încheie antrenamentul” din Ghidat și la „Încheie” de pe Azi, doar dacă are măcar o serie (fără serii, antrenamentul dispare). `exercises_done` față de `exercises_planned` arată un final mai devreme.
18. **`exercise_replaced`** pleacă din Ghidat și din ecranul exercițiului. `option_rank` = poziția variantei alese în listă (1–3), fără motiv.
19. **`exercise_guide_opened`** pleacă o dată pe exercițiu la fiecare deschidere a ecranului exercițiului (și la glisarea pe altul). `media` = ce se vede în acel moment: `clip` dacă clipul e deja pe telefon, altfel `mannequin` sau `silhouette`. Un clip care încă se descarcă apare ca media din cod.
20. **`progress_opened`** și **`community_opened`** pleacă la fiecare intrare pe tab sau pe ecran (`TrackWhenVisible`, după `TickerMode`). `has_group` = zona are deja grupuri.
21. **`community_message_sent`** pleacă doar pentru mesajele scrise, după ce serverul le-a primit. Partajarea antrenamentului nu se numără. **`community_message_reported`** pleacă cu motivul (categoria din listă). **`group_requested`** pleacă după ce serverul a primit cererea. **`calendar_sync_changed`** pleacă la pornirea și la oprirea sincronizării. **`data_exported`** pleacă doar dacă fișierul s-a salvat.
22. **Textul acordului** „Statistici anonime”: „Statistici de folosire și rapoarte de erori, fără date personale. Ne ajută să vedem ce funcționează și ce se strică.” Designul are textul vechi; diferența e notată aici.

## Rezumat pasul 15 (23.12.2026, lucru autonom)

**Terminat** (fiecare sub-pas: `flutter analyze` curat, `flutter test` verde, commit și push pe `etapa-5`; **nimic în cloud, nicio consolă, nicio migrare**, nimic pe `main`):

- **15A** (`9bed5f4`), domeniul: verificarea cheilor (doar UE), poarta, cele 17 evenimente cu proprietăți tipizate, filtrul și curățarea textelor.
- **15B** (`9efe179`), clienții:
  - PostHog și Sentry pornite manual, doar cu acord;
  - id-uri noi și fișierele șterse la orice oprire;
  - auto-init oprit;
  - filtrele Sentry.
- **15C** (`fefb500`):
  - evenimentele legate în ecrane;
  - `account_created` și `update_required_shown` așteaptă pornirea statisticilor;
  - textul acordului cu rapoartele de erori.
- **15D**:
  - README (variabilele, evenimentele, ce pleacă la Sentry) și `env/example.json` cu cheile noi, goale;
  - TODO: ce ai tu de făcut, plus verificarea pe iPhone;
  - manifestul fără `SentryPerformanceProvider`;
  - id-urile telemetriei excluse din backup și din transferul pe alt telefon (decizia 23);
  - build APK debug.

**Verificări:**
- `flutter analyze` fără probleme;
- 1277 de teste verzi;
- `flutter build apk --debug` reușit;
- permisiunile din manifestul final sunt aceleași ca înainte: PostHog cere `ACCESS_NETWORK_STATE`, pe care media3 o aducea deja; Sentry nu adaugă nimic.

23. **Backup:** `files/INSTALLATION` (id-ul Sentry) și `files/telemetry_state.json` nu intră în backup și nu trec pe alt telefon. Id-ul PostHog e în SharedPreferences, deja excluse. Așa, un telefon restaurat nu primește id-ul celui vechi.

**Fără chei, nimic nu pornește:** `env/dev.json` nu are `FORMA_POSTHOG_KEY` și `FORMA_SENTRY_DSN`, deci telemetria e oprită, iar aplicația merge ca înainte (verificat în testul „fără chei în env”).

**Ce ai tu de făcut:** lista din `TODO.md`, „De făcut de tine: PostHog și Sentry (pasul 15)”.

## Întrebări pasul 16 (teste de flux și LANSARE.md), cu varianta recomandată

Scrise la finalul pasului 15. Pasul 16 nu e început.

1. **Ce fluxuri intră în testele de flux?** Recomand câte un test de widget pe fiecare drum mare, prin ecrane (atingeri reale, depozitele din memorie, fără rețea):
   - cont nou → acorduri → confirmare → chestionar → plan → primul antrenament → rezumat;
   - telefon nou: intrare în cont → planul și istoricul aduse din cont;
   - Comunitate: vârstă → localitate → grup → mesaj → raportare; cererea de grup;
   - Profil: acordurile retrase (sincronizarea și telemetria se opresc), export, ștergerea contului;
   - actualizarea obligatorie.
   La fel, testele de așezare (320 px și text 1,3×) pentru ecranele Etapei 5 care nu le au încă.
2. **Verificările cap-coadă de pe serverul local** (acum în scratchpad: sincronizare, ștergere, Comunitate, cereri de grup, moderare, panou, clipuri) intră în repo, în `tool/e2e/`? Recomand **da**: fără chei în fișiere (le iau la rulare din `npx supabase status`), cu garda „doar `127.0.0.1` / `localhost`” care refuză orice alt server și cu un singur script care le rulează pe toate. Nu intră în `flutter test`, pentru că cer Docker.
3. **Cât se păstrează jurnalul de administrare** (`private.audit_log`)? Acum, la nesfârșit. Recomand **2 ani**, cu ștergere automată de un job `pg_cron` zilnic, ca cel al mesajelor raportate (migrare nouă, testată local; pe forma-dev doar cu aprobarea ta).
4. **Cât se păstrează suspendările ridicate sau încheiate?** Recomand tot **2 ani** de la final, în același job. Suspendările active nu se ating.
5. **Conturile neconfirmate** (din TODO): le curățăm tot la pasul 16, cu același job? Recomand **da**: conturile neconfirmate mai vechi de **7 zile** se șterg, cu profilul și acordurile lor. Un cont confirmat nu e atins niciodată.
6. **Structura `LANSARE.md`.** Recomand o singură listă, pe secțiuni, cu cine face fiecare punct (tu / eu):
   - proiectul `forma-prod` (UE, Pro, PITR, SMTP propriu), migrările și cheile;
   - adminii, cu TOTP;
   - textele legale reale (cu PostHog și Sentry, cele 90 de zile, calendarul, jurnalul și suspendările);
   - magazinele: Data safety, etichetele Apple, pagina de ștergere a contului;
   - semnarea build-urilor (keystore Android, certificatele iOS);
   - versiunea minimă și linkurile spre magazine.
   Lista pentru lansare din TODO se mută acolo.
7. **PostHog și Sentry pentru lansare:** proiecte separate pentru `prod`? Recomand un **proiect PostHog separat** pentru producție, ca datele de test să nu se amestece cu cele reale, și **același proiect Sentry**, cu eticheta `environment` (`dev` / `prod`), care există deja. Ambele în UE, create de tine.
8. **Google Play Data safety și etichetele Apple:** scriu eu în `LANSARE.md` un răspuns propus la fiecare întrebare, din ce face codul (ce date, de ce, cu ce acord), pe care îl verifici și îl completezi tu în consolă? Recomand **da**.
9. **Curățarea TODO:** punctele bifate se mută într-o secțiune „Făcute” la final sau se șterg (rămân în git)? Recomand **„Făcute”, la final, pe scurt**, ca să se vadă ce s-a verificat pe telefon.

## Plan pas 16 (teste de flux, curățarea pe server, LANSARE.md), 23.12.2026

**Răspunsurile tale:** ca recomandarea la toate cele 9 întrebări, cu completările:
1. testele de flux mai au două drumuri: planul flexibil (sari peste, mută, antrenament în plus) și un antrenament ghidat complet fără internet (cu clip din cache și fără clip);
2. contul neconfirmat șters de pe server: aplicația spune clar că linkul de confirmare a expirat și oferă crearea din nou a contului; planul și istoricul de pe telefon rămân; cu test;
3. job-urile de ștergere: migrarea doar pe serverul local; pe forma-dev doar după aprobarea ta, cu dry-run întâi;
4. `LANSARE.md` conține și: iOS fără Mac (Apple Developer Program, Codemagic, TestFlight; cheia App Store Connect o pui doar tu în Codemagic; valorile din `env/*.json` ca variabile de mediu în Codemagic; `codemagic.yaml` într-un pas separat), clipurile reale și verificarea antrenorului, SMTP propriu și șabloanele în română, pagina web de ștergere a contului, planul Pro și proiectul de producție „forma” în Frankfurt, testul cu două telefoane și testele rămase din panou, Termenii și Politica verificate de un avocat GDPR, regula Sentry pentru crash-urile native și verificarea pe iOS a fișierelor PostHog și Sentry; plus tot ce e deja în TODO pentru lansare.

Reguli: lucru pe `etapa-5`, câte un commit pe sub-pas, push pe origin; nimic pe `main`, nimic pe forma-dev sau în altă consolă. Serverul local îl pornesc eu (cu Docker Desktop) doar pentru 16A–16B și îl opresc după.

### Sub-pași

- **16A, curățarea pe server (migrare nouă, doar local):** o funcție `private.purge_retention()` și un job `pg_cron` zilnic, `forma-retention`, separat de cel al mesajelor raportate:
  - jurnalul de administrare: intrările mai vechi de **2 ani** se șterg;
  - suspendările încheiate (ridicate sau expirate) se șterg la **2 ani** de la final; cele active, inclusiv cele definitive, nu se ating;
  - conturile neconfirmate se șterg (cu profilul și acordurile, prin `on delete cascade`) când **și crearea, și ultimul email de confirmare** au mai mult de **7 zile**. Un cont confirmat nu e atins niciodată;
  - teste pgTAP (fiecare caz, plus granițele: 6 zile, retrimis ieri, suspendarea definitivă) și drepturile funcției (doar `postgres`).
- **16B, verificările cap-coadă în repo (`tool/e2e/`):** scripturile din scratchpad, toate în Node (cele în Python rescrise, ca să nu mai trebuiască Python):
  - un `lib.mjs` comun cu garda „doar `http://127.0.0.1` / `localhost`”, care refuză orice alt server;
  - cheile luate la rulare din `npx supabase status -o env`, ținute doar în memorie, niciodată afișate sau scrise în fișiere;
  - un singur `run_all.mjs`, care le rulează pe rând și spune la final câte au trecut;
  - un script nou pentru curățare (contul neconfirmat vechi dispare, cel nou rămâne);
  - instrucțiuni în README. Nu intră în `flutter test`, pentru că cer Docker.
- **16C, contul neconfirmat șters de pe server (în aplicație):** vezi deciziile de mai jos. Test de widget pentru drumul întreg: banner → ecranul cu linkul expirat → „Creează contul din nou” → ContNou cu emailul completat; planul și istoricul rămân.
- **16D, testele de flux** (`test/features/stage5_flow_test.dart`), prin ecrane, cu depozitele din memorie, fără rețea:
  1. cont nou → acorduri → confirmare → chestionar → plan → primul antrenament → rezumat;
  2. telefon nou: „Am deja cont” → planul și istoricul aduse din cont;
  3. Comunitate: vârstă → localitate → grup → mesaj → raportare; cererea de grup;
  4. Profil: acordurile retrase (sincronizarea și telemetria se opresc), export, ștergerea contului;
  5. actualizarea obligatorie;
  6. planul flexibil: sari peste, mută, antrenament în plus;
  7. antrenamentul ghidat complet fără internet: cu clipul din cache și fără clip. Fără clip, ecranul Exercițiu arată silueta cu mușchii lucrați (manechinul există doar pentru împinsul de umeri).
- **16E, testele de așezare** (320×568, text 1,3×, ro și en) pentru ecranele Etapei 5 care nu le au încă: ContNou, Acorduri, Autentificare, Parolă nouă, Profil, Date personale, Avatar și ConfirmaEmail cu linkul expirat.
- **16F, `LANSARE.md` și TODO:** lista pentru lansare pe secțiuni, cu cine face fiecare punct; răspunsurile propuse pentru Google Play Data safety și etichetele Apple; TODO curățat (punctele de lansare mutate, cele bifate într-o secțiune „Făcute” la final); la final `flutter analyze`, `flutter test`, build APK debug și rezumatul.

### Decizii mici (varianta prudentă)

1. **Cum află telefonul că un cont neconfirmat a fost șters.** Fără sesiune, aplicația nu poate întreba serverul despre cont fără un punct de acces anonim de tipul „există un cont neconfirmat pentru …?”. Un asemenea punct ar spune oricui care adrese au deja cont, deci nu îl fac. Telefonul ține minte când a plecat ultimul email de confirmare (la creare și la fiecare „Retrimite”) și, după **8 zile** (cele 7 ale serverului plus o zi pentru jobul de noapte), consideră contul șters. Același ecran apare și când un link de confirmare eșuează după cele 8 zile.
2. **Un link eșuat cât contul așteaptă confirmarea** (înainte de cele 8 zile) duce acum la ConfirmaEmail, cu „Linkul a expirat sau a fost deja folosit. Cere altul cu Retrimite emailul.” Până acum ducea la Autentificare, cu resetarea parolei deschisă, care nu are legătură cu confirmarea.
3. **„Creează contul din nou”** uită contul vechi de pe telefon și deschide ContNou cu emailul vechi completat (se poate schimba). Planul, istoricul, pozele și calendarul nu se ating. Contul vechi nu mai există pe server, deci nu se șterge nimic acolo.
4. **`account_created`** (telemetria) se trimite doar când contul a fost chiar confirmat. Renunțarea la contul vechi nu mai contează drept cont creat.
5. **Fișierul `account.json`** primește `pendingSince`. Un fișier vechi, fără dată, o primește la prima pornire (data pornirii), deci cele 8 zile se numără de atunci.
6. **Jurnalul de administrare rămâne „doar adăugare”.** Ștergerea e permisă doar funcției de curățare (un semnal setat de ea, doar în tranzacția ei) și doar pentru intrările mai vechi de 2 ani. Curățarea scrie în jurnal o singură intrare, cu numerele (câte intrări, suspendări și conturi), fără id-uri sau emailuri, și doar dacă a șters ceva.
7. **Jobul** rulează la 03:47 UTC, după cel al mesajelor raportate (03:17).
8. **Scripturile cap-coadă** își șterg conturile la final; dacă unul se oprește la jumătate, conturile lui rămân în baza locală, iar `npx supabase db reset` le șterge.
9. **`clips.mjs` folosește cheia de serviciu a serverului local** (cea de demonstrație din Supabase CLI), doar ca să urce clipul de probă cum ar face consola; Storage nu primește fișiere altfel. Cheia e citită la rulare, ținută în memorie și folosită doar după ce garda a verificat că adresa e `127.0.0.1` / `localhost`. Niciun script nu primește și nu folosește cheile unui proiect din cloud.
10. **Scripturile scrise în Python** (sincronizarea, ștergerea, primele probe ale conturilor) sunt rescrise în Node, ca să ajungă Node, care e oricum cerut de Supabase CLI. Probele conturilor sunt unite într-un singur `accounts.mjs`. Rescrierea a scos și versiunile scrise de mână (`test-1`, `0-local`): scripturile iau versiunile documentelor în vigoare de la server.

## Rezumat pasul 16 (23.12.2026, lucru autonom)

**Terminat.** Fiecare sub-pas are `flutter analyze` curat, testele verzi, commit și push pe `etapa-5`. **Nimic pe forma-dev sau în altă consolă, nicio migrare în cloud**, nimic pe `main`. Serverul local a fost pornit doar pentru 16A–16B, apoi oprit.

- **Planul** (`a01d7e3`).
- **16A** (`ede745b`), curățarea pe server, migrarea `20261224110000_retention`, doar local:
  - jobul `forma-retention` (03:47 UTC) șterge jurnalul > 2 ani, suspendările încheiate de > 2 ani și conturile neconfirmate > 7 zile;
  - jurnalul primește o intrare „Curățare automată” cu numerele, afișată în panou;
  - 28 de teste pgTAP noi.
- **16B** (`c102e2c`, `3ac2e3e`), verificările cap-coadă în `tool/e2e/`:
  - 9 scripturi Node și `run_all.mjs`;
  - garda „doar `127.0.0.1` / `localhost`”, cheile citite la rulare, doar în memorie;
  - versiunile documentelor luate de la server.
- **16C** (`1cea6d0`), contul neconfirmat șters de pe server:
  - după 8 zile, bannerul de pe Azi, ConfirmaEmail și Comunitatea spun că linkul a expirat și oferă „Creează contul din nou”, cu emailul completat;
  - planul și istoricul rămân;
  - 14 teste.
- **16D** (`9620b8a`), cele 7 teste de flux, prin ecrane (`test/features/stage5_flow_test.dart`).
- **16E** (`93c82fb`), testele de așezare pentru ecranele contului și ale Profilului (`stage5_account_layout_test.dart`, 12 teste).
- **16F**:
  - **`LANSARE.md`**: 11 secțiuni, cu cine face fiecare punct și răspunsurile propuse pentru Google Play Data safety și Apple App Privacy;
  - **`TODO.md`**: punctele de lansare mutate în `LANSARE.md`, cele bifate pe scurt în „Făcute”;
  - **README**: trimite la `LANSARE.md`.

**Verificări:**
- `flutter analyze` fără probleme;
- 1312 teste Flutter verzi;
- 561 de teste pgTAP (14 fișiere), după `db reset`;
- toate cele 9 scripturi din `tool/e2e/` trec pe serverul local;
- `flutter build apk --debug` reușit.

**Rămâne la tine:**
- **migrarea `20261224110000_retention` pe forma-dev**: doar cu aprobarea ta, după un `db push --dry-run` care arată doar această migrare;
- **restul**, în `LANSARE.md`.

## Plan pas 6 (Etapa 6: Comunitatea pentru Apple, contactul, panoul), 23.12.2026

**Ce ai cerut:** cele trei puncte despre Comunitate trecute în `LANSARE.md`, pe ramura nouă `etapa-6` (pornită din `main`, `v0.5.0`; `etapa-5` rămâne cum e), plus hotărârile tale din secțiunea 1. Reguli: câte un commit pe sub-pas, push pe `origin/etapa-6`; nimic pe `main`, nimic pe forma-dev sau în vreo consolă. Serverul local îl pornesc eu doar pentru 6C și îl opresc după.

### Sub-pași

- **6A, `LANSARE.md`, secțiunea 1:**
  - cele trei puncte despre Comunitate (contactul publicat, blocarea care anunță moderatorii, toleranța zero în Termeni), cu ce avem deja (filtrare, raportare, blocare);
  - hotărârile tale: vârsta (declarația de 16+, fără acte; la chestionarele de clasificare, „utilizatorii pot comunica între ei”), ocolirea suspendării (acceptată pentru prima versiune; opțional, mai târziu, emailul unui cont suspendat blocat la înscriere), ieșirea automată din panou (30 de minute, la 6D), id-ul aplicației (îl alegi tu).
- **6B, „Ajutor și contact” în Profil:** `FORMA_SUPPORT_EMAIL` și `FORMA_SUPPORT_URL` din `env/*.json`, verificate într-o clasă pură cu teste; un grup nou la finalul Profilului, cu rândurile existente; texte ro/en; teste de widget și de așezare.
- **6C, blocarea care raportează:** migrare nouă (doar local) cu motivul `blocked` și funcția `block_message_author(message_id)`; teste pgTAP; aplicația o folosește la „Blochează” dintr-un mesaj; propoziția „Mesajul ajunge și la moderatori.” în confirmare; motivul nou în panou și în moderarea locală; teste Flutter; verificarea cap-coadă din `tool/e2e/community.mjs` extinsă.
- **6D, ieșirea automată din panou:** după 30 de minute fără activitate, cu avertizare cu un minut înainte; teste.
- **6E, documentele de test:** secțiunea „Conținut interzis și urmări” în `legal/test/termeni.md`, marcată pentru avocat; regula „Fii respectuos” trimite la ea.
- La final: `flutter analyze`, `flutter test`, testele pgTAP, APK debug, rezumatul.

### Decizii mici (varianta prudentă)

1. **„Ajutor și contact” e un grup nou, ultimul din Profil**, cu două rânduri din cele existente:
   - „Scrie-ne”, cu adresa ca valoare, care deschide aplicația de email cu subiectul „Forma”;
   - „Pagina de suport”, cu domeniul ca valoare, care deschide browserul.
   
   Fiecare rând apare doar dacă valoarea lui e validă (emailul de forma `nume@domeniu.tld`; adresa paginii doar `https://`, cu domeniu, fără nume și parolă în ea); fără niciunul, grupul nu apare. Grupul apare și fără cont: și cine n-are cont poate avea nevoie de ajutor. Dacă telefonul nu poate deschide emailul, adresa se copiază și apare mesajul „Am copiat adresa”.
2. **Blocarea dintr-un mesaj e o singură funcție pe server**, `public.block_message_author(message_id)`, cu drepturile utilizatorului (regulile RLS se aplică la fel ca la raportare și blocare):
   - întâi raportarea mesajului cu motivul `blocked`, apoi blocarea autorului, în aceeași tranzacție;
   - raportarea se numără la pragul de 3 ca oricare alta (cu aceeași regulă a conturilor mai vechi de 7 zile), iar indexul unic `(mesaj, persoană)` face ca raportare + blocare să conteze o singură dată (`on conflict do nothing`);
   - motivul `blocked` e rezervat acestei funcții: o raportare directă cu el e refuzată, ca la `word_filter`;
   - mesajul propriu și mesajul unui cont șters sunt refuzate.
3. **Motivul nou apare ca „autor blocat”** (în listă, lângă „cuvânt din listă”), atât în panou, cât și în moderarea locală. Nu e un motiv de ales în foaia „Raportează”.
4. **Telemetria nu se schimbă:** blocarea n-a fost niciodată un eveniment, iar lista celor 17 evenimente din README rămâne aceeași.
5. **Ieșirea automată din panou** numără ca activitate un clic, o tastă sau derularea (nu și simpla mișcare a mouse-ului). La 29 de minute apare o bandă cu numărătoarea inversă și „Rămân conectat”; la 30, panoul închide sesiunea, iar ecranul de intrare spune de ce. Totul ține de ceasurile din pagină: nimic nu se scrie în browser.
6. **Documentele de test rămân la versiunea `test-1`:** nu sunt texte reale, iar o versiune nouă ar cere din nou acordul tuturor conturilor de test. Secțiunea nouă e marcată „DE VERIFICAT DE AVOCAT”.
7. **Regula „Fii respectuos”** primește la final „Detalii în Termeni, la «Conținut interzis și urmări».”, iar sub reguli apare linkul „Deschide Termenii”, care deschide documentul în vigoare (doar cu server; fără documente, linkul nu apare).

## Rezumat pas 6 (Etapa 6, 23.12.2026, lucru autonom)

**Terminat**, pe `etapa-6` (pornită din `v0.5.0`). Fiecare sub-pas are `flutter analyze` curat, testele verzi, commit și push. **Nimic pe `main`, nimic pe forma-dev sau în vreo consolă.** Serverul local a fost pornit doar pentru 6C și pentru verificarea finală, apoi oprit.

- **Planul** (`7c874f3`).
- **6A** (`88ba038`), `LANSARE.md`, secțiunea 1:
  - hotărârile tale (vârsta, ocolirea suspendării, ieșirea din panou, id-ul aplicației);
  - cerințele Apple pentru Comunitate: ce aveam și ce lipsea;
  - secțiunile 3, 7 și 8 trimit la ea.
- **6B** (`9b45588`), „Ajutor și contact” în Profil:
  - `FORMA_SUPPORT_EMAIL` și `FORMA_SUPPORT_URL`, verificate în `SupportContact`;
  - „Scrie-ne” (emailul, cu subiectul) și „Pagina de suport”; dacă emailul nu se poate deschide, adresa se copiază;
  - 9 teste.
- **6C** (`a10f717`), blocarea care raportează:
  - migrarea `20261225100000_block_reports`, doar local: motivul `blocked` și funcția `block_message_author`, cu drepturile utilizatorului;
  - 30 de teste pgTAP;
  - propoziția în confirmare;
  - „autor blocat” în panou și în moderarea locală;
  - `tool/e2e/community.mjs` extins.
- **6D** (`9cfbe38`), ieșirea automată din panou:
  - după 30 de minute, cu banda din ultimul minut și „Rămân conectat”;
  - ecranul de intrare spune de ce;
  - 5 teste.
- **6E** (`a9d898d`), Termenii de test:
  - secțiunea „Conținut interzis și urmări”, marcată pentru avocat;
  - regula „Fii respectuos” trimite la ea, iar sub reguli apare „Deschide Termenii” (doar cu server);
  - 2 teste.
- **Verificarea finală:**
  - **testul de așezare reparat:** „grupul localității” din `stage5_layout_test.dart` (320×568, ro) atingea „Schimbă localitatea” fără să deruleze întâi; regula mai lungă împinsese butonul în afara ecranului. Acum testul derulează până la buton (`tapVisible`);
  - **acest rezumat.**

**Verificări:**
- `flutter analyze` fără probleme;
- 1330 de teste Flutter verzi;
- 591 de teste pgTAP (15 fișiere), după `db reset`;
- toate cele 9 scripturi din `tool/e2e/` trec;
- `flutter build apk --debug` reușit.

**De știut:**
1. **Pe forma-dev, „Blochează” face deocamdată doar blocarea simplă.** Funcția nu există acolo, iar aplicația cade pe blocarea simplă la `PGRST202`. Migrarea intră pe forma-dev doar cu aprobarea ta, după dry-run (în TODO).
2. **Linkul spre Termeni deschide adresa din `legal_documents`.** Pe forma-dev, adresa e cea din `seed.sql` (`blob/etapa-5/legal/test/termeni.md`), deci arată Termenii fără secțiunea nouă până se schimbă adresa sau ramura.
3. **Termenii de test promit „ștergerea” contului la încălcări grave.** Panoul n-are încă ștergerea unui cont de către administratori, iar nota pentru avocat spune asta.
4. **Ieșirea automată acoperă doar panoul deschis** (după codul TOTP). Între parolă și cod, sesiunea nu are drepturi de admin.

## Plan pas 6, completări (după aprobare), 23.12.2026

Hotărârile tale: fără ștergerea contului de către admin în prima versiune; Termenii `test-2` pe forma-dev printr-un fișier SQL pe care îl rulezi tu; migrarea de la 6C pe forma-dev, cu dry-run; apoi unirea în `main` cu tag `v0.6.0`.

- **6F, Termenii și suspendarea permanentă:**
  - panoul are deja suspendarea fără dată de sfârșit (pasul 13: „Definitiv” în fereastra de suspendare, motiv obligatoriu, `user.suspended` în jurnal cu `until` gol, ridicare cu motiv și `user.unsuspended`). Nu e nevoie de migrare nouă;
  - adaug teste pgTAP explicite pentru varianta permanentă (fără motiv refuzată, jurnalul fără final, ridicarea redă accesul și rolul de moderator);
  - Termenii de test: „Ștergere” iese, „Suspendare permanentă” intră; nota pentru avocat rămâne, rescrisă; versiunea devine `test-2`.
- **6G, `tool/legal/forma_dev_terms_test2.sql`:** ca la clipul de probă, adaugă `terms` / `test-2` cu adresa fixată pe tag-ul `v0.6.0` (textul nu se mai schimbă sub aceeași versiune). Se rulează după ce tag-ul e pe GitHub.
- **Mici decizii:**
  1. Panoul și aplicația păstrează cuvântul „definitiv” (deja în teste și pe ecrane); Termenii spun „suspendare permanentă”, ca în cererea ta.
  2. O versiune nouă a Termenilor **nu** cere azi o nouă acceptare: aplicația citește doar dacă acordul e dat, nu și versiunea. Trec în LANSARE.md hotărârea pentru versiunile reale.
  3. `seed.sql` (serverul local) rămâne cu `test-1`: testele pgTAP și cap-coadă folosesc versiunea lui.

**Rezumat completări (23.12.2026):**
- **6F** (`dea88e4`): Termenii `test-2`; 5 teste pgTAP noi pentru suspendarea permanentă (596 în total).
- **6G** (`62a8c91`): `tool/legal/forma_dev_terms_test2.sql`, verificat local într-o tranzacție anulată.
- **forma-dev:** dry-run-ul a arătat doar `20261225100000_block_reports`, apoi am aplicat-o. Verificarea read-only arată:
  - motivul `blocked` există;
  - funcția e „security invoker” și o pot apela doar conturile autentificate;
  - motivul e rezervat funcției.
- **Neverificat pe forma-dev:** blocarea propriu-zisă (o verifici tu din aplicație, cu al doilea cont; hotărârea ta din 23.12.2026). CLI-ul cere o confirmare separată (`--yes`) chiar și pentru testele pgTAP anulate la final, așa că nu le-am rulat. Notele 1 și 3 din rezumatul pasului 6 nu mai sunt de actualitate.

## Plan pas 7 (Etapa 7: „definitivă” peste tot, Termenii test-2, măsurătoarea recunoașterii), 23.12.2026

Ramura `etapa-7`, pornită din `main` (`v0.6.0`). Nimic pe `main`, pe forma-dev sau în vreo consolă.

- **7.1, „definitivă” peste tot** (doar în română; engleza rămâne „permanent”):
  - panoul: durata „Definitivă”; în lista utilizatorilor și în jurnal, „suspendare definitivă” (după „SUSPENDAT” sau „Cont suspendat”, „definitivă” singur n-ar fi acordat); istoricul rămâne „definitivă”;
  - aplicația: „Contul tău are o suspendare definitivă în Comunitate.”;
  - Termenii de test, LANSARE.md: „permanentă” devine „definitivă”.
- **7.2, `tool/legal/forma_dev_terms_test2.sql`:** linkul fixat pe commit-ul de la 7.1 (`blob/<sha>/…`), nu pe tag; fișierul SQL intră în commit-ul următor, pentru că un commit nu-și poate conține propriul hash.
- **7A, `tool/vision_eval/`** (Python, ca `tool/siruta`; nimic în aplicație):
  - pozele și `etichete.csv` (`fisier,tip[,profil]`) stau într-un folder din afara repo-ului; scriptul refuză un folder sau un dosar de rezultate din repo. Raportul și rezultatele brute se scriu tot acolo;
  - autentificare doar prin ADC de la gcloud: refuză variabilele cu chei (`GOOGLE_APPLICATION_CREDENTIALS`, `GOOGLE_API_KEY`, `GEMINI_API_KEY`, `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`) și credențialele de cont de serviciu dintr-un fișier; refuză orice regiune în afară de „eu”, inclusiv din `CLOUD_ML_REGION` / `GOOGLE_CLOUD_LOCATION`;
  - modele: `claude-haiku-5-5`, `claude-sonnet-5-5` (Vertex, `region="eu"`) și `gemini-3.8-flash` (GA, disponibil pe „eu”); același prompt de sistem și același text pentru toate; efort „low” la toate (se poate schimba din linie de comandă), ca să fie comparabile și apropiate de ce ar rula în aplicație;
  - poza se pregătește ca în aplicație: orientarea din EXIF aplicată, apoi micșorată la 1024 px pe latura lungă, JPEG fără EXIF;
  - răspunsul: JSON cu schemă (`confident` / `unsure` cu 2–3 variante / `none`), cerut prin schema fiecărui furnizor **și** validat de script (un răspuns care nu respectă regulile e numărat „invalid”). La refuz nu trecem la alt model, ca măsurătoarea să rămână curată;
  - raportul (Markdown, în română): pe fiecare tip, sigur-corect, nesigur (și dacă varianta bună era printre ele), nimic, greșit; precizia fiecărui tip prezis; confuziile cele mai dese; costul mediu pe poză (tokenii raportați × prețurile UE din `pricing.py`, cu sursa și data); timpul de răspuns (medie, mediană, p90);
  - `--dry-run` verifică pozele și etichetele fără niciun apel; fără `--yes`, scriptul arată numărul de apeluri și o estimare de cost și cere confirmare;
  - teste `unittest` cu un client fals; SDK-urile se importă doar la rularea reală, deci testele merg fără ele;
  - pachete (doar pentru unealtă, nu pentru aplicație): `anthropic[vertex]` și `google-genai` (SDK-urile oficiale pentru Claude și Gemini pe Vertex), `pillow` (micșorarea și scoaterea EXIF), în `requirements.txt`, fixate pe versiunile cu care am verificat;
  - `.gitignore` în `tool/vision_eval/` pentru poze, CSV și rapoarte;
  - README cu pașii pentru Google Cloud: proiectul, facturarea, Vertex AI, modelele din Model Garden, alerta de buget, gcloud și ADC.

**Rezumat pas 7 (23.12.2026):**
- **7.1** (`ea40a55`): „suspendare definitivă” peste tot; testele panoului și ale Comunității, actualizate.
- **7.2** (`6f2e6fd`): `forma_dev_terms_test2.sql` cu linkul `blob/ea40a55…/legal/test/termeni.md`; verificat că pagina are „Suspendare definitivă”.
- **7A:** `tool/vision_eval/`:
  - 32 de teste cu client fals;
  - o probă fără rețea cu SDK-urile reale (`anthropic` 2.25.0, `google-genai` 3.12.0, într-un mediu separat din scratchpad): ambele cereri merg la `aiplatform.eu.rep.googleapis.com` (`…/locations/eu/…`), cu poza, schema și efortul „low”; răspunsurile (inclusiv tokenii de gândire și un răspuns blocat) se citesc corect.
- **Prețuri:**
  - Claude pe „eu”: global + 10% (Haiku 5.5: $0,11 / $0,55; Sonnet 5.5: $2,20 / $11), din pagina de prețuri Vertex;
  - Gemini 3.8 Flash: $0,82 / $4,13, dintr-o sursă terță, de verificat înainte de rulare;
  - pe pagina Vertex apar deja și Claude Sonnet 5.6 și Opus 5.6; măsurătoarea rămâne pe modelele cerute de tine.
- **Verificări:**
  - `flutter analyze` fără probleme;
  - 1330 de teste Flutter;
  - testele Python ale unealtei.

**7A, completări (23.12.2026):**
- **Etichetele din foldere:**
  - forma: `<folder>/<profil>/<tip>/poza.jpg`, cu profilul `acasa` sau `sala` și tipul unul din cele 21 de id-uri sau `nimic`; scriptul scrie singur `etichete.csv`;
  - regula de alegere: dacă există folderul `acasa` sau `sala`, etichetele vin din foldere; altfel, din CSV-ul scris de mână, care rămâne opțional;
  - `etichete.csv` se rescrie la fiecare rulare; unul diferit nu se pierde, e mutat în `etichete.vechi.csv`;
  - orice nume necunoscut (de profil sau de tip), o poză pusă la un nivel greșit, un subfolder în folderul unui tip sau un fișier care nu e poză opresc rularea înainte de orice apel; mesajul le arată pe toate odată, cu lista tipurilor valide;
  - literele mari și mici nu contează (pe Windows nu se deosebesc), iar `Thumbs.db`, `desktop.ini` și fișierele cu punct sunt ignorate;
  - README: tabelul cu cele 21 de id-uri și numele din aplicație, plus un exemplu de structură.
- **Sonnet 5.6 în locul lui 5.5:**
  - pe pagina modelului din documentația Vertex (`claude-sonnet-5-6`, GA), „eu (Europe multi-region)” apare la disponibilitate;
  - prețul, de pe pagina Partner Models Pricing: $2,20 / $11 pe „eu”, la fel ca 5.5;
  - Sonnet 5.6 are doar gândire adaptivă; scriptul nu trimite parametrul `thinking`, deci cererea rămâne aceeași.
- **Gemini 3.8 Flash, pe pagina Google** („Gemini platform model pricing”, cloud.google.com/model-garden/pricing):
  - preț introductiv până la 31.12.2026: $0,825 / $4,125 pe 1M tokeni, non-global;
  - de la 1.01.2027: $1,65 / $8,25;
  - `pricing.prices_for(zi)` alege prețul după ziua rulării, iar raportul notează care s-a folosit;
  - sursa terță (modelavailability.com, $0,82 / $4,13) nu se mai folosește; ea arăta doar prețul introductiv, rotunjit.
- **Teste:** 41, cu client fals.

## Plan pas 7 (noapte): recunoașterea reală a aparatelor, fără alegerea modelului, 24.12.2026

Pe `etapa-7`. Nimic pe `main`, pe forma-dev, în Google Cloud sau în vreo consolă; niciun deploy și niciun apel real spre un model. Supabase doar local. Un commit pe sub-pas, cu push pe `origin/etapa-7`. Modelul rămâne o setare (secretul funcției), completată după măsurătoare.

- **7B, interfața** (`lib/features/onboarding/domain/equipment_recognizer.dart`):
  - `recognize` întoarce un rezultat închis (`sealed`):
    - `RecognitionFound`: sigur, sau „N-am recunoscut” (listă goală), ca acum;
    - `RecognitionUnsure`: nesigur, cu 2–3 variante;
    - `RecognitionManual(motiv)`: fără cont, fără acord, fără internet, limita zilnică, eroare sau timp depășit.
  - Trei implementări:
    - `CloudEquipmentRecognizer`: pregătește poza pe telefon (1024 px, JPEG, fără EXIF, cu `preparePhoto` existent), apelează funcția prin `RecognitionGateway` și verifică răspunsul încă o dată pe telefon;
    - `ManualEquipmentRecognizer(motiv)`;
    - `MockEquipmentRecognizer`: rămâne pentru teste și pentru build-urile fără `env/<mediu>.json`.
  - Providerul alege după starea contului:
    - fără server, simulatul;
    - fără cont, manual;
    - acordurile necitite din lipsă de rețea, manual cu motivul „fără internet”;
    - fără acord, manual;
    - cu acord, cloud.
  - Sigur: aparatul intră în listă cu eticheta volt, ca acum. „Sigur” de la model cu încredere sub prag e afișat la prag, ca să nu dispară.
  - Nesigur: se deschide alegerea manuală (7C) cu variantele primele. Dacă e închisă fără alegere, aparatul intră în listă ca nesigur, cu „Confirmă”, ca acum.
- **7C, alegerea manuală:**
  - foaie (`AppBottomSheet`) cu poza deasupra, câmpul de căutare (`AppTextField`) și lista celor 21 de tipuri (`ListCard`, `ListRow`, `ListRowIcon`);
  - căutarea nu ține cont de diacritice și caută în nume și în detaliu;
  - deasupra apare o linie cu motivul (fără internet, limită atinsă etc.); la nesigur, „Variante” vin primele;
  - totul local, fără rețea.
  - Notată în TODO pentru verificarea ta de design.
- **7D, acordul „Recunoaștere aparate în cloud”:**
  - tip nou de acord pe server: `equipment_recognition`. Migrarea doar locală; documentul în seed trimite la secțiunea nouă din Politica de test;
  - foaia de acord apare la prima scanare, doar cu cont: ce pleacă (poza micșorată, fără locație, fără nume), unde (Google Vertex AI, UE) și faptul că poza nu se păstrează la noi;
  - „Accept” scrie acordul pe server. „Aleg manual” deschide alegerea manuală și ține minte pe telefon refuzul, ca foaia să nu revină la fiecare poză; acordul se poate da oricând din „Acordurile tale”;
  - pe ecranul camerei, sub indicație: „Fotografiază doar aparatul, fără oameni.”;
  - în „Acordurile tale” (doar în Profil, nu la crearea contului): un rând opțional nou. Retragerea invalidează acordurile, iar providerul trece imediat la manual; serverul refuză și el.
  - `ConsentState.total` crește la 5.
- **7E, Edge Function `recognize-equipment`** (`supabase/functions/`, Deno/TypeScript):
  - fără dependențe externe, doar `fetch` și WebCrypto. Motivul: se testează complet fără rețea, iar autentificarea Google (JWT RS256 din cheia contului de serviciu) are câteva zeci de rânduri;
  - ordinea:
    1. sesiunea (`/auth/v1/user` cu tokenul utilizatorului);
    2. configurarea (modelul, proiectul, cheia; regiunea doar „eu”, altfel 503);
    3. poza: doar JPEG, cel mult 1024 px, fără segmente EXIF/XMP, cel mult 1,5 MB; verificată din octeți, fără bibliotecă;
    4. RPC-ul `begin_equipment_recognition()` cu tokenul utilizatorului: verifică acordul și numără scanarea, atomic;
    5. modelul (Claude prin `rawPredict` sau Gemini prin `generateContent`, pe `aiplatform.eu.rep.googleapis.com`, `locations/eu`);
    6. validarea JSON-ului.
  - Funcția nu folosește cheia `service_role`: RPC-ul e `security definer` și citește `auth.uid()` din tokenul utilizatorului.
  - Limita: 30 de scanări pe zi și pe cont (ziua după ora României), numărate la începerea apelului spre model. O eroare a modelului nu dă scanarea înapoi, ca să nu se poată ocoli limita. Tabelul păstrează doar ziua de azi și de ieri; restul se șterge la scrierea următoare.
  - Poza nu se scrie nicăieri. Jurnalul primește doar coduri (`consent_required`, `model_error` etc.), fără corpul cererii sau al răspunsului; erorile spre aplicație sunt coduri fixe. Un test cu un model fals care aruncă o eroare cu poza în mesaj verifică că poza nu apare nici în răspuns, nici în jurnal.
  - **O singură sursă pentru prompt și validare:** `supabase/functions/_shared/equipment_recognition.json` are cele 21 de tipuri (cu descrierile din prompt), promptul de sistem, textele pe profil, schema JSON și regulile (stări, 2–3 variante). `tool/vision_eval` îl citește de acolo, în loc de `catalog.py` / `answer.py` cu texte proprii. Validarea e scrisă în Python și în TypeScript, dar amândouă trec același set de cazuri din `equipment_recognition_cases.json`. Testul Dart verifică lista de tipuri față de enum.
  - Teste Deno cu un model fals și un `fetch` fals. Deno lipsește pe calculator; îl adaug ca unealtă de dezvoltare în `package.json` (pachetul npm `deno`, ca `supabase`), doar pentru teste.
- **7F, iconițele:**
  - 6 iconițe noi în `AppIcons`, în stilul aparatelor: `viewBox` 32, linie 1,8, capete și colțuri rotunjite, dreptunghiuri cu `rx` 1–2, coordonate întregi;
  - previzualizarea: `design/png/iconite-noi.png`, cu cele 7 existente lângă cele 6 noi, la 64 și la 24 px, pe fond deschis și închis.
- **7G, documentele:**
  - Politica de test: secțiunea „Recunoașterea aparatelor”, cu operatorul (Google Vertex AI, UE) și păstrarea de verificat la Google;
  - Termenii de test: o propoziție despre funcția opțională;
  - LANSARE.md: contul Google Cloud de producție, cheia contului de serviciu doar în secretele funcției, alerta de buget, condițiile de păstrare la Google, documentul nou pe forma-dev și în producție.
- **Hotărâri după varianta mai sigură pentru date:**
  - fără cont nu există scanare în cloud;
  - acordurile necitite înseamnă manual;
  - orice răspuns neverificat înseamnă manual;
  - poza pleacă doar după acord și doar pregătită pe telefon;
  - telefonul nu păstrează poza după alegere.

### Decizii 7D (față de plan)

- **Refuzul se scrie pe server, nu pe telefon.** „Aleg manual” înregistrează acordul ca refuzat (`granted = false`), în jurnalul de acorduri, ca orice altă alegere. Foaia apare doar cât timp tipul de acord lipsește cu totul din răspunsurile contului, deci un refuz ține pe toate telefoanele și după reinstalare. Pe lângă asta, un semn în memorie oprește a doua întrebare în aceeași pornire, dacă scrierea pe server nu reușește.
- **Scrierea eșuată nu trimite poza.** Dacă „Accept” nu ajunge pe server (fără internet, eroare), poza nu pleacă: se deschide alegerea manuală, cu motivul potrivit.
- **Indicația „Fotografiază doar aparatul, fără oameni.”** apare mereu pe ecranul camerei, nu doar cu acord: se aplică și la alegerea manuală, iar poza rămâne pe telefon până la alegere.
- **Rândul din „Acordurile tale”** apare doar în Profil. La crearea contului nu se cere: acordul se cere la prima scanare, cu contextul lui.

### Decizii 7E (față de plan)

- **Ordinea:** configurarea se verifică înaintea sesiunii, pentru că adresa serverului și cheia publică vin din ea. Fără configurare, răspunsul e același „not_configured” pentru oricine, fără niciun apel.
- **Acordul în vigoare = ultimul răspuns „da”, indiferent de versiune**, ca la celelalte acorduri. Aplicația nu cere încă din nou un acord când apare o versiune nouă a documentului; notat în TODO ca hotărâre de luat înainte de lansare, pentru toate acordurile.
- **Poza se verifică înainte de numărare:** o poză refuzată (EXIF, prea mare, nu e JPEG) nu consumă din cele 30. Se numără doar cererile care ajung la model; o eroare a modelului nu dă scanarea înapoi.
- **Metadatele permise în JPEG:** doar APP0 (JFIF), APP2 (profil de culoare) și APP14 (Adobe). Orice alt APPn și comentariile sunt refuzate oriunde apar; datele după sfârșitul imaginii la fel.
- **Efortul** e și el o setare (`RECOGNITION_EFFORT`, implicit `low`, ca în măsurătoare).
- **Contorul în export:** `export_my_data` are cheia nouă `equipment_recognition` (zi și număr), copiată din ultima versiune a funcției, ca la pașii anteriori. Un job zilnic (`forma-recognition-usage`, 04:07 UTC) șterge ce e mai vechi de ieri.
- **Deno** e în `package.json` (pachetul oficial `deno`, versiune fixă), doar pentru `npm run test:functions` / `lint:functions`. Scriptul lui de după instalare nu a fost aprobat: nu e necesar, binarul vine din pachetul pe platformă.
- **Testele rulează fără rețea și fără mediu** (`--allow-read` doar pe `supabase/functions`). Pozele de test sunt sintetice (un gradient de 1024×51 px pregătit de `preparePhoto` și o miniatură cu EXIF fals), nu poze reale.
- **Proba locală** (funcția servită local, cont local, cheie Google falsă care eșuează înainte de orice apel): fără token 401, fără acord 403, EXIF 422 fără numărare, cu acord 502 cu scanarea numărată, a 31-a 429, după retragere 403, după deconectare 401. Jurnalul a avut doar coduri.

### Decizii 7G

- **Termenii de test** primesc o propoziție despre recunoașterea opțională, fără o versiune nouă: pe forma-dev Termenii sunt `test-2`, iar o versiune nouă ar cere SQL în consolă, interzis la noapte. Sunt texte de test; versiunea reală se scrie cu avocatul.
- **Politica de test** primește secțiunea `#recunoasterea-aparatelor`, la care trimite documentul `equipment_recognition` din `seed.sql` (pe ramura `etapa-7`). Păstrarea la Google e marcată „de verificat”, nu presupusă.
- **Formularele magazinelor:** la Google Play, pozele din scanare devin „Photos”, opționale și procesate pe loc. La Apple rămân nedeclarate doar dacă Google nu le păstrează după cerere. Ambele sunt de reverificat după condițiile Google (LANSARE.md, 4b).

## Rezumat pasul 7 (noapte, 24.12.2026, lucru autonom)

Pe `etapa-7`, un commit pe sub-pas, toate trimise pe `origin/etapa-7`: 7D `66d65c6`, 7E `5716e2b`, 7F `a6ad3e5`, 7G `6e29336` (7B `b19dbbf` și 7C `59ea4fc` erau deja trimise). Nimic pe `main`, pe forma-dev sau în Google Cloud. Nicio funcție publicată, niciun apel spre un model. Supabase a rulat doar local și e oprit.

**Verificarea finală:**
- `flutter analyze`: fără probleme;
- `flutter test`: 1362 de teste trec;
- pgTAP, după `db reset` cu seed-ul: 17 fișiere, 621 de teste, PASS;
- Python (`tool/vision_eval`): 45 de teste trec;
- funcția: 37 de teste Deno trec, iar `deno lint` și `deno fmt --check` sunt curate;
- `flutter build apk --debug` reușește; permisiunile sunt aceleași ca înainte.

**De verificat de tine** (în TODO):
- foaia de acord „Recunoaștere aparate în cloud”;
- alegerea manuală ajutată de poză;
- iconițele noi (`design/png/iconite-noi.png`).

**Pașii următori, cu aprobarea ta** (LANSARE.md 4b):
- raportul măsurătorii, apoi modelul ales ca secret;
- migrările și documentul nou pe forma-dev;
- publicarea funcției pe forma-dev, cu cheia contului de serviciu pusă de tine;
- testul pe telefon.

## Pasul 7, completări (24.12.2026, după „Pas 7: foarte bine”)

### Decizii 7H: pornirea recunoașterii după un refuz

- **Din Profil › Acordurile tale** exista deja (rândul opțional apare mereu cu cont); am adăugat doar testul.
- **Linkul din alegerea manuală** apare doar când motivul e „fără acord” și există server cu cont. După „Accept”, aceeași poză pleacă spre recunoaștere, fără o a doua fotografie. „Aleg manual” redeschide lista și nu scrie un refuz nou (refuzul era deja pe server). Dacă acordul nu se poate scrie, lista revine cu motivul („Fără internet”), fără link.

### Decizii 7I: acordurile de prelucrare legate de versiunea textului

- **Unde se hotărăște:** pe server, în `my_consents.is_current` (ultimul răspuns e pentru versiunea în vigoare), iar `begin_equipment_recognition()` cere „da” pentru versiunea în vigoare. Aplicația doar citește coloana, deci regula e într-un singur loc.
- **Ce acorduri:** doar „Statistici anonime” și „Recunoaștere aparate în cloud” (`ConsentState.versionBound`), cum ai cerut. Datele de sănătate și noutățile rămân ca azi; le adaug la o vorbă.
- **Un refuz vechi rămâne refuz:** aplicația nu cere din nou acordul celor care au spus „nu” la textul vechi (varianta mai sigură pentru date: nimic nu pornește fără un „da” nou). Acordul se dă oricând din Profil sau din linkul alegerii manuale.
- **Cum se cere din nou:**
  - recunoașterea: foaia de la Scanare, cu subtitlul „Am schimbat textul acestui acord…”; „Aleg manual” scrie refuzul pentru textul nou;
  - statisticile: un banner pe Azi (nu o foaie care apare singură), cu foaia „Accept / Nu accept”; închisă fără răspuns, nu scrie nimic și bannerul rămâne;
  - în Acordurile tale, rândul apare oprit, cu nota „Textul s-a schimbat…”.
- **Dacă serverul vede textul nou înaintea aplicației** (versiune publicată cât aplicația e deschisă): funcția răspunde 403, aplicația trece la listă și citește din nou acordurile, iar la poza următoare apare foaia.
- **Migrarea** `20261227100000_consent_versions` e doar locală până la aprobarea ta (dry-run pe forma-dev). Adaugă o coloană la `my_consents` (aplicațiile vechi o ignoră) și înlocuiește funcția.
- **Documentul de pe forma-dev:** `tool/legal/forma_dev_equipment_recognition_test1.sql`, cu adresa fixată pe commit-ul 7G. Îl rulezi tu în SQL Editor, ca la Termenii `test-2`.

### forma-dev și funcția nepublicată (7J)

- **Dry-run:** exact cele trei migrări ale etapei 7 (`20261226100000`, `20261226110000`, `20261227100000`), fără seed și fără roluri; aplicate apoi cu `db push --remote --yes`, cum ai aprobat.
- **Verificat doar prin citire** (`db query --remote --read-only`): enum-ul are `equipment_recognition`; `my_consents` are `is_current`; codul celor trei funcții și vederea au același md5 ca pe serverul local; `begin_equipment_recognition` e „security definer”, `authenticated` o poate chema, `anon` nu; curățarea nu e la îndemâna conturilor; `forma-recognition-usage` e programat la `7 4 * * *`. Documentul `equipment_recognition` lipsește (îl rulezi tu). Lista funcțiilor Edge de pe forma-dev e goală.
- **Fără funcție, aplicația ajunge curat la listă:** un test cu clientul Supabase real și un server local care răspunde ca gateway-ul (404 `NOT_FOUND`) arată că cererea pleacă cu sesiunea, iar rezultatul e alegerea manuală cu „Recunoașterea n-a mers acum”. Pe ecran, la fel, fără excepții, iar aparatul se alege din listă. Fără documentul acordului, „Accept” e refuzat de server și scanarea trece tot la listă.

## Etapa 8 (ramura `etapa-8`, din `v0.7.0`), 24.12.2026

### Decizii 8A: și datele de sănătate și noutățile, legate de versiunea textului

- **Regula e aceeași** (`ConsentState.versionBound` are acum toate cele patru acorduri de prelucrare). Termenii și Politica rămân pe hotărârea din LANSARE.md §3.
- **Datele de sănătate cu un „da” vechi:**
  - aplicația nu mai sincronizează (starea „doar pe telefon”); Profil arată „Oprite: textul acordului s-a schimbat”;
  - pe server, `health_sync_allowed()` cere „da” pentru versiunea în vigoare (migrarea locală `20261228100000_health_consent_version`), deci politicile RLS refuză citirea și scrierea copiei;
  - **copia din cont nu se șterge** (ai cerut doar oprirea sincronizării); se vede în „Exportă datele mele” și pleacă odată cu contul. Un „Nu accept” la textul nou o șterge, ca orice retragere, iar foaia spune asta înainte.
- **Noutățile** nu se trimit încă; regula e doar în aplicație (banner, notă).
- **Cererea din nou, ca la statistici:** câte un rând pe Azi, în același card, în ordinea sănătate, statistici, noutăți. Foaia de la statistici a devenit una generală (`consent_renewal_sheet.dart`); cheile de text comune au nume generale (`consentRenewal…`).
- **La deconectare**, foaia „Ștergi datele de pe telefon?” consideră copia din cont la zi doar cu acordul valabil (varianta mai sigură: nu promite o copie care poate fi veche).

## Plan pas 8 (lucru autonom, 24.12.2026)

Am trecut prin tot TODO.md. Reguli: migrări doar locale; nimic pe `main`, în consolă sau în Google Cloud; nicio funcție în afara TODO; fără schimbări de design la ecranele cu design.

**De făcut singur, în ordinea importanței pentru utilizator** (câte un commit pe punct):

1. **8B.1, Azi la schimbarea zilei.** Dacă aplicația stă deschisă peste miezul nopții sau revine din fundal a doua zi, Azi arată ziua de ieri până la o schimbare. Remediul: un „ceas al zilei” care se reîmprospătează la miezul nopții și la revenirea în aplicație; Azi, Progres și programul îl urmăresc. Fără schimbări vizuale.
2. **8B.2, atingerea notificării pozelor deschide Comparatorul.** Acum deschide Azi. Notificarea primește o destinație (`payload`), iar aplicația o urmează și la pornirea din notificare. Doar reminderul pozelor; notificarea pauzei rămâne cum e (revine în antrenament).
3. **8B.3, nume scurte pentru exercițiile cu nume lungi** (ro și en), ca butonul din Înlocuire să spună „Înlocuiește cu …” în loc de doar „Înlocuiește”. Doar unde numele întreg nu încape; restul rămân cu numele întreg.
4. **8B.4, Comunitatea: mesajele mai vechi la derulare.** Serverul primește deja `older_than`; chatul încarcă următoarele 100 când ajungi sus. Fără element vizual nou (doar indicatorul de încărcare existent, dacă există; altfel nimic).

Apoi **8C** (accesibilitatea) și **8D** (pornirea aplicației), cum ai cerut.

**Cer o hotărâre de-a ta, nu le fac** (cu varianta mea recomandată):

- **„Anulează” la „Sari peste”**: recomand un rând „Ai sărit peste ziua asta · Anulează” pe Azi până la miezul nopții. Cere design.
- **Durata antrenamentului** (designul arată 40 min): recomand să rămână durata planului; o alegere 30 / 45 / 60 ar schimba planul și cere design.
- **Zilele libere la alegerea zilelor** (calendarul în chestionar): recomand să vină odată cu schimbarea zilelor din Profil, nu în chestionar (mai puține permisiuni la prima pornire).
- **Schimbarea emailului**: cere șablonul „Change email” în consolă și un ecran fără design. Recomand după SMTP-ul propriu (LANSARE.md).
- **„Refă planul” și „Schimbarea echipamentului” din Profil**: recomand un singur flux, „Refă planul”, cu confirmare, care reia chestionarul de la echipament și păstrează istoricul. Cere design pentru confirmare.
- **Două telefoane cu același cont**: recomand „Adu planul din cont” în Profil › Datele de antrenament. Cere design.
- **Mânerele de selecție în câmpul de mesaj**: elemente vizuale noi; recomand mânerele sistemului (Cupertino pe iOS, cele din Android pe Android), dar asta aduce stiluri implicite pe care regulile le interzic fără acordul tău.
- **Codul QR pentru TOTP în panou**: cere un pachet nou (`flutter_svg` sau `qr`). Recomand `qr` (desenăm noi pătratele, fără SVG).
- **Notificări pentru raportări noi (moderatori)**: recomand un punct pe tabul Comunitate; cere design.
- **Indicațiile vocale** (pachet `flutter_tts`) și **Favoritele** (un loc unde se văd): cer design și, la prima, un pachet.
- **Calendarul care se prelungește fără deschiderea aplicației**: ar cere lucru în fundal (`workmanager`); recomand să rămână cum e (se prelungește la fiecare deschidere).
- **Iconițele panoului web**: cer sigla de la designer.
- **Textele panoului într-un pachet separat**: recomand să așteptăm până crește panoul.
- **Editor de catalog în panou**: funcții noi de admin; recomand după lansare.

**Nu sunt de dezvoltare** (le faci tu sau cer cloud ori telefon): PostHog și Sentry, documentele pe forma-dev, testele pe telefon (galerie, reminder, calendar, Comunitate, sincronizare, ștergere cont), clipul de probă, TOTP și hook-ul pe forma-dev, push, email, Realtime la scară, lista de localități, sincronizarea pozelor (Etapa 6, cu hotărârea ta despre criptare).

### Decizii 8B (în timpul lucrului)

- **8B.4, mesajele mai vechi**:
  - câte 100 pe pagină (cât era deja prima pagină; serverul acceptă cel mult 200);
  - pagina următoare se cere când mai sunt sub 600 px până sus. Se cere și când prima pagină nu umple ecranul;
  - o singură cerere odată. Fără rețea nu apare nimic nou: se reîncearcă la următoarea derulare;
  - fără element vizual nou, pentru că chatul nu avea un indicator de încărcare;
  - la fiecare schimbare se reîncarcă doar pagina cea mai nouă, ca înainte. Mesajele care ies din ea pentru că au venit altele mai noi rămân în listă. Cele scoase de server din mijlocul ei (șterse, autor blocat) dispar. Regula e o clasă pură, `ChatPages`, cu teste.

### Decizii 8C: auditul de accesibilitate

Ecranele: Bun venit, chestionarul (obiectiv, echipament, forță, zile, planul), Azi (și cu bannerele de reînnoire), Ghidat (încălzire, serie, pauză), sumarul, Progres, Comunitate, Profil. Testul nou e `test/accessibility/accessibility_audit_test.dart`.

**Reparat, fără schimbări vizuale:**

1. **Dublul tap cu TalkBack / VoiceOver** pe butoanele care își ascund copiii din arborele de accesibilitate: „Înapoi”, taburile, zilele din chestionar, iconițele din antete. Acțiunea „tap” se pierdea odată cu copiii; acum `Pressable` o dă direct (și apăsarea lungă).
2. **Ordinea de citire în Ghidat**: se citea „Greutate, Repetări, 20 kg, 10”, apoi butoanele. Acum fiecare card se citește întreg: „Greutate, 20 kg”, − / +, apoi „Repetări, 10”. Valoarea anunță schimbarea, ca înainte.
3. **Cardurile de pe Azi** (recorduri, antrenamente) erau butoane fără etichetă, cu textul într-un nod separat. Acum sunt un singur nod, citit întreg.
4. **Etichetele de secțiune** (CONT, ANTRENAMENT…) sunt titluri pentru navigarea pe titluri și se citesc cu literele lor, nu cu majuscule. În chestionar nu se mai citesc de două ori (grupul de sub ele are deja eticheta).
5. **Mesajele tale din chat** se citesc cu „Tu” la început (pe ecran rămân fără nume, ca în design).
6. **Pauza din Ghidat** ieșea cu 4 px din ecran la 320 px cu text 1,3×. Acum „Pauză 01:30” se micșorează doar cât să încapă lângă „Sari peste”; la mărimea normală e la fel.

**Verificat, fără probleme:**

- **Contrastul**: toate textele folosesc culorile temei, cu cel puțin 4,5:1. Pe lime: ink 15:1, ink2 7:1, ink3 5,1:1. Pe închis: onDark3 6,9:1. Portocaliul „muscle” (2,7:1 pe deschis) colorează doar liniuța din legendă, nu text. Testul compară culoarea din cod cu fundalul de sub text, nu pixelii: ghidul din Flutter raporta valori false (1,4:1 la „Profil”) din cauza marginilor netezite ale literelor.
- **Etichete**: niciun element apăsabil fără etichetă pe ecranele de mai sus.
- **Text 1,3×**: toate ecranele încap, în ro și en, pe 390×844 și 320×568.

**Pentru tine (în TODO):** țintele de 48 cer spațiu în layout, deci o schimbare de design; acum toate au cel puțin 44. Și verificarea pe telefon cu TalkBack / VoiceOver.

### Decizii 8D: pornirea aplicației

**Cum am măsurat:** build de profilare pe emulatorul Android local (API 37, x86_64, randare software), fără server (fără fișierul de mediu, ca să nu trimit cereri spre forma-dev). Datele goale, deci primul ecran e Bun venit. `flutter run --profile --trace-startup`, plus 6 porniri reci (`am start -W`) cu cronometre temporare în `main` (scoase după măsurătoare). Pe emulator, valorile absolute sunt mult mai mari decât pe un telefon; contează proporțiile.

**Ce încetinește (pe emulator):**

1. **Înainte de Dart (~2 s din ~3,4 s):** încărcarea claselor aplicației (multe fișiere dex: plugin-urile, Sentry, PostHog), providerii Android care rulează înaintea aplicației (PostHog își scrie mesajul „AUTO_INIT is disabled” încă de aici), apoi motorul Flutter și înregistrarea celor ~25 de plugin-uri. Geolocator își pornește serviciul de locație la înregistrare, fără să ceară locația. Nu le-am atins: scoaterea unui provider sau a unui plugin schimbă comportamentul.
2. **În `main`, până la primul ecran (~0,3 s):** citirea versiunii instalate (`package_info_plus`, o întrebare la Android) ținea singură 175–300 ms, mai mult decât restul la un loc. Deschiderea stocării: 10–30 ms. Fișierele salvate: 25–70 ms. Construirea primului cadru: 40–110 ms.
3. **Desenarea primului cadru (~0,5 s după construire):** randarea software a emulatorului (Impeller pe OpenGL ES emulat). Pe un telefon e mult mai rapidă; nu e ceva de reparat în cod.

**Reparat (sigur, fără schimbare de comportament):** versiunea instalată se citește în paralel cu stocarea, serverul și fișierele, în loc de după ele. Tot se așteaptă înainte de primul ecran, deci „Actualizează aplicația” funcționează la fel. Rezultat, media pe 5 porniri reci: până la `runApp` de la 279 la 220 ms (−21%), primul cadru construit de la 351 la 281 ms. Cu `--trace-startup`: de la framework la primul cadru, de la 658 la 545 ms.

**Nefăcut, pentru că schimbă comportamentul:**

- primul ecran fără să aștepte versiunea (ar câștiga încă ~0,2 s, dar „Actualizează aplicația” ar putea apărea cu o clipă după primul ecran);
- citirea fișierelor salvate în paralel (câștig de câteva milisecunde, nu merită riscul).

Pe telefon trebuie măsurat din nou, inclusiv cu serverul (`Supabase.initialize`, care acum se suprapune cu citirea versiunii). E notat în TODO.

### Rezumat pasul 8 (24.12.2026, lucru autonom)

**Terminat**, pe `etapa-8` (din `v0.7.0`), câte un commit pe sub-pas, toate publicate pe `origin/etapa-8`. Nimic pe `main`, în consolă, în Google Cloud sau pe forma-dev:

- **8A** (`4928e87`): acordul pentru datele de sănătate și cel pentru noutăți, legate de versiunea textului. Migrarea `20261228100000` e doar locală;
- **8B** (`b2e683a`): planul;
- **8B.1** (`43c860c`): Azi trece singur la ziua nouă;
- **8B.2** (`7ea6cfa`): notificarea pozelor deschide Comparatorul;
- **8B.3** (`8a68cfe`): nume scurte pentru exerciții;
- **8B.4** (`71cbdfe`): mesajele mai vechi din chat;
- **8C** (`125679c`): auditul de accesibilitate;
- **8D** (`d98d5e9`): pornirea aplicației.

**Verificări la final:**

| Verificare | Rezultat |
|---|---|
| `flutter analyze` | curat |
| `flutter test` | 1419 trec |
| pgTAP, după `db reset` | 641 trec |
| Deno | 37 trec |
| Python | 45 OK |
| `flutter build apk --debug` | construit |

Supabase local și emulatorul sunt oprite.

**De făcut de tine** (detaliile sunt în TODO.md):

1. migrarea `20261228100000` pe forma-dev, cu dry-run;
2. hotărârile din „Plan pas 8”;
3. țintele de 48 (schimbare de design);
4. TalkBack / VoiceOver și pornirea, pe telefon.

## Etapa 9 (24.12.2026): răspunsurile la „Plan pas 8”

Ramura `etapa-9`, din `main` (`v0.8.0`). Hotărârile tale sunt în TODO.md (secțiunile „Așteaptă designul tău”, „Hotărâte: rămân cum sunt” și „Idei pentru versiuni viitoare”).

### Decizii 9.2: ținte de atingere de 48

**Cum, fără să se miște nimic pe ecran.** În raport propusesem ca elementul să crească la 48 în aranjare, iar spațiul de lângă el să scadă cu tot atât. Am făcut altfel, cu același rezultat pentru tine, dar mai sigur:
- **Aranjarea rămâne exact cea de acum** (locul minim tot 44, `AppSizes.minTouchTarget`).
- **Zona de atingere are 48** (`AppSizes.touchZone`) și trece cu 2 px peste loc, în spațiul liber din jur.
- **Atingerile din banda în plus** ajung la element printr-un strat de la rădăcina aplicației (`TouchZoneScope`), ca `TouchDelegate` pe Android. Fără el, părinții (rândul de 44 al antetului, bara de taburi) ar respinge atingerea; asta încercasem în 8C și nu mersese.
- **Dreptunghiul citit de TalkBack / VoiceOver** e chiar zona de atingere (48×48), nu partea vizibilă.

Regulile stratului:
- o atingere care nimerește direct alt element apăsabil rămâne a lui (excepție: elementul care îl conține, ex. cardul din jurul unui buton);
- elementul trebuie să fie vizibil (atingerea în centrul lui ajunge la el);
- punctul nu trebuie să fie tăiat de lista sau foaia care conține elementul;
- derularea pornită din bandă merge ca înainte.

**Verificat pixel cu pixel.** Am comparat 132 de capturi, înainte și după, pe 390 și 320 px: 46 de ecrane și foi, la toate pozițiile de derulare. Diferă doar ce ai aprobat:
- chestionarul: +4 între rândurile de pastile, +3 deasupra linkului de accidentări;
- calendarul din Progres: rânduri de 48; coloane de 48 pe 390 px, cel puțin 44 pe ecranele înguste.

**Ajustări fără efect vizibil** (ca zona să nu fie tăiată de o listă):
- rândul grupurilor din Comunitate are acum 48, iar spațiile de deasupra și de dedesubt scad cu 2 fiecare;
- în Ghidat, 2 din cei 22 px de sub antet stau deasupra listei, ca zona lui X să nu intre peste ce derulează sub antet (la derulare, conținutul dispare cu 2 px mai jos).

**Săgețile lunii din calendar.** Zonele lor de 44 stau lipite. Cea de 48 a fiecărei săgeți crește spre exterior: cea din stânga spre titlu, cea din dreapta spre marginea cardului (`MinTouchTarget.zoneAlignment`). În raportul de la 8C le trecusem greșit cu „0”: în măsurătoare era activă doar „Luna următoare”.

**Butoanele − / + din Ghidat.** Pe ecran rămân 48×44, cum e în design; zona și nodul au 48×48. Nu mai e nevoie să schimb spațiile cardului (8→6, 14→12), pentru că aranjarea nu se mai modifică.

**Excepții, cu zona „cât locul din layout” pe o latură** (`zone` cu latura 0; TODO, „Ținte sub 48”):
- „Ai uitat parola?”: 44 de înălțime. Dedesubt e direct câmpul parolei, cu „Arată parola”;
- motivele din Înlocuire și zonele din Accidentări: 44 de înălțime, pentru că rândurile de pastile se ating. 48 ar cere +4 între rânduri, ca la accent;
- zilele din „Zile”: cât coloana, 48 pe ecranul din design. Pe 320 px au ~39 (și înainte erau sub 44, dar zonele de 44 se suprapuneau);
- zilele din calendar: cât coloana (cum ai hotărât).

**Teste:**
- `checkTouchTargets` cere 48×48 peste tot (44 doar pe latura „cât locul din layout”);
- auditul de accesibilitate are un grup nou: ecranele principale și foile lor, în ro și en, pe 390 și 320 px, la toate pozițiile de derulare. Verifică zonele (48, atingerea la margini, fără suprapuneri) și dreptunghiurile citite de cititorul de ecran. Excepțiile sunt numite în test;
- teste de componentă pentru strat: banda de sub un rând de 44, vecinul atins direct, butonul din card, marginea listei, alinierea zonei, − / +.

### Decizii 9.3: codul QR pentru TOTP

- **Pachetul:** `qr` 4.0.1 (BSD-3-Clause, editor verificat kevmoo.com, ultima versiune 29.10.2026, o singură dependență: `meta`). Din el folosim doar matricea de module (`QrMatrix`, în `lib/admin/domain/`); desenul e al nostru (`AdminQrCode`), cu `ink` pe `surface`.
- **Conținutul:** linkul `otpauth://` primit de la Supabase, nu SVG-ul lui. Așa nu avem nevoie de `flutter_svg`.
- **Corecția de erori:** medie (~15%), cea implicită. Codul nu crește mult, dar se citește și de pe un ecran cu reflexii.
- **Desenul:** zona liberă de 4 module cerută de standard, cu un număr întreg de pixeli pe modul. Latura e de cel mult 232 px. Linkul lung de la Supabase (cheie de 32 de caractere, email lung) încape cu cel puțin 4 px pe modul.
- **Textele:** „1. Scanează codul cu aplicația de autentificare:”, apoi codul. Cheia apare dedesubt, cu „Sau adaugă contul de mână, cu această cheie:”. Cititorul de ecran spune „Cod QR cu cheia, pentru aplicația de autentificare”, fără să citească cheia; cheia se citește din câmpul ei, ca până acum.
- **Verificare:** o captură a ecranului, citită cu OpenCV (`QRCodeDetector`), a dat exact linkul. Testele verifică:
  - versiunea, cele trei repere și liniile de sincronizare;
  - că același link dă același cod;
  - că ecranul arată codul linkului.

### Decizii 9.4: mânerele de selecție în câmpul de mesaj

- **Mânerele:** `cupertinoTextSelectionHandleControls` pe iOS și `materialTextSelectionHandleControls` în rest. Vin din `cupertino_ui` și `material_ui`, deja în proiect. Culoarea e `ink`, din `textSelectionTheme` al temei (o aveam deja). Meniul nu se schimbă: pe iOS e al sistemului, pe Android e al nostru.
- **Când apar:** ca la câmpul standard din Flutter:
  - după apăsarea lungă;
  - după o atingere pe un text care nu e gol;
  - niciodată după mutarea cursorului de pe tastatură.

  O atingere pe mânerul cursorului deschide sau închide meniul.
- **Doar câmpul de mesaj** (cum ai hotărât). Câmpurile din formulare (`AppTextField`) rămân fără mânere.
- **Reparat pe drum:** meniul nostru copiere / lipire de pe Android, folosit de câmpul de mesaj și de `AppTextField`.
  - **Problema:** `Center`-ul din butoane nu avea `heightFactor`, așa că pastila se întindea pe toată înălțimea și apărea sub câmp, în afara ecranului. Pe 320 px, butoanele mai depășeau și lățimea cu 12 px.
  - **Acum:** pastila are 44 și stă la 8 px de marginile ecranului. Dacă butoanele nu încap, se derulează pe orizontală.
  - **Verificat:** pe capturi, pe 390 și 320 px, cu Android și iOS.
- **Teste** (`test/core/chat_composer_test.dart`):
  - apăsarea lungă arată mânerele potrivite platformei, în `ink`;
  - tastatura nu le arată;
  - meniul are 44, încape între margini pe 320 px și stă deasupra rândului.

### Decizii 9.5: țintele rămase (hotărârea din 25.12.2026)

- **Înlocuire și Accidentări:** `runSpacing: 4` între rândurile de pastile, ca la accent. Zona e de 48 pe ambele laturi.
- **„Ai uitat parola?”:** 4 px sub rândul etichetei. Zona de 48 crește doar în jos (`touchZoneAlignment: Alignment.topCenter`), pentru că deasupra e direct câmpul emailului. Măsurat pe 320 px: zona se oprește la 2 px deasupra lui „Arată parola”.
- **Testul:** Autentificarea intră în auditul de accesibilitate. Excepția pentru pastilele din `Wrap` a fost scoasă.
- **Zilele din „Zile” pe 320 px:** așteaptă designul tău (TODO).

## Plan pas 10 (lucru autonom, noaptea de 25.12.2026): pregătirea tehnică pentru lansare

Ramura `etapa-10`, din `main` (`v0.9.0`). Reguli: nimic pe `main`, pe forma-dev, în consolă sau în Google Cloud; fără conturi și fără chei noi. Câte un commit pe sub-pas, push pe `origin/etapa-10`. Ce nu pot hotărî singur notez aici, cu varianta mea recomandată, și merg mai departe.

**10A. Secretele în istoricul git.**
- Caut în toate commit-urile, pe toate ramurile, cu `git log -p --all` și expresii regulate:
  - cheile Supabase (`sb_secret_`, `service_role`, JWT-uri `eyJ…`);
  - cheile private (`-----BEGIN`), cheile Google (`AIza`, conturile de serviciu), AWS (`AKIA`);
  - tokenurile GitHub, Sentry și PostHog (personal API key `phx_`);
  - parolele scrise în cod (`password=`) și URL-urile `postgresql://` cu parolă.
- Caut fișierele comise vreodată: `.env*`, `env/*.json` (în afară de `example.json`), `*.jks`, `*.keystore`, `key.properties`, `*.p8`, `*.p12`, `google-services.json`, `GoogleService-Info.plist`, credențialele gcloud.
- **Fără unelte noi** (gitleaks ar fi un binar descărcat): doar git și grep.
- Dacă găsesc ceva, nu rescriu istoricul și nu fac force push. Îți spun ce și unde.
- Ce e public prin natura lui (cheia publishable / anon, cheia de proiect PostHog `phc_`, DSN-ul Sentry) nu e secret, dar îl notez dacă apare în git.

**10B. Build-ul de release Android.**
- Rulez `flutter build appbundle --release`, cu semnarea de debug din `build.gradle.kts`, doar pentru verificare. Verific:
  - **R8:** Flutter pornește micșorarea codului și a resurselor în release. Regulile pluginurilor vin în AAR-urile lor (`consumer-rules`). Adaug `proguard-rules.pro` doar dacă R8 cere ceva (avertismente „Missing class”) sau dacă aplicația pică pe build-ul de release.
  - **Obfuscarea:** cu `--obfuscate --split-debug-info=build/symbols`. Simbolurile rămân doar local (sunt deja ignorate în `.gitignore`), pentru încărcarea ulterioară în Sentry. Notez comanda în LANSARE.md. Încărcarea o face pluginul `sentry_dart_plugin` sau CLI-ul Sentry, cu tokenul tău, deci nu acum.
  - **Backup-ul:** `allowBackup` rămâne pornit, pentru plan și istoric. Regulile există din pașii 6 și 15; le verific față de căile reale de pe telefon:
    - pozele criptate (`files/photos/`);
    - cheia din secure storage (`shared_prefs/FlutterSecureStorage.xml`);
    - id-urile Sentry și PostHog, plus `telemetry_state.json`.

    Verific și ce ar mai trebui exclus: coada PostHog, sesiunea Supabase.
  - **Doar HTTPS:** `network_security_config.xml` cu `cleartextTrafficPermitted="false"`. În debug păstrez excepția pentru serverul local (`10.0.2.2`, `127.0.0.1`), printr-un fișier separat în `src/debug`.
  - **Mărimea AAB-ului:** notez dimensiunea și ce ocupă cel mai mult (`--analyze-size`, pe arm64).
  - **Manifestul final:** îl citesc din build și îl compar cu lista de permisiuni (10E).
- **Testele de flux pe profile:** testele de flux sunt teste de widget (`test/features/...flow`); rulează pe mașina locală, nu pe un build. Pe build-ul de profile, pe emulatorul local, le rulez cu `flutter drive --profile`, prin `integration_test`, fără server (fără env).
  - `integration_test` vine cu Flutter SDK, ca `flutter_test`, deci nu e un pachet nou de pe pub.dev. Adaug un `integration_test/` care rulează aceleași fluxuri principale: chestionar → plan → antrenament ghidat → sumar.
  - Dacă emulatorul nu pornește sau `flutter drive` nu merge pe Windows, notez și merg mai departe.

**10C. iOS fără Mac.**
- **`ios/Runner/PrivacyInfo.xcprivacy`**, inclus în ținta Runner prin `project.pbxproj`, scris de mână:
  - API-urile cu motiv cerute de Apple: UserDefaults, data fișierelor, timpul de la pornire, spațiul de pe disc. Le declar pe cele folosite de codul nostru sau de pluginuri care nu au manifest propriu; verific fiecare plugin din pub cache.
  - Datele colectate, aliniate cu răspunsurile din LANSARE.md §10 (App Privacy): email, id de utilizator, conținutul scris de utilizator, zona aproximativă, rapoartele de erori și interacțiunea cu aplicația (doar cu acord), fără tracking.
- **Textele permisiunilor în ro și en:** `ro.lproj/InfoPlist.strings` și `en.lproj/InfoPlist.strings`, cu `PBXVariantGroup` în proiect și `ro` în `knownRegions`. `Info.plist` păstrează textele în română ca rezervă.
- **Podfile pentru permission_handler:**
  - Flutter 3.50 folosește implicit Swift Package Manager. permission_handler 9.7 își ia acolo permisiunile din cheile `NS…UsageDescription` din `Info.plist`, deci nu mai e nevoie de nimic.
  - Scriu totuși `ios/Podfile` (șablonul Flutter, cu `platform :ios` la versiunea minimă cerută de pluginuri). Are macro-urile `PERMISSION_CAMERA`, `PERMISSION_LOCATION_WHENINUSE` și `PERMISSION_NOTIFICATIONS`, pentru cazul în care build-ul trece pe CocoaPods (un plugin fără Swift Package Manager).
- **Restul de „pe Mac” care se poate scrie ca fișier:**
  - **Folderul pozelor exclus din backup-ul iCloud:** un apel mic în `AppDelegate.swift`, la pornire, cu `isExcludedFromBackup` pe `Application Support/photos`.
  - **`ITSAppUsesNonExemptEncryption` = false** în `Info.plist`. Folosim doar HTTPS și AES pentru fișiere locale, deci intrăm la excepție. Tu confirmi la prima trimitere.
  - **Orientarea:** aplicația e gândită doar pentru portret (pe Android, `MainActivity` nu blochează). Verific ce face codul Dart.
  - **`codemagic.yaml`:** recomand să-l scriu în pasul cu Codemagic, după ce există contul și grupurile de variabile, ca numele să se potrivească. Nu-l scriu acum.
- **Ce se poate verifica doar pe Mac sau pe Codemagic** rămâne în LANSARE.md §8:
  - că build-ul trece;
  - că raportul de confidențialitate generat de Xcode conține manifestele;
  - că dialogurile de permisiuni apar în ambele limbi.

**10D. Dependențele.**
- `flutter pub outdated`, apoi vulnerabilitățile cunoscute:
  - pentru pub, întreb baza publică osv.dev, cu numele și versiunile pachetelor din `pubspec.lock` (fără alte date);
  - pentru npm (CLI-ul Supabase), rulez `npm audit`.
- Actualizez doar versiunile patch și minor compatibile, cu toate testele trecute. Versiunile majore le listez în raport, cu recomandarea mea, fără să le schimb.

**10E. Permisiunile.**
- Lista finală, în LANSARE.md: Android din manifestul unit al build-ului de release, iOS din `Info.plist`. Fiecare are motivul și ecranul care o cere. Scot ce nu folosim (dacă un plugin aduce o permisiune nefolosită, `tools:node="remove"`).

**10F. Textele pentru magazine, în ro și en**, în `design/magazine/`:
- numele;
- descrierea scurtă (Play, 80 de caractere) și subtitlul (App Store, 30);
- descrierea lungă;
- cuvintele cheie (App Store, 100 de caractere);
- notele pentru reviewer: contul de test, ce e Comunitatea, cum se moderează, unde e ștergerea contului.

Fără promisiuni medicale și fără „rezultate garantate”. Pentru conținut, din DESIGN.md și din aplicație.

**10G. Engleza.** Trec prin `app_en.arb` (și textele en din catalog, dacă au aceeași problemă). Repar ce sună tradus din română, fără să schimb cheile ARB sau sensul. Mai verific:
- textele lungi, prin testele de încadrare (en, 320 px);
- textele legale, pe care nu le ating (au versiune și le hotărăști tu).

**La final:** analyze, toate testele, AAB-ul de release, raportul.

**Hotărâri pe care nu le iau singur** (cu varianta recomandată; le completez pe parcurs):
- **Id-ul aplicației** (`ro.numeletau.forma`, pe ambele platforme): rămâne până îl alegi tu (LANSARE.md §1). Recomand să-l alegi înainte de prima încărcare în Play Console, pentru că nu se mai poate schimba.
- **`codemagic.yaml`:** în pasul cu Codemagic (vezi 10C).

### Decizii 10A: secretele în istoricul git (curat)

Am scanat 154 de commit-uri, pe toate ramurile: numele fișierelor comise vreodată și fiecare linie adăugată.
- **Fișiere:** singurul fișier din `env/` comis vreodată e `env/example.json`, cu valori goale în toate cele trei versiuni. Nu apar `.env`, keystore-uri, `key.properties`, `.p8` / `.p12`, `google-services.json` sau chei de cont de serviciu. `env/dev.json`, `android/local.properties` și `android/key.properties` sunt ignorate de git.
- **Conținut:** fără chei Supabase (`sb_secret_`, JWT-uri, adresele reale `<ref>.supabase.co`), fără chei private reale, chei Google / AWS, tokenuri GitHub, chei PostHog personale sau tokenuri Sentry. Fără URL-uri Postgres cu parolă.
- **Potriviri false, verificate una câte una:**
  - `phc_abcd…` / `phx_abcd…` și DSN-ul `0123…@o4508000000000000` din testele telemetriei;
  - PEM-urile „fals” / „AAAA” și cheia generată în testele funcției `recognize-equipment`;
  - domeniile-exemplu `abcdefgh.supabase.co` și `x.supabase.co`;
  - cheia TOTP de exemplu `JBSWY3DPEHPK3PXP`;
  - `forma-dev.supabase.co` în testul codului QR (numele proiectului, nu o cheie).
- **`supabase/config.jsonc`:** doar `env(...)`, fără valori. Scripturile e2e iau cheile locale din `supabase status`, la rulare.
- **Pentru data viitoare:** `tool/secrets_scan.sh` face aceeași căutare și ascunde valorile în rezultat. L-am trecut în LANSARE.md §11.

### Decizii 10C: iOS fără Mac

- **PrivacyInfo.xcprivacy:**
  - Am verificat cele 19 pluginuri iOS. Toate au manifest propriu, cu două excepții:
    - `path_provider_foundation` 2.6, care nu mai are cod nativ (merge prin FFI);
    - `sentry_flutter`, care aduce SDK-ul Sentry Cocoa, cu manifestul lui.
  - **API-uri cu motiv:** în codul nostru, singurul e data fișierelor (`stat`) din cache-ul clipurilor → `C617.1`. UserDefaults îl declară `shared_preferences_foundation`, care vine indirect.
  - **Date colectate:** exact lista din LANSARE.md §10, cu o excepție: pozele trimise la recunoașterea aparatelor. Nu le declar până la hotărârea din §4b (dacă Google le păstrează).
- **Textele permisiunilor:**
  - **ro:** aceleași ca în `Info.plist`.
  - **en:** traduse firesc, cu numele din `app_en.arb` („Forma · Workout”, „Suggest free days”).
  - Am adăugat `CFBundleLocalizations` (ro, en): fără el, iOS nu dă aplicației Flutter limba română chiar dacă telefonul e în română.
- **Podfile: nu.** `posthog_flutter` și `sentry_flutter` au doar `Package.swift`, deci build-ul iOS merge numai cu Swift Package Manager (implicit în Flutter 3.50). Acolo, `permission_handler` 9.7 își alege permisiunile din cheile `NS…UsageDescription`. Un Podfile n-ar fi folosit și ar sugera greșit că permisiunile se configurează acolo.
- **`project.pbxproj`, editat de mână:** `PrivacyInfo.xcprivacy` și `InfoPlist.strings` (grup de variante en / ro) în resursele țintei Runner, plus `ro` în `knownRegions`. Am verificat doar că acoladele și parantezele se închid. Primul build pe Codemagic confirmă restul (LANSARE.md §8).
- **Backup-ul iCloud:** `AppDelegate` creează `Application Support/photos` și îl marchează `isExcludedFromBackup` la fiecare pornire. „Șterge pozele” șterge folderul cu tot cu marcaj, iar o poză nouă îl creează fără marcaj până la pornirea următoare. Accept: copia din backup oricum n-ar putea fi deschisă, pentru că cheia nu pleacă de pe telefon.
- **`ITSAppUsesNonExemptEncryption` = false.**
- **Hotărâri pe care nu le iau singur:**
  - **iPad:** proiectul are `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone și iPad), iar `Info.plist` permite și ecranul culcat. Designul e doar pentru telefon, în portret. Pe iPad, App Store cere capturi de iPad, iar aplicația trebuie să arate bine și pe ecran mare. **Recomand:** doar iPhone (`"1"`) și doar portret, pe iOS și pe Android, la prima versiune. Nu am schimbat; e o decizie de produs.
  - **`NSMicrophoneUsageDescription`:** nu l-am adăugat, pentru că Forma nu înregistrează sunet. Dacă Apple îl cere la încărcare, textul e pregătit în LANSARE.md §8.

### Decizii 10F: textele pentru magazine

- **Fișierele:** `design/magazine/ro.md` și `en.md`. Fiecare câmp e un bloc `text` sub un titlu „(max N)”, cu limitele magazinelor. `test/store_texts_test.dart` verifică:
  - lungimile;
  - cuvintele cheie (fără spații, fără repetări);
  - o listă de cuvinte interzise: „garantat”, „vindecă”, „slăbești”, „cure”, „weight loss”, „clinically” etc.
- **Numele:** „Forma: antrenament în sală” / „Forma: Gym Workout Planner”. „Forma” singur e probabil deja luat în magazine, iar numele cu descriere ajută la căutare. **De hotărât de tine** (cu id-ul aplicației, LANSARE.md §1). Recomand varianta de aici.
- **Fără promisiuni:** fără kilograme pierdute, fără „rezultate” și fără termene. Descrierea lungă se încheie cu nota că Forma nu e un serviciu medical (aceeași idee ca în aplicație, la accidentări).
- **Recunoașterea aparatelor din poză:** funcția nu e publicată (aștepți măsurătoarea). Descrierea o menționează, iar deasupra e varianta de paragraf fără ea, pentru o lansare fără funcție. Aplicația spune oricum „Fotografiezi aparatele” pe ecranul de bun venit; dacă funcția nu e pornită la lansare, trebuie schimbat și acolo.
- **Notele pentru reviewer:** în engleză (recenzorii citesc în engleză) și aceeași informație în română. Conțin:
  - contul de test;
  - aplicația fără cont;
  - Comunitatea: grupul pe localitate, vârsta de 16+ și toți pașii de moderare, cu etichetele exacte din aplicație;
  - ștergerea contului: Profil › Cont › „Șterge contul”;
  - datele de sănătate, cu acordul separat.

  Ele promit un cont de test pregătit, membru al grupului „Forma Review”. L-am trecut la tine, în LANSARE.md §7.

### Decizii 10B: build-ul de release Android

- **Build-ul de release** (`flutter build appbundle --release --obfuscate --split-debug-info=build/symbols`, semnat cu cheia de debug, doar pentru verificare) trece:
  - **R8** micșorează și ascunde codul Java/Kotlin cu regulile aduse de pluginuri. Nu lipsește nicio clasă, iar `mapping.txt` se generează;
  - **simbolurile Dart** rămân local, în `build/symbols/`. Încărcarea în Sentry o faci tu, cu tokenul tău (LANSARE §7). În cod nu există `runtimeType` sau comparații pe numele claselor, care s-ar strica la obfuscare;
  - **mărimea:** AAB-ul are 66 MB, din care ~37 MB sunt simbolurile de depanare și mapping-ul, care rămân la Google Play. Pe un telefon arm64 se descarcă ~13–14 MB.
- **`network_security_config`:**
  - release: doar HTTPS, doar certificatele sistemului, plus `usesCleartextTraffic="false"`;
  - debug: în plus, HTTP către `10.0.2.2` / `127.0.0.1` / `localhost`, pentru Supabase local pe emulator.

  Cererile din Dart nu țin cont de configul Android, dar codul refuza deja `http` în afara debug. Configul acoperă partea nativă (playerul video, Sentry, PostHog).
- **Backup-ul:** `allowBackup` rămâne pornit, pentru că planul și istoricul merită restaurate pe un telefon nou. Regulile existente excludeau deja pozele, secure storage, preferințele și id-urile de telemetrie. Am găsit și închis o problemă: `data/calendar.json` intra în backup. Pe Android, id-urile evenimentelor sunt numere de rând locale, deci pe alt telefon ar fi putut indica evenimente străine, pe care sincronizarea le-ar fi mutat sau șters. Acum e exclus din ambele reguli (Android ≤ 11 și 12+). După restaurare, sincronizarea calendarului pornește de la zero. Pe iOS id-urile EventKit sunt unice, deci riscul e mic; n-am schimbat nimic acolo.
- **`WAKE_LOCK` scos din manifest** (`tools:node="remove"`). O aduce ExoPlayer, dar `video_player` nu cere niciodată să țină telefonul treaz. Ecranul rămâne aprins în antrenament prin `wakelock_plus`, care folosește un flag al ferestrei, fără permisiune.
- **Testele de flux pe telefon:** `integration_test/flows_test.dart` refolosește testele din `test/features/` (chestionarul, Etapa 4, Etapa 5), fără copii. Au intrat `integration_test` și `flutter_driver`, ca `dev_dependencies` din SDK-ul Flutter, deci nu sunt pachete noi de pe pub. Pe build-ul de profile, pe emulator (API 37), **toate trec; unul e sărit pe telefon.** Pe drum am reparat două lucruri, ambele din teste, nu din aplicație:
  - binding-ul de integrare nu înregistrează tastatura simulată, așa că `enterText` nu scria nimic și picau cele 4 fluxuri cu formulare. Acum o înregistrăm în `flows_test.dart`;
  - testul „după refuz trimite în Setări” trimite aplicația în „paused”. Pe telefon nu se mai desenează cadre în starea asta, iar `tester.pump()` aștepta la nesfârșit. Testul e sărit doar pe telefon (`onDevice`); cu `flutter test` rulează ca înainte;
  - `loadAppFonts` sare peste fișierele de font care nu există pe telefon, unde fonturile sunt deja în aplicație.

### Decizii 10D: dependențele

- **Vulnerabilități cunoscute: niciuna.**
  - Am verificat toate pachetele pub din `pubspec.lock` în baza OSV (osv.dev, ecosistemul „Pub”), înainte și după actualizare: 183, apoi 186, cu cele aduse de `integration_test`. Interogarea e validă: același API găsește avertismentele cunoscute pentru `http` și `dio`.
  - `npm audit`, pentru uneltele Node din repo: 0.
- **Actualizate (doar minor și patch, în limitele din `pubspec.yaml`), cu `flutter pub upgrade`:**
  - directe: `flutter_riverpod` 3.4.3 → 3.5.0, `sentry_flutter` 10.9.0 → 10.10.0, `supabase_flutter` 2.18.5 → 2.18.6, `image` 4.13.1 → 4.14.0;
  - indirecte: `riverpod`, `sentry`, `supabase`, `gotrue`, `archive`, `camera_android_camerax`, `image_picker_android`, `vector_math`.

  Analiza și toate testele trec după actualizare.
- **Rămase în urmă, cu recomandarea mea:**
  - **`go_router` 17.5 → 18.2 (versiune majoră).** 18.0 mută widgeturile Material/Cupertino în pachetele noi `material_ui` / `cupertino_ui` și cere Flutter 3.44. Avem Flutter 3.50, deci merge. Din 18.x ne interesează 18.1.4: repară butonul Înapoi al sistemului după ce schimbi fila dintr-un `StatefulShellRoute` care are o rută deschisă, iar noi folosim `StatefulShellRoute`. **Recomand** un pas separat înainte de lansare: actualizarea, apoi testele de flux pe telefon și o verificare de mână a butonului Înapoi pe Android, între file. Nu l-am făcut acum, pentru că regula e „doar patch sau minor”.
  - **`geolocator` 14.0 → 14.2 (minor), dar nu se poate rezolva.** 14.2 aduce `geolocator_linux` 0.3, care cere `dbus` 0.7, iar `wakelock_plus` 1.8 cere `dbus` 0.8. Conflictul vine din pachetele pentru Linux, pe care nu le folosim. **Recomand** să așteptăm o versiune nouă a `geolocator_linux`. 14.2 nu are nimic important pentru noi.
  - **`cross_file` 0.4, `geolocator_windows` 0.3, `material_color_utilities` 0.13.1:** indirecte, blocate de pachetele care le folosesc (sau de SDK-ul Flutter). Se rezolvă singure când acele pachete se actualizează.

### Decizii 10E: permisiunile

- **Lista finală:** LANSARE.md §8b, cu motivul și ecranul pentru fiecare permisiune, Android și iOS. Pe Android am luat-o din manifestul final al build-ului de release, după ce s-au unit manifestele pluginurilor.
- **Nicio permisiune nefolosită:**
  - `WAKE_LOCK` e scoasă (10B);
  - `ACCESS_FINE_LOCATION` era deja scoasă;
  - galeria nu cere permisiune pe Android (selectorul de poze al sistemului).

  Cele rămase fără dialog le aduc pluginurile și sunt folosite. `RECEIVE_BOOT_COMPLETED` și `VIBRATE` vin cu notificările (mementoul trebuie să rămână după repornirea telefonului), iar `USE_FINGERPRINT` e pentru deblocarea pozelor pe Android 7–8.
- **Textele iOS aliniate cu ce face aplicația.** Apple respinge textele care nu descriu folosirea reală:
  - **locația:** spunea „orașul și cartierul, ca să-ți arate grupul local”. Aplicația folosește locația o singură dată, ca să sugereze localitățile din apropiere, iar grupul vine din localitatea din profil. Textul nou spune asta.
  - **galeria:** pomenea doar aparatele. Din galerie se pot alege și pozele de progres.
  - **camera:** „pozele de start” → „pozele de progres”, pentru că și mementoul cere poze noi.

  Schimbate în `Info.plist`, `ro.lproj` și `en.lproj`.
- **`NSPhotoLibraryUsageDescription` rămâne,** deși selectorul sistemului (PHPicker) nu cere acces la galerie: `image_picker` îl cere în documentație, iar fără el unele căi vechi din plugin ar opri aplicația.

### Decizii 10G: engleza

- **Am citit toate cele 1763 de texte din `app_en.arb`,** cu originalul în română alături unde sensul nu era clar. Am schimbat 26 de valori și nicio cheie. Textele legale (Termenii, Politica) nu sunt în ARB și nu le-am atins.
- **Ortografia americană, peste tot la fel.** Aplicația scria deja „recognize” în majoritatea textelor, dar câteva aveau forma britanică: „recognise”, „analysed”, „Licence”, „grey”. Acum toate sunt americane.
- **Ce suna tradus, cu exemple:**
  - „Permanently in plan” → „Permanently in the plan”;
  - „In 4 weeks you compare them with new ones. Progress shows better than on the scale.” → „In 4 weeks, compare them with new ones. Progress shows up better in photos than on the scale.”;
  - „I add 2.5 kg” → „the weight goes up by 2.5 kg” (Forma nu vorbește la persoana întâi în plan);
  - „We left out exercises for your {areas}” → „We've left out exercises that load your {areas}”;
  - „Squat to a chair” → „Chair squat”;
  - „Worked muscles” → „Muscles worked”;
  - „Looping mannequin” → „Looping figure” (celelalte descrieri spun „figure” / „silhouette”);
  - „marching on the spot” → „marching in place”;
  - „Tick Terms and privacy” → „Check Terms and privacy”;
  - „applies for every member” → „applies to every member”;
  - „changed upwards” → „changed to an older one”;
  - „until Sunday” → „through Sunday” (duminica e inclusă, ca în română).
- **Ce n-am schimbat:** formulările scurte și directe, care sunt alese ca în design („Got it”, „Not now”), și textele de 2–3 cuvinte care nu sună nefiresc. Câteva texte noi sunt puțin mai lungi. Testele de așezare în engleză, la 320 px și cu textul mărit, trec cu ele.
- **Textele de permisiuni iOS în engleză:** schimbate la 10E, cu aceeași grijă.

### Răspunsurile tale la Etapa 10 (25.12.2026)

- **Doar iPhone și doar portret**, aplicat în proiect (10H): `TARGETED_DEVICE_FAMILY = 1`, doar portret în `Info.plist`, `screenOrientation="portrait"` pe Android; păzite de `test/app/native_config_test.dart`.
- **Numele din magazine:** „Forma: plan de antrenament” / „Forma: Workout Planner”. În engleză, „workout” a ieșit din cuvintele cheie (e acum în nume; App Store nu numără de două ori un cuvânt), înlocuit cu „lifting”. Testul verifică numele exact și că niciun cuvânt cheie nu repetă un cuvânt din nume.
- **Marca „Forma”:** verificarea EUIPO, OSIM și în cele două magazine e în LANSARE.md §1, la tine, înainte de publicare.
- **Restul, ca recomandarea:** id-ul aplicației rămâne `ro.numeletau.forma` până îl alegi (înainte de prima încărcare în Play Console); `codemagic.yaml` în pasul cu Codemagic; în descriere rămân ambele variante ale paragrafului despre recunoaștere, iar la lansare se alege după cum e funcția pornită (cu textul de pe ecranul de bun venit); `geolocator` 14.2 așteaptă un `geolocator_linux` nou; `NSMicrophoneUsageDescription` nu se adaugă; `go_router` 18 pe ramura `etapa-11`.
- **Regula nouă de Git** (după două uniri în care tag-ul și push-ul au pornit deși unirea eșuase): în CLAUDE.md, secțiunea „Git”.

## Etapa 11: go_router 18 (25.12.2026)

Ramura `etapa-11`, din `main` (`v0.10.0`). Nu se unește fără aprobarea ta.

### Decizii 11A: go_router 17.5 → 18.2.1

- **Ce s-a schimbat pentru noi:** 18.0 trece widgeturile pe `material_ui` / `cupertino_ui` (le folosim deja) și cere Flutter 3.44 (avem 3.50). În cod nu a trebuit schimbat nimic: analiza e curată, toate testele trec.
- **Corecția din 18.1.4** (Înapoi ignorat după ce părăsești o filă care are o rută proprie deschisă) **nu ne atinge acum:** fiecare filă are o singură rută, iar ecranele deschise dintr-o filă (exercițiul, setările din Profil, recordurile) sunt pe navigatorul de la rădăcină și acoperă bara de file. Actualizarea e preventivă, pentru ziua în care o filă va avea rute proprii. Noile teste trec la fel și pe 17.5 (verificat), deci nu se schimbă nimic pentru utilizator.
- **Testele noi, `test/app/system_back_test.dart`,** pe drumul pe care vine Înapoi din Android (`popRoute`; aplicația nu folosește întoarcerea predictivă):
  - pe fiecare din cele 5 file, fără ecran deschis, Înapoi lasă aplicația în fundal (`SystemNavigator.pop`, doar numărat în test) și nu schimbă fila;
  - un ecran deschis dintr-o filă se închide cu Înapoi, iar fila își păstrează starea (ziua aleasă pe Plan);
  - după schimbarea filei, Înapoi închide ecranul filei noi (Profil › Calendar), iar Plan rămâne cum era;
  - de pe Azi, după o trecere prin Progres, „Vezi exercițiile” se închide cu Înapoi.

  Sunt incluse și în `integration_test/flows_test.dart`: pe emulator (profile, API 37) toate cele 41 de teste trec, unul e sărit pe telefon (cel cunoscut, `onDevice`).
- **Rămâne:** Înapoi încercat de mână pe un telefon Android, după unire, și hotărârea ta despre Înapoi de pe o filă alta decât Azi (TODO, „Amânate”).

### Decizii 11B: id-ul aplicației `ro.samipinte.forma`

- Hotărârea ta (25.12.2026). Schimbat pe Android (`applicationId`, `namespace`, pachetul Kotlin, cu fișierul mutat) și pe iOS (`PRODUCT_BUNDLE_IDENTIFIER` în cele 6 configurații, `CFBundleURLName`). În Dart nu apare id-ul.
- **Redirect-urile din Supabase rămân:** `forma://auth-callback` nu conține id-ul, deci pe forma-dev nu e nimic de schimbat. Schema `forma` rămâne; un link interceptat de altă aplicație cu aceeași schemă n-ar folosi la nimic, pentru că PKCE schimbă codul pe sesiune doar cu cheia de pe telefonul care a cerut linkul.
- **Pe un telefon de test**, aplicația cu id-ul vechi rămâne instalată separat; se dezinstalează de mână. Datele ei nu trec în aplicația nouă.

## Etapa 12: ajustările din design (25.12.2026)

Ramura `etapa-12`, din `main` (`v0.11.0`). Designul: `design/screens/` (AziSarit, RefaPlanul, AduPlanul, Zile320, TabBarModerator, Identitate, TabBar și Profil actualizate), `design/iconita/` și `design/DESIGN-ajustari.md`. Reguli: migrările doar local; nimic pe forma-dev, în consolă sau în Google Cloud; un commit pe sub-pas, push pe ramură, fără unire în `main`.

**Plan, pe sub-pași:**
- **12A. Iconița și favicon-ul:** `tool/icons/` (script Deno cu `resvg`, din SVG-urile din `design/iconita/`), `flutter_launcher_icons` ca dependență de dezvoltare (iOS, Android adaptiv + monocrom), favicon-ul panoului (SVG, plus PNG 32 și 16).
- **12B. Zilele pe 4 coloane sub 360 px** (`DayToggleRow`), cu zonele de 48.
- **12C. Punctul pentru moderatori** pe tabul Comunitate, cât timp au raportări deschise.
- **12D. „Anulează” după „Sari peste”** pe Azi, până la miezul nopții.
- **12E. „Refă planul”** din Profil: foaia de confirmare și fluxul de la Scanare, precompletat.
- **12F. „Ai două planuri”** din Profil › Datele de antrenament, cu sincronizarea pe trei căi (planul din cont nu mai e înlocuit fără întrebare).

Deciziile fiecărui sub-pas, mai jos, pe măsură ce le iau.

### Decizii 12A: iconița și favicon-ul

- **PNG-urile din SVG:** `tool/icons/render.ts`, rulat cu `npm run icons` (Deno din repo plus `resvg` pe WebAssembly, luat de pe npm la prima rulare, licența MPL-2.0; e doar o unealtă de dezvoltare și nu intră în aplicație). Apoi `dart run flutter_launcher_icons` (dependență de dezvoltare, config în `flutter_launcher_icons.yaml`).
- **iOS:** din `iconita-1024.svg`, pătrată, fără canal alfa (`remove_alpha_ios`). Generatorul pune și mărimile de iPad în `Contents.json`; nu strică nimic, deși aplicația e doar pentru iPhone.
- **Android:** adaptivă (fundal `#D6F84A` + `android-foreground.svg`) și monocromă. Generatorul adaugă implicit o margine de 16 % în jurul literei, deci ar fi micșorat-o față de design; am pus-o la 0 %, pentru că SVG-ul are deja litera în zona sigură. Iconița veche (Android 7, fără formă adaptivă) e varianta rotunjită din `favicon.svg`.
- **Problema generatorului pe iOS:** `flutter_launcher_icons` 0.14.4 scrie `AppIcon` în loc de `YES` la `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` din `project.pbxproj`. Am refăcut fișierul din git, iar `test/app/app_icon_test.dart` verifică setarea; pasul e scris și în comentariul scriptului.
- **Panoul web:** `favicon.svg` (același ca în design), plus PNG 32 și 16, legate din `index.html`. Iconițele din manifest (192, 512 și „maskable”) vin din aceleași SVG-uri; cele „maskable” au fundalul lime pe toată suprafața și litera în zona sigură.
- **Neschimbat:** iconița mică din notificări (`ic_stat_reminder`, clopoțelul). Designul nu cere o variantă nouă pentru ea.

### Decizii 12B: zilele pe 4 coloane sub 360 px

- **Pragul e lățimea ecranului** (`MediaQuery`), nu a rândului, ca în DESIGN-ajustari.md §5: sub 360, 4 coloane cu spațiu 8 (pe 320: 64 × 52 fiecare), ziua și punctul pe același rând; de la 360 în sus, rândul de 7 neschimbat.
- **Rândul al doilea** are 3 zile pe primele 3 coloane; a patra rămâne goală, ca în design.
- **Textul mărit:** ziua crește în înălțime cât să încapă eticheta. Cu textul foarte mare (2×), eticheta și punctul se micșorează cât să încapă în coloană (la 1,3× rămân la mărimea normală).
- **Auditul de accesibilitate** nu mai are excepția pentru zile pe 320 px. Rămâne excepția pentru ecranele între 360 și ~380 px, unde 7 zile au 44–48 de lățime.

### Decizii 12C: punctul pentru moderatori

- **Sursa:** numărul de raportări deschise din `my_moderation` (același ca în foaia ⓘ). Punctul apare cât timp e peste 0, pe orice tab, inclusiv pe Comunitate.
- **Când se cere din nou numărul:** la revenirea în aplicație, la fiecare atingere a tabului Comunitate și după fiecare decizie din „Moderare”. Fără cereri periodice în fundal: dacă alt moderator închide raportarea, punctul dispare la următoarea revenire sau atingere.
- **Cu mesaje noi în același timp:** se vede doar punctul portocaliu, iar cititorul de ecran spune „Comunitate, raportări noi de verificat”. Mesajele noi se văd oricum în grup.
- **Fără server sau fără rol de moderator:** fără punct și fără cereri în plus (rolul cere cont confirmat și 16+, ca până acum).

### Decizii 12D: „Anulează” după „Sari peste”

- **Ce anulează:** scoate săritura zilei de azi din program (`ScheduleChanges.withoutSkip`), deci programul devine exact cel dinainte. Seria (care folosește săriturile pentru pauze) și evenimentele din calendar se refac singure, pentru că urmează programul. O mutare a aceleiași zile (făcută înainte de săritură) rămâne.
- **Când:** doar pentru ziua de azi, până la 23:59, ora telefonului. O zi viitoare sărită arată rândul abia în ziua ei. După miezul nopții, rândul dispare și săritura rămâne. Dacă aplicația e deschisă peste miezul nopții, se schimbă odată cu ziua (`currentDayProvider`).
- **Cu un antrenament deschis**, rândul nu apare: cardul „Continuă antrenamentul” are întâietate, ca până acum.
- **Telemetria:** anularea nu trimite un eveniment. Lista evenimentelor e trecută în Politica de confidențialitate, iar un eveniment nou ar cere un text nou.
- **Semnul din bandă:** ziua sărită are acum „»” pe gri (și când e azi), ca în design. Înainte avea iconița „sari peste”.
- **Ecranele mici:** pe 320 px cu text mare, după foaia „Mută sau sari peste” lista rămânea derulată la card, iar rândul cu „Anulează” era mai sus. Din 12K (hotărârea ta), lista derulează singură până la el.

### Decizii 12E: „Refă planul”

- **Ce se precompletează:** toate răspunsurile planului de acum (obiectiv, nivel, sex, accent, durată, accidentări, zile), profilul de echipament și aparatele lui, ca aparate confirmate. Omul poate fotografia altele, șterge sau schimba profilul.
- **Greutățile din Forță:** pentru fiecare exercițiu, ultima serie de lucru din istoric (greutatea și repetările ei). Unde nu există istoric rămâne ce era în plan, inclusiv „Nu știu încă”. Seriile de test nu contează aici. Progresia din antrenamente oricum continuă după istoric, pe id-ul exercițiului.
- **Planul vechi rămâne până la „Salvează și începe”.** Dacă omul iese la jumătate (X, Înapoi, butonul Înapoi al sistemului), nu se schimbă nimic pe disc. Răspunsurile rămase în memorie se suprascriu la următorul „Refă planul”.
- **La salvare:**
  - planul nou pornește azi;
  - reminderul pozelor, intervalul, ziua aleasă și „doar pe acest telefon” rămân;
  - înlocuirile de exerciții nu trec (noul plan vine din echipamentul nou), dar exercițiile retrase (`ExerciseCatalog.retired`) rămân retrase;
  - nu se importă poze și nu apare explicația notificărilor, care țin de primul plan;
  - se trimite evenimentul existent `plan_created`, cu `first_plan: false` (câmp care exista deja), deci nu trebuie text nou în Politica de confidențialitate.
- **Programul:** mutările dispar (cheile lor sunt zilele planului vechi), la fel săriturile de azi încolo. Săriturile trecute rămân, pentru serie. Calendarul se rescrie singur, pentru că urmează planul și programul.
- **Un antrenament deschis** nu se atinge: rămâne în istoric, cu exercițiile lui, și se poate continua sau încheia.
- **Rândul din Profil:** „Refă planul”, cu valoarea „Sală · din 14 dec.” (profilul și data de start). Textul „Profil echipament” a fost scos din ARB.

### Decizii 12F: „Ai două planuri”

- **Cum se știe că sunt două planuri:** telefonul ține minte în `sync.json`, lângă cont, amprenta planului și a programului din cont de la ultima sincronizare reușită (`SyncBase`). La fiecare sincronizare:
  - planurile sunt la fel: nimic;
  - s-a schimbat doar telefonul (sau contul n-are plan): se trimite, ca până acum;
  - s-a schimbat doar contul, adică celălalt telefon: **planul și programul se aduc pe acest telefon**. Înainte, telefonul le suprascria mereu pe cele din cont, deci câștiga ultimul care se sincroniza. Așa „și pe celălalt telefon” din notă devine adevărat;
  - s-au schimbat amândouă, sau telefonul nu are încă amprente (prima sincronizare după actualizare) și planurile diferă: „Ai două planuri”.
- **Același plan scris de o versiune mai veche** a aplicației (alt număr de format, același conținut după citire) nu e un conflict: se trimite în formatul nou.
- **Un plan scris de o versiune mai nouă** nu se citește și nu se suprascrie. Antrenamentele se unesc mai departe.
- **Programul** (mutări, sărituri) schimbat pe ambele: câștigă telefonul, ca până acum. Schimbat doar în cont: se aduce.
- **Cât timp alegerea așteaptă:** planul și programul nu pleacă și nu vin. Antrenamentele se unesc mai departe după id, pentru că sunt copia de siguranță și nu se pot pierde prin unire. Precedentul „alt cont pe telefon” oprește tot, dar acolo e vorba de datele altcuiva.
- **Cifrele de pe carduri** vin din istoricul unit: antrenamentele terminate, recordurile și ultimul antrenament **de la începutul fiecărui plan**. Antrenamentele nu țin minte de pe ce telefon vin, așa că data de start e singurul reper.
- **Selecția implicită:** planul cu mai multe antrenamente. La egalitate, cel de pe telefon.
- **„salvat marți”** vine din `updated_at` al planului din cont. Se citește, nu se trimite nimic nou, deci nu trebuie migrare. Fără dată, se folosește data de start a planului. Formatul: azi, ieri, ziua săptămânii (ultimele 6 zile), apoi data.
- **„Folosește planul din cont”** citește din nou contul înainte să înlocuiască planul (celălalt telefon l-ar fi putut schimba între timp). Dacă în cont nu e program, se păstrează săriturile trecute de pe telefon (ca la „Refă planul”).
- **„Păstrează planul de pe telefon”** trimite planul și programul. Celălalt telefon îl aduce la următoarea lui sincronizare, dacă nu și-a schimbat între timp planul (atunci vede și el „Ai două planuri”).
- **Serverul nu răspunde:** mesajul de sub buton, nimic schimbat, alegerea rămâne de făcut.
- **Unde apare:** doar în Profil › Antrenament › Datele de antrenament (valoarea „Două planuri”), cum spune designul. Nu am pus un banner pe Azi. Rândul „Datele de antrenament” s-a mutat din Confidențialitate în Antrenament, după „Refă planul”, ca în `Profil.dc.html`. Fără conflict, duce ca înainte la acorduri.
- **Ștergerea datelor de pe telefon** și ștergerea contului șterg și amprentele (sunt în același `sync.json`). La intrarea altui cont, amprentele vechi se uită.

## Etapa 12, partea a doua: hotărârile tale (25.12.2026)

Tot pe `etapa-12`. Hotărârile: sincronizarea nouă rămâne; banner pe Azi pentru „Ai două planuri”; „de la 15 dec.” sub cifrele de pe carduri; Înapoi de pe o filă duce pe Azi; fără eveniment la „Anulează”; iconița din notificări din `android-monochrome.svg`; derularea până la „Anulează”. Apoi analyze, toate testele, fluxurile pe emulator și, dacă trec, unirea ca `v0.12.0`.

**Sub-pași:** 12G bannerul, 12H „de la … ” pe carduri, 12I Înapoi pe Azi, 12J iconița din notificări, 12K derularea la „Anulează”.

### Decizii 12G: bannerul „Ai două planuri” pe Azi

- **Textul împărțit pe două rânduri, ca la bannerul acordurilor:** titlul „Ai două planuri”, sub el „Din cont și de pe telefon” (12), iar în dreapta „Alege” (13, `ink2`, ca valorile din Profil) și săgeata. Într-un singur rând, „Ai două planuri, din cont și de pe telefon” ar fi fost tăiat cu „…” pe 390 px, pentru că rândul are un singur rând de titlu.
- **Locul:** după bannerele acordurilor, înaintea notelor și a cardului antrenamentului. Iconița ⚠ și cardul alb, ca la acorduri.
- **Tot rândul e butonul** (56 de înălțime), citit „Ai două planuri, Din cont și de pe telefon, Alege”. Deschide `/profile/two-plans` peste Azi; Înapoi (sau butonul din antet) se întoarce pe Azi.
- **Dispare** când conflictul se rezolvă: după alegere (de pe Azi sau din Profil) sau după o sincronizare fără conflict. Dacă alegerea nu se salvează (fără internet), bannerul rămâne.

### Decizii 12H: „de la …” pe cardurile din „Ai două planuri”

- **Sub „antrenamente” și sub „recorduri”**, pe un al treilea rând (11, `ink3`): „de la 1 dec.”, data de start a planului de pe card (în engleză „since 1 Dec”). Sub „ultimul” nu, pentru că acolo e deja o dată.
- **Cititorul de ecran** spune „3 antrenamente, 2 recorduri, de la 1 dec., ultimul: 15 dec.”.

### Decizii 12I: Înapoi de pe o filă duce pe Azi

- **Cum:** `BackButtonListener` în `TabShell`. Primește apăsarea înaintea routerului, deci și când nicio rută nu se poate închide (atunci go_router ar fi cerut direct ieșirea, fără să întrebe un `PopScope`).
- **Ordinea:** întâi se închide ce e deschis peste filă (ecran, foaie, dialog), ca până acum. Doar când fila e ecranul de sus și routerul n-are ce închide, Înapoi trece pe Azi (`goBranch`, deci fila părăsită își păstrează starea: ziua aleasă în Plan, derularea). De pe Azi, aplicația trece în fundal.
- **Pe iPhone** nu se schimbă nimic: nu există butonul.
- **Antrenamentul deschis și rezumatul** au mai departe `PopScope`-ul lor: sunt rute de deasupra filelor, deci ascultătorul nu le atinge.

### Decizii 12J: iconița din notificări

- **Silueta din `android-monochrome.svg`**, albă pe transparent, generată de `npm run icons` (`tool/icons/render.ts`) ca PNG în cele 5 densități (24 dp: 24, 36, 48, 72 și 96 px), `res/drawable-*/ic_stat_forma.png`. Înlocuiește clopoțelul (`ic_stat_reminder.xml`, șters) la toate notificările: reminderul pentru poze și pauza dintre serii.
- **Decupată pe contur:** în SVG litera stă în zona sigură a iconiței adaptive (~42 % din înălțime), deci în bara de stare ar fi ieșit de ~10 dp. Scriptul ia aceleași forme (bara F și punctul), fără transformarea de micșorare, pe o pânză cu marginea de 2 dp din ghidul Android: litera are 20 dp înălțime, centrată.
- **Numele nou** e trecut și în `res/raw/keep.xml`, ca build-ul de release să nu scoată iconița (aplicația o cere după nume, din Dart).

### Decizii 12K: derularea până la „Anulează”

- **Când:** foaia „Mută sau sari peste” de pe cardul de pe Azi s-a închis, iar ziua de azi e acum sărită (nu și după „Mută” sau după închiderea foii fără alegere). Dacă rândul cu „Anulează” se vede deja întreg, lista nu se mișcă.
- **Cât:** doar cât să se vadă rândul întreg, cu 16 px deasupra. De obicei rândul e deasupra cardului, deci ajunge sus. Cu animațiile oprite din setările telefonului, saltul e fără animație (`MediaQuery.disableAnimations`).
- **Anunțul:** rândul era deja o regiune live (`role="status"`). Motorul Flutter anunță o regiune live nouă doar dacă are text: pe Android cu un eveniment de schimbare a conținutului, pe iOS mutând focusul VoiceOver pe ea. Rândul are text, iar testul o verifică. Problema era alta: lista de pe Azi e leneșă, deci un rând în afara ecranului nici nu exista, și n-avea ce anunța. Derulat în ecran, rândul se construiește și se anunță. N-am folosit `SemanticsService.sendAnnouncement`, pentru că Android a scos din uz anunțurile directe, iar pe iPhone ar fi dublat anunțul.
- **De încercat pe telefon** (TODO, la accesibilitate): TalkBack și VoiceOver citesc „Ai sărit peste ziua asta. Poți anula până la miezul nopții.” după închiderea foii.

## Etapa 13: ecranele făcute fără design, verificate de designer (25.12.2026)

Pe `etapa-13`, din `main`. Sursa: `design/DESIGN-ajustari-2.md` și ecranele `AziBannerAcorduri`, `AcorduriTextNou`, `AlegereManuala320`, `IconiteAparate`, plus cele 21 de SVG-uri din `design/iconita/aparate/`. Fără unire în `main`.

**Sub-pași:** 13A iconițele pe tip, 13B bannerul unic pentru acorduri și Acordurile tale cu „Au text nou” (un singur flux, deci un singur sub-pas), 13C alegerea manuală compactă sub 700 px, 13D umbra din foile de acord.

### Decizii 13A: iconițele celor 21 de aparate

- **Corespondența** fișier → id din catalog e în `design/iconita/aparate/README.md`. Id-ul e numele din `EquipmentType`, același ca în `equipment_recognition.json`. Testul `test/core/equipment_icons_test.dart` citește tabelul și verifică faptul că fiecare iconiță din aplicație desenează exact SVG-ul ei: chenarul și lungimea fiecărui contur. Numele diferă doar la `bara_dreapta.svg` (`barbell`) și `bicicleta.svg` (`exerciseBike`).
- **Copiate în `AppIcons`**, nu încărcate ca fișiere SVG: aplicația desenează deja iconițele din path-uri. Un pachet SVG nou ar fi fost o dependență în plus. Singura completare e `IconRotated`, pentru `transform="rotate(-45 22.5 8.75)"` de la banca romană.
- **Cele 13 iconițe vechi de aparate au fost scoase**, inclusiv cele 6 din Etapa 7. În Galerie, rândurile folosesc acum `dumbbells` și `straightBar`. Bicicleta de pe „Antrenament în plus” (încălzirea) e acum cea nouă.
- **Familiile pentru „Nu sunt sigur”** (variantele propuse în Echipament) se calculau din iconița comună. Cu o iconiță pe tip, fiecare aparat ar fi rămas singur în familia lui și ar fi dispărut alegerea între presă piept și presă umeri. Varianta mai sigură: familiile sunt acum scrise explicit și sunt exact cele de dinainte (presele; tras/ramat/scripete; cele trei pentru picioare; băncile; ganterele; barele). Echipamentul din Etapa 7 rămâne fiecare singur în familia lui. Un test le fixează.

### Decizii 13B: bannerul unic și Acordurile tale cu „Au text nou”

- **Bannerul** numără acordurile cerute din nou de pe Azi: sănătatea, statisticile și noutățile. Recunoașterea aparatelor rămâne cerută la Scanare, ca până acum (Etapa 12). Textul se construiește din bucăți: „Până alegi, X.”, „X și Y.”, „X, Y și Z.”. Pentru noutăți, care nu apar în design, am folosit „nu primești noutăți”, la fel ca în foaia lor. Titlul are plural: „unui acord”, „a 2 acorduri”, „a 20 de acorduri”.
- **Locul bannerului:** imediat sub zile, la 12 px, ca în design. Notele care stăteau acolo (confirmarea emailului, „Ai sărit peste”) rămân deasupra lui, în ordinea de până acum. „Ai două planuri” rămâne separat, sub el. Iconița ⚠ a dispărut doar din bannerul acordurilor.
- **Bannerul e un buton** citit „Am schimbat textul…, Până alegi…, Vezi”. În design e un link (`<a>`), dar celelalte bannere de pe Azi sunt butoane, iar comportamentul e același.
- **Acordurile tale:** grupul „Au text nou” cuprinde toate acordurile cu „da” pentru un text vechi, inclusiv recunoașterea (în Profil se poate alege și ea). Ordinea e sănătate, statistici, noutăți, recunoaștere. Starea „Până alegi…” e scrisă pentru fiecare: la sănătate, textul din design; la statistici, ca în banner; la noutăți „nu primești noutăți”; la recunoaștere „pozele aparatelor nu pleacă din telefon”.
- **„Nu accept” se scrie la salvare**, cu data și versiunea textului nou, chiar dacă acordul era deja oprit. Altfel acordul ar fi rămas „cu text nou” la nesfârșit, iar bannerul n-ar mai fi dispărut. Un card fără răspuns nu se scrie. Logica e pură și testată: `ConsentState.changesWithRenewals`.
- **„Nu accept” la datele de sănătate** afișează deasupra butonului nota de până acum („copia din cont se șterge, pe telefon rămân toate”), ca regiune live, ca la retragerea din Profil.
- **„Citește textul nou”** deschide foaia de până acum (06): ce s-a schimbat, la ce folosește acordul și linkul spre Politică. Designerul a păstrat-o, dar bannerul nu mai duce la ea. „Accept” / „Nu accept” din foaie aleg acum răspunsul pe card, fără să scrie nimic. Totul se scrie o dată, la „Salvează acordurile”. Varianta mai sigură: o singură cale de scriere. Foaia închisă fără alegere lasă cardul neschimbat. Pentru recunoaștere, foaia are textul ei („Până răspunzi din nou, poza nu pleacă din telefon”).
- **`aria-pressed`** devine „selectat” pentru cititorul de ecran. Flutter n-are starea „apăsat”, iar „comutat” ar fi citit pe Android ca un comutator.
- **Grupul cardului** se citește „Datele de sănătate în cont, text nou”. Titlul și eticheta „TEXT NOU” nu se mai citesc separat, ca să nu se repete. Starea e regiune live, deci se anunță când se schimbă.
- **„Celelalte”:** Termenii cu bifă (citită „Acceptat”), fără linkurile spre documente, ca în design. Linkurile rămân în foaia „Citește textul nou” și în ecranul obișnuit. Urmează comutatoarele acordurilor fără text nou. La sănătate, textul scurt din design: „… Pozele de progres nu ajung niciodată pe server.”
- **Zonele de atingere:** între „Citește textul nou” (44 în layout, zonă de 48) și butoane am lăsat 4 px, ca zonele să nu se suprapună. Designul le lipește.
- **Fără acorduri cu text nou**, ecranul e cel de până acum. Nota „Textul s-a schimbat. Activează din nou…” din cardul negru și de sub comutatoare a dispărut, pentru că acele acorduri sunt acum în grupul de sus.
- **Testele de accesibilitate** nu mai verifică zonele de atingere din paginile acoperite de altă pagină sau din filele inactive (`TickerMode` oprit). Până acum nu exista în audit un ecran deschis peste Azi.

### Decizii 13C: alegerea manuală pe ecranele joase

- **„Înălțimea disponibilă”** e înălțimea ecranului fără barele sistemului (bara de stare, bara de navigare), nu și fără tastatură. Pragul e 700: la 700 aranjarea rămâne mare, de la 699 în jos e compactă. Altfel, la deschiderea tastaturii pe un telefon mare poza ar fi sărit în miniatură chiar sub degetul care scrie. Cu tastatura deschisă, lista se strânge ca până acum.
- **Compactă:** miniatura pozei de 56 × 56 (rază 12) în stânga titlului, titlul de 26, subtitlul de 13/17, margini de 16. Foaia urcă cel mult până la 12 px sub bara de stare, iar lista ocupă restul: la 320 × 568 încap 5 rânduri întregi.
- **Subtitlul scurt „Alege-l din listă.”** ascunde motivul („Fără internet.”, „Ai folosit toate scanările de azi.”, „Recunoașterea automată merge doar cu un cont.”). Varianta mai sigură: motivul întreg rămâne eticheta citită de TalkBack / VoiceOver, ca să nu se piardă cu totul. Pe ecran se vede doar textul scurt, ca în design. De confirmat de designer dacă motivul trebuie să rămână vizibil, măcar la „Fără internet”.
- **Linkul „Recunoaștere automată: activează”** are iconița camerei (16, linie 2) în ambele aranjări, nu doar pe ecranele mici, ca să arate la fel peste tot. Cu text mărit poate trece pe două rânduri (are minim 44, nu înălțime fixă).
- **Rândurile** rămân cele de până acum (padding 14, tot rândul se apasă). În design, „+” e un buton separat de 44 × 48; tot rândul apăsabil dă o zonă mai mare și e citit o singură dată. Numele lungi se taie pe un rând, iar cititorul de ecran citește numele întreg (testat la 320 cu text 1,3×).

### Decizii 13D: umbra de jos la foile de acord

- **Când apare:** doar cât timp mai e text sub marginea zonei care se derulează. Dacă textul încape (la 390 cu text 1× încape în ambele foi), umbra lipsește. La capătul textului dispare, iar dacă urci, revine. Așa umbra spune mereu adevărul despre „mai e text” și nu acoperă degeaba ultimul rând.
- **Unde:** în foaia de acord la prima scanare (01 și 02, aceeași foaie) și în foaia cu textul nou (06), peste marginea de jos a zonei care se derulează, adică deasupra butoanelor, care rămân fixe jos. Înălțimea e 16, gradientul merge de sus în jos din fundalul foii transparent în fundalul opac.
- **Culoarea** e fundalul paletei (`#F3F1EC` în tema deschisă, cum spune designul), nu valoarea scrisă direct. Pe tema închisă umbra urmează fundalul închis, altfel s-ar vedea o dungă deschisă.
- **Fără animație:** umbra apare și dispare pe loc, deci nu e nimic de oprit la „Reducere mișcare”.
- **Nu primește atingeri și nu se citește:** o atingere pe ultimul rând, sub umbră, ajunge la rând (de exemplu la linkul „Detalii”). TalkBack / VoiceOver nu o anunță.
- **Widgetul** e `BottomScrollFade` din `core/widgets`, ca să fie folosit la fel și în alte foi, dacă designul o cere.

## Etapa 13, partea a doua: răspunsurile designerului (25.12.2026)

**Sub-pași:** 13E motivul pe ecran în alegerea manuală compactă, 13F foaia „Citește textul nou” doar pentru citit.

### Decizii 13E: motivul în subtitlul alegerii manuale compacte

- **Subtitlul compact** e „<motiv scurt> Alege-l din listă.” (de exemplu „Fără internet. Alege-l din listă.”), cu motivul pe ecran, cum a cerut designerul. Fără motiv rămâne „Alege-l din listă.”. Eticheta separată pentru TalkBack / VoiceOver din 13C dispare: se citește exact ce se vede.
- **Motivele scurte** sunt texte noi, câte unul pe motiv. Am ales lungimea astfel încât, la 320 px cu text 1×, subtitlul să încapă în cel mult două rânduri („poate trece pe două rânduri”), în ro și en; testul le măsoară pe toate. Lățimea subtitlului la 320 e doar 164 px (lângă miniatură și butonul Închide), deci chiar „Fără internet. Alege-l din listă.” ocupă două rânduri. Pentru asta am scurtat două motive: „Recunoașterea cere un cont.” și „Fără acordul pentru cloud.”. Cu text mărit, subtitlul poate avea trei rânduri; nu se taie nimic, antetul crește, iar lista rămâne derulabilă.
- **„Ai folosit toate scanările de azi.”**, nu „cele 30 de scanări”: limita de 30 stă pe server (`begin_equipment_recognition`), iar aplicația nu o cunoaște. Dacă limita se schimbă pe server, o aplicație deja instalată ar afișa un număr greșit. Textul fără număr rămâne adevărat și e la fel cu cel din aranjarea mare. De confirmat cu designerul, dacă vrea numărul.
- **„Nu l-am recunoscut sigur.”** e motivul la un rezultat nesigur, cum l-a dat designerul. En: “I couldn't recognize it for sure.”.
- **Aranjarea mare** rămâne cum era: acolo subtitlul e deja motivul întreg („Fără internet. Alege aparatul din listă.”), deci nu se repetă. Testat pentru fiecare motiv.
- **Lista la 320:** cu subtitlul pe două rânduri, la 320 × 568 cu text 1× tot se văd 5 rânduri întregi (testat pentru fiecare motiv).

### Decizii 13F: foaia „Citește textul nou”, doar pentru citit

- **Alegerea se face doar pe cardul din Acordurile tale**, iar salvarea pe ecran („Salvează acordurile”). Foaia arată textul nou, la ce folosește acordul și linkul „Detalii”. Jos are doar „Închide”, plus butonul rotund Închide din colț, ca orice foaie.
- **„Închide” e un buton cu contur (`SecondaryButton`), nu unul plin.** Un buton plin volt, în locul unde era „Accept”, ar putea fi apăsat din obișnuință ca un „da”. Are 54 de înălțime, peste zona de 48.
- **Ce era ales pe card rămâne ales** după ce foaia se închide: citirea nu schimbă și nu scrie nimic (testat).
- **Nota de la datele de sănătate** („La „Nu accept”, copia din cont a datelor de sănătate se șterge…”) rămâne în foaie: e informația de care ai nevoie înainte să alegi pe card. Nota de sub listă, care apare când „Nu accept” e ales, rămâne și ea.
- **Foaia de acord de la prima scanare** (01/02) nu se schimbă: acolo „Accept” / „Aleg manual” sunt chiar alegerea, nu există un card.

## Etapa 14: două comunități (lucru autonom, noaptea de 25.12.2026)

Ramura `etapa-14`, din `main` (`v0.13.0`). Sursa: `design/DESIGN-doua-comunitati.md` și ecranele `ComunitateDoua`, `ComunitatileTale` (`doua` / `una` / `asteptare`), `ADouaComunitate` (`normala` / `primele7zile`). Reguli: nimic pe `main`, pe forma-dev, în consolă sau în Google Cloud; migrările doar pe serverul local; fără chei și conturi noi; un commit pe sub-pas, push pe `origin/etapa-14`. Copia identică a designului din `design/forma-doua-comunitati/` (aceleași fișiere) n-o comit și n-o șterg: e a ta.

### Plan pas 14

**Modelul de date (14A, o migrare nouă).**
- **`public.community_memberships`** (`user_id`, `area_id`, `joined_at`; cheia `(user_id, area_id)`), cu RLS pornit și fără niciun drept direct pentru `anon` / `authenticated`: se citește și se scrie doar prin funcții `security definer`. Un trigger refuză al treilea rând pentru același cont (cu lacăt pe cont, ca două intrări simultane să nu treacă amândouă).
- **„Acasă” nu e o coloană**, ci se deduce: e rândul a cărui zonă e zona localității contului. Așa nu pot exista două „Acasă” și nici un „Acasă” în altă zonă decât a contului.
- **În `profiles`, două date ținute doar de server** (fără drept de scriere din aplicație):
  - `community_started_at`: prima intrare în Comunitate (începutul celor 7 zile libere);
  - `community_changed_at`: data ultimei schimbări care contează (regula 9: doar ea, fără istoric).
- **Ce e o „schimbare”:** intrarea într-o comunitate nouă, ieșirea dintr-una și schimbarea localității contului. Ieșirea e permisă oricând, dar pornește și ea cele 30 de zile (designul: „Ai ieșit din Cluj-Napoca pe 25 dec. … de pe 24 ian.”). În perioada liberă, schimbările nu consumă nimic (regula 10: „o consumă, dacă nu e în perioada liberă”), deci data nu se scrie.
- **Intrarea într-o comunitate nouă e permisă** dacă: contul are 16+, nu e suspendat, are deja prima intrare, are mai puțin de 2 comunități, nu e deja în zona aceea, zona are grupuri, și e fie în perioada liberă, fie fără schimbare, fie la cel puțin 30 de zile de la ultima.
- **Schimbarea localității contului:** aceeași regulă, în triggerul existent din `profiles` (înlocuiește regula veche „24 de ore libere”). Comunitatea „Acasă” se mută în zona nouă (dacă omul era în ea); dacă zona nouă e chiar a doua lui comunitate, rămâne doar ea. Înainte de prima intrare în Comunitate, localitatea se schimbă liber (nu există încă nicio comunitate și nici acces la mesaje).
- **Prima intrare** (`enter_community()`): la „Intră în grup”, o dată: scrie `community_started_at` și creează comunitatea „Acasă”. Aplicația o cheamă și singură dacă era deja în chat (conturi create după migrare, pe telefoane care intraseră pe versiunea veche).
- **Conturile existente** (migrarea): fiecare profil primește comunitatea „Acasă”, `community_started_at` = data contului (deci regula veche a celor 24 de ore se termină aici, iar conturile mai noi de 7 zile au restul perioadei libere) și `community_changed_at` = vechea `locality_changed_at`. Coloana `locality_changed_at` rămâne, goală și nefolosită, pentru că versiunile vechi ale aplicației o cer în profil.
- **Accesul:** `community_areas()` (zonele contului din token, doar cu 16+ și fără suspendare) înlocuiește `community_area()` în toate regulile: grupuri, mesaje (citire, scriere, Realtime), profilurile din chat, anunțuri, cererea de grup, moderatorii. Suspendarea golește lista, deci se aplică în ambele. `community_area()` rămâne, pentru versiunile vechi, ca zona „Acasă”.
- **Confidențialitatea:** nicio funcție nu întoarce comunitățile altcuiva; `community_profiles` dă tot doar numele scurt și avatarul. Numărul de membri al unei zone numără comunitățile (cu 16+), nu localitățile din profil.
- **Moderatorii locali:** moderează doar zona „Acasă”, cât sunt membri acolo (cu 18+ și fără suspendare). O a doua comunitate nu dă niciun drept de moderare. O cerere de grup pentru altă zonă decât „Acasă” nu poate cere rolul de moderator.
- **Cererea de grup** (regula 10): `request_group(wants_moderator, locality_siruta)` pentru zona „Acasă” (ca până acum) sau pentru o zonă nouă, dacă omul are loc pentru ea; nu consumă schimbarea. După aprobare, intrarea e o intrare obișnuită (consumă, în afara perioadei libere). Răspunsul la o cerere pentru altă zonă apare tot în foaia de răspuns de pe tab.
- **Funcții noi pentru aplicație:** `my_communities()` (comunitățile, zona „Acasă” chiar dacă omul a ieșit din ea, perioada liberă, data ultimei schimbări și data următoarei intrări posibile), `join_community(locality_siruta)`, `leave_community(area_id)`, `search_community_areas(query)` (rezultatele căutării, pe zone, cu grupurile și membrii). `my_community()` primește zona ca parametru opțional.
- **Exportul** primește comunitățile (zona, județul, de când, dacă e „Acasă”) și cele două date; la ștergerea contului, rândurile pleacă prin `on delete cascade`.
- **Testele pgTAP:** fiecare regulă de mai sus, plus scrierile directe în tabel și în coloanele din `profiles`, refuzate.

**14B. Aplicația: domeniul și datele.**
- `CommunityChangeRule` (pură, în `domain/`): perioada liberă, data următoarei schimbări, textele de confirmare; cu teste unitare. Înlocuiește `LocalityChangeRule`.
- `CommunityDirectory.mine()` devine lista de comunități (`MyCommunities`); depozitul de test din memorie aplică aceleași reguli, ca testele de widget să le poată verifica fără server.
- Ultima comunitate deschisă se ține minte în setările Comunității (pe telefon, nu pe server).

**14C. Aplicația: ecranele.**
- Comutatorul pe Comunitate (doar cu două comunități), `role="tablist"`, plus rândul cu județul, membrii și „zonă aproximativă”; subgrupurile și mesajele sunt ale comunității alese.
- Comunitățile tale (`/community/communities`), cu cele trei stări și „Cum funcționează”; „Ieși” cu confirmare.
- A doua comunitate (`/community/second`): căutarea în lista SIRUTA (fără GPS), rezultatele ca radio, nota cu data sau perioada liberă, „Intră în comunitatea din …” sau „Cere un grup pentru …” (fluxul existent `CerereGrup`, pentru zona aleasă).
- Teste: fiecare regulă vizibilă, ținte de 48, text mărit 1,3× la 390 și 320, ro și en; verificare vizuală față de design (test temporar de randare, șters).

**14D.** Un subagent nou, fără acces la implementarea aplicației, primește doar migrarea nouă și `DESIGN-doua-comunitati.md` și caută ocoliri. Repar ce găsește, cu teste, și trec aici ce a găsit.

**14E.** Capturile pentru magazine, de pe emulator (1080 × 2400), cu date de probă fără nume reale, ro și en, într-un test temporar (șters), în `design/magazine/capturi/` și arhiva `capturi-magazine.zip` (ignorată de git).

**Hotărâri pe care le iau singur (varianta mai sigură), cu motivul:**
- **Butonul ⓘ** deschide foaia de până acum („Despre grup”), cu un rând nou, primul, „Comunitățile tale”. Designul spune că ⓘ deschide direct Comunitățile tale, dar foaia ține regulile, persoanele blocate și moderarea, care n-au alt drum. Eticheta lui ⓘ devine „Comunitățile tale și detaliile grupului”, ca în design. De confirmat cu designerul.
- **Fără nicio comunitate** (a ieșit din toate): pe tab, titlul, o explicație scurtă și butonul „Comunitățile tale”. În Comunitățile tale, locul gol al comunității „Acasă” are un card punctat „Intră din nou în …”, ca „Adaugă a doua comunitate”. Nu sunt în design; de confirmat.

### Decizii 14A–14B: ce s-a schimbat față de plan

- **Fără `enter_community()`.** Prima intrare în Comunitate e momentul în care contul primește prima dată categoria de vârstă 16+ (triggerul din `profiles` scrie atunci `community_started_at`). Comunitatea „Acasă” se creează la crearea profilului (trigger nou), deci și conturile create de versiunile vechi ale aplicației o au, fără niciun apel nou. Motivul: o funcție în plus pe care versiunile vechi n-o cheamă ar fi lăsat conturi fără comunitate.
- **Conturile existente:** `community_started_at` = data la care au primit categoria 16+ (`age_group_set_at`), nu data contului; `community_changed_at` = vechea `locality_changed_at`, care apoi se golește. Coloana rămâne (versiunile vechi o cer), fără să mai fie folosită sau exportată.
- **Data ultimei schimbări se scrie doar în afara perioadei libere** (intrare, ieșire, mutarea localității contului într-o altă zonă). O localitate nouă în aceeași zonă nu e o schimbare de comunitate și e liberă oricând.
- **`my_community()` își păstrează forma** (zona, membrii, grupurile), ca versiunile vechi să meargă; primește zona ca parametru opțional. Fără parametru dă zona „Acasă”.
- **Verificarea din aplicație la schimbarea localității** folosește aceeași regulă de 30 de zile și blochează și o localitate din aceeași zonă (serverul o permite). E varianta mai prudentă pe telefon: aplicația nu știe zona localității înainte de a o trimite.
- **Ultima comunitate deschisă și ultima ieșire** („Ai ieșit din Cluj-Napoca pe 25 dec.”) se țin pe telefon, în setările Comunității (schema 7). Serverul ține doar data, ca în regula 9. Dacă ieșirea ținută pe telefon nu e chiar ultima schimbare (alt telefon, schimbarea localității), cardul de așteptare scrie „Ultima schimbare: …”.
- **Răspunsul la o cerere de grup pentru altă localitate** apare în aceeași foaie de pe tab, după cel pentru localitatea contului. Serverul le marchează văzute împreună, deci aplicația le arată pe amândouă înainte să le marcheze.

### 14D: verificarea de securitate (subagent nou, doar cu migrarea și designul)

Subagentul a citit doar `20261229100000_two_communities.sql` și `DESIGN-doua-comunitati.md`. N-a găsit nicio cale spre o a treia comunitate și nicio ocolire a suspendării. Ce a găsit și ce am făcut:

- **F1 (mare, dacă aplicația ar putea scrie datele din `profiles`):** `community_started_at` / `community_changed_at` scrise direct ar ocoli ambele reguli. **Nu se aplică:** din Etapa 5, `profiles` are `revoke all` și drepturi de `update` doar pe coloanele numite (prenume, nume, telefon, localitate, avatar, categoria de vârstă); coloanele noi n-au niciun drept. Testele existente încearcă scrierea și sunt refuzate; am adăugat și verificarea drepturilor (`has_column_privilege`).
- **F2 (mediu, teoretic):** un cont cu 16+ fără `community_started_at` ar avea acces fără reguli. Starea nu apare (profilul se creează fără vârstă, iar `under_16` nu urcă singur), dar am închis-o: accesul cere și prima intrare, iar prima intrare se socotește din categoria de azi (`current_age_group`). Test nou.
- **F3 (mediu, dacă aplicația ar putea șterge și recrea profilul):** **nu se aplică**, fiindcă `authenticated` n-are `insert` sau `delete` pe `profiles`. Am adăugat testul care o verifică.
- **F4 (mic, corectitudine):** la conturile existente, data intrării din migrare era suprascrisă cu ora migrării. Reparat (o dată din trecut se păstrează doar la inserarea din migrare; aplicația nu poate scrie în tabel). Test nou.
- **F5 (mic):** ordinea lacătelor diferea între intrare/ieșire și schimbarea localității, deci două apeluri simultane ale aceluiași cont puteau da „deadlock” (fără stare greșită). Acum toate iau întâi rândul din `profiles`, apoi lacătul contului. Fără test (nu se poate provoca determinist).
- **F6 (mic):** cererea cu rolul de moderator pentru „Acasă” era permisă și după ieșirea din „Acasă”. Acum cere să fie membru acolo. Test nou.
- **F7 (informativ):** numărul de membri al unei zone e vizibil (designul îl arată: „128 de membri”). Într-o zonă foarte mică, schimbarea numărului imediat după ce cineva anunță ceva ar putea trăda a doua lui comunitate. Nu schimb nimic: designul cere numărul exact. De discutat cu designerul dacă sub un prag (ex. 5) arătăm „sub 5 membri”.

Migrarea am modificat-o pe loc: n-a fost aplicată nicăieri în afara serverului local (nici pe forma-dev).

### 14E: capturile pentru magazine

- 14 capturi brute, 1080 × 2400, de pe emulator (Medium Phone API 37, 420 dpi), build `profile`, în `design/magazine/capturi/` (`ro_…` / `en_…`) și în arhiva `capturi-magazine.zip` din rădăcină (ignorată de git). Testul și driverul au fost temporare și sunt șterse.
- Ecranele: 1 Azi, 2 antrenamentul ghidat (seria), **2b „Cum se face”** (exercițiul cu indicațiile; în antrenament, indicațiile sunt pe ecranul deschis din „Cum se face”, așa că am pus amândouă), 3 Planul tău (sala din design, 5 aparate), 4 Progres, 5 Comunitate (Cluj-Napoca „Acasă” și Baia de Criș), 6 scanarea aparatelor (cu aparatul recunoscut).
- Datele: un plan început pe 23 noiembrie, cu 11 antrenamente și greutăți care cresc; ziua e vineri, 18 decembrie. Numele din chat sunt inventate și scurte (Ioana M., Radu T., Mara P.), ca în design. În engleză, conversația e tradusă (în aplicație, mesajele sunt cum le scriu oamenii).
- Bara de stare a telefonului nu apare (e doar ecranul aplicației, cu spațiul ei sus și jos). Se poate adăuga la machete, dacă magazinele sau designerul o cer.

### Raportul Etapei 14 (dimineața de 26.12.2026)

Ramura `etapa-14`, urcată pe `origin`; **nimic unit în `main`**, nimic pe forma-dev, în consolă sau în Google Cloud. Commit-urile: planul și designul, 14A (serverul), 14B (aplicația: domeniul și datele, cu începutul ecranelor), 14C (ecranele), 14D (securitatea), 14E (capturile), apoi verificările finale.

- **Serverul (14A, 14D):** o migrare nouă, `20261229100000_two_communities.sql`. Regulile din design sunt verificate în baza de date: cel mult 2 comunități (și direct în tabel), ieșirea oricând, intrarea într-o comunitate nouă o dată la 30 de zile, 7 zile libere, aceeași regulă la schimbarea localității, suspendarea în ambele comunități, doar data ultimei schimbări, exportul și ștergerea odată cu contul. Ceilalți membri nu văd a doua comunitate a cuiva. Testele pgTAP au acum 103 verificări pentru Etapa 14.
- **Aplicația (14B, 14C):** comutatorul pe Comunitate, Comunitățile tale (două, una, în așteptare), A doua comunitate (căutare în lista SIRUTA, fără GPS), ieșirea cu confirmare, cererea de grup pentru altă localitate, tabul fără nicio comunitate. Toate textele sunt în ro și en. Am comparat ecranele cu designul printr-un test temporar de randare, șters apoi.
- **Securitatea (14D):** 7 constatări. Două nu se aplică, pentru că drepturile pe `profiles` erau deja corecte; am adăugat teste care o confirmă. Patru sunt reparate, iar trei dintre reparații au teste noi; ordinea lacătelor nu se poate testa determinist. Una rămâne de discutat cu designerul (detalii mai sus, la 14D).
- **Capturile (14E):** 14 capturi PNG, 1080 × 2400, în `design/magazine/capturi/` și în `capturi-magazine.zip`.
- **Verificările finale:**
  - `flutter analyze` fără probleme;
  - `flutter test`: 1738 trec;
  - pgTAP: 744 în 19 fișiere, toate trec pe o bază proaspătă. După scripturile e2e, datele lăsate de ele fac să pice o verificare de numărare, deci pgTAP se rulează după `db reset`;
  - Deno: 37 trec;
  - Python: 45 trec;
  - e2e pe serverul local: 9 din 9 scripturi trec. `community.mjs` e actualizat la regula nouă și verifică acum și `my_communities` și `join_community`;
  - fluxurile pe emulator (`flows_test`, profile): 89 trec, 1 sărit;
  - APK-ul debug e construit.
- **Ce rămâne:** e în `TODO.md`: confirmările de la designer și aplicarea migrării pe forma-dev după unire.

### Răspunsurile de dinaintea unirii (26.12.2026)

- **Numărul de membri:** sub 10 membri, serverul nu mai trimite numărul exact. Asta e constatarea F7 din 14D. Modificarea e făcută în aceeași migrare, `20261229100000`, care nu era încă pe forma-dev:
  - `private.area_summary` întoarce `members: null` și `members_under: 10`;
  - `search_community_areas` are coloanele `members` (null sub 10) și `members_under`;
  - pragul e definit într-un singur loc, `private.few_members()`, iar numărătoarea în `private.member_count`, care nu se poate chema din aplicație;
  - testele pgTAP confirmă că, în zonele mici, numărul exact nu se citește nici prin `my_communities`, nici prin `my_community`, nici prin căutare, nici chemând direct funcțiile private, și că de la 10 membri în sus se vede numărul exact.

  În aplicație, `members` e acum nullable, iar textul afișat e „sub 10 membri” / „under 10 members”.
- **ⓘ și tabul fără nicio comunitate:** confirmate așa cum sunt.
- **pgTAP după e2e:** am adăugat `npm run test:db` (`supabase db reset --local && supabase test db`), trecut și în README.
- **Verificările de dinaintea unirii:**
  - `flutter analyze` fără probleme;
  - `flutter test`: 1740 trec;
  - pgTAP (`npm run test:db`, rulat după e2e): 751 în 19 fișiere, toate trec;
  - Deno: 37 trec;
  - Python: OK;
  - e2e: 9 din 9 scripturi trec;
  - fluxurile pe emulator: 89 trec, 1 sărit.
- **forma-dev:** dry-run-ul a arătat doar `20261229100000_two_communities.sql`, deci am aplicat-o. Am verificat apoi prin citire, cu o interogare doar de citire:
  - lista migrărilor e la fel local și pe server;
  - pe `community_memberships`: RLS pornit, niciun drept direct pentru `anon` sau `authenticated`; există cheia primară și cele două chei străine, plus triggerele de limită și de imutabilitate;
  - pe `profiles`: triggerul pentru „Acasă”; `community_started_at` și `community_changed_at` nu se pot modifica din aplicație;
  - funcțiile publice sunt `security definer`, cu `search_path` gol, pentru `authenticated`, nu pentru `anon`;
  - `private.area_summary`, `private.member_count` și `private.few_members` nu se pot chema din aplicație;
  - regulile noi sunt în corpul funcțiilor: prima intrare cerută, „sub 10”, `members_under`, `moderator_requires_home`.

## Corecturi după Etapa 14 (26.12.2026, ramura `corectii-capturi`)

- **„CORP ÎNTREG · 3 ZILE” se citea „CORPÎNTREG”.** Am verificat cele trei ipoteze pe rând:
  - textul nu e lipit: în ARB și pe ecran sunt spații obișnuite, U+0020;
  - niciun spațiu neîntreruptibil nu s-a pierdut;
  - nu e o rupere de rând: titlul stă pe un singur rând.

  Cauza e fontul. Archivo are o pereche de kerning „P” + spațiu de −0,05 em, iar la wdth 68 spațiul are doar 0,125 em. După „P” rămân deci 2,55 px în loc de 4,25 px, la 34 px. Celelalte litere au kerning cu spațiul cel mult −0,022 em (F, K, Y). Randarea designului (`Planul generat.png`) are același defect.

  Corectura: titlurile display (toate cele 14 stiluri, Archivo condensat 850, MAJUSCULE) primesc +0,05 em între cuvinte (`AppTypography.displayWordSpacingEm`). Kerningul literelor rămâne cel din design. Testul `test/core/display_word_spacing_test.dart` măsoară cu fonturile reale, pentru fiecare stil, atât cauza, cât și corectura. Testul fluxului de onboarding verifică titlul din „Planul tău”: spațiile sunt U+0020, stă pe un rând și are spațiul în plus. Fără corectură, ambele teste pică.
- **Capturile „Cum se face” (ro_2b, en_2b), refăcute.** În 14E ecranul exercițiului nu se deschisese, iar testul pornea oricum cu animațiile reduse, deci cu playerul oprit la start. Capturile noi arată „Împins umeri cu gantere” (05 / 06, vineri) cu playerul pornit și sunt făcute la t ≈ 1,40 s din bucla de 3 s:
  - jumătatea repetării: inelul de tempo e la ~47 %, faza „JOS”;
  - manechinul coboară, cu brațele aproape întinse, iar mușchii sunt luminați;
  - se vede indicația „BRAȚE APROAPE VERTICALE”.

  Ce s-a schimbat la rulare:
  - am folosit `timeDilation` 20 și cadrele `fullyLive`, ca momentul capturii să fie precis;
  - emulatorul cădea (cod 139) cu randarea software (SwiftShader / lavapipe) imediat ce apărea playerul, așa că l-am pornit cu `-gpu host`.

  Capturile au 1080 × 2400 și sunt și în `capturi-cum-se-face.zip`, ignorată de git. `capturi-magazine.zip` are încă vechile 2b. Testul de capturi a fost temporar.

## Corecturi: încălzirea și echipamentul din profil (28.12.2026, ramura `corectii-incalzire`)

**Problema de pe telefon:** încălzirea propunea bicicletă, deși profilul nu o are.

**Cauza.** Codul presupunea că orice profil „Sală” are bicicletă, fără să se uite la echipament. Textul spunea „pe bicicletă sau mers alert”; „alergare pe bandă” nu apare nicăieri în aplicație, dar „mers alert”, într-o sală, se citește ca bandă.

**Decizii**
- **Cardio-ul din încălzire** (`WarmupPlanner`, `plan/domain/warmup.dart`): bicicleta apare doar dacă e în echipamentul planului, în Sală și în Acasă. E singurul aparat de cardio dintre cele 21 de tipuri. Fără ea, în ordine: mers pe loc cu genunchii sus (implicit), pași laterali cu brațele sus, mers pe loc.
- **Rotirile de brațe și de șolduri și genuflexiunile ușoare** erau deja pașii 2–4 ai încălzirii și rămân. De aceea nu apar ca variante de cardio.
- **Durata:** varianta fără aparat are acum 3 minute, ca bicicleta (înainte, 1 minut).
- **Fără sărituri:** nicio variantă nu are sărituri, nici în Acasă, nici în Sală. Un test verifică asta pentru Acasă.
- **Durerile:** variantele care solicită zona marcată nu se propun (genunchi și șold la genunchii sus, umăr la pașii laterali). Mersul pe loc rămâne mereu. Zonele sunt propuse de noi, de verificat de antrenor. Pașii 2–4 nu țin cont de dureri, ca până acum.
- **Variantele nu sunt în `ExerciseCatalog`:** nu au serii, greutăți, clip sau istoric, iar un id nou ar fi cerut o migrare. Au ghid propriu ro/en (trei pași și greșeala frecventă), marcat în `app_ro.arb` pentru antrenor.
- **„Altă variantă”:** o pastilă sub titlul încălzirii deschide o foaie din componentele de la Înlocuire, cu varianta de acum bifată și ghidul celei alese. Alegerea ține doar pentru antrenamentul de acum și nu se salvează: după ieșire și reluare, încălzirea revine la varianta implicită.
- **Încălzirea specifică:** aplicația nu are serii ușoare înainte de primul exercițiu, doar setul de test (la „Nu știu încă”). N-am schimbat nimic aici. (Adăugată apoi, la cererea ta: „Seria de încălzire”, mai jos.)
- **Planurile salvate** se corectează singure, fiindcă planul se reface din răspunsuri.

**Lista locurilor verificate**

| Loc | Putea propune echipament absent? | Ce am făcut |
|---|---|---|
| Generatorul de plan: exercițiile, Forța, zilele de mobilitate | Nu | Test general |
| Generatorul de plan: încălzirea | **Da:** bicicletă în orice profil „Sală” | Reparat |
| Antrenamentul în plus: exercițiile și „Altă variantă” | Nu | Test general |
| Antrenamentul în plus: încălzirea | **Da:** la fel | Reparat |
| Antrenamentul în plus reluat la încălzire | **Da:** bicicletă în orice profil, și Acasă | Reparat, cu test |
| Recuperarea: mobilitatea | Nu | Test general |
| Recuperarea: cardio-ul ușor | **Da:** bicicletă în orice profil „Sală” | Reparat; textul e „Mers alert, afară sau pe loc”, iar iconița de bicicletă apare doar cu bicicleta |
| `ReplacementFinder` | Nu | Test general |
| Înlocuirile salvate (`PlanReplacements`) | Doar teoretic, dacă se schimbă cerințele din catalog | Înlocuirea fără aparatul cerut nu se aplică; test |
| Antrenamentul rămas deschis când planul primește alt echipament („Refă planul”, planul adus din cont) | **Da:** „Continuă” păstra exercițiile vechi | Se încheie dacă mai are exerciții imposibile; seriile făcute rămân în istoric; teste |
| Ghidurile: ramat cu o mână, extensii triceps cu gantera | **Da:** cereau bancă, deși exercițiul cere doar gantere | „pe bancă, pe un scaun stabil sau pe genunchi”; „sprijinit pe o mână” în loc de „pe bancă” |
| Ghidul: flexii cu bara | **Da:** cerea bara EZ și celor cu bară dreaptă | Textul e valabil pentru ambele |
| Numele aparatului (Plan, Exercițiu, Înlocuire, Forță) | **Da:** „Scripete cu cablu” la cine are doar scripete de perete, „Gantere” la cele reglabile | Apare aparatul din profil |

Testul general, `test/features/equipment_only_from_profile_test.dart`, trece prin 45 de seturi de echipament: nimic, fiecare aparat singur, toate fără câte unul, sala din design, toate.

**Verificările finale (28.12.2026):**
- `flutter analyze` fără probleme;
- `flutter test`: 1768 trec;
- fluxurile pe emulator (`flows_test`, profile): 89 trec, 1 sărit. La prima încercare emulatorul s-a blocat la instalare, înainte de teste; după repornire au trecut. Fluxurile nu deschid foaia „Altă variantă”: ea e verificată doar de testele de widget și de o randare temporară;
- pgTAP, Deno și e2e nu le-am rulat: serverul nu s-a schimbat.

### Seria de încălzire la primul exercițiu cu greutate (28.12.2026)

Regula ta: o serie de 8 repetări la ~50% din greutatea de lucru, care se poate sări și nu se numără la serii, volum sau recorduri. Codul e în `WarmupSet` (`workout/domain/warmup_set.dart`) și `GuidedWorkout`. Ce am hotărât eu:
- **Primul exercițiu cu greutate** e primul la care ajungi, nu neapărat primul din listă (ex. „Începe seria” de la exercițiul 3). Doar o serie pe antrenament.
- **Setul de test:** dacă un exercițiu din antrenament are set de test, nu apare nicio serie de încălzire în tot antrenamentul.
- **Minimul aparatului:** catalogul nu are greutăți minime. Am folosit un pas al aparatului (2,5 kg; 5 kg la presa de picioare; 2 kg la gantere), iar la bară, bara goală: 20 kg, 10 kg la bara EZ.
- **Fără ceva mai ușor:** dacă greutatea de lucru nu e peste minim (ex. bara goală), seria nu apare.
- **Rotunjirea** e cea din restul aplicației, la cel mai apropiat pas (la jumătate, în sus). La greutăți mici, procentul real poate trece de 50% (6 kg → 4 kg).
- **După ea** vine pauza obișnuită de 90 s, care se poate sări. Greutatea și repetările se pot schimba cu − / +, fără efect asupra seriilor de lucru.
- **Nu se salvează deloc**, deci nu poate ajunge în istoric, sincronizare sau progresie. Dacă ieși după ea, înainte de prima serie de lucru cu greutate, la reluare apare din nou.

**Verificări:** `flutter analyze` fără probleme; 1779 de teste trec; fluxurile pe emulator (build profile): 89 trec, 1 sărit. Unirea în `main`, cu tag `v0.14.2`, e aprobată de tine; nimic pe forma-dev.

**Capturile „Planul tău”** (`ro_3`, `en_3`), refăcute după unire: 1080 × 2400, de pe emulator, build profile, cu sala din design (5 aparate, fără bicicletă). Sunt și în `capturi-plan.zip`, ignorată de git; `capturi-magazine.zip` le are încă pe cele vechi. Testul de capturi a fost temporar.

## Imaginile aparatelor și banda de alergat (31.12.2026, ramura `imagini-aparate`)

Pornită din `main`, după `design/DESIGN-imagini-aparate.md`. Fără unire în `main`, nimic pe forma-dev.

**Sub-pași:** 1 tipul nou în catalog, prompt și alegerea manuală; 2 încălzirea pe bandă; 3 imaginile și miniaturile; 4 foaia cu imaginea mare; 5 documentele și verificările.

**Ecranele de design:** în `design/screens/` erau versiunile vechi, iar `AparatDetaliu` lipsea. Cele trei din folderul dezarhivat `forma-imagini-aparate (1)/` le-am copiat acolo. Arhiva, folderul ei și `design/forma-doua-comunitati/` nu sunt în git; nu le-am șters.

### Imaginile și miniaturile

- **Fișierele** sunt în `assets/equipment/` (21, în total ~200 KB), copii identice ale celor din design; un test le compară. Rămâne valabil și fără internet.
- **Rezerva:** `aparat_ramat` nu are imagine, deci apare iconița pe pătratul de 40, centrată în locul de 56, ca numele să rămână aliniate. La fel dacă o imagine nu se poate citi.
- **„Refă planul”** n-are listă proprie: trece prin Scanare și Echipament, care au miniaturile. Le are și „Adaugă manual” din Echipament.
- **Banda de jos din Scanare** (pătrate de 48 pe fundal închis) păstrează iconițele: designul nu o pomenește, iar imaginile au fundal crem.
- **Tot rândul adaugă aparatul**, ca până acum (13C), în afară de miniatură. În design doar „+” e buton.
- **La 320 × 568** se văd 4 rânduri întregi și jumătate din al cincilea (erau 5): rândurile au 68, nu 60.
- **Rândurile cresc cu textul:** aparatul nesigur din Echipament depășea rândul cu 12 px la text 1,3×. Acum `ListRow` are înălțime minimă, nu fixă, iar întrebarea („bară dreaptă sau EZ?”) se vede întreagă, pe câte rânduri cere.

### Foaia cu imaginea mare

- **„Am acest aparat”**: în alegerea manuală și în „Adaugă manual” alege aparatul, ca atingerea rândului. În Echipament confirmă un aparat nesigur; la unul deja confirmat doar închide foaia.
- **„Nu e acesta”**: în liste te întoarce la listă. În Echipament nu șterge nimic singur, ci deschide „Ce aparat e?”, cu variantele și „Nu am acest aparat”.
- **Butoanele** stau unul sub altul când textele nu încap alăturate (la 320 sau cu text mărit), cu „Am acest aparat” primul.
- **Ecranele joase:** imaginea și titlul se micșorează, ca „Cum îl recunoști” să se vadă fără derulare (la text 1×).
- **Butonul Închide** stă deasupra imaginii. În design imaginea urcă 8 px sub el și i-ar acoperi marginea.
- **Locul** („La sală · …”) l-am împărțit eu: cele 8 aparate mari „La sală”; scripetele de perete și atașamentul de bancă „Acasă”; restul „La sală sau acasă”.
- **Textele:** doar cel de la presa de piept vine din design. Celelalte 21, plus toate cele în engleză, sunt scrise de mine după imagini și marcate pentru antrenor în `app_ro.arb`. Descrierile imaginilor, pentru cititorul de ecran, sunt tot ale mele.

### Banda de alergat

- **Id-ul** e `treadmill`, ultimul din catalog. În „Nu sunt sigur” e singură în familia ei.
- **Promptul s-a schimbat** (o linie nouă), deci și amprenta lui din `equipment_recognition_cases.json`. O măsurătoare făcută înainte nu mai e pe același prompt. Funcția rămâne nepublicată. În teste, „tip necunoscut” e acum `rowingMachine`.
- **Încălzirea:** „3 minute de mers alert pe bandă, fără să alergi”, doar dacă banda e în profil. Cu bicicletă și bandă, bicicleta rămâne prima, iar banda e în „Altă variantă”.
- **Durerile:** nu e propusă la dureri de șold, genunchi sau gleznă. Bicicleta nu are nicio restricție, dar mersul alert e pe picioare; varianta mai sigură, de verificat de antrenor.
- **Ghidul** cere cheia de siguranță prinsă de haine, viteza cea mai mică la pornire și coborârea doar cu banda oprită.
- **Cardio-ul ușor de recuperare** rămâne „Mers alert, afară sau pe loc” și cu bandă în profil: designul cere banda doar la încălzire.

### Verificările (31.12.2026)

- `flutter analyze` fără probleme; `flutter test`: 1813 trec (150 de fișiere);
- fluxurile pe emulator (`flows_test`, build profile): 97 trec, 1 sărit. Au intrat și testele foii cu imaginea mare, plus decodarea celor 21 de imagini din APK;
- `tool/vision_eval`: 45 de teste; funcțiile (Deno): 37, plus lint. Toate fără apeluri spre Google;
- pgTAP și e2e nu le-am rulat: nu s-a schimbat nicio migrare;
- comparat cu designul pe randări: 390 (ro), 320 (ro) și 320 cu text 1,3× (en).

### Completarea: ramatul, banca de împins și banca pentru abdomene (31.12.2026)

După `design/DESIGN-imagini-aparate-2.md`, pe aceeași ramură. **Sub-pași:** 6 ramatul; 7 cele două tipuri noi; 8 exercițiile; 9 documentele și verificările.

- **Imaginea băncii de împins** era salvată peste `presa_piept.webp` (presa de piept arăta o bancă cu bară), iar `banca_impins.webp` lipsea. Am mutat-o la numele ei și am readus presa de piept din git.
- **Rezerva cu iconiță** rămâne pentru orice imagine care nu se poate citi, deși acum toate cele 24 de tipuri au imagine. Testele o verifică la fiecare tip.
- **Ramatul:** „Cu sprijin la piept”, fără „șezând”; în engleză numele e „Chest-supported row” (era „Seated row machine”). Poziția din player e „în picioare”. Promptul de recunoaștere acceptă și modelele cu scaun, fiindcă în săli există amândouă.
- **Id-urile:** `benchPressStation` și `sitUpBench`, ultimele din catalog. Banca cu suport intră în familia băncilor la „Nu sunt sigur” și „Ce aparat e?”; banca pentru abdomene e singură în familia ei.
- **Iconița băncii pentru abdomene** are perna cu linia mai groasă (3,6). `AppIconData` nu știa două grosimi în aceeași iconiță; acum știe (`IconStroke`).
- **Împinsul la piept cu bara** cere bară dreaptă și ori banca cu suport, ori o bancă și un rack. Fără bară în profil nu apare.
- **Banca cu suport nu deblochează altceva:** nu ține loc de rack la genuflexiuni (n-are brațe de siguranță) și nici de bancă plată la gantere, ridicări de bazin sau extensii (stâlpii sunt la capăt). Varianta mai sigură; cine are și o bancă obișnuită o adaugă separat.
- **Recomandarea cu cineva alături** e în pasul 3 al ghidului și apare la toți, și la cei cu rack: ghidul e unul singur, iar sfatul nu strică.
- **Exercițiile pentru abdomen:** 3 × 10, fără greutate, evitate la dureri de zonă lombară sau de șold. Stau ultimele în locul abdomenului, ca exercițiile de la pasul 14E: primul plan rămâne cu plank și dead bug, iar ele apar la „Generează alt plan”, la înlocuiri și la „Altă variantă”.
- **Numele lungi** se taie la 320 px („Bancă cu suport pentr…”), ca în design (un rând, cu „…”); foaia cu imaginea și cititorul de ecran le dau întregi. Pe două rânduri s-ar vedea tot numele, dar rândul ar crește la 70. L-am lăsat ca în design; de hotărât în TODO.
- **Sacul de box** nu era în „Idei pentru versiuni viitoare”, deși designul spune că e; l-am trecut acolo.
- **Serverul:** nicio migrare. Catalogul de pe server ține doar corecturi, iar exercițiile noi n-au niciuna.

Verificările completării (31.12.2026):

- `flutter analyze` fără probleme; `flutter test`: 1829 trec (151 de fișiere), rulate pe rând, în 6 grupe, cu `--concurrency=2`;
- `flutter build apk --debug` reușit; cele 24 de imagini sunt în APK;
- `tool/vision_eval`: 45 de teste; funcțiile (Deno): 37, plus lint. Toate fără apeluri spre Google;
- randări comparate cu designul la 390 (ro), 320 (ro) și 320 cu text 1,3× (en);
- fluxurile pe emulator, rulate pe 01.01.2027, înainte de unire (`flows_test`, build profile, API 37): 109 trec, 1 sărit. Acoperă decodarea celor 24 de imagini din APK (și ramatul) și alegerea celor două bănci. Testele exercițiilor de pe bănci (`bench_station_exercises_test.dart`, 10) nu erau în fluxuri; le-am adăugat.
- avertismentul Kotlin de la `cryptography_flutter`: în TODO, cu ce spune documentația Flutter.

## Nutriția, faza 1 (01.01.2027, ramura `nutritie`)

Pornită din `main` (v0.15.0), după `design/DESIGN-nutritie.md`. Unită în `main` ca v0.16.0 pe 02.01.2027, cu aprobarea ta.

**Sub-pași** (6–9, după răspunsurile tale: setul de alimente, gramele, ștergerea, textul acordului): 1 calculul; 2 modelul alimentelor, jurnalul și salvarea pe telefon; 3 ecranele; 4 contul, exportul și ștergerea; 5 scriptul alimentelor, sursele și documentele.

### Calculul și limitele

- **Cifrele din ecrane nu ies exact din formulă:** menținerea e 2 460 (în ecran 2 450), creșterea 2 710 (în ecran 2 700). Am urmat formula din fișier.
- **Rotunjirea la 10 kcal** nu trece niciodată sub metabolismul de repaus sau sub menținere − 500; acolo rotunjește în sus.
- **Ritmul** apare ca interval („+0,2–0,3 kg”), nu ca o singură cifră.
- **Vârsta** nu se completează din profil: Forma ține doar categoria. Se salvează vârsta scrisă și data ei, apoi crește singură cu anii întregi trecuți.
- **Sub 18 ani:** ajunge ca una dintre surse să spună asta, vârsta scrisă aici sau categoria de la Comunitate. Atunci rămâne doar Menținere. Dacă și indicele e sub 18,5, apare nota despre vârstă.
- **Un scop care nu mai e permis** (greutatea a scăzut, de exemplu) trece pe Menținere, cu o notă pe Scop, pe Azi și în jurnal.

### Ecranele

- **Activitatea zilnică nu e aleasă dinainte** prima dată (în design pare aleasă una): altfel mulți ar lăsa-o greșită.
- **„Nu specific”** apare doar dacă planul are sexul nespecificat; atunci, sau cu text mărit, sexul trece pe rândul lui.
- **Scopurile indisponibile** au textul `text3`, nu griul din design (#6B6E75), care avea contrast de 3,95:1.
- **Profil › Nutriție:** prima atingere deschide configurarea; după aceea, o foaie cu comutatorul, „Datele și ținta” și „Jurnalul zilei”. Rândul apare doar cu un plan, fiindcă ținta folosește antrenamentele din plan.
- **Oprită:** dispar cardul de pe Azi, jurnalul și adresele lor; datele rămân. Cu acordul dat, și comutatorul se sincronizează, deci se oprește pe ambele telefoane.
- **Masa propusă** la „Adaugă masa” vine din ora telefonului (4–11 mic dejun, 11–16 prânz, 18–23 cină, altfel gustări) și se poate schimba în foaie. De la „+” al unei mese, masa e deja aleasă.
- **Ordinea meselor** e cea din fișier: Mic dejun, Prânz, Cină, Gustări.
- **Peste țintă:** text neutru, fără roșu și fără avertisment.
- **Ziua trecută își păstrează ținta;** ziua de azi o folosește pe cea de acum. Fiecare aliment ține minte caloriile de când a fost adăugat, deci un set nou nu schimbă trecutul.
- **Cel mult 2 000 g** la o singură adăugare. Un aliment care nu mai e în set se poate muta sau șterge, nu recalcula.
- **Fișierele stricate** de nutriție pornesc de la zero, fără mesajul „Nu am putut citi…” de pe Azi, care vorbește despre plan și istoric.

### Datele

- **Pe telefon:** două fișiere, în afara copiei din cloud a telefonului Android.
- **În cont:** datele și scopul sunt documentul `nutrition` din `health_documents`; jurnalul, câte un rând pe zi în `nutrition_days`. Aceeași regulă ca la plan: `health_sync_allowed()`, pentru versiunea în vigoare a textului. Un „nu” șterge copia, un „da” vechi o lasă, dar o închide.
- **Două telefoane:** la date și scop câștigă ultima salvare; jurnalul se unește aliment cu aliment, iar ce s-a șters pe unul nu revine de pe celălalt. Nutriția nu așteaptă alegerea din „Ai două planuri”.
- **Textul acordului s-a schimbat:** numește acum și datele de nutriție. Fără asta, acordul n-ar fi acoperit jurnalul alimentar. Versiunea nouă a documentului e în LANSARE.md §3 și în TODO; eu n-am publicat nimic.
- **Un server fără migrare** (forma-dev, azi) nu strică sincronizarea: planul și antrenamentele merg, nutriția rămâne pe telefon.
- **Ștergerea de pe telefon** (deconectare cu ștergere, alt cont, contul șters) ia și nutriția, chiar dacă o sincronizare e în curs.
- **Statisticile** nu primesc niciun eveniment despre nutriție.
- **Foaia „Ștergi datele de antrenament…”:** textul mai lung nu mai încăpea la 320 px cu text 1,3×, așa că derulează odată cu restul foii.

### Alimentele

- **Două surse USDA:** SR Legacy pentru alimentele simple, FNDDS pentru mâncărurile gătite. Lista aleasă are 281 de alimente, în `tool/foods/foods.txt`.
- **Setul e construit** (`assets/data/foods.json`, 48 KB). La prima rulare pe fișierele USDA, scriptul a refuzat 59 de intrări, corectate numai după ele:
  - 40 erau doar gramaje sau semnul „~”, puse acum exact ca în USDA (ex. porumbul 103 g, măslina neagră 4,4 g, crenvurștul 49 g);
  - 18 aveau altă descriere în USDA. Unde descrierea nu e același lucru, s-a schimbat și numele din aplicație: supele nu mai sunt „de casă”, salata de cartofi e „cu ou și maioneză”, wrap-ul e cel „cu pui la grătar; fast-food”;
  - **Carbonara** nu există în USDA; în loc e „Paste cu sos de smântână”, sub numele ei adevărat;
  - **Musli** nu există în aceste fișiere, deci a ieșit din listă;
  - **Cacaua** era refuzată pe nedrept: USDA dă 228 kcal, cu factori de calorii proprii ei. Scriptul citește acum factorii din fișier și acceptă valoarea doar dacă se potrivește cu ei.
- **Schimbate și din cele acceptate**, unde USDA are ceva mai potrivit: mămăliga „fără grăsime” (58 kcal), ardeii umpluți „cu carne și orez”, plus bucata la sarma, clătită, cheeseburger și ciocănel de pui.
- **Verificarea caloriilor,** în afară de factorii proprii de mai sus: între 4P + 9G + 4 × (carbohidrați − fibre) și 4P + 9G + 4 × carbohidrați, cu 12% toleranță (cel puțin 12 kcal). USDA socotește fibrele mai puțin de 4 kcal, deci formula simplă ar respinge legumele și tărâțele.
- **Unitățile:** gramele trebuie să fie în USDA; cele socotite de noi sunt marcate cu „~” (ex. lingura de iaurt grecesc).
- **Fără băuturi alcoolice:** aplicația e folosită și sub 18 ani.
- **Fără înlocuiri:** telemeaua, cașul sau urda nu apar sub numele altei brânze. USDA nu le are, iar o valoare apropiată ar părea exactă.

### Hotărârile tale (01.01.2027) și ce am ales eu unde nu spuneau

- **Formula are dreptate** față de cifrele din design. Codul rămâne cum e.
- **Gramele se scriu direct:** la „grame”, între − și + e mereu câmpul (nu apare abia la atingere), ca să se vadă că se poate scrie. Numere întregi, 1–2000; în afara lor, eroarea stă sub câmp și nu se adaugă nimic. − / + merg tot din 10 în 10, pe zeci întregi: 247 → 250 sau 240. Bucățile, feliile și lingurile rămân doar cu − / +.
- **„Șterge datele de nutriție”** e în foaia de la Profil › Nutriție, și cu nutriția oprită.
  - **Întâi contul, apoi telefonul.** Dacă datele au fost sincronizate și serverul nu răspunde, nu se șterge nimic și foaia spune de ce. Altfel, copia din cont le-ar aduce înapoi.
  - **Se șterg și de pe celelalte telefoane ale contului,** la următoarea sincronizare; altfel un alt telefon le-ar trimite înapoi. Pentru asta serverul ține minte doar momentul ștergerii. Foaia o spune înainte de confirmare.
  - **Merge și fără acordul în vigoare:** a șterge nu cere acord.
  - **Ieșit din cont:** se șterg de pe telefon, iar foaia spune că în cont rămâne copia până intri în el.
  - **Un telefon care n-a mai sincronizat nutriția cu acel cont** își păstrează datele lui.
  - **Rămâne un caz rar:** dacă alt telefon trimite date chiar în secunda ștergerii, ele pot rămâne în cont; a doua ștergere le ia.
- **Textul acordului, versiunea `test-2`:** `tool/legal/forma_dev_health_data_test2.sql`, cu adresa fixată pe commit-ul pasului 8. Rulat de probă pe serverul local, apoi de tine pe forma-dev.
- **Migrarea `20270101100000_nutrition` pe forma-dev (02.01.2027):** dry-run-ul a arătat doar migrarea asta, fără seed și fără roluri; aplicată cu aprobarea ta, doar pentru ea. Verificat prin citire, înainte și după:
  - `nutrition_days` și `nutrition_deletions` au RLS activ, cu politicile din migrare; fără cont nu există niciun drept pe ele;
  - codul celor trei funcții e identic cu cel din migrare; în afară de ce e în ea, nicio politică, funcție, constrângere sau tabel nu s-a schimbat.

Verificările finale ale pașilor 6–9 (01–02.01.2027):

- `flutter analyze` fără probleme; `flutter test`: 1964 trec, niciunul sărit, în două procese, fără emulator;
- scriptul alimentelor 16 teste, funcțiile Supabase 37, măsurătoarea 45; pgTAP 789 și cap-coadă 9 din 9, pe serverul local;
- apoi fluxurile pe emulator, cu setul de alimente și nutriția: trec toate; unul e sărit pe telefon intenționat (cere cadre cu aplicația în fundal), dar rulează în `flutter test`;
- proba pe telefon, cu sincronizare pe forma-dev: trecută (02.01.2027, făcută de utilizator).

**Versiunea (02.01.2027):** `pubspec.yaml` trece de la `1.0.0+1` (neschimbat până acum) la `0.16.0+2`, ca etichetele din git. Numele scade, dar Android se uită la numărul de build, care crește, deci actualizarea merge peste versiunea instalată. De la acum, numărul de build crește la fiecare versiune instalată.

Verificările de dinaintea setului de alimente (01.01.2027, fără emulator):

- `flutter analyze` fără probleme; `flutter test`: 1941 trec, 1 sărit (fișierul `assets/data/foods.json`, care nu e construit încă), rulate în două procese;
- pe serverul local: 776 de teste pgTAP și cele 9 scripturi cap-coadă;
- scriptul alimentelor: 15 teste, cu arhive mici făcute în test, nu cu fișierele USDA; `tool/vision_eval` și cele 37 de teste ale funcțiilor;
- nerulate: build-ul APK, fluxurile pe emulator, proba pe telefon.

## Întrebări

- ~~**Pasul 11: legătura spre grupul cel mai apropiat** din `CerereGrup` și `CerereTrimisa`~~. Ai răspuns pe 23.12.2026: fără legătură. Fiecare vede doar grupurile zonei lui, fără excepții. Linkul din design e depășit; notat în `design/DESIGN-etapa5.md`.

- ~~**Pasul 8: ce facem când pe același telefon intră alt cont?**~~ Ai răspuns pe 22.12.2026; vezi „Pasul 8, completare”.
- ~~**Pasul 6: pot șterge `tab_placeholder_screen.dart`?**~~ Da; șters (și textul `tabPlaceholderBody`).

## Rezumat pasul 9 (22.12.2026, lucru autonom)

**Terminat** (fiecare parte: `flutter analyze` curat, teste Flutter și SQL verzi, commit și push pe `etapa-5`; **nimic în cloud**, nimic pe `main`):

- **A** (`40a62b9`), serverul:
  - `delete_my_account()` scrie în jurnal doar „cont șters” și ora, fără id și fără email;
  - `export_my_data()` întoarce doar datele celui care o apelează;
  - 24 de teste pgTAP noi.
- **B** (`3e68812`), ecranul „Șterge contul”:
  - ce se șterge și ce rămâne;
  - bifa „Șterge și datele de pe acest telefon”, nebifată implicit, cu numărul de antrenamente și de poze și avertismentul despre poze;
  - nota despre calendar;
  - confirmarea cu „ȘTERGE” sau cu parola;
  - întâi serverul, abia apoi calendarul și telefonul.
- **C** (`a25d095`), „Exportă datele mele”:
  - Profil › Confidențialitate, plus linkul de pe „Șterge contul”;
  - fișierul `forma-export-AAAA-LL-ZZ.json`, cu secțiunile „din cont” și „de pe telefon”, fără poze;
  - salvarea prin „Salvează ca” al sistemului (`file_picker`).
- **D** (`2d389ee`), verificarea: 963 de teste Flutter, 142 de teste pgTAP și 23 de verificări REST pe serverul local, toate verzi.
- **„Plan pas 10”** e mai sus. Nu l-am implementat.
- Serverul local e oprit.

**De testat pe telefon** (Android, cu serverul local sau după migrare):

1. **„Șterge contul” fără bifă**:
   - contul dispare;
   - ajungi în Profil fără cont;
   - planul, istoricul și pozele rămân;
   - evenimentele Forma dispar din calendar, dacă sincronizarea era pornită.
2. **„Șterge contul” cu bifă**: ajungi la Bun venit, iar planul, istoricul, pozele și evenimentele din calendar dispar.
3. **„Confirm cu parola”**: cu parola greșită nu se șterge nimic.
4. **Fără internet**: apare eroarea și pe telefon nu se schimbă nimic, nici calendarul.
5. **„Exportă datele mele”**:
   - se deschide dialogul de salvare de pe Android;
   - fișierul ajunge unde alegi și se deschide într-un editor de text;
   - diacriticele se văd corect;
   - nu conține poze.
6. **Calendarul fără acces** (accesul retras din Setări înainte de ștergere): contul se șterge, apoi apare mesajul „Șterge-le din aplicația Calendar”.

**De aprobat:**

1. **Migrarea `20261222170000_account_deletion_log_and_export.sql` pe forma-dev.** Nu am aplicat-o. Comanda, după aprobare: `npx supabase db push --remote --dry-run`, apoi `npx supabase db push --remote`. Altfel, ștergerea și exportul din aplicație nu merg pe forma-dev: exportul dă eroare, iar ștergerea merge doar fără rândul din jurnal.
2. **Ordinea la ștergere: întâi serverul, apoi calendarul** (în plan era invers). Motivul: dacă serverul refuză, pe telefon nu se schimbă nimic.
3. **Pachetul `file_picker` 13.6.3**: pe Android nu adaugă permisiuni, doar `<queries>`; pe iOS e de verificat pe Mac (în TODO).
4. **Politica de confidențialitate**:
   - jurnalul de administrare păstrează doar faptul că un cont a fost șters și când;
   - intrările mai vechi „rol dat / luat” ale moderatorilor rămân cu un id fără nume;
   - mesajele raportate: cel mult 90 de zile.
5. **Întrebările pentru pasul 10** (secțiunea „Plan pas 10”).

**Răspunsul tău (22.12.2026):**

- Pasul 9 e în regulă, iar ordinea la ștergere (întâi serverul, apoi calendarul) e aprobată.
- Politica de confidențialitate: jurnalul de administrare și cele 90 de zile sunt notate în TODO.
- Întrebările pasului 10: vezi „Răspunsurile tale” și „Rămase fără răspuns”, la „Plan pas 10”.
- **Migrarea `20261222170000` e aplicată pe forma-dev:**
  - rularea de probă (`db push --remote --dry-run`) a arătat doar această migrare, fără seed și fără roluri;
  - aplicată apoi cu `db push --remote --yes` (CLI-ul cere `--yes` când rulează din agent);
  - verificat, doar cu citire: istoricul forma-dev are toate cele 8 migrări;
  - `delete_my_account` și `export_my_data` sunt `security definer` și le poate apela doar `authenticated`, nu `anon`.

## Rezumat pașii 5–8

**Terminat** (fiecare pas cu `flutter analyze` curat, toate testele Flutter și SQL verzi, commit și push pe `etapa-5`; nimic pe `main`, nimic în cloud):

- **Pasul 5, conturile** (`01904cb`): ContNou, Acordurile tale, ConfirmaEmail, Autentificare, cu documentele legale de test marcate „TEST · nu pentru publicare”.
- **Pasul 6, Profil și Avatar** (`5db2050`): Date personale, Localitate, Acorduri, „Deconectează-te”, „Șterge contul” (cu nota despre calendar).
- **Pasul 7, programul flexibil și calendarul** (`cae0a3a`): Opțiuni sesiune, MutaZi, Antrenament în plus, Setări calendar, Permisiune calendar.
- **Pasul 8, sincronizarea** (`7e088b6`): planul, programul (mutări, sărituri) și antrenamentele terminate, cu cele în plus, doar cu acordul pentru sănătate; la retragere, copia din cont se șterge pe server.
- La final: 921 de teste Flutter și 118 teste SQL (pgTAP), toate verzi. Serverul local e oprit.
- Pasul 9 nu l-am început.

**A rămas / așteaptă decizia ta:**

1. **Migrările în cloud** (nu le-am aplicat; lista e în TODO.md): `20261222130000`, `20261222140000`, `20261222150000`, `20261222160000`, plus cele mai vechi care nu sunt încă acolo. Odată cu ele: documentele legale din `seed.sql`, sau textele reale.
2. **Întrebările de mai sus**:
   - ce facem când pe același telefon intră alt cont (acum: nu se sincronizează nimic);
   - dacă pot șterge `tab_placeholder_screen.dart`, care nu mai e folosit.
3. **Amânările noi din TODO.md**:
   - „Anulează” la „Sari peste”;
   - durata antrenamentului în plus;
   - zilele libere la alegerea zilelor;
   - exportul GDPR;
   - schimbarea emailului;
   - schimbarea echipamentului din Profil;
   - două telefoane cu același cont;
   - ștergerea antrenamentelor și în cont;
   - textul despre dezinstalare în Întrebările frecvente.

**De verificat de tine:**

1. **Deciziile de mai sus**, mai ales:
   - pasul 7: −/+ de 44 px; calendarele luate de pe telefon; switch-ul care șterge evenimentele;
   - pasul 8: ce se sincronizează și ce nu; rândul nou „Datele de antrenament” din Profil; nota de retragere din Acorduri; protecția pentru alt cont.
2. **Pe telefon, cu serverul local sau după migrări**:
   - cont nou → confirmă emailul → Intră;
   - Profil (avatar, date personale, localitate, acorduri);
   - „Șterge contul”;
   - calendarul pe Android (lista din TODO.md);
   - sincronizarea: antrenament terminat → reinstalare → Intră (planul și istoricul revin); acord retras → copia din cont dispare.
3. **Documentele legale de test** din `legal/test/`: rămân doar pentru teste. Înainte de publicare trebuie textele reale, pe un site al aplicației.
4. **Ecranele noi față de design**: Opțiuni sesiune, MutaZi, Antrenament în plus, Setări calendar, Permisiune calendar, Profil. Butoanele principale sunt centrate, iar zonele de atingere sunt de 44 px peste tot.
