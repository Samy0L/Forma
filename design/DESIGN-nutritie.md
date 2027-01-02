# Design · nutriție

Ecranele sunt în `design/screens/`: `NutritieDate`, `NutritieScop` (proprietatea `restrictie`: `niciuna`, `sub18`, `imc`), `AziNutritie`, `JurnalZi`, `AdaugaAliment`, `FarfurieConfirmare` (faza 2) și `Profil` (rândul nou „Nutriție”). Pe canvas, în rândul „11 · Nutriție”.

Cifrele din ecrane sunt un exemplu (78 kg, 180 cm, 24 de ani, bărbat, stă mai mult jos, 3 antrenamente pe săptămână).

## Principii

- **Opțional, oprit implicit.** Se pornește din Profil › Nutriție. Un singur comutator o oprește și ascunde tot: cardul de pe Azi, jurnalul și notificările.
- **Fără presiune.** Nicio culoare de alarmă (fără roșu) când se trece de țintă: bara rămâne neagră, iar textul spune neutru „ai trecut de țintă cu 120 kcal”. Fără serii pentru „ai mâncat puțin”, fără „ai ars X, deci poți mânca Y”, fără notificări care cer să mănânci mai puțin.
- **Estimări, nu sfat medical.** Nota din `NutritieScop` apare la configurare și în „Cum am calculat”.
- **Date de sănătate.** Greutatea, înălțimea, vârsta, ținta și jurnalul rămân pe telefon. Se sincronizează în cont doar cu acordul pentru datele de sănătate (aceeași regulă și aceeași versiune de acord ca restul datelor de sănătate). Intră în export și se șterg odată cu contul.
- **Verificare înainte de lansare.** Formulele, factorii și limitele de mai jos le verifică un nutriționist (în `LANSARE.md`, lângă verificarea antrenorului).

## Datele (`NutritieDate`)

- Greutate (kg, cu o zecimală), înălțime (cm), vârstă (ani), sexul pentru formulă (Femeie / Bărbat) și activitatea în afara sălii: „Mai mult stau jos”, „Pe picioare o parte din zi”, „Muncă fizică”.
- Precompletate din profil unde există (sexul, vârsta). Dacă profilul are „Prefer să nu spun”, apare a treia opțiune, „Nu specific”: folosim media celor două formule, cu nota „rezultatul e mai puțin exact”.
- Numărul de antrenamente vine din planul activ și se actualizează când se schimbă planul.
- Validare: greutate 30–300 kg, înălțime 120–230 cm, vârstă 16–100 de ani (aplicația e de la 16 ani).

## Calculul (`NutritieScop`)

- **Metabolismul de repaus:** Mifflin-St Jeor: 10 × kg + 6,25 × cm − 5 × ani, + 5 la bărbați, − 161 la femei (media, −78, la „Nu specific”).
- **Menținerea:** metabolismul × factorul de activitate, din activitatea zilnică și antrenamentele pe săptămână:
  - stă mai mult jos: 1,2 (0–1 antrenamente), 1,375 (2–3), 1,465 (4–5), 1,55 (6–7);
  - pe picioare: fiecare valoare + 0,1;
  - muncă fizică: fiecare valoare + 0,2;
  - plafon 1,9.
- **Scopuri:**
  - Menținere: ținta = menținerea.
  - Slăbire: menținerea − 15%, dar cel mult − 500 kcal, și niciodată sub metabolismul de repaus.
  - Masă musculară: menținerea + 250 kcal.
- **Macronutrienți:**
  - proteine 1,6 g/kg;
  - grăsimi 27% din ținta de calorii, minimum 0,6 g/kg;
  - carbohidrați: restul (minimum 0; dacă ar ieși sub 100 g, se reduc întâi grăsimile până la minim).
- **Ritm estimat:** (diferența zilnică × 7) / 7 700 kcal pe kg, afișat ca interval rotunjit la 0,1 kg (ex. „−0,3–0,4 kg pe săptămână”).
- Rotunjire: calorii la 10 kcal, grame la 1 g. Afișare cu spațiu la mii („2 450”).
- **„Cum am calculat”**: o foaie cu formula, factorul ales, cifrele intermediare și nota despre estimări.

