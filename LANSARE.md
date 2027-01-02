# Lista pentru lansare

Tot ce trebuie făcut înainte ca Forma să ajungă în Google Play și App Store, pe secțiuni. Punctele
de lansare din `TODO.md` au fost mutate aici la pasul 16, cu tot cu detalii. `TODO.md` păstrează
doar ce ține de dezvoltare.

Fiecare punct spune cine îl face:
- **Tu**: conturi, console, chei, decizii, texte legale, teste pe telefon;
- **Eu**: cod, migrări, documente;
- **Împreună**: eu pregătesc, tu verifici și aprobi.

Reguli care rămân valabile și aici:
- Proiectele și conturile (Supabase, PostHog, Sentry, Google Cloud, Google Play, Apple, Codemagic) le creezi tu. Eu nu creez nimic în conturile tale.
- Cheile secrete nu trec prin mine și nu intră în repo: cheia `service_role`, parola bazei de date, tokenurile, cheia contului de serviciu Google Cloud, cheia App Store Connect, keystore-ul Android.
- Orice schimbare în cloud se face doar cu aprobarea ta, de fiecare dată, cu o rulare de probă (`--dry-run`) înainte.

## 1. Hotărâri și cerințe înainte de lansare

### Hotărârile tale (23.12.2026)

- [x] **Id-ul aplicației: `ro.samipinte.forma`** (hotărârea ta, 25.12.2026), pe ambele platforme. Schimbat în Etapa 11, pasul 11B:
  - Android: `applicationId` și `namespace` în `android/app/build.gradle.kts`, pachetul din `MainActivity.kt` (mutat în `kotlin/ro/samipinte/forma/`);
  - iOS: `PRODUCT_BUNDLE_IDENTIFIER` în toate configurațiile (testele: `ro.samipinte.forma.RunnerTests`) și numele schemei de URL din `Info.plist`;
  - `test/app/native_config_test.dart` îl verifică. După prima publicare nu se mai poate schimba.
  - **Redirect-urile Supabase nu se schimbă:** linkurile din emailuri folosesc schema `forma://auth-callback`, care nu conține id-ul.
  - **Tu, la crearea aplicațiilor:** în Play Console și în App Store Connect (plus App ID-ul din Apple Developer) id-ul trebuie să fie exact acesta. Linkul spre Google Play pentru `private.store_links` (§11) va fi `https://play.google.com/store/apps/details?id=ro.samipinte.forma`.
- [x] **Doar iPhone și doar portret, la prima versiune** (hotărârea ta, 25.12.2026). Aplicat la sfârșitul Etapei 10:
  - iOS: `TARGETED_DEVICE_FAMILY = 1` și doar `UIInterfaceOrientationPortrait` în `Info.plist`. Pe iPad, aplicația pentru iPhone rulează în modul de compatibilitate, deci App Store nu cere capturi de iPad;
  - Android: `MainActivity` cu `android:screenOrientation="portrait"`. Pe ecranele mari (tablete, pliabile deschise), Android 16+ ignoră blocarea orientării pentru aplicațiile cu `targetSdk` 36+; acolo aplicația poate apărea și culcată, cu aceeași aranjare îngustă;
  - `test/app/native_config_test.dart` verifică cele trei fișiere.
- [x] **Numele din magazine** (hotărârea ta, 25.12.2026): „Forma: plan de antrenament” (ro) și „Forma: Workout Planner” (en), în `design/magazine/` și în `test/store_texts_test.dart`.
- [ ] **Tu, înainte de publicare: numele „Forma” e liber ca marcă și în magazine.**
  - **EUIPO** (eSearch plus / TMview), în clasele 9 (aplicații), 41 (antrenament, fitness) și 42 (software ca serviciu): mărci „FORMA” sau foarte asemănătoare, înregistrate sau în curs;
  - **OSIM** (baza de date a mărcilor din România), aceleași clase;
  - **Google Play** și **App Store**: aplicații numite „Forma” sau „Forma: …” în fitness; App Store Connect refuză un nume deja folosit de altă aplicație, așa că numele se rezervă la crearea aplicației;
  - dacă apare un conflict, numele se schimbă înainte de capturile de ecran și de texte (`design/magazine/`, `app_ro.arb` / `app_en.arb`, numele de sub iconiță).
- [x] **Vârsta: rămâne declarația de 16+, fără verificare cu acte.** Cum e acum:
  - Comunitatea cere anul nașterii, fără să arate pragul, și calculează pe telefon cu vârsta cea mai mică posibilă;
  - pe telefon rămâne doar rezultatul (16+ / sub 16), în `community.json`;
  - corectura „Am greșit anul nașterii” din Profil se poate folosi o singură dată;
  - în profil ajunge doar categoria (sub 16 / 16–17 / 18+), iar regulile serverului permit scrierea în Comunitate doar cu 16+.

  **La chestionarele de clasificare** (Google Play, Apple) se răspunde că utilizatorii pot comunica între ei (secțiunile 7 și 8).
- [x] **Ocolirea suspendării cu un cont nou: acceptată pentru prima versiune**, fără identificarea telefonului.
  - Ștergerea contului șterge și suspendările lui, deci cine e suspendat definitiv își poate face alt cont.
  - **Opțional, mai târziu:** la înscriere, emailul unui cont suspendat e refuzat. Asta ar cere păstrarea unei amprente a emailului după ștergere (de exemplu un hash), trecută în Politica de confidențialitate, cu temei și durată.
- [x] **Eu (Etapa 6, pasul 6D, făcut):** **ieșirea automată din panoul de administrare** după 30 de minute fără activitate (clic, tastă, derulare), cu avertizare cu un minut înainte și „Rămân conectat”.

### Comunitatea: ce cere Apple pentru conținutul scris de utilizatori

Apple cere filtrare, raportare, blocarea utilizatorilor abuzivi și un contact publicat. În motivele de respingere mai apar două lucruri: blocarea trebuie să anunțe și moderatorii, iar Termenii trebuie să spună clar că nu se tolerează conținutul ofensator.

**Ce avem deja:**
- **Filtrarea:** lista de cuvinte e pe server și o editează adminul. Un mesaj cu un cuvânt din listă e ascuns automat („Ascuns până la verificare”) și ajunge la moderare.
- **Raportarea:** apăsare lungă pe mesaj, apoi motivul; după 3 raportări mesajul se ascunde automat; moderatorii locali și panoul închid cazurile. Termenul de răspuns ține de organizare: Apple vrea o reacție rapidă, de obicei sub 24 de ore.
- **Blocarea:** „Blochează pe {nume}”, cu confirmare; ținută pe server (rămâne și pe un telefon nou); mesajele celui blocat dispar imediat; deblocarea din „Persoane blocate”.

**Ce lipsea:**
- [ ] **Contactul publicat.**
  - **Eu (Etapa 6, pasul 6B, făcut):** „Ajutor și contact” în Profil, cu emailul și pagina de suport, din `FORMA_SUPPORT_EMAIL` și `FORMA_SUPPORT_URL` (în `env/*.json` și ca variabile de mediu în Codemagic). Fără valori, rândurile nu apar.
  - **Tu:** o adresă de suport pe domeniul aplicației (poate fi același domeniu ca la SMTP) și o pagină de suport. Pagina de suport e cerută oricum de App Store Connect.
  - **Avocatul:** adresa intră și în Termeni, și în Politică.
