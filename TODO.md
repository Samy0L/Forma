# TODO

Sarcinile amânate ale proiectului. Orice sarcină amânată de acum încolo se trece aici. Ce trebuie făcut înainte de publicare (conturi, magazine, texte legale, antrenor, teste pe iPhone) e în `LANSARE.md`, mutat acolo la pasul 16.

## De făcut de tine: PostHog și Sentry (pasul 15)

Până nu sunt cheile în `env/dev.json`, telemetria e oprită și aplicația merge ca înainte. Ce fac eu nu atinge conturile tale; cheile le pui tu.

- [ ] **PostHog Cloud EU**: un proiect nou pe `eu.posthog.com` (nu `us.`). Din Project settings copiezi **Project API key** (`phc_…`) în `env/dev.json`, la `FORMA_POSTHOG_KEY`. `FORMA_POSTHOG_HOST` rămâne gol (înseamnă UE). Cheia personală (`phx_…`) nu se pune nicăieri: aplicația o refuză.
- [ ] **Setările PostHog** (Project settings):
  - „Discard client IP data” pornit;
  - autocapture, heatmaps, session replay, surveys și web analytics oprite (aplicația oricum nu le trimite, dar așa nici nu pot fi pornite din greșeală);
  - păstrarea datelor la cea mai scurtă perioadă din planul tău;
  - fără integrări sau destinații care trimit datele mai departe.
- [ ] **Sentry în UE**: organizația se creează cu regiunea de date **EU (Germania)**; regiunea nu se mai poate schimba după aceea. Un proiect Flutter, apoi **DSN-ul** (`https://…@o….ingest.de.sentry.io/…`) în `env/dev.json`, la `FORMA_SENTRY_DSN`. Un DSN fără `.de.` e refuzat. Token-urile Sentry (auth tokens) nu se pun nicăieri.
- [ ] **Setările Sentry** (Settings › Security & Privacy, la organizație și la proiect):
  - „Data Scrubber” și „Use Default Scrubbers” pornite;
  - „Prevent Storing of IP Addresses” pornit;
  - o regulă „Advanced Data Scrubbing”: metoda **Remove**, pe câmpurile `contexts.device.name`, `contexts.device.id`, `contexts.device.timezone`, `contexts.culture.timezone`, `contexts.device.connection_type` și `contexts.device.carrier`. E pentru crash-urile native, care nu trec prin filtrul din aplicație. Verifică selectorii cu „Preview” pe primul eveniment primit;
  - Session Replay și Performance oprite.
- [ ] **Mediul**: `FORMA_ENVIRONMENT` = `dev` pentru forma-dev; `prod` doar în build-ul de lansare.
- [ ] **Testul pe telefon**, cu `"FORMA_TELEMETRY_IN_DEBUG": "true"` în `env/dev.json` (doar pentru test) și `flutter run --dart-define-from-file=env/dev.json`:
  - fără bifa „Statistici anonime”: în PostHog și în Sentry nu apare nimic;
  - cu bifa (cont confirmat): apare `app_opened`, apoi evenimentele din README la fiecare acțiune (plan, antrenament, înlocuire, Progres, Comunitate, calendar, export). În PostHog, la un eveniment, verifici că nu există `$ip`, persoană sau proprietăți în afara listei;
  - prima eroare ajunsă în Sentry (aplicația nu are încă un buton de eroare de probă; dacă vrei unul în build-ul de test, spune-mi): fără utilizator, IP, numele telefonului sau fus orar; modelul și versiunea Android rămân;
  - retragi bifa din Profil › Confidențialitate: nu mai pleacă nimic; după repornirea aplicației, cu bifa pusă din nou, PostHog arată un id anonim nou;
  - deconectarea și ștergerea contului: la fel, nu mai pleacă nimic;
  - la final scoți `FORMA_TELEMETRY_IN_DEBUG` (sau îl lași gol).

## Nutriția (01.01.2027, ramura `nutritie`)

- [ ] **Tu: fișierele USDA**, ca să construiesc setul de alimente. Le descarci ca .zip, în Downloads, fără să le dezarhivezi:
  - https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_sr_legacy_food_csv_2018-04.zip (6,7 MB)
  - https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_survey_food_json_2024-10-31.zip (3,7 MB)
- [ ] **Eu, după ele:** rulez `tool/foods/build_foods.py`, corectez în `foods.txt` descrierile și gramele care nu se potrivesc, pun `assets/data/foods.json` în `pubspec.yaml`. Până atunci, la adăugarea unui aliment aplicația spune că lista nu s-a putut încărca. **Ramura nu se unește în `main` înainte.**
- [ ] **Împreună, pe forma-dev:** întâi o versiune nouă a documentului `health_data` (textul numește acum și nutriția), apoi migrarea `20270101100000_nutrition.sql`, după dry-run și aprobarea ta. Până atunci, aplicația sincronizează restul și ține nutriția doar pe telefon.
- [ ] **Faza 2: poza farfuriei** (`FarfurieConfirmare.dc.html` și secțiunea ei din `design/DESIGN-nutritie.md`), abia după măsurătoarea recunoașterii aparatelor. Cere: propria măsurătoare pe poze cu farfurii, acord separat, limită zilnică separată; caloriile se calculează tot din setul nostru de alimente.
- [ ] **Tu: câteva hotărâri de design:**
  - gramele merg din 10 în 10: pentru 250 g sunt 15 atingeri. Câmp de scris sau pași mai mari la apăsare lungă?
  - foaia unui aliment nu are buton de închidere în design (se închide trăgând-o în jos sau atingând în afara ei);
  - foaia de la Profil › Nutriție (comutatorul, „Datele și ținta”, „Jurnalul zilei”) e compusă de mine din componentele existente.
