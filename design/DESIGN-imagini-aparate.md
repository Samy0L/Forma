# Design · imaginile realiste ale aparatelor

Ecranele sunt în `design/screens/`: `IconiteAparate` (acum „Imaginile aparatelor”), `AlegereManuala320` și `AparatDetaliu`. Imaginile sunt în `design/iconita/aparate-imagini/`, 512 × 512, WebP, numite după tip, ca SVG-urile din `design/iconita/aparate/` (corespondența cu id-urile din catalog e deja în `design/iconita/aparate/README.md`).

## Imaginile

- 21 de imagini: toate tipurile, fără `aparat_ramat`. Imaginea lui seamănă prea mult cu presa de piept și se reface; până atunci ramatul folosește iconița cu linii.
- `banda_alergat.webp` + `design/iconita/aparate/banda_alergat.svg`: tip nou (vezi mai jos).
- Imaginile intră **în aplicație** (assets), nu se descarcă de pe server: alegerea manuală merge și fără internet. Fundalul lor e crem deschis, aproape la fel ca `#F3F1EC`, așa că stau direct pe fundalul aplicației, fără chenar alb.
- Dacă o imagine lipsește, se afișează iconița cu linii, pe pătratul ei de 40 px, ca acum.

## Unde apar

- **Alegerea manuală**: în listă, miniatura de 56 × 56 (colțuri 10 px) ia locul pătratului cu iconița; rândul crește la 68 px. Imaginea e decorativă (`alt=""`), pentru că numele e chiar lângă ea.
- **Echipament** (aparatele găsite) și **Refă planul**: aceeași miniatură, unde acum e iconița.
- **Imaginea mare (`AparatDetaliu`)**: atingerea miniaturii (nu a rândului) deschide o foaie cu imaginea pe toată lățimea, numele, locul („La sală · aparat cu greutăți pe ghidaj”), „Cum îl recunoști” (2–3 propoziții) și două butoane: „Nu e acesta” / „Am acest aparat”. Aici imaginea are un text alternativ care descrie aparatul.
- „Cum îl recunoști”: câte un text scurt pentru fiecare tip, ro/en, marcat pentru verificarea antrenorului.
- Iconița cu linii rămâne în locurile mici (sub 40 px), unde o imagine nu s-ar distinge, și ca rezervă.

## Tipul nou: bandă de alergat

- Tipul 22, „Bandă de alergat” / „Treadmill”, cu iconița și imaginea lui.
- Intră în catalogul de recunoaștere (promptul din `supabase/functions/_shared/equipment_recognition.json` și testele din `tool/vision_eval`), în alegerea manuală și în încălzire: dacă e în profil, încălzirea poate propune mers alert pe bandă (fără alergare implicit, pentru începători), la fel ca bicicleta.
