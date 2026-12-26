# Design · două comunități

Ecranele sunt în `design/screens/`: `ComunitateDoua`, `ComunitatileTale` (proprietatea `stare`: `doua`, `una`, `asteptare`) și `ADouaComunitate` (proprietatea `perioada`: `normala`, `primele7zile`). Pe canvas, în rândul „10 · Două comunități”.

## Regulile (hotărâte)

1. Un om poate fi în **cel mult 2 localități** (zone de grup = UAT, București pe sector, ca acum). În fiecare localitate are acces la subgrupurile ei (General, Începători, Antrenament acasă). Limita e pe localități, nu pe subgrupuri.
2. **Prima** comunitate e cea din localitatea contului („Acasă”). **A doua** e opțională, „Unde studiezi sau lucrezi”, aleasă din lista SIRUTA, ca la cont. Nu se folosește GPS-ul; pe server ajunge doar codul localității.
3. **Ieșirea** dintr-o comunitate e permisă oricând, imediat, fără nicio așteptare.
4. **Intrarea într-o comunitate nouă** după o ieșire: cel mult o dată la **30 de zile**, socotite de la ultima schimbare.
5. **Perioada liberă:** în primele **7 zile** de la prima intrare în Comunitate, schimbările sunt libere.
6. **Schimbarea localității contului** intră sub aceeași regulă (30 de zile, cu aceeași perioadă liberă la început), pentru că mută și comunitatea „Acasă”.
7. **Confidențialitate:** ceilalți membri nu văd în ce altă comunitate mai e cineva; lista o vede doar omul însuși. Mesajele dintr-o comunitate nu apar în cealaltă.
8. **Moderare:** o suspendare se aplică în ambele comunități. Moderatorii locali văd doar comunitatea lor.
9. **Date:** serverul ține doar data ultimei schimbări (pentru regula de 30 de zile), nu tot istoricul. Comunitățile omului intră în „Exportă datele mele” și se șterg odată cu contul.
10. **Cererea unui grup nou** pentru o localitate fără grup nu consumă schimbarea; intrarea în grup, după aprobare, o consumă (dacă nu e în perioada liberă).
11. Regulile se verifică **pe server** (RLS / funcție), nu doar în aplicație.

## Ecranele

- **Comunitate (`ComunitateDoua`):** sus, comutatorul între cele două localități (`role="tablist"`), fiecare cu eticheta („Acasă” / „Unde studiezi”) și numele. Sub el: județul, membrii, „zonă aproximativă”. Subgrupurile și mesajele sunt ale localității alese. Cu o singură comunitate, comutatorul nu apare, iar ecranul arată ca acum. Butonul (i) deschide Comunitățile tale. Aplicația ține minte ultima localitate deschisă.
- **Comunitățile tale (`ComunitatileTale`):** cardurile celor două localități, fiecare cu „Ieși” (cere confirmare: „Ieși din Cluj-Napoca? Vei putea intra într-o comunitate nouă de pe 24 ianuarie.”; în perioada liberă, fără a doua propoziție). Locul gol: „Adaugă a doua comunitate”. În așteptare: cardul cu data de la care se poate („A doua comunitate, de pe 24 ian.”), zilele rămase și o bară de progres, plus „Cum funcționează” cu cele 4 reguli.
- **A doua comunitate (`ADouaComunitate`):** căutarea localității, rezultatele ca radio (cu grupuri / „fără grup încă, îl poți cere”), nota cu data următoarei schimbări (sau perioada liberă) și butonul „Intră în comunitatea din …” / „Cere un grup pentru …” (duce în fluxul existent `CerereGrup`).
- Ieșirea din comunitatea „Acasă” e permisă; omul rămâne cu cea de-a doua (sau fără niciuna). Localitatea contului nu se schimbă.