- [ ] **Tu: ștergerea doar a datelor de nutriție.** Acum, „Oprită” le ascunde, dar le păstrează; se șterg odată cu datele de pe telefon sau cu contul. Vrei și un „Șterge datele de nutriție” în foaia din Profil?
- [ ] **Copia iCloud de pe iPhone:** pe Android, fișierele de nutriție nu intră în copia din cloud. Pe iPhone, la fel ca planul și istoricul, intră în copia telefonului. De hotărât pentru toate odată (cere cod nativ și un Mac pentru probă).
- [ ] **Pe un telefon (după setul de alimente):** tastatura la datele de configurare (kg cu virgulă, „Gata” pe iPhone), căutarea, TalkBack și VoiceOver pe jurnal și pe butoanele − / +.

## Amânate

- [ ] **Tu: Termenii `test-2` pe forma-dev.** Rulezi `tool/legal/forma_dev_terms_test2.sql` în SQL Editor (linkul e fixat pe commit-ul de la pasul 7.1, deja pe GitHub). Conturile existente nu trebuie să accepte din nou (LANSARE.md, secțiunea 3).
- [ ] **Tu: documentul acordului „Recunoaștere aparate în cloud” pe forma-dev.** Rulezi `tool/legal/forma_dev_equipment_recognition_test1.sql` în SQL Editor (linkul e fixat pe commit-ul 7G). Fără el, „Accept” din foaia de acord nu se poate salva, iar scanarea rămâne pe alegerea din listă. Funcția `recognize-equipment` se publică după măsurătoare, cu cheia pusă de tine (LANSARE.md 4b).
- [ ] **Tu: verifică „Blochează” pe forma-dev, în aplicație.** Migrarea e aplicată, structura e verificată, dar n-am rulat nimic care scrie pe forma-dev. Doi membri din aceeași zonă: unul blochează autorul unui mesaj, iar în panou (Raportări) mesajul apare cu „autor blocat”. Sau, cu aprobarea ta, rulez pe forma-dev testul `block_reports.test.sql` (într-o tranzacție anulată la final; CLI-ul cere `--yes`).
- [ ] **Accesibilitatea pe telefon, cu TalkBack și VoiceOver** (după 8C): dublul tap pe „Înapoi” și pe taburi; în Ghidat se citește „Greutate, 20 kg”, apoi − / +, iar valoarea nouă se anunță la apăsare; pe Azi, cardurile cu recorduri și antrenamente se citesc întregi; navigarea pe titluri (CONT, ANTRENAMENT…) în Profil; mesajele tale din chat încep cu „Tu”. După Etapa 12: pe Azi, după „Sari peste” din foaia „Mută sau sari peste”, se citește „Ai sărit peste ziua asta. Poți anula până la miezul nopții.” (și pe un ecran mic, unde lista derulează până la rând); bannerul „Ai două planuri” se citește întreg, cu „Alege”. După Etapa 9: chenarul de focus al butoanelor mici (Înapoi, săgețile calendarului, pastilele) are 48×48; o atingere la 1–2 px lângă un buton mic (sub antet, între pastile) ajunge la el. În Comunitate, apăsarea lungă pe un cuvânt din câmpul de mesaj: mânerele se trag și măresc selecția; meniul copiere / lipire apare deasupra.
- [ ] **Pornirea pe un telefon (după 8D):** `flutter run --profile --trace-startup --dart-define-from-file=env/dev.json` pe telefon, de 3 ori; valorile sunt în `build/start_up_info.json`. Pe emulator, primul cadru a venit la ~3,4 s de la pornirea procesului, din care ~2 s înainte de Dart (clase, providerii Android, plugin-urile). Dacă pe telefon partea asta trece de ~1 s, merită discutat ce plugin-uri pot porni mai târziu (decizia ta).
- [ ] **Text mărit peste 1,3×** (ex. 2× din Accesibilitate): netestat. La 1,3× totul încape; la valori mai mari, rândurile cu înălțime fixă din design (ex. butoanele de 44) pot tăia textul.
- [ ] **Design pentru ecranul de final** („Antrenament terminat”): nu există în `design/`; acum e compus din elementele existente (banda de statistici și lista de recorduri din Progres, rândul de program din Zile). De revăzut cu designerul. Volumul numără ambele mâini la gantere și ambele părți la exercițiile pe o parte; plank-ul și setul de test nu intră.
- [ ] **Pozele corpului din galerie, pe telefon (Android și iPhone)**: „Alege din galerie” deschide selectorul sistemului fără să ceară acces la toate pozele; o poză făcută în portret apare dreaptă și după salvare; „Alege alta” redeschide galeria; cu camera refuzată, linkul „Alege din galerie” merge.
- [ ] **Reminderul programat pe un telefon Android**: notificarea apare la 09:00 în ziua din „Următoarele poze” (de probat cu data telefonului mutată), cu clopoțelul în bara de stare; rămâne programată după repornirea telefonului; fără alarme exacte poate întârzia câteva minute. În Setări → Aplicații → Forma → Notificări canalul se numește „Reminderul pentru poze”.
- [ ] **Etapa 6: sincronizarea pozelor în cloud** (mutată din Etapa 5, decizia din 22.12.2026) (criptate, cu cheia rămasă pe telefon; nu pentru cine a ales „doar pe acest telefon”). Abia atunci textul de pe Poze poate spune din nou „Criptate pe telefon și în cloud”; acum spune „Criptate pe telefon”.
- [ ] **Comunitatea pe un telefon Android** (grupul de pe forma-dev merge, testat pe 23.12.2026; testul cu două dispozitive simultan e în `LANSARE.md`): tastatura (bara de taburi se ascunde, câmpul rămâne deasupra); lipirea textului în câmp (meniul nostru, cu „Lipește”); apăsarea lungă pe mesaje. Din pasul 10: dialogul de locație (doar „aproximativă”) apare în foaia localității, la „Localitatea din apropiere”, cu refuzul și „Deschide Setările”; „Ascuns până la verificare” la un mesaj cu un cuvânt din listă.
- [ ] **Serviciul real de recunoaștere a aparatelor**, care înlocuiește `MockEquipmentRecognizer` prin `equipmentRecognizerProvider`. Hotărârea ta (23.12.2026): model în cloud pe Vertex AI, endpoint-ul „eu”, plus alegerea manuală ajutată de poză. Întâi măsurătoarea (Etapa 7, pasul 7A): **tu** pregătești proiectul Google Cloud și pozele și rulezi `tool/vision_eval/` (pașii în README-ul ei); apoi alegem modelul după raport.
- [ ] **Tu: verificarea de design pentru alegerea manuală a aparatului** (pasul 7C, fără ecran în `design/`). Foaia „Ce aparat e?” e compusă din componentele existente:
  - poza deasupra, cu colțurile cardurilor (96–148 px înălțime, după ecran);
  - câmpul de căutare din foaia localității;
  - „Variante” (rândurile evidențiate, ca un aparat nesigur în Echipament) și „Toate aparatele” (rândurile din „Adaugă manual”).
  Apare la Scanare când poza nu se poate recunoaște automat (fără cont, acord sau internet, limita zilnică, eroare) sau când rezultatul e nesigur.
  Fără acord (refuzat, retras sau dat pentru un text vechi), sub listă apare linkul discret „Recunoaștere automată: activează” (`GhostLink` compact): deschide foaia de acord, iar după „Accept” aceeași poză pleacă spre recunoaștere.
