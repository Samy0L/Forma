# Prompturi pentru Claude Code — dă-le pe rând, câte unul pe sesiune

Lucrează în etape. După fiecare etapă: rulează aplicația (`flutter run`), verifică ecranele față de capturile din
`design/png/`, cere corecturi dacă e cazul, apoi fă commit în git înainte de etapa următoare.

---

## Etapa 1 — fundația: temă și componente

```
Citește CLAUDE.md și design/DESIGN.md. Apoi uită-te la toate fișierele din design/screens/ (și la design/png/ dacă există).

Sarcina ta acum, doar fundația, fără ecrane finale:
1. Configurează proiectul Flutter existent după CLAUDE.md: pachetele din Stack, structura de foldere, go_router, Riverpod, localizare ro/en cu ARB.
2. Adaugă fonturile Archivo (variabil, cu axele wght și wdth) și Inter Tight ca asset-uri. Spune-mi exact de unde să descarc fișierele dacă nu le poți descărca tu.
3. Creează tema în lib/core/theme din DESIGN.md §1: AppColors (tema deschisă și cea închisă), AppTypography (display condensat cu FontVariation, cifre tabulare, corp, eyebrow), AppRadii, AppSpacing.
4. Creează toate componentele din DESIGN.md §2 în lib/core/widgets, copiind exact mărimile și stările din fișierele .dc.html.
5. Fă un ecran temporar „Galerie componente” care le arată pe toate, în toate stările (normal, selectat, dezactivat), pe fundal deschis și închis.

Înainte să scrii cod, spune-mi planul în câteva puncte și ce pachete adaugi. La final rulează flutter analyze și flutter test.
```

## Etapa 2 — onboarding

```
Implementează fluxul de onboarding din design/DESIGN.md §3, fidel fișierelor: Main, Chestionar, PozeCorp, Scanare, Echipament, Forta, Zile, Plan.
- Folosește doar componentele și tema din lib/core. Dacă îți lipsește o componentă, adaug-o acolo, nu în ecran.
- Starea onboarding-ului (obiectiv, nivel, timp, profil echipament, aparate, forță de start, zile) într-un provider Riverpod.
- Scanarea: deocamdată camera reală cu pachetul camera, dar recunoașterea aparatelor e un serviciu mock (EquipmentRecognizer) care returnează lista din Echipament.dc.html. Lasă interfața gata pentru un serviciu real de recunoaștere.
- Logica din DESIGN.md §5 (împărțirea pe zile, greutatea de start cu Epley și pașii pe echipament, „Nu știu încă” → set de test) în domain/, cu teste unitare.
- Generarea planului (PlanGenerator) folosește aparatele confirmate, zilele, obiectivul și greutățile de start. Rezultatul trebuie să arate ca Plan.dc.html.
- Pozele corpului: doar UI-ul și fluxul acum; stocarea criptată o facem într-o etapă separată.
Arată-mi planul înainte de cod.
```

## Etapa 3 — antrenament

```
Implementează Azi, Exercitiu (cu ExercisePlayer), Ghidat și Inlocuire, plus bara de taburi (TabBar.dc.html), după DESIGN.md.
- ExercisePlayer după DESIGN.md §4: un strat de animație abstract (ExerciseAnimation) cu o implementare temporară CustomPainter care reproduce manechinul și mișcarea din ModelExercitiu.dc.html, plus stratul de indicații (cue-uri, arc 90°, inel tempo, săgeți, serii × repetări) sincronizat cu un AnimationController de 3 s. Indicațiile vin din date (ExerciseMedia), nu sunt hardcodate. Respectă MediaQuery.disableAnimations și butonul de pauză.
- Antrenamentul ghidat ca state machine testată: serii, steppere, pauză 90 s cu numărătoare reală, sari peste, următorul exercițiu, salvarea istoricului.
- Progresia automată din DESIGN.md §5, cu teste.
- Înlocuirea arată doar variante posibile cu echipamentul profilului activ, pentru aceiași mușchi; „Doar azi” sau „Permanent în plan”.
Arată-mi planul înainte de cod.
```

## Etapa 4 — progres, poze private, comunitate

```
Implementează Progres, Comparator și Comunitate după DESIGN.md.
- Progres: calendar lunar din istoricul antrenamentelor, recorduri personale, serie de săptămâni.
- Poze private (DESIGN.md §6): stocare criptată pe dispozitiv (cheie în flutter_secure_storage), acces cu local_auth, opțiunea „doar pe acest telefon”, comparator înainte/după cu slider, reminder lunar cu notificare locală.
- Comunitate: UI complet cu date mock și interfețe pentru un backend de chat (ChatRepository). Locație doar aproximativă (oraș/cartier), cerută cu explicație înainte de dialogul sistemului; raportare și blocare.
Arată-mi planul înainte de cod.
```

## Etapa 5 — backend (când ești gata)

```
Propune-mi 2 variante de backend pentru: conturi, sincronizarea planurilor și a istoricului, chat de grup pe zone aproximative cu moderare, recunoașterea aparatelor din poze și stocarea opțională în cloud a pozelor criptate. Compară costuri, complexitate și confidențialitate, apoi așteaptă alegerea mea înainte de implementare.
```