- [ ] **Blocarea anunță moderatorii.**
  - **Eu (Etapa 6, pasul 6C, făcut):** blocarea pornită dintr-un mesaj trimite și o raportare a mesajului, cu motivul „blocat”. Se numără la pragul de 3, dar o persoană contează o singură dată pentru același mesaj (raportare + blocare = 1). Motivul apare în panou și în moderarea locală.
  - **Împreună:** migrarea e pe forma-dev (23.12.2026, după dry-run); în producție, odată cu celelalte.
- [ ] **Toleranța zero în Termeni.**
  - **Eu (Etapa 6, pasul 6E, făcut):** secțiunea „Conținut interzis și urmări” (ascundere, suspendare temporară sau definitivă) în Termenii de test, marcată pentru avocat; regula „Fii respectuos” din aplicație trimite la ea.
  - **Hotărârea ta (23.12.2026):** în prima versiune administratorii nu șterg conturi; cea mai aspră urmare e suspendarea definitivă din Comunitate (motiv obligatoriu, în jurnal, se poate ridica). Termenii de test sunt la versiunea `test-2`.
  - **Avocatul:** forma finală a secțiunii, în Termenii reali (secțiunea 3).

## 2. Conținutul

- [ ] **Tu:** **clipurile reale ale exercițiilor.** Drumul e gata de la pasul 14: bucket-ul `exercise-clips`, descărcarea, cache-ul, redarea, silueta fără internet.
  - **Specificațiile**, din `design/animatii/CLIPURI.md`:
    - MP4 H.264, 8 s, 2 repetări, în buclă fără tăietură vizibilă;
    - fundal `#0B0C0E`, fără sunet, 720p, cel mult 2 MB, fără watermark vizibil;
    - numele fișierului = id-ul exercițiului, cu `_` (`dumbbell_shoulder_press.mp4`).
  - Tabelul cu corespondența dintre prompturi și exerciții e tot acolo.
  - **Eu:** câte o migrare pentru fiecare clip (bucla, repetările, tempo-ul, faza de început, indicațiile).
  - **Tu:** urci clipurile în bucket-ul `exercise-clips` din consolă și aprobi migrarea.
- [ ] **Tu (cu un antrenor):** **verificarea conținutului de antrenament.** Corecturile intră prin migrări (eu).
  - **Ghidurile celor 41 de exerciții din Etapa 3** (ro și en), scrise fără verificare de specialitate. Le găsești în `lib/l10n/app_*.arb`:
    - pașii și greșelile frecvente: cheile `guide…`;
    - indicațiile scurte din player: cheile `cue…`;
    - pașii încălzirii din Ghidat: cheile `warmup…`.
  - **Cele 13 exerciții noi din pasul 14E** (sala de acasă din prompturi):
    - **lista:** genuflexiuni, împins la piept, împins deasupra capului și ridicări de bazin cu bara, tracțiuni asistate cu bandă, extensii triceps culcat cu bara EZ, tras și abdomene la scripete din genunchi, extensii fesieri la scripete, hiperextensii la 45°, extensii și flexii la atașamentul de bancă, roata din genunchi;
    - **de verificat:**
      - ghidurile ro/en (marcate în `app_ro.arb`);
      - seriile, repetările și greutățile de start din `ExerciseCatalog`: bara goală de 20 kg la exercițiile mari cu bara, 10 kg la bara EZ și la atașament;
      - zonele solicitate și locul în sesiuni (`SessionTemplates`, cu locul nou `glutes`);
    - **echipamentul cerut:**
      - genuflexiunile și împinsul la piept cu bara cer rackul;
      - împinsul și fluturările la scripete cer scripetele de sală, cu mânere din ambele părți, nu cel de perete.
  - **Greutățile implicite după sex** (`DefaultLoad` în `plan/domain/start_weight.dart`): la „Femeie” și „Prefer să nu spun”, valorile din catalog × 0,6 la partea de sus și × 0,8 la partea de jos, rotunjite la pas.
  - **Accentul** pe „Picioare și fesieri” / „Partea de sus” (`PlanGenerator.applyFocus`): mută o serie de la un exercițiu din cealaltă zonă; cel mult 4 serii pe exercițiu, cel puțin 2 la cel care cedează.
  - **Pragurile „Antrenamentului în plus”** (`MuscleFatigue`, `ExtraWorkoutPlanner` în `workout/domain/extra_workout.dart`):
    - fiecare serie de lucru din ultimele 72 de ore contează × 1 până la 24 h, × 0,6 între 24 și 48 h, × 0,3 între 48 și 72 h; mușchii secundari primesc jumătate;
    - o grupă cu scorul ≥ 6 pe 72 h e obosită și nu se alege;
    - o grupă cu scorul ≥ 6 pe 48 h a lucrat intens: niciun exercițiu cu greutăți care o solicită, nici ca mușchi secundar;
    - se aleg cele mai odihnite 2 grupe mari, plus un exercițiu de abdomen;
    - „a 3-a zi la rând” și peste 5 antrenamente pe săptămână dau avertisment;
    - la recuperare: 4 exerciții de mobilitate și cardio ușor de 10 / 15 / 20 de minute (la planuri de 30 / 45 / 60).
  - **Încălzirea** (28.12.2026; texte marcate în `app_ro.arb`, cheile `warmup…`): cele 5 variante de cardio de 3 minute (bicicletă, mers alert pe bandă – adăugat pe 31.12.2026, fără alergare și nu la dureri de șold, genunchi sau gleznă –, mers pe loc cu genunchii sus, pași laterali cu brațele sus, mers pe loc), ghidurile lor și zonele solicitate (`WarmupCardio` în `plan/domain/warmup.dart`). Tot aici: dacă rotirile și genuflexiunile din încălzire trebuie să țină cont de dureri (acum nu țin).
  - **Seria de încălzire** la primul exercițiu cu greutate (28.12.2026; `WarmupSet` în `workout/domain/warmup_set.dart`): 1 serie, 50% din greutatea de lucru, 8 repetări, apoi pauza de 90 s; minimul de 20 kg la bară și 10 kg la bara EZ. Nu apare în antrenamentele cu set de test.
  - **„Cum îl recunoști”** (31.12.2026): câte un text scurt pentru cele 24 de tipuri de aparate, ro și en, cheile `equipmentRecognize…` din `app_ro.arb` (marcate). Tot aici: unde se găsește fiecare aparat („La sală”, „Acasă”), în `placeDetail` din `onboarding_l10n.dart`.
  - **Împinsul cu bara pe banca cu suport** (31.12.2026): fără rack, deci fără brațe de siguranță. Ghidul spune „La greutăți mari, lucrează cu cineva lângă tine.” (`guideBarbellBenchPressStep3`). De hotărât dacă ajunge pentru începători și dacă setul de test e potrivit acolo.
  - **Exercițiile de pe banca pentru abdomene** (31.12.2026): „Abdomene pe banca declinată” și „Ridicări de genunchi pe banca declinată”, 3 × 10, fără greutate. De verificat ghidurile (`guideDeclineBench…`), unghiul mic, poziția cu capul în jos și zonele solicitate (lombar și șold).
  - **Trei pași schimbați** (28.12.2026): `guideOneArmDumbbellRowStep1`, `guideDumbbellKickbackStep1` (sprijin pe bancă, scaun sau genunchi) și `guideBarbellCurlStep1` (bara dreaptă sau EZ).
  - **Clipurile generate cu AI**, împreună cu ghidurile.