- [ ] **Tu: verificarea de design pentru acordul „Recunoaștere aparate în cloud”** (pasul 7D, fără ecran în `design/`):
  - foaia de la prima scanare: titlu, lista numerotată a regulilor (ca la regulile grupului), „Detalii în Politica de confidențialitate”, „Accept” și „Aleg manual”;
  - rândul opțional nou din Profil › Acordurile tale, cu nota la retragere;
  - linia „Fotografiază doar aparatul, fără oameni.” sub indicația camerei (13 px, `onDark3`).
- [ ] **Tu: verificarea de design pentru acordurile cu textul schimbat** (fără ecran în `design/`), compuse din componentele existente:
  - pe Azi, bannerele „Sincronizarea datelor de sănătate e oprită”, „Statisticile anonime sunt oprite” și „Noutățile prin notificări sunt oprite” (rânduri într-un card, ca bannerul de confirmare a emailului), cu foaia acordului: textul lui, „Detalii în Politica de confidențialitate”, „Accept” și „Nu accept”; la sănătate, și nota că „Nu accept” șterge copia din cont;
  - la Scanare, foaia de acord cu alt subtitlu („Am schimbat textul acestui acord…”);
  - în Profil › Acordurile tale, nota „Textul s-a schimbat. Activează din nou dacă ești de acord.” sub rândul oprit (12/16, `text2`) și în cardul închis al datelor de sănătate (12/16, `onDark`); în Profil, „Datele de antrenament” arată „Oprite: textul acordului s-a schimbat”.
  Hotărârile (24.12.2026): la toate acordurile de prelucrare (sănătate, statistici, noutăți, recunoaștere), un „da” e valabil doar pentru versiunea textului. Pentru Termeni și Politică rămâne întrebarea din LANSARE.md §3.