## Limite de siguranță (pe telefon și verificate în teste)

- **Sub 18 ani** (`restrictie: sub18`): doar Menținere. Slăbirea și Masa musculară apar dezactivate, cu nota din design.
- **Indice de masă corporală sub 18,5** (`restrictie: imc`): fără Slăbire; Menținerea și Masa musculară rămân. Nota din design recomandă medicul.
- Ținta nu coboară niciodată sub metabolismul de repaus, iar deficitul nu depășește 500 kcal pe zi, oricare ar fi datele.
- Dacă datele se schimbă și scopul ales nu mai e permis, ținta trece automat la Menținere, cu o notă.

## Azi (`AziNutritie`)

- Cardul „Nutriție azi” apare sub antrenament, doar cu nutriția pornită: caloriile zilei din țintă, bara neutră, cele trei macronutrienți (consumat / țintă) și „Adaugă masa”. „Jurnal” deschide `JurnalZi`.
- Bara are `role="progressbar"` cu valorile reale.

## Jurnalul (`JurnalZi`)

- Ziua curentă, cu navigare la zilele trecute (nu în viitor).
- Rezumatul: calorii, „mai ai …” (sau, peste țintă, textul neutru de mai sus) și macronutrienții.
- Mesele: Mic dejun, Prânz, Cină, Gustări; fiecare cu „+”, alimentele (nume, cantitate, kcal) și o stare goală.
- Atingerea unui aliment îl deschide pentru editare (cantitate, masa) sau ștergere.
- Jos: „Caută aliment” și „Poza farfuriei”. **„Poza farfuriei” apare doar când recunoașterea din faza 2 e disponibilă și are acord**; până atunci rămâne doar „Caută aliment”, pe toată lățimea.

## Adaugă un aliment (`AdaugaAliment`)

- Căutare care ignoră diacriticele, în română și engleză; rezultatele recente și frecvente sus.
- Unități: grame pentru toate; pentru alimentele numărabile și unități ușoare (bucată, cu pas de ½; felie; lingură; lingurița; cană), fiecare cu echivalentul în grame afișat („≈ 100 g, fără coajă și sâmbure”).
- Caloriile și macronutrienții se recalculează la fiecare schimbare de cantitate.
- Sursa e afișată pe ecranul alimentului („Sursa: USDA FoodData Central”).

## Baza de alimente

- **USDA FoodData Central** (domeniu public, CC0), intrată în aplicație (assets), ca să meargă fără internet. Un set de bază de câteva sute de alimente comune, cu nume în română și engleză și unitățile ușoare de mai sus. Sursa menționată în Despre / Licențe.
- Un script în `tool/` construiește setul din fișierele descărcate de la USDA (nu din API la rulare) și verifică fiecare intrare (kcal ≈ 4P + 4C + 9G, în toleranță).
- Open Food Facts (produse ambalate, cod de bare) rămâne pentru o versiune viitoare: cere atribuire vizibilă pe fiecare ecran cu datele lor și licența ODbL pentru orice bază derivată.

## Faza 2: poza farfuriei (`FarfurieConfirmare`)

- Doar după măsurătoarea de la aparate, cu același sistem (Vertex AI, regiunea UE, funcția Edge pe Frankfurt, fără păstrarea pozei).
- **Acord separat**, „Recunoaștere mâncare în cloud”, cu versiune de text, ca la aparate.
- Modelul întoarce doar alimentele și o cantitate estimată, legate de intrări din baza noastră. **Caloriile se calculează întotdeauna din baza de alimente**, nu din răspunsul modelului.
- Fiecare aliment are un număr pe poză și în listă. Cele nesigure au chenar gros și o notă („Verifică: poate fi pâine albă”). Fiecare cantitate se poate ajusta (−/+), alimentul se poate șterge, iar „Adaugă ce lipsește” deschide căutarea.
- Nimic nu se salvează fără „Salvează la …”. Masa se alege din butonul de sus.
- Limită zilnică de poze, separată de cea de la aparate. Fără internet sau fără acord: doar căutarea manuală.