- [ ] **Tu (cu un nutriționist sau dietetician autorizat):** **verificarea nutriției**, înainte ca funcția să ajungă la utilizatori. Totul e în `lib/features/nutrition/domain/nutrition_calculator.dart`; corecturile le fac eu.
  - **Formulele și factorii:**
    - metabolismul de repaus: Mifflin–St Jeor; la „Nu specific”, media celor două formule;
    - factorul de activitate, din activitatea zilnică și antrenamentele pe săptămână din plan;
    - scopurile: Slăbire, Menținere, Creștere musculară, cu ritmul estimat arătat ca interval;
    - proteinele, grăsimile și carbohidrații; mai ales proteinele pe kilogram la greutăți foarte mari.
  - **Limitele de siguranță:**
    - sub 18 ani: doar Menținere (și dacă doar Comunitatea spune că e sub 18). De hotărât și dacă Mifflin–St Jeor e potrivit sub 18 ani sau dacă ținta trebuie ascunsă;
    - indicele de masă corporală sub 18,5: fără Slăbire;
    - ținta nu coboară niciodată sub metabolismul de repaus;
    - deficitul e de cel mult 500 kcal pe zi.
  - **Cazurile pe care aplicația nu le întreabă:** sarcina, alăptarea, diabetul, tulburările alimentare, bolile de rinichi. Ajunge nota din aplicație („Sunt estimări, nu sfat medical. Dacă ești însărcinată, ai diabet sau altă afecțiune, vorbește întâi cu un medic sau cu un nutriționist.”) sau e nevoie de o întrebare la configurare?
  - **Textele** (cheile `nutrition…` din `lib/l10n/app_ro.arb` și `app_en.arb`), mai ales notele de siguranță și „Cum am calculat”.
  - **Alimentele** (`tool/foods/foods.txt`): numele în română și unitățile marcate cu „~”, care sunt estimările noastre. Valorile vin din USDA.

## 3. Textele legale

- [ ] **Tu:** **Termenii și Politica de confidențialitate, verificate de un avocat GDPR.**
  - Acum sunt texte de test: `legal/test/termeni.md` și `confidentialitate.md`, marcate „TEST · nu pentru publicare”, cu linkuri spre GitHub. Local, versiunea e `test-1` din `supabase/seed.sql`; pe forma-dev, Termenii trec la `test-2` cu `tool/legal/forma_dev_terms_test2.sql`.
  - Consimțămintele din aplicație se leagă de versiunea documentelor.
  - Termenii au nevoie de secțiunea „Conținut interzis și urmări” (toleranță zero, cu ascundere și suspendare temporară sau definitivă) și de adresa de contact (secțiunea 1).
  - [ ] **Tu, cu avocatul:** **o versiune nouă cere din nou acceptarea?** Azi, nu: fiecare acord se salvează cu versiunea în vigoare atunci, dar aplicația verifică doar dacă acordul e dat, nu și versiunea. Conturile vechi rămân pe versiunea acceptată, iar cele noi acceptă versiunea nouă. Dacă avocatul cere reacceptarea la schimbări importante, construiesc un ecran care apare la pornire până la acceptare (eu, după hotărâre).
    - Întrebarea rămâne deschisă doar pentru Termeni și Politică.
  - **Hotărât (24.12.2026): toate acordurile de prelucrare sunt legate de versiunea textului:** „Datele de sănătate în cont”, „Statistici anonime”, „Noutăți prin notificări” și „Recunoaștere aparate în cloud”. Un „da” e valabil doar pentru versiunea la care s-a dat (`my_consents.is_current`; migrările `20261227100000_consent_versions` și `20261228100000_health_consent_version`).
    - O versiune nouă a unuia dintre texte (alt furnizor, altă regiune, alte date) oprește prelucrarea pentru toți cei care au acceptat versiunea veche, până răspund din nou:
      - datele de sănătate nu se mai sincronizează (serverul refuză citirea și scrierea copiei, `health_sync_allowed`); copia din cont nu se șterge, iar datele de pe telefon rămân;
      - statisticile se opresc în aplicație; noutățile nu se trimit;
      - funcția `recognize-equipment` refuză scanarea (403).
    - Aplicația cere din nou acordul: pentru sănătate, statistici și noutăți, câte un banner pe Azi cu foaia „Accept / Nu accept” (la sănătate, „Nu accept” șterge copia din cont, ca retragerea); pentru recunoaștere, foaia de la Scanare. Un refuz vechi rămâne refuz și nu se cere din nou.
    - De aceea, o versiune nouă a acestor texte se publică doar pentru o schimbare reală, nu pentru corecturi.
  - Ce trebuie să conțină Politica, din deciziile Etapei 5:
    - **Unde stau datele.** Toate datele sunt în UE:
      - Supabase, în Frankfurt;
      - PostHog (statistici) și Sentry (rapoarte de erori), ca împuterniciți, în regiunea UE;
      - pentru PostHog și Sentry: temeiul (consimțământul, bifa „Statistici anonime”), lista datelor din README („Statistici și rapoarte de erori”) și cum se retrage acordul.
    - **Datele de sănătate.** Planul, istoricul, accidentările și sexul ajung pe server doar cu acordul separat pentru datele de sănătate; fără el rămân pe telefon. La retragere, copia din cont se șterge.
    - **Nutriția** (01.01.2027): înălțimea, greutatea, vârsta, scopul și jurnalul alimentar sunt tot date de sănătate. Același acord, aceeași versiune, aceeași retragere. Textul acordului din aplicație le numește acum, deci **la publicare e nevoie de o versiune nouă a documentului `health_data`**: cine a acceptat textul vechi nu a acceptat și nutriția.
      - „Șterge datele de nutriție” din Profil le șterge de pe telefon și din cont. Pe server rămâne doar momentul ștergerii (`nutrition_deletions`), până la ștergerea contului; apare și în export. De trecut în Politică.
      - Ordinea: întâi versiunea nouă a documentului, apoi migrarea `20270101100000_nutrition`. Invers, un „da” dat pentru textul vechi ar ajunge și pentru nutriție. Pe forma-dev sunt făcute amândouă (02.01.2027); în producție, în aceeași ordine.
    - **Comunitatea:**
      - pe server ajunge doar codul localității alese, niciodată coordonatele (localitatea cea mai apropiată se calculează pe telefon);
      - pentru vârstă, doar categoria (sub 16 / 16–17 / 18+), nu anul nașterii.
    - **Mesajele la ștergerea contului.** Mesajele din Comunitate se șterg odată cu contul.
      - Excepție: cele raportate și aflate în moderare se păstrează cel mult 90 de zile de la prima raportare, doar pentru moderare, apoi se șterg automat.
      - Dacă moderarea se închide mai devreme și autorul și-a șters contul, mesajul se șterge la închiderea cazului.
    - **Jurnalul de administrare:**
      - ștergerea unui cont lasă în jurnal doar faptul că un cont a fost șters și ora, fără id, email sau alte date;
      - intrările mai vechi „rol dat / luat” rămân, cu un id care după ștergere nu mai e legat de niciun nume, email sau profil.
    - **Cât păstrăm** (pasul 16, jobul zilnic `forma-retention`):
      - jurnalul de administrare: 2 ani;
      - suspendările încheiate: 2 ani de la final;
      - conturile neconfirmate: 7 zile de la ultimul email de confirmare, cu profilul și acordurile lor.
    - **Dreptul de acces.** „Exportă datele mele” din Profil dă un fișier JSON cu datele din cont și de pe telefon. Pozele de progres nu sunt incluse, pentru că stau doar pe telefon (criptate; sincronizarea lor vine abia în Etapa 6).
    - **Ștergerea contului**, din aplicație și de pe pagina web (secțiunea 5).
    - **Recunoașterea aparatelor** (Etapa 7; textul de test e în `legal/test/confidentialitate.md#recunoasterea-aparatelor`):
      - **operatorul:** Google Vertex AI (Google Cloud), regiunea UE, ca împuternicit; acordul separat, cerut la prima scanare și retras din Profil;
      - **ce pleacă:** poza micșorată (≤ 1024 px, JPEG fără EXIF) și „sală” / „acasă”; fără nume, email sau locație;
      - **ce păstrăm:** poza nu se păstrează la noi (nici în Storage, nici în jurnale); doar numărul de scanări pe zi, azi și ieri, pentru limita de 30;
      - **ce păstrează Google:** după verificarea de mai jos (secțiunea 4b).
    - **Calendarul:**
      - evenimentele au titlul neutru „Forma · Antrenament”, fără greutăți, exerciții sau accidentări;
      - intervalele ocupate (fără titluri) se citesc doar cu bifa separată și doar pe telefon;
      - nimic din calendar nu pleacă de pe telefon.
