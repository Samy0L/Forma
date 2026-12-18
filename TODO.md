# TODO

Sarcinile amânate ale proiectului. Orice sarcină amânată de acum încolo se trece aici.

## De făcut pe Mac

- [ ] **Textele permisiunilor iOS în engleză și română.** Acum `ios/Runner/Info.plist` are doar textele în română pentru `NSCameraUsageDescription` și `NSPhotoLibraryUsageDescription`. De adăugat din Xcode:
  - `InfoPlist.strings` localizat pentru `en` și `ro` (Runner → Info.plist strings → Localize), cu ambele chei;
  - `ro` în lista de localizări a proiectului (Project → Info → Localizations).
- [ ] **Testarea fluxului pe iPhone**, cu camera reală:
  - dialogul de permisiune apare abia după ecranul cu explicația; după refuz, „Deschide Setările” duce în Setări, iar la revenire camera pornește singură;
  - pozele de start: camera frontală implicit, comutarea pe cea din spate, temporizatorul de 10 s, „Refă” și „Folosește poza”;
  - pozele nu apar în aplicația Poze și nici în alt album;
  - Scanare: blițul (doar camera din spate), „Alege din galerie”, profilul Sală / Acasă;
  - camera se închide când aplicația trece în fundal și se redeschide la revenire;
  - gestul de întoarcere (glisare din stânga) și „Reduce Motion”.

## Amânate

- [ ] **Testarea pe un telefon Android** cu camera reală: aceleași verificări ca pe iPhone (`DeviceScanCamera` nu e acoperită de teste; testele folosesc camera simulată).
- [ ] **Etapa 3: salvarea locală** a răspunsurilor din onboarding și a planului (acum stau doar în memorie).
- [ ] **Etapa 3: ecranul Azi**, care înlocuiește ecranul temporar `/today`. Textul „5 exerciții” din design e greșit: regula e 45 min → 6 exerciții.
- [ ] **Etapa 3: playerul și Înlocuire**, care folosesc mușchii principali/secundari și tempo-ul din `ExerciseCatalog`.
- [ ] **Etapa 4: stocarea criptată a pozelor de start**, deschise doar cu Face ID sau amprentă (acum stau doar în memorie).
- [ ] **Etapa 4: permisiunile de locație și notificări** (cu `permission_handler`), inclusiv reminderul lunar pentru poze.
- [ ] **Serviciul real de recunoaștere a aparatelor**, care înlocuiește `MockEquipmentRecognizer` prin `equipmentRecognizerProvider`.
- [ ] **„+ Profil nou”** pentru profilurile de echipament (acum doar Sală și Acasă).
