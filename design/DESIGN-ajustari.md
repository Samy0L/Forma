# Design · ajustări, sincronizare și identitate

Ecranele noi sunt în `design/screens/` (același format ca restul: `.dc.html`). Tokenii, fonturile și componentele rămân cei din `DESIGN.md`. Pe canvas sunt în rândul „08 · Ajustări, sincronizare & identitate”.

## 1. Azi după „Sari peste” (`AziSarit.dc.html`)

- Rândul de sub săptămână: „Ai sărit peste ziua asta” + „Poți anula până la miezul nopții.” + butonul „Anulează” (contur, 44 px). E `role="status"`.
- Rândul apare doar în ziua sărită, până la 23:59, ora telefonului. După miezul nopții dispare, iar sesiunea rămâne mutată.
- Cardul mare devine luminos (alb, nu negru): „Azi · zi liberă”, titlul „Odihnește-te, reluăm luni” și rândul cu următoarea sesiune (data, numele, durata). Ziua din titlu e cea a sesiunii mutate.
- În bara săptămânii, ziua sărită are semnul » pe gri.
- „Anulează”: sesiunea revine pe azi, cardul negru normal reapare și apare un mesaj scurt (3 s, `role="status"`): „Antrenamentul de azi e din nou în plan.” Anularea pune la loc tot ce a schimbat „Sari peste”, inclusiv evenimentele din calendar.
- În cardul negru, linkul de jos devine „Mută sau sari peste” (deschide `OptiuniSesiune`).

## 2. Refă planul (`RefaPlanul.dc.html` + `Profil.dc.html`)

- În Profil › Antrenament, rândul „Profil echipament” e înlocuit de „Refă planul” (valoare: profilul și data planului) și de „Datele de antrenament”.
- Foaia de confirmare: titlul „Refaci planul?”, textul cu pașii, cardul „Rămân” (istoricul și recordurile; greutățile atinse, ca punct de plecare; seria, pozele și setările calendarului) și „Se schimbă” (planul de acum se încheie azi; antrenamentele viitoare din calendar se înlocuiesc).
- „Refă planul” deschide fluxul de la Scanare (echipament), apoi Forța și Zilele, cu valorile de acum precompletate. Planul vechi se încheie abia când noul plan e salvat; dacă omul iese la jumătate, rămâne planul vechi.
- „Renunță” și X închid foaia fără nicio schimbare.

## 3. Două planuri: din cont sau de pe telefon (`AduPlanul.dc.html`)

- Apare din Profil › Datele de antrenament, când contul are un plan salvat de pe alt telefon, diferit de cel de pe acest telefon.
- Două carduri radio (`role="radiogroup"`): „Din cont” și „Pe acest telefon”. Fiecare arată numele planului, zilele și profilul, antrenamentele, recordurile și data ultimului antrenament. Implicit e selectat planul cu mai multe antrenamente.
- Nota de sub carduri spune exact ce se înlocuiește; se schimbă cu selecția.
- Butonul: „Folosește planul din cont” / „Păstrează planul de pe telefon”.
- Istoricul și recordurile de pe ambele se păstrează (unite după id-ul antrenamentului). Se înlocuiește doar planul activ.

## 4. Punctul pentru moderatori (`TabBar.dc.html`, `TabBarModerator.dc.html`)

- Proprietate nouă `badge` (`off` / `on`) pe TabBar. Punct portocaliu `#FF5B3A` de 10 px, cu inel de 2 px în culoarea fundalului (lime pe tabul activ).
- Apare doar pentru moderatori, cât timp au raportări deschise în grupurile lor. Dispare când nu mai e niciuna deschisă, nu la simpla deschidere a tabului.
- Numele citit de TalkBack/VoiceOver: „Comunitate, raportări noi de verificat”.

## 5. Zilele pe ecrane înguste (`Zile320.dc.html`)

- Sub 360 px lățime, zilele trec pe 4 coloane (4 + 3), butoane de 52 px înălțime, cu ziua și punctul pe același rând. Așa fiecare are cel puțin 48 × 48.
- De la 360 px în sus rămâne rândul de 7, ca în `Zile.dc.html`.

## 6. Iconița și sigla (`Identitate.dc.html`, `design/iconita/`)

- `iconita-1024.svg`: iconița pentru App Store și Google Play, pătrată, fără colțuri rotunjite și fără transparență (magazinele aplică singure forma).
- `android-foreground.svg` (pe 108 dp, litera în zona sigură) + fundal `#D6F84A`: iconița adaptivă Android.
- `android-monochrome.svg`: iconița pentru temele colorate de sistem (Android 13+).
- `favicon.svg`: panoul web (și ca PNG 32 și 16 px).
- Geometria literei e fixă (o singură cale SVG), nu un font. Punctul portocaliu e aceeași culoare ca mușchii lucrați din player.
- Sigla: iconița mică + „FORMA” în Archivo (lățime 68 %, greutate 850) + punctul portocaliu. Pe fundal deschis, textul e `#141518`; pe fundal închis, `#F3F1EC`.
