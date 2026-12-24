# Forma: textele pentru magazine (română)

Pentru Google Play (fișa magazinului) și App Store Connect (localizarea „Romanian”). Limitele sunt cele
ale magazinelor, în caractere; `test/store_texts_test.dart` verifică lungimile și cuvintele interzise
(promisiuni medicale, „rezultate garantate”).

Fiecare câmp e blocul `text` de sub titlul lui. Se copiază exact, fără ghilimele.

## Numele

### Numele aplicației: App Store și Google Play (max 30)

```text
Forma: antrenament în sală
```

### Subtitlul: App Store (max 30)

```text
Plan simplu pentru începători
```

### Descrierea scurtă: Google Play (max 80)

```text
Planul tău de sală, din aparatele pe care le ai. Fiecare serie, pas cu pas.
```

### Textul promoțional: App Store (max 170)

```text
Știi exact ce să faci în sală: un plan pe zilele tale, greutatea de start calculată pentru tine și fiecare serie explicată pas cu pas.
```

### Cuvintele cheie: App Store (max 100)

Separate prin virgulă, fără spații. Numele aplicației nu se repetă aici: App Store îl caută oricum.

```text
sală,fitness,începători,forță,gantere,aparate,greutăți,exerciții,program,mușchi,culturism,gym
```

## Descrierea

### Descrierea lungă: App Store și Google Play (max 4000)

Dacă recunoașterea aparatelor din poză nu e pornită la lansare (LANSARE.md §4b), al doilea paragraf
devine: „Răspunzi la câteva întrebări, alegi aparatele pe care le ai la sală sau acasă, iar Forma…”.

```text
Forma e pentru cine intră în sală și nu știe de unde să înceapă.

Răspunzi la câteva întrebări, fotografiezi aparatele pe care le ai la sală sau acasă (ori le alegi din listă), iar Forma îți face un plan săptămânal pe zilele alese de tine. În sală, aplicația te duce prin fiecare exercițiu: ce greutate pui, câte repetări faci și cât stai la pauză.

CE PRIMEȘTI
• Un plan pe zilele tale, de la una la șapte pe săptămână, cu încălzire și revenire
• Greutatea de start, calculată din ce ridici acum. Dacă nu știi încă, primul antrenament are o serie de test
• Antrenamentul ghidat: seria curentă, greutatea, repetările și pauza cronometrată
• Progresie simplă: când faci toate repetările în două antrenamente la rând, Forma îți propune greutatea următoare
• Fiecare exercițiu explicat pe scurt: mișcarea, mușchii lucrați și greșeala cea mai des întâlnită
• Înlocuiri cu echipamentul tău, când un aparat e ocupat sau un exercițiu nu ți se potrivește
• Progresul: calendarul antrenamentelor și recordurile tale
• Poze de progres, dacă vrei: criptate, păstrate doar pe telefon și deschise cu Face ID sau cu amprenta
• Antrenamentele în calendarul telefonului, dacă pornești sincronizarea

COMUNITATEA
Un grup cu oamenii din localitatea ta, găsit după zona aproximativă, niciodată după locația exactă. Poți scrie mesaje, poți arăta un antrenament terminat și poți raporta sau bloca pe oricine. Grupurile sunt moderate și sunt pentru persoane de cel puțin 16 ani.

CONFIDENȚIALITATE
Poți folosi Forma fără cont: planul și istoricul rămân pe telefon. Cu un cont, le regăsești și pe un telefon nou. Statisticile anonime și rapoartele de erori pornesc doar cu acordul tău. Contul se poate șterge oricând, din aplicație.

Forma nu e un serviciu medical și nu înlocuiește sfatul unui medic sau al unui antrenor. Dacă ai o accidentare sau o problemă de sănătate, întreabă un medic înainte să începi.
```

### Ce e nou în versiunea 1.0 (max 500)

```text
Prima versiune Forma: planul pe zilele tale, antrenamentul ghidat, progresul și grupul din localitatea ta.
```

## Notele pentru reviewer

Apple: App Store Connect › App Review Information › Notes. Google: Play Console › App content › App access.
Recenzorii citesc de obicei în engleză, deci la trimitere se folosesc notele din `en.md`; textul de mai
jos e aceeași informație, în română.

### Notele pentru reviewer (max 4000)

```text
CONTUL DE TEST
Emailul și parola sunt în câmpurile „Sign-in information”. Pe primul ecran: „Am deja cont”. Contul e confirmat, are un plan salvat și e deja în grupul de test „Forma Review”, cu câteva mesaje.
Aplicația merge și fără cont: „Începe · durează 2 minute”, apoi „Continuă fără cont”.

CE FACE APLICAȚIA
Un plan de sală pentru începători: chestionarul (obiectiv, nivel, accidentări), echipamentul disponibil, greutatea de start, zilele. Apoi antrenamentul ghidat, serie cu serie. Camera e folosită doar pentru recunoașterea aparatelor și pentru pozele de progres, care sunt opționale. Aparatele se pot adăuga și manual.

COMUNITATEA (conținut scris de utilizatori)
Tabul „Comunitate”: un grup pe localitate, găsit după zona aproximativă (doar codul localității pleacă de pe telefon) sau după localitatea aleasă de mână. Înainte de intrare se cere anul nașterii; grupurile sunt pentru persoane de 16+.
Moderarea:
• Filtrul de cuvinte, pe server: un mesaj cu un cuvânt din listă e ascuns până la verificare.
• Raportarea: apăsare lungă pe un mesaj › „Raportează mesajul” › motivul. Mesajul dispare imediat pentru cine l-a raportat; după 3 raportări se ascunde pentru toți.
• Blocarea: apăsare lungă › „Blochează pe {nume}”, cu confirmare. Mesajele persoanei blocate dispar, iar moderatorii sunt anunțați. Deblocarea: detaliile grupului › „Persoane blocate”.
• Moderatorii locali și administratorii verifică raportările în cel mult 24 de ore. Pot ascunde mesaje și pot suspenda autorii din Comunitate, temporar sau definitiv.
• Termenii interzic conținutul ofensator („Conținut interzis și urmări”). Contactul e în Profil › „Ajutor și contact”.

ȘTERGEREA CONTULUI
În aplicație: Profil › Cont › „Șterge contul”. Pe web: pagina din câmpul „Account deletion” al Play Console.

DATELE DE SĂNĂTATE
Planul și istoricul antrenamentelor se salvează în cont doar cu acordul pentru datele de sănătate, cerut separat. Fără acord, rămân doar pe telefon.
```
