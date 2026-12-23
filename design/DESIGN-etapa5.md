# Forma — ecrane noi pentru Etapa 5 (completare la DESIGN.md)

Aceleași reguli ca în DESIGN.md: valorile exacte sunt în fișierele din `design/screens/`, tema și componentele existente se refolosesc, textele merg în ARB. `TabBar.dc.html` e actualizat: tabul Profil duce acum la `Profil`.

| Fișier | Pas în plan | Ce face |
|---|---|---|
| `ContNou` | 5 | Creare cont, pas 1/3: prenume + nume (opțional) pe același rând, email, parolă (cu „Arată parola”), telefon opțional cu +40, localitate cu căutare SIRUTA. Sub prenume: cum apare în comunitate („Andrei P.”). |
| `Consimtaminte` | 5 | Pas 2/3: Termeni + Politică (obligatoriu, cu linkuri), datele de sănătate pe card închis (separat, explicit, cu nota că pozele nu ajung pe server), apoi „Opționale”: statistici și noutăți, ca switch-uri oprite implicit. „Creează contul” e dezactivat până la bifa obligatorie; textul de sub buton explică de ce. |
| `ConfirmaEmail` | 5 | Pas 3/3: adresa folosită, 3 pași, „aplicația merge normal până confirmi”, „Deschide aplicația de email”, „Retrimite” cu numărătoare, „Am greșit adresa”. |
| `Autentificare` | 5 | „Am deja cont”: email, parolă, „Ai uitat parola?” deschide pe loc cardul de resetare (link valabil o oră). |
| `Profil` | 6 | Tab Profil: avatar (atingerea deschide `Avatar`), „Andrei P.”, localitate, nota că în comunitate se văd doar avatarul, prenumele și inițiala. Grupuri: Cont, Antrenament (echipament, calendar, poze), Confidențialitate (acorduri, export, „Am greșit anul nașterii”). Jos: „Deconectează-te” și „Șterge contul” (culoarea danger #B3261E). |
| `Avatar` | 6 | 12 avatare în grilă de 4: 9 siluete (forme de păr diferite: scurt, lung, coc, creț, cărare laterală, fără păr) pe fundaluri din paleta aplicației și 3 cu inițiale. Independent de sex. Previzualizare mare sus. Formele SVG sunt în `renderVals()`. |
| `OptiuniSesiune` | 7 | Bottom sheet peste Azi: „Mută pe altă zi”, „Sari peste” (cu efectul explicat), nota despre pauza din serie, iar jos intrarea spre „Antrenament în plus”. |
| `MutaZi` | 7 | Banda săptămânii (zilele trecute estompate) și variantele: azi, sâmbătă (RECOMANDAT, liber), duminică (ocupat 17:30–19:00). Statusul vine din orele ocupate din calendar (doar dacă e pornită citirea). Sub listă: ce se întâmplă cu ordinea sesiunilor și cu evenimentul din calendar. |
| `AntrenamentInPlus` | 7 | Titlul vine din grupele alese, cardul „De ce acest antrenament”, starea celor 6 grupe din ultimele 3 zile (odihnit / parțial / obosit, cu text, nu doar culoare), lista exercițiilor, nota pentru zile la rând, „Altă variantă” și „Începe”. |
| `SetariCalendar` | 7 | Switch sincronizare, alegerea calendarului (Google / iCloud / Outlook), ora (−/+ din 30 în 30 de min) și durata din plan, switch „Sugerează zile libere”, previzualizarea evenimentului („Forma · Antrenament”), „Oprește și șterge evenimentele Forma”. |
| `PermisiuneCalendar` | 7 | Ecran închis înaintea dialogului de permisiune: ce adăugăm, ce actualizăm sau ștergem, ce nu citim. „Continuă” / „Nu acum”. |
| `CerereGrup` | 11 | Comunitate fără grup în localitate: cardul cu cele 3 subgrupuri, bifa „Vreau să fiu moderator local”, cât durează verificarea, regula unei singure cereri. Linkul către cel mai apropiat grup existent e depășit (vezi notele). |
| `CerereTrimisa` | 11 | Starea cererii ca pași (trimisă → verificare → grupul apare), „Retrage cererea” și cele două notificări posibile (aprobat / respins cu motiv). Butonul „Vezi grupul … între timp” e depășit (vezi notele). |
| `Admin` | 13 | Panou web (pagină fluidă, se adaptează la lățime): bara de sus cu căutare și „2FA ACTIV”, meniul lateral, „Cereri de grupuri” (tabel cu Aprobă / Respinge…) și „Raportări recente” (tabel cu stare și acțiuni). Nota despre jurnalul care nu poate fi șters. „Respinge…” și „Suspendă autorul…” deschid un dialog cu motiv obligatoriu. |

Note:
- Zona de grup e comuna sau orașul (UAT), iar în București sectorul: Florești din `CerereGrup` e o comună.
- Numele și datele din ecrane sunt exemple.
- **Linkurile spre grupul cel mai apropiat sunt depășite** (decizia din 23.12.2026, pasul 11): „Între timp, vezi grupul Cluj-Napoca · 8 km” din `CerereGrup` și „Vezi grupul Cluj-Napoca între timp” din `CerereTrimisa` nu se implementează. Fiecare vede doar grupurile zonei lui, fără excepții: cine n-are grup în zonă nu citește și nu scrie în grupul altei zone.
- Chatul de grup din `Comunitate` (Etapa 4) nu mai arată „Văzut” (decizia din 22.12.2026, pasul 10): sub mesajele proprii rămâne doar ora. Excepție: la un mesaj ascuns, rândul arată „Ascuns până la verificare” și linkul „Ce înseamnă?”.
- Punctul pentru mesaje noi pe iconița Comunității din `TabBar` nu e în design (decizia din 22.12.2026): 8 px, culoarea #141518, cu un contur de 1,5 px #D6F84A, în colțul din dreapta sus al iconiței. Apare doar pe alt tab decât Comunitatea; cititorul de ecran spune „Comunitate, mesaje noi”.