- [ ] **Tu:** **textele reale pe o pagină publică a aplicației**, cu un URL stabil (pentru magazine și pentru `legal_documents`). Tot atunci, textele emailurilor din `supabase/templates/`.
- [ ] **Împreună:** **versiunea reală în `legal_documents`** pe serverul de producție. Eu pregătesc comanda SQL, tu o rulezi în consolă. Fără ea nu se pot crea conturi.

## 4. Serverul de producție „forma” (Supabase)

- [ ] **Tu:** **proiectul `forma`**:
  - în regiunea **Frankfurt (eu-central-1)**, pe planul **Pro**;
  - cu backup și **PITR** pornite;
  - parola bazei de date o păstrezi tu.
- [ ] **Împreună:** **migrările**, toate din `supabase/migrations/`, doar după aprobarea ta:
  1. tu faci `npx supabase login` și `link` pe proiectul `forma`;
  2. eu rulez `db push --dry-run` și îți arăt lista;
  3. aplicăm doar după ce aprobi.

  Fără `seed.sql`: documentele de test și grupurile de test nu ajung în producție.
- [ ] **Tu:** **setările din consolă** (aceleași ca pe forma-dev, din `supabase/config.jsonc`):
  - **Hooks:** Authentication › Hooks › Custom Access Token → `private.custom_access_token_hook` (rolul `app_role` în token);
  - **Email:** în Authentication › Sign In / Providers › Email:
    - „Confirm email” pornit;
    - „Secure password change” pornit;
    - parola de minimum 8 caractere;
    - 60 s între emailuri;
    - linkurile valabile o oră (3600 s);
  - **Redirect:** Authentication › URL Configuration › Redirect URLs: `forma://auth-callback` (fără el, linkurile din emailuri nu deschid aplicația);
  - **MFA:** Authentication › Multi-Factor › „Authenticator app (TOTP)” pornit (fără el, adminii nu ajung la `aal2`, iar funcțiile de admin refuză).
- [ ] **Tu:** **SMTP propriu și șabloanele de email în română.** Serverul de email inclus în Supabase trimite doar câteva emailuri pe oră și doar către membrii echipei.
  - **Tu:** un furnizor (de exemplu Resend, Postmark sau Brevo), cu domeniul aplicației (SPF, DKIM); datele lui intră în Authentication › Emails › SMTP Settings.
  - **Împreună:** șabloanele din `supabase/templates/` (confirmare, parolă uitată), cu subiectele din `supabase/config.jsonc`. Eu revizuiesc textele, tu le pui în Authentication › Emails.
  - **După aceea, opțional:** emailul cu răspunsul la cererea de grup (o funcție pe server; în TODO).
- [ ] **Tu:** **adminii de producție.** Pentru fiecare:
  1. își face cont din aplicație;
  2. primește rolul din SQL Editor: `select private.set_role('email', 'admin');`;
  3. își activează TOTP la prima intrare în panou.

  Panoul rulează doar local (README, „Panoul de administrare, local”).
- [ ] **Tu:** **`env/prod.json`**, după `env/example.json` (nu intră în git):
  - URL-ul proiectului și cheia publică (`sb_publishable_…`);
  - cheile PostHog și Sentry de producție;
  - `FORMA_ENVIRONMENT` = `prod`.

  Cheia secretă nu se pune nicăieri: aplicația o refuză.
- [ ] **Împreună:** **migrarea de curățare** (`20261224110000_retention`). E aplicată pe forma-dev (23.12.2026, după dry-run). În producție intră odată cu celelalte.

## 4b. Recunoașterea aparatelor (Google Cloud, Vertex AI)

Funcția `recognize-equipment` e scrisă și testată doar pe serverul local (Etapa 7) și nu e publicată nicăieri. Fără ea, aplicația trece curat la alegerea din listă (testat: serverul răspunde 404). Modelul se alege după măsurătoare (`tool/vision_eval/`) și e doar o setare.

- [ ] **Tu:** **contul și proiectul Google Cloud de producție**, separat de proiectul măsurătorii:
  - facturarea pe contul firmei sau al tău;
  - API-ul Vertex AI pornit;
  - accesul la modelul ales, în regiunea **„eu”** (multi-regiunea UE). Funcția refuză orice altă regiune.
- [ ] **Tu:** **alerta de buget** pe proiect (de exemplu, la 50%, 90% și 100% dintr-o sumă lunară), cu email către tine. Opțional, o cotă de cereri pe minut pentru Vertex AI. Limita din aplicație e de 30 de scanări pe zi și pe cont.
- [ ] **Tu:** **contul de serviciu** doar pentru funcție, cu un singur rol: **Vertex AI User** (`roles/aiplatform.user`).
  - Cheia JSON o creezi tu și o pui **doar în secretele funcției** (Supabase › Edge Functions › Secrets, sau `npx supabase secrets set` rulat de tine). Niciodată în repo, în aplicație, în panou sau în chat.
  - La nevoie o rotești din consola Google (o cheie nouă, apoi o ștergi pe cea veche).
- [ ] **Tu, cu avocatul:** **condițiile Google pentru date.**
  - Cât păstrează Google pozele trimise la Vertex AI (cache, jurnalele pentru abuz) și dacă le folosește la antrenarea modelelor. Acolo unde se poate, păstrarea zero.
  - Cloud Data Processing Addendum acceptat în contul Google Cloud.
  - Rezultatul intră în Politică (secțiunea 3) și în formularele magazinelor (secțiunea 10).