- [ ] **Tu: verificarea de design pentru „Altă variantă” la încălzire** (28.12.2026, fără ecran în `design/`): pastila de sub titlul încălzirii din Ghidat și foaia cu variantele de cardio, compuse din componentele de la Înlocuire, plus „Cum se face” și greșeala frecventă pentru varianta aleasă.
- [ ] **Tu: verificarea de design pentru seria de încălzire** (28.12.2026, fără ecran în `design/`), în Ghidat, la primul exercițiu cu greutate:
  - deasupra stepperelor, „SERIE DE ÎNCĂLZIRE” în locul lui „SERIA 1 DIN 3”, cu greutatea ușoară și 8 repetări;
  - sub ele, sfatul „Serie ușoară, înainte de 10 × 20 kg. Nu se numără la serii și recorduri.”;
  - în lista seriilor, un rând în plus, primul, bifat după ce e făcută;
  - „Sari peste” (butonul cu contur din încălzire), deasupra butonului „Am terminat seria”.
- [x] **Capturile pentru magazine cu „Planul tău”** (ro_3, en_3): refăcute pe 28.12.2026, după v0.14.2, cu o sală fără bicicletă; și în `capturi-plan.zip`.
- [ ] **„+ Profil nou”** pentru profilurile de echipament (acum doar Sală și Acasă).
- [ ] **Tu: poze cu cele trei tipuri noi pentru măsurătoare** (31.12.2026): câte 5–10 cu banda de alergat (`treadmill`), banca cu suport pentru împins (`benchPressStation`) și banca pentru abdomene (`sitUpBench`), în `sala\<id>\` și `acasa\<id>\`, înainte de `tool/vision_eval`. Promptul s-a schimbat (trei linii noi și cea a ramatului), deci măsurătoarea se rulează pe versiunea asta.
- [ ] **Tu: numele lungi de aparate la 320 px** (31.12.2026): „Bancă cu suport pentr…” și „Bancă pentru abdome…” se taie, ca în design. Pe două rânduri s-ar vedea întregi, cu rândul de 70 în loc de 68.
- [ ] **Clipurile pentru cele două exerciții de pe banca pentru abdomene** (31.12.2026): `decline_bench_crunch.mp4` și `decline_bench_knee_raise.mp4` nu au încă prompturi în `design/animatii/`. Până atunci apare silueta.
- [ ] **Tu: verificarea iconițelor noi** (pasul 7F): rackul, scripetele de perete, banca romană 45°, atașamentul pentru picioare, roata pentru abdomen și benzile elastice sunt desenate în `AppIcons`, pe grila aparatelor (viewBox 32, linie 1,8). Toate, lângă cele 7 existente, la 64 și 24 px, pe fond deschis și închis: `design/png/iconite-noi.png`.
- [ ] **Notificarea pauzei pe telefon (Android și iPhone)**: ieși din aplicație în timpul pauzei → „Pauza s-a terminat · Urmează seria 2 din 3: …” apare la final (pe Android poate întârzia puțin, mai ales cu ecranul stins); revenind în aplicație, notificarea dispare; cu aplicația deschisă, vibrația se simte (pe Android depinde de setarea „Vibrații la atingere”). În Setări → Aplicații → Forma → Notificări canalul se numește „Pauza dintre serii”.
- [ ] **Etapa 5: criteriile insignei „Mentor”** (acum vine din datele de test).
- [ ] **Comunitatea: Realtime la scară mare** (pasul 10). Mesajele noi vin prin `postgres_changes`, iar serverul verifică regula de acces pentru fiecare abonat și fiecare mesaj. Merge pentru grupuri mici; la mulți utilizatori activi, trecerea la Realtime Broadcast trimis din baza de date. Tot acolo: un mesaj ascuns dispare pentru ceilalți abia la următoarea reîncărcare, pentru că regula de acces oprește și evenimentul de ascundere.
- [ ] **Etapa 5: proiectul din cloud (forma-dev)** (după pasul 0; pentru producție, `LANSARE.md`, secțiunea 4): `npx supabase link` și `npx supabase db push` (doar cu acordul tău, de fiecare dată); apoi, din consolă:
  - Authentication → Hooks → Custom Access Token: funcția `private.custom_access_token_hook` (rolul `app_role` în token);
  - versiunile reale ale Termenilor, Politicii și textelor de consimțământ în `legal_documents` (fără ele nu se pot crea conturi);
  - contul tău de admin: `select private.set_role('emailul@tau.ro', 'admin');` în SQL Editor, după ce îți faci cont din aplicație;
  - Authentication → Sign In / Providers → Email (ca în `supabase/config.jsonc`, pasul 5): „Confirm email” pornit, parola de minimum 8 caractere, „Secure password change” pornit, intervalul minim între emailuri 60 s, linkurile valabile o oră (3600 s);
  - Authentication → URL Configuration → Redirect URLs: `forma://auth-callback` (fără el, linkurile din emailuri nu deschid aplicația);
  - Authentication → Emails: șabloanele în română din `supabase/templates/` (confirmare și parolă uitată, cu subiectele din `config.jsonc`) și un SMTP propriu (serverul de email implicit al Supabase trimite doar câteva emailuri pe oră și doar către membrii echipei).
