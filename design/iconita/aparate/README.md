# Iconițele aparatelor

Câte un SVG pe tip de aparat (grilă 32, linie 1,8, capete și colțuri rotunjite, culoarea textului).
În aplicație, fiecare e copiat ca `AppIconData` în `lib/core/widgets/icons/app_icons.dart`, iar
`EquipmentType.icon` (`lib/features/onboarding/presentation/onboarding_l10n.dart`) alege iconița după tip.

Id-ul din catalog e numele din `EquipmentType` (`lib/features/onboarding/domain/equipment.dart`), același
ca `id` din `supabase/functions/_shared/equipment_recognition.json`. Testul
`test/core/equipment_icons_test.dart` citește tabelul de mai jos: verifică faptul că fiecare fișier și
fiecare id apar o singură dată și că iconița din aplicație desenează exact SVG-ul.

| Fișier | Id în catalog | În `AppIcons` | Nume (ro) |
|---|---|---|---|
| `presa_piept.svg` | `chestPressMachine` | `chestPress` | Presă piept |
| `presa_umeri.svg` | `shoulderPressMachine` | `shoulderPress` | Presă umeri |
| `aparat_tras_piept.svg` | `latPulldownMachine` | `latPulldown` | Aparat tras la piept |
| `aparat_ramat.svg` | `seatedRowMachine` | `seatedRow` | Aparat ramat |
| `scripete_cablu.svg` | `cableStation` | `cableStation` | Scripete cu cablu |
| `presa_picioare.svg` | `legPressMachine` | `legPress` | Presă picioare |
| `aparat_extensii_picioare.svg` | `legExtensionMachine` | `legExtension` | Aparat extensii picioare |
| `aparat_flexii_picioare.svg` | `legCurlMachine` | `legCurl` | Aparat flexii picioare |
| `banca_reglabila.svg` | `adjustableBench` | `adjustableBench` | Bancă reglabilă |
| `banca_plata.svg` | `flatBench` | `flatBench` | Bancă plată |
| `gantere.svg` | `dumbbells` | `dumbbells` | Gantere |
| `gantere_reglabile.svg` | `adjustableDumbbells` | `adjustableDumbbells` | Gantere reglabile |
| `bara_dreapta.svg` | `barbell` | `straightBar` | Bară dreaptă |
| `bara_ez.svg` | `ezBar` | `ezBar` | Bară EZ |
| `rack_tractiuni.svg` | `powerRack` | `powerRack` | Rack cu bară de tracțiuni |
| `scripete_perete.svg` | `wallCable` | `wallCable` | Scripete de perete |
| `banca_romana_45.svg` | `romanChair` | `romanChair` | Bancă romană 45° |
| `atasament_picioare.svg` | `benchLegAttachment` | `benchLegAttachment` | Atașament picioare la bancă |
| `roata_abdomen.svg` | `abWheel` | `abWheel` | Roată pentru abdomen |
| `benzi_elastice.svg` | `resistanceBands` | `resistanceBands` | Benzi elastice |
| `bicicleta.svg` | `exerciseBike` | `bike` | Bicicletă |
| `banda_alergat.svg` | `treadmill` | `treadmill` | Bandă de alergat |
| `banca_impins.svg` | `benchPressStation` | `benchPressStation` | Bancă cu suport pentru împins |
| `banca_abdomene.svg` | `sitUpBench` | `sitUpBench` | Bancă pentru abdomene |

Unde numele diferă:

- `bara_dreapta.svg` e tipul `barbell` (în aplicație: „Bară dreaptă”, cu detaliul „Bară cu discuri”).
- `bicicleta.svg` e tipul `exerciseBike` (folosit doar la încălzire); aceeași iconiță apare și pe
  „Antrenament în plus” la încălzire.
- `rack_tractiuni.svg` e `powerRack`, `banca_romana_45.svg` e `romanChair`, `atasament_picioare.svg`
  e `benchLegAttachment`.

Ca să adaugi un tip: SVG-ul aici, un rând în tabel, valoarea în `EquipmentType`, iconița în `AppIcons`
și ramura în `EquipmentType.icon`. Testul pică până când se potrivesc toate.

## Imaginile realiste

În `design/iconita/aparate-imagini/`, WebP de 512 × 512, cu același nume ca SVG-ul. Sunt copiate în `assets/equipment/`,
iar `EquipmentType.imageAsset` (`lib/features/onboarding/presentation/equipment_image.dart`) alege imaginea după tip.
Toate tipurile au imagine; iconița cu linii rămâne rezerva pentru una care lipsește sau nu se poate citi. O imagine nouă se
pune în ambele foldere, cu ramura ei din `imageAsset`; testul `test/features/onboarding/equipment_images_test.dart` pică
până se potrivesc.