- [ ] **Împreună:** **migrările** `20261226100000_equipment_recognition_consent`, `20261226110000_equipment_recognition_usage` și `20261227100000_consent_versions`. Sunt aplicate pe forma-dev (24.12.2026, după dry-run); în producție intră odată cu celelalte, cu dry-run și aprobarea ta (secțiunea 4). A doua programează jobul zilnic `forma-recognition-usage`.
- [ ] **Împreună:** **documentul nou în `legal_documents`** (`equipment_recognition`, secțiunea din Politică), pe forma-dev și în producție. Eu pregătesc comanda SQL, tu o rulezi în consolă (pentru forma-dev: `tool/legal/forma_dev_equipment_recognition_test1.sql`). Fără el acordul nu se poate salva, iar scanarea rămâne pe alegerea din listă.
- [ ] **Împreună:** **publicarea funcției**, întâi pe forma-dev, după aprobarea ta:
  - secretele: `RECOGNITION_MODEL` (după măsurătoare), `RECOGNITION_REGION=eu`, `RECOGNITION_EFFORT`, `GOOGLE_CLOUD_PROJECT`, `GOOGLE_SERVICE_ACCOUNT_JSON`;
  - verificarea JWT pornită (implicit);
  - funcția nu folosește cheia `service_role`.
- [ ] **Tu:** **testul pe telefon**, pe forma-dev: prima scanare cere acordul; cu acord, aparatul e recunoscut; „Aleg manual” și retragerea din Profil trec la alegerea din listă; fără internet, alegerea merge.

## 5. Pagina web pentru ștergerea contului (cerută de Google Play)

- [ ] **Eu (pas separat):** o pagină statică pentru Cloudflare Pages:
  - verificarea se face prin linkul din email (Supabase Auth, `shouldCreateUser: false`), cu un răspuns neutru care nu spune dacă adresa are cont;
  - pagina de confirmare apelează `delete_my_account()`;
  - textele sunt în română și engleză.
- [ ] **Tu:** contul Cloudflare, publicarea paginii și domeniul ei. Linkul îl treci în Play Console (secțiunea 7).

## 6. Statistici și rapoarte de erori (PostHog, Sentry)

- [ ] **Tu:** pentru forma-dev, lista din TODO („De făcut de tine: PostHog și Sentry”): proiectul PostHog EU, organizația Sentry EU, setările, testul pe telefon.
- [ ] **Tu:** **un proiect PostHog separat pentru producție**, tot pe `eu.posthog.com`, ca datele de test să nu se amestece cu cele reale. Aceleași setări ca la dev:
  - „Discard client IP data” pornit;
  - capturile automate, session replay și surveys oprite;
  - păstrarea datelor cea mai scurtă din plan;
  - fără destinații care trimit datele mai departe.
- [ ] **Tu:** **același proiect Sentry**, deosebit prin `environment` (`dev` / `prod`, din `FORMA_ENVIRONMENT`).
- [ ] **Tu:** **regula Sentry pentru crash-urile native** (Java, Kotlin, Swift), care nu trec prin filtrul din aplicație. În Settings › Security & Privacy › Advanced Data Scrubbing, o regulă cu metoda **Remove** pe:
  - `contexts.device.name`, `contexts.device.id`, `contexts.device.timezone`;
  - `contexts.culture.timezone`;
  - `contexts.device.connection_type`, `contexts.device.carrier`.

  Verifică selectorii cu „Preview” pe primul eveniment primit.
- [ ] **Împreună:** **fișierele PostHog și Sentry pe iOS.** `DeviceTelemetryFiles` șterge doar căile de pe Android și `INSTALLATION`; pe iOS căile nu sunt verificate.
  - **De verificat:** după retragerea acordului, în containerul aplicației nu mai rămâne:
    - id-ul Sentry (`Library/Caches/io.sentry/…`, fișierul `installation`);
    - coada PostHog (`Library/Application Support/…posthog…`).
  - **Fără Mac (Xcode › Download Container):** eu adaug un ecran de depanare, doar în build-ul de test, care listează fișierele din containerul aplicației înainte și după retragere. Tu faci testul pe iPhone, din TestFlight.
  - Căile găsite le adaug în `device_telemetry_files.dart`.
  - **Tot atunci:** notificările push nu ajung în PostHog (`CAPTURE_PUSH_NOTIFICATION_OPENED` e oprit în `Info.plist`).

## 7. Android și Google Play

- [ ] **Tu:** **cheia de încărcare** (upload keystore):
  - o generezi la tine cu `keytool`;
  - o păstrezi în afara repo-ului, cu o copie de rezervă;
  - cheia finală o păstrează Google Play App Signing.
- [ ] **Eu:** **build-ul de lansare semnat** cu această cheie. Acum `release` folosește cheia de debug. Datele vin din `android/key.properties`, ignorat de git, pe care îl completezi tu.
- [x] **Eu (Etapa 10B): build-ul de release verificat**, deocamdată semnat cu cheia de debug:
  - comanda: `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` (la lansare, plus `--dart-define-from-file=env/prod.json`);
  - **R8** (minify + shrink) rulează cu regulile aduse de pluginuri, fără clase lipsă. Fișierul de corespondență e în `build/app/outputs/mapping/release/mapping.txt`;
  - **obfuscarea Dart:** simbolurile rămân local în `build/symbols/` (ignorat de git). Fără ele, erorile din Sentry arată nume ascunse. Codul nu depinde nicăieri de numele claselor (`runtimeType`), deci obfuscarea nu schimbă comportamentul;
  - **AAB-ul are ~66 MB,** dar cea mai mare parte (simbolurile de depanare ~32 MB, mapping ~5 MB) rămâne la Google Play și nu ajunge pe telefoane. Descărcarea estimată pe un telefon arm64 e de ~13–14 MB;
  - **rețeaua:** `network_security_config.xml` permite doar HTTPS în release; build-ul de debug permite HTTP doar către emulator / localhost, pentru Supabase local. Partea de Dart refuza deja `http` în afara debug (`BackendSetup`, `TelemetrySetup`);
  - **backup-ul Android** (cloud și transfer pe telefon nou) exclude: pozele criptate, cheile din secure storage, id-urile de telemetrie (PostHog, Sentry, `telemetry_state.json`), preferințele notificărilor și, nou, `calendar.json` (id-urile evenimentelor din calendar sunt locale telefonului; după restaurare, sincronizarea ar putea muta sau șterge evenimente străine);
  - **testele de flux pe telefon** (build de profile): `flutter drive --profile -d <telefon> --driver=test_driver/integration_test.dart --target=integration_test/flows_test.dart`. Refolosesc testele din `test/features/` (chestionarul, Etapa 4, Etapa 5).
- [ ] **Tu (la lansare): simbolurile în Sentry**, cu tokenul tău, după fiecare build trimis în magazin (eu nu am și nu cer tokenul):
  - `sentry-cli debug-files upload --org <org> --project <proiect> build/symbols`;
  - `sentry-cli upload-proguard --org <org> --project <proiect> build/app/outputs/mapping/release/mapping.txt`.

  Păstrează `build/symbols/` și `mapping.txt` pentru fiecare versiune publicată: fără ele, erorile acelei versiuni nu mai pot fi citite.