- [ ] **Actualizarea listei de localități** când INS publică o versiune nouă: `tool/siruta/build_siruta.py` + o migrare nouă (localitățile noi primesc zona UAT-ului lor), apoi `tool/siruta/add_coordinates.py` cu un CSV Wikidata proaspăt, pentru `assets/data/localities.tsv`.
- [ ] **Notificările push** (Firebase Cloud Messaging / APNs). În Etapa 5, răspunsul la o cerere de grup (aprobare sau respingere, cu motiv) se anunță doar în aplicație, fără push (decizia din 22.12.2026; emailul e amânat, vezi mai jos); notificările Comunității (mesaje noi, mesaj ascuns) sunt doar în aplicație. Push-ul ar cere `firebase_messaging` și configurarea Firebase și APNs.
- [ ] **Emailul cu răspunsul la cererea de grup** (Etapa 5, pasul 11). Serverul de email inclus în Supabase trimite doar emailurile de autentificare (și doar câteva pe oră), deci un email propriu cere un SMTP propriu (ex. Resend, Postmark, Brevo, cu domeniul aplicației) și o funcție pe server care îl trimite la aprobare sau respingere. Până atunci, răspunsul apare doar în aplicație, iar nota din `CerereGrup` spune „Te anunțăm în aplicație” (designul spune „în aplicație și pe email”).
- [ ] **Moderarea: textul pentru autor după decizie.** Autorul vede „Ascuns până la verificare” și după ce un moderator a confirmat ascunderea. Un text ca „Ascuns de moderare” ar cere design și un câmp nou în `group_messages`.
- [ ] **Textele panoului sunt în ARB-ul aplicației** (prefixul `admin`, cam 250 de texte), deci ajung și în aplicația de pe telefon. `flutter gen-l10n` folosește un singur `l10n.yaml`; separarea ar cere un pachet Dart separat pentru panou. Merită când panoul crește. Hotărârea ta (24.12.2026): rămân unde sunt.
- [ ] **Clipul de probă pe telefon**, după migrare: urci `tool/clips/dumbbell_shoulder_press.mp4` în bucket-ul `exercise-clips`, rulezi `tool/clips/forma_dev_test_clip.sql` în SQL Editor, apoi deschizi aplicația de două ori (prima pornire descarcă datele, a doua le aplică). Pe „Împins umeri cu gantere”: clipul în locul manechinului, indicațiile „Expiră când împingi” / „Coboară controlat” la momentele lor, inelul SUS/JOS sincron cu ganterele, fără sunet și fără să oprească muzica; cu „Reduce Motion” clipul stă pe primul cadru până la Play; fără internet, la prima deschidere, manechinul.
- [ ] **TOTP pe forma-dev**: în consolă, Authentication › Multi-Factor › „Authenticator app (TOTP)” trebuie să fie pornit (local e pornit din `supabase/config.jsonc`). Fără el, adminii nu pot ajunge la `aal2`, iar funcțiile de admin refuză.
- [ ] **Zilele libere la alegerea zilelor** (planul B, „și la alegerea zilelor”): la Zile din chestionar nu există încă acces la calendar. De pus când zilele se pot schimba din Profil. Hotărârea ta (24.12.2026): vin odată cu schimbarea zilelor din Profil, nu în chestionar.
- [ ] **Calendarul pe un telefon Android**: Google Calendar și calendarul local; evenimentele apar, se mută, dispar; ora schimbată mută toate evenimentele viitoare; „Resetează datele” le șterge; permisiunea retrasă din Setări.
- [ ] **Textul despre dezinstalare** (Etapa 5, pasul 4, cerut pe 22.12.2026): „Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar, ca să ștergem evenimentele Forma.” Pus la ștergerea contului (pasul 6) și sub „Oprește și șterge evenimentele Forma” din Setări calendar (pasul 7); rămâne de pus în viitoarele Întrebări frecvente.
- [ ] **Calendarul: limitele de acum.**
  - evenimentele se refac la pornirea aplicației și la orice schimbare de plan sau program; dacă aplicația nu e deschisă câteva săptămâni, calendarul nu se mai prelungește (rămân evenimentele puse până atunci); Hotărârea ta (24.12.2026): rămâne așa, fără lucru în fundal.
  - Forma ține minte id-urile evenimentelor în `calendar.json`: după o reinstalare (sau un `calendar.json` stricat), evenimentele vechi rămân în calendar și trebuie șterse de mână (Forma nu caută evenimente după titlu, ca să nu citească titlurile altor evenimente);
  - ora e locală: la o călătorie în alt fus orar, evenimentele rămân la ora locului unde au fost puse.
