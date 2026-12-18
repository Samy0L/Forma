# Forma — specificație de design pentru implementare (Flutter)

Sursa de adevăr pentru valori exacte (culori, dimensiuni, texte) sunt fișierele din `design/screens/*.dc.html`.
Fiecare fișier e un ecran de telefon de 390 pt lățime, scris în HTML cu stiluri inline: citește valorile de acolo.
Capturile PNG din `design/png/` (dacă există) arată cum trebuie să arate rezultatul.

Notă despre fișierele `.dc.html`: sunt în formatul unui editor de design. `{{nume}}` sunt valori calculate în
blocul `<script>` de la final (`renderVals()`), `<sc-for>` = listă repetată, `<sc-if>` = afișare condiționată,
`<dc-import name="X">` = componenta din `X.dc.html`, `<a href="Y.dc.html">` = navigare spre ecranul Y.
Logica din `renderVals()` descrie comportamentul dorit (ex. împărțirea planului pe zile, calculul greutății de start).

---

## 1. Tokens

### Culori — tema deschisă (majoritatea ecranelor)
| Token | Hex | Folosire |
|---|---|---|
| `bg` | `#F3F1EC` | fundal ecran |
| `surface` | `#FFFFFF` | carduri, butoane secundare |
| `surfaceSubtle` | `#F8F7F3` | rânduri de încălzire/revenire în plan |
| `track` | `#E6E2DA` | fundal control segmentat, chip-uri neutre |
| `line` | `#DFDBD2` | contururi carduri, separatoare |
| `lineStrong` | `#DCD8CF` | contur butoane icon / back |
| `lineSoft` | `#ECE9E2` | separatoare în interiorul cardurilor |
| `chipLine` | `#CFCBC2` | contur chip-uri neselectate, switch oprit |
| `ink` | `#141518` | text principal, butoane primare, selecții |
| `ink2` | `#4A4D54` | text secundar |
| `ink3` | `#5F6269` | etichete mici, numere de ordine (min. contrast 4.5:1 pe `bg`) |
| `volt` | `#D6F84A` | accentul unic: CTA pe fundal închis, selecție activă, badge-uri. Text pe volt = mereu `ink` |
| `voltTint` | `#FAFDE9` | rând evidențiat ("nesigur — confirmă") |
| `muscle` | `#FF5B3A` | mușchi principal (hărți statice) |
| `muscleSoft` | `#FFA08C` | mușchi secundar |

### Culori — tema închisă (Scanare, Antrenament ghidat, Înlocuire fundal, player exercițiu)
| Token | Hex |
|---|---|
| `darkBg` | `#0E0F11` |
| `stage` | `#0B0C0E` (scena playerului) |
| `darkSurface` | `#1C1D21` |
| `darkLine` | `#2A2C31` / `#2E3035` / `#33353B` (de la subtil la vizibil) |
| `onDark` | `#F3F1EC` |
| `onDark2` | `#C9CBD0` |
| `onDark3` | `#A3A6AD` |

### Gradient „holografic” pentru mușchii lucrați (doar în playerul de exerciții)
`#7FD6FF` → `#B9A4FF` → `#FF9EC6`, plus o copie estompată (blur ~7) sub formă, pentru strălucire.

### Tipografie
- **Display**: `Archivo` (variabil, axe `wght` și `wdth`). Titluri: `wght 850`, `wdth 66–70`, MAJUSCULE,
  line-height 0.93–1.0. Mărimi: 52 (bun venit), 44 (card „Azi”), 38 (titlu ecran), 36, 34.
- **Cifre**: `Archivo`, `wdth 72–80`, `wght 700–850`, cifre tabulare (`FontFeature.tabularFigures()`).
- **Text**: `Inter Tight` 400/500/600/700. Lead 16/22, corp 15/22, 14/19–20, 13/18, caption 12, etichetă tab 11.
- **Eyebrow** (etichete mici deasupra secțiunilor): 12–13, 600, majuscule, letter-spacing 0.06–0.08em, culoare `ink2`/`ink3`.
- În Flutter: pune fonturile variabile ca asset și folosește `fontVariations: [FontVariation('wght', 850), FontVariation('wdth', 68)]`.
  Ambele familii trebuie să acopere diacriticele românești (ă â î ș ț).

### Rază colțuri
6 (tag-uri) · 9–10 (elemente interioare) · 12 (butoane icon, input-uri, segmente) · 14 (butoane primare, liste) ·
16 (carduri) · 20–22 (carduri hero, player) · 28 (bottom sheet) · 999 (pastile).