- [ ] **Tu:** **contul de dezvoltator Google Play** și aplicația în Play Console:
  - fișa magazinului, în română și engleză, cu capturile de ecran. Textele sunt în `design/magazine/ro.md` și `en.md` (Etapa 10F): numele, descrierile, cuvintele cheie, notele pentru reviewer;
  - chestionarul de clasificare a conținutului: utilizatorii pot comunica între ei (chat în grupuri, cu filtrare, raportare și blocare); vârsta e declarată (16+), fără verificare cu acte (secțiunea 1);
  - publicul țintă: 16+;
  - **Data safety**, cu răspunsurile propuse în secțiunea 10;
  - linkul Politicii de confidențialitate și linkul paginii de ștergere a contului (secțiunea 5);
  - accesul pentru recenzori: un cont de test confirmat, cu instrucțiuni (notele din `design/magazine/en.md`).
- [ ] **Tu:** **contul de test pentru recenzori** (Google și Apple), pe serverul de producție. Notele din `design/magazine/` promit trei lucruri:
  - contul e confirmat și are un plan salvat (cu acordul pentru datele de sănătate);
  - e membru al unui grup de test „Forma Review”, cu câteva mesaje;
  - emailul și parola sunt în câmpurile „Sign-in information” / „App access”.

  Grupul se creează din panou, ca orice grup. Dacă schimbi numele grupului, schimbă-l și în note.
- [ ] **Tu:** **testarea internă** în Play Console înainte de producție, cu un AAB din `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json`.

## 8. iOS fără Mac (Apple Developer, Codemagic, TestFlight)

- [ ] **Tu:** **Apple Developer Program** (99 USD pe an; ca organizație cere un număr D-U-N-S). Apoi App ID-ul, cu id-ul ales la secțiunea 1, și aplicația în App Store Connect.
- [ ] **Tu:** **cheia App Store Connect API** (Issuer ID, Key ID, fișierul `.p8`):
  - o creezi în App Store Connect › Users and Access › Integrations;
  - o pui **doar tu** în Codemagic (Team settings › Integrations › Developer Portal);
  - nu mi-o trimiți și nu intră în repo.
- [ ] **Tu:** **contul Codemagic**, legat de repo. Valorile din `env/dev.json` și `env/prod.json` intră ca **variabile de mediu** în Codemagic: un grup pentru dev, unul pentru prod, cu cele secrete marcate „Secure”. Build-ul le transformă în `--dart-define`.
- [ ] **Eu (pas separat):** **`codemagic.yaml`**: build-ul iOS, semnarea automată prin integrarea de mai sus și trimiterea în TestFlight. Îl scriu după ce există contul și grupurile de variabile, ca numele să se potrivească.
- [x] **Eu (Etapa 10C): ce s-ar fi făcut pe Mac și se poate scrie ca fișier:**
  - **`ios/Runner/PrivacyInfo.xcprivacy`**, inclus în ținta Runner. Are API-ul cu motiv folosit de codul nostru (data fișierelor din cache-ul clipurilor, `C617.1`) și datele colectate, aceleași ca la App Privacy (secțiunea 10). Pluginurile au manifestele lor.
  - **Textele permisiunilor în română și engleză:** `ro.lproj/` și `en.lproj/InfoPlist.strings`, cu `ro` în lista de localizări a proiectului și `CFBundleLocalizations` (ro, en) în `Info.plist`. Fără `CFBundleLocalizations`, iOS ar da aplicației doar engleza.
  - **Permisiunile pentru `permission_handler`:** fără Podfile. Flutter 3.50 folosește Swift Package Manager, iar `posthog_flutter` și `sentry_flutter` există doar așa, deci build-ul iOS nu poate trece pe CocoaPods. Cu Swift Package Manager, `permission_handler` 9.7 pornește singur permisiunile ale căror texte există în `Info.plist`: cameră, galerie, locație, calendar. Notificările sunt pornite implicit.
  - **Folderul pozelor exclus din backup-ul iCloud:** `AppDelegate.swift`, la fiecare pornire.
  - **`ITSAppUsesNonExemptEncryption` = false** în `Info.plist`: doar HTTPS și AES pentru fișierele de pe telefon. Tu confirmi la prima trimitere în App Store Connect.
- [ ] **Împreună, la primul build pe Codemagic** (nu se poate verifica pe Windows):
  - build-ul trece, inclusiv `project.pbxproj` editat de mână (fișierele noi din `ios/Runner`);
  - în jurnalul build-ului: `PERMISSION_HANDLER_VERBOSE=1` arată `PERMISSION_CAMERA`, `PERMISSION_LOCATION_WHENINUSE` și `PERMISSION_NOTIFICATIONS` = 1;
  - raportul de confidențialitate din Xcode (Organizer › Generate Privacy Report) conține manifestul aplicației și pe cele ale pluginurilor;
  - pe iPhone, dialogurile de permisiuni apar în română și în engleză, după limba telefonului;
  - dacă emailul de după încărcare (ITMS-90683) cere `NSMicrophoneUsageDescription` (pluginul camerei leagă și API-uri audio, deși Forma nu înregistrează sunet), se adaugă textul: „Forma nu înregistrează sunet. Camera e folosită doar pentru poze.” / „Forma never records audio. The camera is used only for photos.”
- [ ] **Tu:** **TestFlight pe iPhone**: testerii interni, apoi testele de la secțiunea 9.
- [ ] **Tu:** **App Store Connect:**
  - fișa aplicației și capturile de ecran;
  - clasificarea de vârstă: utilizatorii pot comunica între ei (conținut generat de utilizatori), cu vârsta declarată de 16+ (secțiunea 1);
  - **App Privacy**, cu răspunsurile propuse în secțiunea 10;
  - linkul Politicii;
  - contul de test pentru recenzie.

  Cerințele Apple pentru aplicațiile cu chat (filtrare, raportare, blocare, contact publicat) sunt în secțiunea 1.

## 8b. Permisiunile: lista finală (Etapa 10E)

Fiecare permisiune e cerută abia pe ecranul care o folosește, după un ecran al nostru care explică de ce. Refuzul nu blochează restul aplicației.

### Android (din manifestul final al build-ului de release)