- [ ] **Contul întâi, de testat pe telefon**: instalare curată → „Creează cont” → „Continuă cu planul” → linkul din email deschis pe telefon după ce planul e gata (bannerul dispare, datele ajung în cont); „Am deja cont” pe un telefon nou; „Continuă fără cont” → Comunitatea → „Creează cont”.
- [ ] **Alt cont pe telefon, de testat pe telefon**: deconectare cu „Păstrează” → intră alt cont → „Renunță” / „Folosește contul nou” (pozele și evenimentele din calendar dispar); deconectare cu „Șterge de pe telefon”.
- [x] **Sincronizarea: două telefoane cu același cont, ambele cu plan** (Etapa 12F: amprentele de la ultima sincronizare și „Ai două planuri”): fiecare își trimite planul („telefonul e sursa principală”), deci câștigă ultimul care sincronizează. Antrenamentele se unesc corect. Poate un „Adu planul din cont” în Profil. „Adu planul din cont” așteaptă designul tău (secțiunea de mai jos).
- [ ] **Sincronizarea: ștergeri.** Un antrenament nu se poate șterge acum din aplicație; când va putea, ștergerea trebuie trimisă și în cont (acum unirea după id l-ar aduce înapoi).
- [ ] **Sincronizarea pe telefon**: cont nou cu acord, antrenament terminat, apoi aplicația reinstalată și „Intră” (planul și istoricul revin); acordul retras din „Acordurile tale” (copia din cont dispare: verifică în tabelele `health_documents` / `workouts`).
- [ ] **Ștergerea contului cu calendarul fără acces** (testul 6 din lista pasului 9, `DECIZII-AUTONOM.md`, „Rezumat pasul 9”; încă netestat): accesul la calendar retras din Setări înainte de ștergere. Contul se șterge, apoi apare mesajul „Șterge-le din aplicația Calendar”.
- [ ] **Schimbarea emailului** din „Date personale” (acum doar de citit): cere confirmarea noii adrese prin email (`updateUser(email:)` + șablonul „Change email” în română). Hotărârea ta (24.12.2026): după SMTP-ul propriu (vezi „Emailul cu răspunsul la cererea de grup”).
- [ ] **Hook-ul pentru rol pe forma-dev**: Authentication › Hooks › Custom Access Token → `private.custom_access_token_hook` (de activat de utilizator în consolă).
- [x] **`go_router` 18.2.1** (Etapa 11, ramura `etapa-11`, neunită): analiza, toate testele și testele de flux pe emulator (profile, API 37) trec; Înapoi între file are teste noi (`test/app/system_back_test.dart`, rulate și pe emulator).
- [ ] **Înapoi încercat de mână pe un telefon Android, între file** (după unirea Etapei 12): pe Plan alegi Miercuri, deschizi un exercițiu, Înapoi → Plan, tot pe Miercuri; încă un Înapoi → Azi; din nou pe Plan, tot Miercuri. Pe Profil › Calendar, Înapoi → Profil, apoi → Azi. De pe Azi, Înapoi → aplicația trece în fundal. Cu foaia „Refă planul” deschisă, Înapoi închide doar foaia.
- [x] **Înapoi pe o filă alta decât Azi** (hotărârea ta, Etapa 12I): duce pe Azi; de pe Azi aplicația iese, ca în ghidul Android.
- [ ] **`cryptography_flutter` și Kotlin-ul inclus în AGP** (01.01.2027). La fiecare build Android apare „Your app uses the following plugins that apply Kotlin Gradle Plugin (KGP): cryptography_flutter”. E singurul nostru pachet rămas pe modul vechi; 2.3.4 (21.11.2025) e ultima versiune publicată.
  - **De când blochează:** documentația Flutter spune doar „într-o versiune viitoare”, fără număr. Planul echipei era Flutter 3.50 ([flutter#189235](https://github.com/flutter/flutter/issues/189235), încă deschis), dar cu 3.50.4, versiunea noastră, build-ul trece și apare doar avertismentul. Limita sigură e **AGP 10**, unde modul vechi nu mai poate fi păstrat (noi avem AGP 9.3.1, cu `android.builtInKotlin=false`).
  - **Înainte de orice actualizare de Flutter sau AGP:** verifică dacă a apărut o versiune nouă a pachetului (cereri deschise la autor: [#225](https://github.com/dint-dev/cryptography/pull/225) și [#232](https://github.com/dint-dev/cryptography/pull/232)). După ea, `android.builtInKotlin=true` în `android/gradle.properties`.
  - **Dacă nu apare:** scoatem `cryptography_flutter` și rămânem pe `cryptography`. Codul nostru îl importă doar pe acesta, deci ar trebui să meargă la fel, dar criptarea pozelor ar fi în Dart, mai lentă; de măsurat pe telefon și de verificat că pozele vechi se deschid.
  - Ghidul Flutter: [Migrating Flutter Android projects to built-in Kotlin](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin).
- [ ] **`geolocator` 14.2** așteaptă un `geolocator_linux` nou (conflict pe `dbus`, doar pentru Linux).

## Așteaptă designul tău (hotărârea din 24.12.2026; nu se încep înainte)

- [x] **„Anulează” la „Sari peste”** pe Azi, până la miezul nopții (Etapa 12D, AziSarit.dc.html).
- [x] **„Refă planul” în Profil** (Etapa 12E), cu confirmare: pentru când utilizatorul își schimbă sala sau termină cele 8 săptămâni (tabul Plan nu are „Generează alt plan”). Un singur flux, care acoperă și schimbarea echipamentului: reia chestionarul de la echipament și păstrează istoricul.
  - [x] **Schimbarea echipamentului din Profil**, prin „Refă planul” (rândul „Profil echipament” arată doar valoarea): ar cere și refacerea planului.
- [x] **„Adu planul din cont”** (Etapa 12F, „Ai două planuri”) în Profil › Datele de antrenament, pentru două telefoane cu același cont.
- [x] **Moderarea: punctul pentru raportări noi** pe tabul Comunitate (Etapa 12C, TabBarModerator.dc.html).
- [ ] **Iconițele panoului web** (`web/favicon.png`, `web/icons/`) sunt cele implicite din Flutter; de înlocuit cu sigla Forma. Panoul rulează doar local, deci nu e urgent.
- [ ] **Iconița aplicației** (Android și iOS), de la designer.
- [x] **Zilele din „Zile” pe ecranele înguste**: sub 360 px, 4 coloane (4 + 3), cu 48 × 48 (Etapa 12B, Zile320.dc.html).
- [x] **Două comunități, confirmate (26.12.2026):** ⓘ deschide foaia „Despre grup” cu primul rând „Comunitățile tale”; tabul fără nicio comunitate, cu cardul „Intră din nou în …”; sub 10 membri serverul trimite doar „sub 10”, iar aplicația scrie „sub 10 membri”.
- [ ] **Capturile pentru magazine** sunt fără bara de stare a telefonului; de adăugat la machete dacă e nevoie (Etapa 14E).
- [x] **Migrarea `20261229100000_two_communities.sql` pe forma-dev**: aplicată pe 26.12.2026, după dry-run (doar ea) și aprobare; regulile au fost verificate prin citire.

## Hotărâte: rămân cum sunt (24.12.2026)

- **Durata antrenamentului**: rămâne cea a planului; nu există alegerea 30 / 45 / 60.
- **Calendarul** se prelungește la fiecare deschidere a aplicației, fără lucru în fundal.
- **Textele panoului** rămân în ARB-ul aplicației.
- **Zilele din calendar pe ecranele înguste**: 48 pe 390 px, cel puțin 44 pe ecranele mai înguste, fără alt aranjament.

## Idei pentru versiuni viitoare

- [ ] **Clipurile doar pe Wi-Fi**, ca setare (acum se descarcă la nevoie pe orice rețea; fiecare are cel mult 2 MB).
- [ ] **Oglindirea clipului pentru partea stângă** la exercițiile pe o singură parte (prompturile le generează pentru partea dreaptă).
- [ ] **Mesajele private** între membrii aceluiași grup (cu blocare, raportare și moderare ca în grupuri; doar între persoane de 16+).
- [ ] **Poza reală de profil**: doar cu moderare automată a imaginilor și raportare; până atunci, avatarul se alege din setul predefinit. Pozele de progres nu pot fi folosite niciodată ca poză de profil.
- [ ] **Editor de catalog în panou**: acum corecturile intră doar prin migrări (se văd în git). Un editor ar cere funcții noi de admin cu jurnal, cu aceleași validări.
- [ ] **Indicațiile vocale în Ghidat** (butonul din design e ascuns; ar cere un pachet text-to-speech, de ex. `flutter_tts`).
- [ ] **Favoritele** („Salvează la favorite” pe ecranul Exercițiu e ascuns până există un loc unde se văd favoritele).
- [ ] **Sacul de box** (31.12.2026, din `design/DESIGN-imagini-aparate-2.md`): nu e tip de aparat, pentru că nu avem exerciții pentru el. De reluat dacă apar.

## Făcute

Pe scurt; detaliile sunt în `DECIZII-AUTONOM.md` și în istoricul git.

- [x] Etapa 3: salvarea locală (JSON), ecranul Azi, ecranul Exercițiu, antrenamentul ghidat, Înlocuire.
- [x] Etapa 4: pozele criptate (AES-256-GCM), deblocarea cu Face ID / amprentă, sesiunile foto, Comparatorul, reminderul pentru poze, `FLAG_SECURE`, permisiunea de locație, notificarea pauzei.
- [x] Etapa 4, pasul 11: textul mărit 1,3×, testele de flux și de așezare.
- [x] Testele pe un telefon Android (18 și 20.12.2026): Bun venit → Plan, Etapele 3–4, notificarea pozelor, deblocarea.
- [x] Prompturile pentru toate cele 54 de exerciții și cele 13 exerciții noi în catalog (pasul 14E).
- [x] Etapa 5: „Am deja cont”, contul întâi la prima pornire, Profilul, alt cont pe același telefon, sincronizarea (pașii 5–8).
- [x] Etapa 5, pasul 7: ecranele pentru programul flexibil și calendar.
- [x] Etapa 5, pasul 9: „Exportă datele mele”; ștergerea contului și exportul testate pe telefon (22.12.2026).
- [x] Etapa 5, pasul 10: serverul Comunității, raportările, ștergerea mesajelor la ștergerea contului (cu cele 90 de zile pentru moderare), atribuirea SIRUTA, tokenul minimal.
- [x] Etapa 5, pașii 11–12: cererea de grup și moderarea, testate de tine pe telefon (23.12.2026).
- [x] Migrările pe forma-dev, aprobate: primele 7 cu documentele de test (22.12.2026), `20261222170000` (22.12.2026), `20261224100000_exercise_catalog` (23.12.2026); grupul pentru Baia de Criș.
- [x] Pasul 16: conturile neconfirmate șterse după 7 zile (jobul `forma-retention`), cu „Linkul a expirat” și „Creează contul din nou” pe telefon; punctele de lansare mutate în `LANSARE.md` (inclusiv PostHog și Sentry în textele legale).
- [x] Migrarea `20261224110000_retention` pe forma-dev (23.12.2026, aprobată, după o rulare de probă care a arătat doar această migrare): `forma-retention` la 03:47 UTC, lângă `forma-purge-moderation` (03:17), ambele active; funcțiile nu pot fi apelate de `anon` / `authenticated`; jurnalul rămâne „doar adăugare”.
- [x] Migrările Etapei 7 pe forma-dev (24.12.2026, aprobate, după o rulare de probă care a arătat doar aceste trei): `20261226100000_equipment_recognition_consent`, `20261226110000_equipment_recognition_usage`, `20261227100000_consent_versions`. Verificat în modul read-only: codul funcțiilor și vederea `my_consents` sunt identice cu serverul local (md5), `begin_equipment_recognition` e „security definer” și o pot apela doar conturile autentificate, `forma-recognition-usage` e programat la 04:07 UTC; nicio funcție Edge publicată.
- [x] Migrarea `20261225100000_block_reports` pe forma-dev (23.12.2026, aprobată, după o rulare de probă care a arătat doar această migrare): motivul `blocked` există, `block_message_author` e „security invoker”, o pot apela doar conturile autentificate, iar motivul e rezervat funcției (verificat în modul read-only).
- [x] Etapa 8, 8B.1: Azi (și Progres, programul, pozele) trece singur la ziua nouă: la miezul nopții, cu aplicația deschisă, și la revenirea din fundal.
- [x] Etapa 8, 8B.2: atingerea reminderului pentru poze deschide Comparatorul (și când notificarea pornește aplicația). De verificat pe telefon, odată cu reminderul.
- [x] Etapa 8, 8B.3: nume scurte (ro și en) pentru cele 31 de exerciții cu nume de peste 21 de caractere; restul rămân întregi. De recitit de tine: lista e în `app_ro.arb` / `app_en.arb`, cheile `exercise…Short`.
- [x] Etapa 8, 8B.4: în chat, mesajele mai vechi se încarcă la derulare, câte 100, până la primul mesaj al grupului.
- [x] Etapa 8, 8C: auditul de accesibilitate (etichete, ordinea de citire, contrast, text 1,3× pe ecranul mic), cu un test care rulează pe ecranele principale.
- [x] Etapa 9, 9.5: țintele rămase la 48: +4 între rânduri la motivele din Înlocuire și la zonele din Accidentări, +4 sub „Ai uitat parola?” (zona crește doar în jos). Autentificarea intră în auditul de accesibilitate.
- [x] Etapa 9, 9.4: mânerele de selecție ale sistemului în câmpul de mesaj din Comunitate (iOS și Android, culoarea `ink` din temă); excepția aprobată. Tot aici, reparat meniul nostru copiere / lipire de pe Android (câmpul de mesaj și câmpurile de text): se întindea pe toată înălțimea și ieșea din ecran; acum are 44, stă la 8 px de margini și se derulează pe ecranele înguste.
- [x] Etapa 9, 9.3: codul QR la înregistrarea TOTP în panou, cu pachetul `qr` (BSD-3-Clause); pătratele le desenăm noi, cu culorile din temă. Verificat: OpenCV citește din captură exact linkul `otpauth://`. Cheia și linkul rămân dedesubt, pentru adăugarea de mână. La prima intrare reală în panou, scanează codul cu aplicația ta.
- [x] Etapa 9, 9.2: ținte de atingere de 48 și dreptunghiurile pentru TalkBack / VoiceOver de 48, fără schimbări pe ecran (în afara celor două spații din chestionar și a calendarului, aprobate); butoanele − / + din Ghidat cu zona de 48×48. Test pe ecranele principale și foile lor.
- [x] Etapa 8, 8D: pornirea măsurată pe emulator; versiunea instalată se citește în paralel cu restul (−60–70 ms până la primul ecran).
