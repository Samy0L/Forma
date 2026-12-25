# Design · ecranele făcute fără design (verificare)

Am verificat cele 37 de capturi din `design/png/fara-design/`. Majoritatea respectă sistemul și rămân cum sunt. Mai jos, doar ce se schimbă. Ecranele noi sunt în `design/screens/`; pe canvas, în rândul „09 · Acorduri, alegere manuală & iconițe”.

## Rămân cum sunt

- Foaia de acord pentru recunoaștere (01, 02), foaia de statistici (06), „Ai două planuri” (05), Ajutor și contact (08), „Linkul a expirat” (09), „Actualizează aplicația” (10).
- Singura completare la foile de acord (01, 02, 06): când textul nu încape și se derulează (la 320 px), pune o umbră discretă (gradient de 16 px, din `#F3F1EC` transparent în opac) la marginea de jos a zonei care se derulează, ca să se vadă că mai e text. Butoanele rămân fixe jos, ca acum.

## 1. Un singur banner pentru acordurile cu text nou (`AziBannerAcorduri.dc.html`)

Înlocuiește cele două bannere de pe Azi (04). Titlurile lor se tăiau cu „…” chiar și la 390 px.

- Un singur banner, oricâte acorduri au text nou. Tot cardul e un link spre Acordurile tale.
- 2 sau mai multe: „Am schimbat textul a 2 acorduri” / „Până alegi, datele de sănătate nu se sincronizează și statisticile sunt oprite.”
- Unul singur: „Am schimbat textul unui acord” + propoziția doar pentru acel acord (sănătate: „Până alegi, datele de sănătate nu se sincronizează.”; statistici: „Până alegi, statisticile sunt oprite.”).
- Titlul și textul trec pe mai multe rânduri, nu se taie niciodată.
- Iconița: document pe fundal lime (nu semnul „!”: nu e o eroare). În dreapta, „Vezi” cu săgeată.
- „Ai două planuri” rămâne banner separat, sub acesta, când apar amândouă.

## 2. Acordurile tale cu text nou (`AcorduriTextNou.dc.html`)

Înlocuiește cardul negru din 07. Cardul negru cu bifa goală părea „selectat” și „oprit” în același timp.

- Acordurile cu text nou urcă primele, sub titlul de grup „Au text nou · alege din nou”. Fiecare e un card alb cu eticheta „TEXT NOU” (lime, text negru), descrierea, starea de acum („Până alegi, aceste date rămân doar pe telefon.”), linkul „Citește textul nou” și două butoane egale: „Accept” / „Nu accept” (`aria-pressed`). Niciunul nu e ales la început.
- După alegere, starea devine „Vei accepta textul nou.” sau „Rămâne oprit.”. Cardul rămâne în grup până la salvare.
- Restul, sub „Celelalte”: Termenii (obligatoriu, cu bifă, fără comutator) și comutatoarele obișnuite.
- „Salvează acordurile” devine activ la prima schimbare. Salvarea scrie data și versiunea textului pentru fiecare acord schimbat.
- Când niciun acord nu are text nou, grupul de sus dispare și ecranul arată ca până acum.

## 3. Alegerea manuală pe ecrane mici (`AlegereManuala320.dc.html`)

La 320 px (03), poza mare lăsa loc doar pentru 2–3 rânduri.

- Sub 700 px înălțime disponibilă, poza devine miniatură de 56 × 56 lângă titlu, iar subtitlul se scurtează la „Alege-l din listă.” Lista are loc pentru ~5 rânduri.
- Peste 700 px rămâne ca acum (poza mare deasupra).
- Linkul „Recunoaștere automată: activează” primește iconița camerei în față, ca să se vadă că e un link.
- Numele lungi din listă se taie cu „…” doar pe un singur rând, dar numele întreg rămâne în eticheta citită de TalkBack/VoiceOver.

## 4. Iconițele celor 21 de aparate (`IconiteAparate.dc.html`, `design/iconita/aparate/`)

În listă (11), mai multe aparate aveau aceeași iconiță (presă piept / presă umeri; tras la piept / ramat / scripete cu cablu; cele trei pentru picioare; cele două bănci; gantere / gantere reglabile; bară dreaptă / bară EZ). Acum fiecare tip are iconița lui.

- 21 de SVG-uri, câte unul pe tip, numite după tip (de exemplu `banca_romana_45.svg`). Fă tu legătura cu id-urile din catalog; unde numele diferă, notează corespondența în `design/iconita/aparate/README.md`.
- Grilă 32, linie 1,8, capete și colțuri rotunjite, aceeași culoare ca textul (`#141518`). În listă: 24 px pe un pătrat de 40 px.
- Înlocuiesc și cele 6 iconițe noi făcute în etapa 7, ca tot setul să fie desenat la fel.
- Folosește-le peste tot unde apare un aparat: Echipament recunoscut, alegerea manuală, Refă planul.