| Permisiune | De ce | Unde e cerută |
|---|---|---|
| `CAMERA` | Recunoașterea aparatelor și pozele de progres | Chestionar › Scanare (și Profil › Echipament), Pozele de start, Înainte / după › poze noi. Dialog al sistemului, după explicația noastră |
| `ACCESS_COARSE_LOCATION` | O singură dată, ca să sugerăm localitățile din apropiere. Calculul se face pe telefon | Localitatea ta › „Folosește locația aproximativă” (la crearea contului și din Profil). Dialog al sistemului. Fără `ACCESS_FINE_LOCATION` |
| `READ_CALENDAR`, `WRITE_CALENDAR` | Antrenamentele în calendar; orele ocupate (fără titluri) pentru „Sugerează zile libere” | Profil › Calendar, după ecranul „Antrenamentele tale, în calendar”. Dialog al sistemului |
| `POST_NOTIFICATIONS` | Mementoul pentru pozele de progres | Înainte / după › memento, după ecranul „Memento pentru poze”. Dialog al sistemului (Android 13+) |
| `RECEIVE_BOOT_COMPLETED` | Mementoul programat rămâne după repornirea telefonului (`flutter_local_notifications`) | Fără dialog |
| `VIBRATE` | Notificarea mementoului poate vibra (`flutter_local_notifications`) | Fără dialog |
| `USE_BIOMETRIC`, `USE_FINGERPRINT` | Deschiderea pozelor private cu amprenta sau fața (`local_auth`). `USE_FINGERPRINT` e pentru Android 7–8 | Înainte / după, când pozele sunt blocate. Fără dialog de permisiune |
| `INTERNET`, `ACCESS_NETWORK_STATE` | Contul, sincronizarea, Comunitatea, statisticile cu acord. Starea rețelei: PostHog și playerul clipurilor | Fără dialog |
| `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | Internă (androidx.core), de semnătură: doar aplicația noastră o are | Fără dialog |

Scoase sau neadăugate:
- `WAKE_LOCK`: o adaugă playerul video (ExoPlayer), dar nu o folosim. Ecranul rămâne aprins în antrenament prin `wakelock_plus`, care nu are nevoie de ea. E scoasă din manifest cu `tools:node="remove"`.
- Galeria: fără `READ_MEDIA_IMAGES` sau `READ_EXTERNAL_STORAGE`. `image_picker` folosește selectorul de poze al sistemului, care nu cere permisiune.
- `ACCESS_FINE_LOCATION`: o aduce `geolocator`; e scoasă la fel, cu `tools:node="remove"`.
- Fără locația în fundal, fără microfon, fără `SCHEDULE_EXACT_ALARM`.

Data safety (secțiunea 10) și fișa din Play Console trebuie să rămână în acord cu tabelul. La orice plugin nou: `build/app/intermediates/merged_manifests/release/` arată ce permisiuni aduce.

### iOS (`Info.plist`, cu textele în `ro.lproj` și `en.lproj`)

| Cheie | De ce | Unde e cerută |
|---|---|---|
| `NSCameraUsageDescription` | Recunoașterea aparatelor și pozele de progres | Aceleași ecrane ca la Android |
| `NSPhotoLibraryUsageDescription` | O poză aleasă din galerie: un aparat de recunoscut sau o poză de progres | Butonul „Alege din galerie”. Selectorul sistemului (PHPicker) nu cere acces la toată galeria; textul rămâne pentru că `image_picker` îl cere |
| `NSLocationWhenInUseUsageDescription` (+ `NSLocationDefaultAccuracyReduced`) | Localitățile din apropiere, o singură dată, cu precizie redusă | Localitatea ta › „Folosește locația aproximativă” |
| `NSCalendarsUsageDescription` (iOS 16 și mai vechi), `NSCalendarsFullAccessUsageDescription` (iOS 17+) | Ca la Android | Profil › Calendar |
| `NSFaceIDUsageDescription` | Deschiderea pozelor private cu Face ID | Înainte / după, când pozele sunt blocate |
| Notificările (fără cheie în `Info.plist`) | Mementoul pentru poze | Înainte / după › memento, după ecranul nostru |

Fără microfon. Dacă Apple cere totuși `NSMicrophoneUsageDescription` la încărcare, textul e pregătit în secțiunea 8.

## 9. Testele rămase pe telefon

- [ ] **Tu:** **testul cu două dispozitive simultan** (cu emulatorul sau cu un al doilea telefon), cu două conturi din aceeași zonă:
  - mesajele în timp real, în ambele sensuri, și punctul de pe tabul Comunitate la un mesaj de pe celălalt dispozitiv;
  - „Bravo”, blocarea, raportarea și mesajul ascuns (automat sau de moderator), văzut pe celălalt dispozitiv;
  - cererea de grup: „În curs de aprobare” pe al doilea cont din aceeași localitate;
  - suspendarea din panou văzută pe telefon („Contul tău e suspendat…”, cu motivul, temporară și definitivă), apoi ridicarea ei: grupul revine la următoarea deschidere a tabului.
- [ ] **Tu:** **testele rămase din panou.** Ai testat deja pe forma-dev (23.12.2026) intrarea cu TOTP, aprobarea cererii de grup, raportările și moderatorul local.
  - **Pregătirea:**
    - rolul de admin pentru contul tău, din SQL Editor;
    - TOTP activ (secțiunea 4);
    - panoul pornit cu `flutter run -d chrome -t lib/admin/main.dart --dart-define-from-file=env/dev.json`.
  - **Testele rămase:**
    - **respingerea** unei cereri de grup, cu motiv;
    - **suspendarea și ridicarea**;
    - **anunțurile:**
      - creat pentru zona ta, apare deasupra chatului;
      - „×” îl ascunde doar pe telefonul tău;
      - „Oprește” din panou îl scoate pentru toți;
    - **jurnalul**, inclusiv o intrare „Curățare automată” după prima rulare a jobului de curățare;
    - **versiunea minimă:**
      - o versiune mai mare decât cea instalată blochează aplicația cu „Actualizează aplicația”;
      - după „Fără minim” în panou, „Verifică din nou” o deblochează;
    - **contul fără rol:** „Contul nu are acces”.
- [ ] **Tu:** **testele de pe Android încă nebifate.** Lista e în `TODO.md`, cu detaliile, la punctele cu același nume:
  - reminderul programat pentru poze;
  - notificarea pauzei;
  - pozele corpului din galerie;
  - Comunitatea pe un telefon Android;
  - calendarul pe un telefon Android;
  - ștergerea contului cu calendarul fără acces;
  - contul întâi pe o instalare curată;
  - alt cont pe același telefon;
  - sincronizarea după reinstalare;
  - clipul de probă.
- [ ] **Tu:** **pe iPhone, prin TestFlight** (lista de la „De făcut pe Mac”, mutată aici):
  - **Camera și pozele de start:**
    - dialogul de permisiune apare abia după ecranul cu explicația;
    - după refuz, „Deschide Setările” duce în Setări, iar la revenire camera pornește singură;
    - camera frontală e implicită; merg comutarea pe cea din spate, temporizatorul de 10 s, „Refă” și „Folosește poza”;
    - pozele nu apar în aplicația Poze și nici în alt album;
    - Scanare: blițul (doar camera din spate), „Alege din galerie”, profilul Sală / Acasă;
    - camera se închide când aplicația trece în fundal și se redeschide la revenire;
    - gestul de întoarcere (glisare din stânga) și „Reduce Motion”.
  - **Pozele private:**
    - cheia rămâne în Keychain după repornirea telefonului și după o actualizare a aplicației; pozele se deschid;
    - Comparatorul:
      - Face ID apare singur la deschidere;
      - „Renunță” lasă pozele blocate;
      - codul telefonului merge ca alternativă;
      - pe un iPhone cu Touch ID, textele spun „Touch ID”;
    - în comutatorul de aplicații pozele sunt acoperite de siluete, iar după revenirea din fundal Face ID apare din nou;
    - pe un iPhone fără cod pozele se deschid, cu nota „Pune o blocare pe telefon…”;
    - pozele din galerie: selectorul sistemului fără acces la toate pozele, poza în portret apare dreaptă.
  - **„Exportă datele mele”:** „Descarcă fișierul” deschide „Salvează în Fișiere”; fișierul ajunge acolo și se deschide.
  - **Reminderul pentru poze:**
    - explicația apare după „Salvează și începe”, apoi dialogul sistemului;
    - după „Nu acum”, Comparatorul arată „Notificări oprite”, iar „Pornește notificările” cere dialogul;
    - după refuz, „Deschide Setările” duce în Setări; la revenire, cu notificările pornite, cardul arată „Îți amintim dimineața, la 4 săptămâni”;
    - notificarea arată bine (titlu, text), cu aplicația deschisă și închisă: Profil › „Trimite notificarea pozelor acum”, în build-ul de test;
    - notificarea apare la 09:00 în ziua din „Următoarele poze” (de probat cu data telefonului mutată); după o sesiune nouă de poze, data se mută;
    - Forma apare în Setări › Notificări abia după ce s-a cerut permisiunea, nu la pornire.
  - **Notificarea pauzei:** apare la final când ieși din aplicație în timpul pauzei și dispare la revenire.
  - **Calendarul:**
    - dialogul cere accesul complet (iOS 17+: „Full Access”);
    - evenimentele „Forma · Antrenament” apar în calendarul ales (iCloud, Google adăugat în iOS);
    - se mută la „Mută pe altă zi” și dispar la „Sari peste” și la „Oprește și șterge”;
    - cu accesul retras din Setări nu se strică nimic (starea „fără acces”).
  - **Telemetria:** fișierele PostHog și Sentry (secțiunea 6).

## 10. Formularele magazinelor: răspunsurile propuse

Scrise din ce face codul acum. **Tu** le verifici, și cu avocatul, odată cu Politica, apoi le completezi în consolă. Dacă se schimbă ceva în aplicație până la lansare, le actualizez.

### Google Play: Data safety

- **Se colectează date?** Da.
- **Se partajează cu terți?** Nu. Supabase, PostHog, Sentry și Google Cloud (Vertex AI, pentru recunoașterea aparatelor) sunt furnizori de servicii (împuterniciți), ceea ce Google nu socotește partajare.
- **Criptate în tranzit?** Da (HTTPS).
- **Utilizatorii pot cere ștergerea datelor?** Da, din aplicație (Profil › Șterge contul) și de pe pagina web.

| Categorie Google | Ce anume | Obligatoriu? | De ce |
|---|---|---|---|
| Personal info › Name | prenumele; numele, opțional | doar pentru cont (aplicația merge și fără cont) | contul, Comunitatea (prenumele și inițiala) |
| Personal info › Email address | emailul contului | doar pentru cont | contul, autentificarea |
| Personal info › Phone number | telefonul, opțional | opțional | recuperarea contului |
| Personal info › Address | localitatea aleasă (codul SIRUTA) | doar pentru cont | grupul Comunității din zonă |
| Personal info › Other info | categoria de vârstă (sub 16 / 16–17 / 18+); sexul, doar în planul sincronizat | opțional | accesul la Comunitate; greutățile de start |
| Location › Approximate location | doar la „Localitatea din apropiere”: telefonul calculează localitatea, serverul primește doar codul ei | opțional | sugestia localității |
| Health and fitness › Health info | accidentările și zonele cu dureri din plan; înălțimea, greutatea, vârsta și scopul de la Nutriție | opțional, doar cu acordul pentru datele de sănătate | sincronizarea planului |
| Health and fitness › Fitness info | planul, programul, antrenamentele, jurnalul alimentar | opțional, doar cu acordul pentru datele de sănătate | sincronizarea între telefoane |
| Messages › Other in-app messages | mesajele din grupurile Comunității | opțional | Comunitatea, moderarea |
| App activity › App interactions | evenimentele din README, fără date personale | opțional, doar cu „Statistici anonime” | statistici |
| App info and performance › Crash logs, Diagnostics | rapoartele de erori, fără date personale | opțional, doar cu „Statistici anonime” | stabilitatea aplicației |
| Device or other IDs | id-ul anonim de instalare (PostHog, Sentry), șters la retragerea acordului | opțional, doar cu „Statistici anonime” | statistici, rapoarte de erori |
| Photos and videos › Photos | poza aparatului, micșorată și fără EXIF, trimisă spre recunoaștere; procesată pe loc („processed ephemerally”), nepăstrată la noi | opțional, doar cu „Recunoaștere aparate în cloud” | recunoașterea aparatelor (de reverificat după condițiile Google, secțiunea 4b) |

**Nu se colectează** (rămân doar pe telefon):
- pozele de progres; cele din scanare, fără acordul „Recunoaștere aparate în cloud”;
- calendarul;
- coordonatele;
- anul nașterii;
- contactele.

### Apple: App Privacy

- **Tracking:** nu. Aplicația nu leagă datele de date de la alte firme și nu are reclame.
- **Data Linked to You**, cu scopul App Functionality:
  - Contact Info: Name, Email Address, Phone Number;
  - Location: Coarse Location (doar codul localității, la „Localitatea din apropiere”);
  - Health & Fitness: Health, Fitness (și datele de nutriție; doar cu acordul pentru datele de sănătate);
  - User Content: Other User Content (mesajele din Comunitate);
  - User Content: Photos or Videos, doar dacă Google păstrează pozele mai mult decât durează cererea (Apple nu socotește colectare o poză procesată doar pe loc). De hotărât după secțiunea 4b.
  - Identifiers: User ID (id-ul contului).
- **Data Not Linked to You**, doar cu „Statistici anonime”, fără cont asociat și fără profil de persoană, cu scopurile Analytics și App Functionality:
  - Usage Data: Product Interaction;
  - Diagnostics: Crash Data;
  - Identifiers: Device ID (id-ul anonim de instalare).

## 11. În ziua lansării

- [ ] **Eu:** versiunea în `pubspec.yaml` (acum `0.16.0+2`; numărul de build doar crește) și notele versiunii.
- [ ] **Eu:** `bash tool/secrets_scan.sh`: caută chei, tokenuri și fișiere secrete în tot istoricul git. Ultima rulare: 25.12.2026, curat (Etapa 10A).
- [ ] **Tu:** build-urile de producție cu `env/prod.json` (`FORMA_ENVIRONMENT` = `prod`).
- [ ] **Tu:** după publicare, **linkurile spre magazine** în `private.store_links` (comanda SQL e în README), ca „Actualizează aplicația” să arate „Deschide magazinul”. Codul e gata de la pasul 14.
- [ ] **Tu:** versiunea minimă rămâne goală la prima lansare. Se pune din panou doar când o versiune veche trebuie oprită.
- [ ] **Tu:** în primele zile, urmărești Sentry (`environment: prod`) și jurnalul din panou.

## După lansare (nu blochează lansarea)

Rămân în `TODO.md`:
- notificările push;
- emailul cu răspunsul la cererea de grup;
- mesajele private;
- sincronizarea pozelor (Etapa 6);
- editorul de catalog din panou;
- indicațiile vocale;
- favoritele;
- textul despre dezinstalare în viitoarele Întrebări frecvente.
