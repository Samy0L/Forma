# Design · imaginile aparatelor, completare

Completează `DESIGN-imagini-aparate.md`. Fișierele de aici le înlocuiesc sau le adaugă pe cele din etapa anterioară.

## Schimbări

- `aparat_ramat.webp`: imaginea nouă (aparat de ramat cu sprijin la piept, cu discuri). Acum toate tipurile au imagine; rezerva cu iconiță rămâne pentru orice imagine lipsă.
- Descrierea ramatului din „Cum îl recunoști” și din catalog: „cu sprijin la piept”, fără „șezând” (aparatul din imagine se folosește în picioare, cu pieptul pe pernă).

## Două tipuri noi

- **23 · Bancă cu suport pentru împins** (`banca_impins`, „Bench press station”): bancă plată cu suporturi fixe pentru bară. Permite împinsul la piept cu bara fără rack; are nevoie și de bară dreaptă în profil. Fără brațe de siguranță: în ghid, recomandarea de a lucra cu cineva lângă tine la greutăți mari (marcat pentru antrenor).
- **24 · Bancă pentru abdomene** (`banca_abdomene`, „Decline sit-up bench”): bancă declinată cu role pentru picioare. Exerciții: abdomene pe banca declinată (cu unghi mic pentru începători) și ridicări de genunchi; ghiduri ro/en marcate pentru antrenor.
- Pentru amândouă: catalog, recunoaștere (`equipment_recognition.json` și testele din `tool/vision_eval`), alegerea manuală, generatorul și ReplacementFinder, cu iconița și imaginea lor.

## Nefolosit

- Sacul de box nu intră acum ca tip: planurile Forma sunt de forță, iar sacul n-ar avea exerciții. E trecut în „Idei pentru versiuni viitoare”.
