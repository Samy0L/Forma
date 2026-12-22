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

## Întrebări

## Rezumat