### Spațiere și dimensiuni
- Padding lateral: 24 în onboarding, 20 în ecranele cu tab bar.
- Ecranele din design includ zona de sus (56) și jos (34): în Flutter folosește `SafeArea` în loc de valori fixe.
- Buton primar: înălțime 56. Buton secundar / icon / segmentat: 44. Chip-uri: 32–36. Tab bar: 60 + inset jos.
- Ținte de atingere minim 44×44.
- Iconițe: set cu contur (stroke 1.8–2.2, capete rotunjite), ex. Lucide. Fără emoji.

---

## 2. Componente (de construit o singură dată, reutilizate)
| Componentă | Unde apare | Note |
|---|---|---|
| `PrimaryButton` | peste tot | `ink` cu text `bg`, săgeată `volt` la dreapta; varianta pe fundal închis: `volt` cu text `ink` |
| `SecondaryButton` / `GhostLink` | Bun venit, Poze | contur 1–1.5 px sau doar text |
| `BackButton` | onboarding | 44×44, alb, contur `lineStrong`, chevron |
| `OnboardingProgress` | Chestionar, Poze, Forță, Zile | 6 segmente de 4 px + „n/6” |
| `SegmentedControl` | nivel, profil echipament, unghi foto | track `track`, segment activ alb cu umbră fină |
| `ChoiceCard` (radio) | obiective, variante de înlocuire | selectat: contur 2 px `ink` + bulină `volt` cu bifă |
| `Chip` / `Pill` | timp, motive, grupuri | selectat: fundal `ink`, text `bg` |
| `DayToggle` | Zile | 7 butoane; activ = `ink` + punct `volt` |
| `Stepper` (− valoare +) | Forță, Antrenament ghidat | pas diferit pe echipament (vezi logica) |
| `ToggleSwitch` | Poze | 52×32, activ `ink` |
| `ListCard` / `ListRow` | Echipament, Plan, Recorduri | rânduri 56–60, separatoare `lineSoft` |
| `StatBlock` | Plan, Progres, Azi | cifră Archivo mare + caption |
| `BodyMap` (față/spate) | Azi | hartă schematică a corpului, mușchi principal/secundar colorați |
| `ExercisePlayer` | Exercițiu (`ModelExercitiu.dc.html`) | vezi secțiunea 4 |
| `AppTabBar` | Azi, Progres, Comunitate (`TabBar.dc.html`) | 5 taburi: Azi, Plan, Progres, Comunitate, Profil; activ = pastilă `volt` sub iconiță |
| `BottomSheet` | Înlocuire | rază 28 sus, mâner 40×5 |
| `ChatBubble`, `ActivityCard` | Comunitate | bulă proprie `ink`, a altora albă cu contur; badge „MENTOR” |
| `BeforeAfterSlider` | Comparator | două imagini suprapuse, decupare la poziția slider-ului |

---

## 3. Ecrane și flux
| Fișier | Rută propusă | Ce face | Navighează spre |
|---|---|---|---|
| `Main` | `/welcome` | bun venit, 3 pași, comutator RO·EN | Chestionar / Azi („Am deja cont”) |
| `Chestionar` | `/onboarding/goal` | obiectiv, nivel, timp/antrenament, accidentări (opțional) | Poze |
| `PozeCorp` | `/onboarding/photos` | 3 poze opționale (față/profil/spate), confidențialitate, „doar pe telefon”, reminder lunar | Scanare |
| `Scanare` | `/onboarding/scan` | cameră, detectare aparat cu încredere %, profil Sală/Acasă, miniaturi salvate | Echipament |
| `Echipament` | `/onboarding/equipment` | listă aparate recunoscute, unul „nesigur → Confirmă”, adaugă manual / încă o poză | Forță |
| `Forta` | `/onboarding/strength` | **greutatea și repetările actuale** pe exercițiile principale, „Nu știu încă” → set de test | Zile |
| `Zile` | `/onboarding/days` | alege zilele; planul se reîmparte live | Plan |
| `Plan` | `/plan` | plan săptămânal generat: încălzire, exerciții, revenire, regula de progresie | Azi, Exercițiu |
| `Azi` | `/today` (tab) | salut, serie săptămâni, săptămâna curentă, cardul antrenamentului de azi, recorduri, reminder poze | Ghidat, Exercițiu, Progres, Comparator |
| `Exercitiu` | `/exercise/:id` | player în buclă, mușchi lucrați, pași, greșeală frecventă | Înlocuire, Ghidat |
| `Ghidat` | `/workout/:sessionId` | antrenament ghidat (temă închisă): serii, steppere, pauză 90 s, sfaturi de progresie | Exercițiu, Înlocuire |
| `Inlocuire` | sheet peste Ghidat/Exercițiu | motiv, 3 variante cu echipamentul tău, „doar azi / permanent” | înapoi |
| `Progres` | `/progress` (tab) | statistici, calendar lunar, recorduri personale, link comparator | Comparator |
| `Comparator` | `/progress/photos` | slider înainte/după, unghi, luni, reminder | — |
| `Comunitate` | `/community` (tab) | grup local după zonă aproximativă, chat, mentori, raportare | — |
| `TabBar`, `ModelExercitiu` | componente | — | — |

