# Decizii luate în lucrul autonom (Etapa 5, pașii 5–8)

Început pe 22.12.2026. Fiecare decizie are pasul și motivul. Întrebările la care m-am oprit sunt la secțiunea „Întrebări”, iar rezumatul la final.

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

## Întrebări

- **Pasul 6: pot șterge `lib/features/shell/presentation/tab_placeholder_screen.dart`?** Ecranul provizoriu al taburilor nu mai e folosit (Profil era ultimul tab care îl folosea), la fel textul `tabPlaceholderBody` din ARB. Nu l-am creat în această sesiune, așa că l-am lăsat.

## Rezumat