---

## 4. Playerul de exercițiu (`ModelExercitiu.dc.html`)
Structura: animație în buclă (ca un GIF), peste care aplicația desenează indicații sincronizate cu timpul.

- **Buclă**: 3 s = 1 s faza concentrică (sus) + 2 s faza excentrică (jos). Tempo-ul vine din datele exercițiului.
- **Strat 1 — manechin**: în design e un manechin vectorial (umeri cu gantere). În aplicație:
  `ExerciseAnimation` abstract, cu implementare temporară `CustomPainter` care reproduce rotațiile din design
  (brațul: 0°→70° la umăr, antebrațul: 0°→−62° la cot, easing cubic) și, mai târziu, clip-uri 3D reale
  (video cu fundal transparent / Rive / Lottie) — fără să se schimbe restul playerului.
- **Strat 2 — mușchi**: gradient holografic + strălucire; opacitatea pulsează 0.45 → 1 → 0.45 (vârf la finalul fazei sus).
- **Strat 3 — indicații** (date, nu imagini):
  - cue „COATELE SUB ÎNCHEIETURI” + arc 90° la cot: vizibile în t ∈ [0, 0.24 s) ∪ [2.7 s, 3 s)
  - cue „BRAȚE APROAPE VERTICALE”: vizibil în t ∈ [0.75 s, 1.5 s)
  - inel tempo: se umple 0 → 100% pe durata buclei; text „SUS” în faza 1, „JOS” în faza 2
  - săgeți ↑ „1 s” și ↓ „2 s”: cea a fazei curente opacă, cealaltă 22%
  - „3 × 10” + „SERII × REPETĂRI” jos-dreapta; pastile sus: index + nume, „În buclă”
- **Control**: buton pauză/play; respectă „Reduce Motion” (`MediaQuery.disableAnimations`): oprește în poziția de start.
- **Model de date propus**: `ExerciseMedia { animationRef, tempo {up, down}, cues: [{textKey, start, end, anchor}], primaryMuscles, secondaryMuscles }`.

---

## 5. Logică de business din design
- **Împărțirea planului pe zile** (`Zile`): 1 → Corp întreg; 2 → Corp întreg A/B; 3 → A/B/A;
  4 → Sus/Picioare ×2; 5 → Împins/Tras/Picioare/Sus/Picioare; 6 → Împins/Tras/Picioare ×2;
  7 → Împins/Tras/Picioare/Mobilitate/Împins/Tras/Picioare.
  Sfat: >4 zile → avertisment pentru începători; zile consecutive cu ≤3 zile → explicație de alternare.
- **Greutatea de start** (`Forta`): `1RM = w × (1 + reps/30)` (Epley); `start = round(1RM × 0.75 / pas) × pas`,
  minim `w` (nu porni sub ce ridici deja). Pași: aparate/scripete 2.5 kg, presă picioare 5 kg, gantere 2 kg (afișat „2 × N kg”).
  „Nu știu încă” → primul antrenament include un set de test pentru acel exercițiu.
- **Progresie**: toate repetările făcute în 2 antrenamente consecutive → +2.5 kg (sau pasul echipamentului).
- **Antrenament ghidat**: stare per serie (făcut / curent / urmează), steppere greutate ±2.5 kg și repetări ±1,
  „Am terminat seria” → salvează seria și pornește pauza de 90 s (cu „Sari peste”); după ultima serie → „Următorul exercițiu”.
- **Înlocuire**: variantele vin doar din echipamentul profilului activ și lucrează aceiași mușchi; opțiune „Doar azi / Permanent în plan”.

## 6. Confidențialitate și siguranță (cerințe, nu doar UI)
- Pozele corpului: criptate local (cheie în `flutter_secure_storage`), deschise cu `local_auth` (Face ID / amprentă),
  opțiune „doar pe acest telefon” (fără upload). Nu apar nicăieri în comunitate.
- Reminder lunar: notificare locală pe 1 ale lunii la 09:00 (configurabilă).
- Comunitate: doar locație aproximativă (oraș/cartier, ex. geohash cu precizie mică), niciodată coordonate exacte;
  raportare și blocare utilizatori, moderare (cerințe Apple/Google pentru conținut generat de utilizatori).
- Permisiuni (cameră, locație, notificări) cerute în context, cu explicație înainte de dialogul sistemului.

## 7. Limbi
Toate textele în fișiere ARB (`app_ro.arb` implicit, `app_en.arb`). Niciun text hardcodat în widget-uri.
Textele românești din design sunt textele finale pentru `ro`.
