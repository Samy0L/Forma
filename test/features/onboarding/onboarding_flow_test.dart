import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/data/device_access.dart';
import 'package:forma/features/onboarding/data/scan_camera.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/domain/exercise.dart';

import '../../support/app_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('fluxul complet: de la Bun venit la planul salvat', (tester) async {
    final services = TestServices();
    final container = await pumpForma(tester, services: services);

    // Bun venit → Chestionar.
    await tapVisible(tester, find.text('Începe · durează 2 minute'));
    expect(find.text('CE VREI SĂ OBȚII?'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);

    // Sexul: valorile din design (Forță, planul) sunt cele pentru „Bărbat”.
    expect(find.text('Schimbă doar greutățile de pornire și silueta.'), findsOneWidget);
    await tapVisible(tester, find.text('Bărbat'));
    expect(container.read(onboardingProvider).sex, Sex.male);
    expect(container.read(onboardingProvider).focus, TrainingFocus.balanced);

    // Accidentări: genunchi.
    await tapVisible(tester, find.text('Accidentări sau dureri? Adaugă (opțional)'));
    expect(find.text('ACCIDENTĂRI SAU DURERI'), findsOneWidget);
    await tester.tap(find.text('Genunchi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gata'));
    await tester.pumpAndSettle();
    expect(find.text('Dureri: genunchi · Modifică'), findsOneWidget);
    expect(container.read(onboardingProvider).injuries, {BodyArea.knee});

    // Poze: toate trei, fără temporizator.
    await tapVisible(tester, find.text('Continuă'));
    expect(find.text('POZELE DE START'), findsOneWidget);
    await tapVisible(tester, find.text('Fă pozele'));
    expect(find.text('Față · 1/3'), findsOneWidget);
    expect(services.camera.facing, CameraFacing.front);
    await tester.tap(find.text('10 s'));
    await tester.pumpAndSettle();
    for (final title in ['Față · 1/3', 'Profil · 2/3', 'Spate · 3/3']) {
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Fă poza'));
      await tester.pumpAndSettle();
      expect(find.text('Poza nu se salvează în galeria telefonului.'), findsOneWidget);
      await tester.tap(find.text('Folosește poza'));
      await tester.pumpAndSettle();
    }
    expect(container.read(onboardingProvider).photos.keys, PhotoAngle.values.toSet());
    expect(find.text('POZELE DE START'), findsOneWidget);
    expect(find.text('Sari peste, poate mai târziu'), findsNothing);

    // Scanare: toate aparatele din lista simulată.
    await tapVisible(tester, find.text('Continuă'));
    expect(services.camera.facing, CameraFacing.back);
    await tester.tap(find.bySemanticsLabel('Fotografiază'));
    await tester.pumpAndSettle();
    expect(find.text('Presă piept la aparat'), findsOneWidget);
    expect(find.text('· sigur 94%'), findsOneWidget);
    expect(find.text('Gantere?'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.bySemanticsLabel('Fotografiază'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Gata (6)'), findsOneWidget);

    // Echipament: bara nesigură se confirmă înainte de Continuă.
    await tester.tap(find.text('Gata (6)'));
    await tester.pumpAndSettle();
    expect(find.text('AM GĂSIT 6 APARATE'), findsOneWidget);
    expect(find.text('Nu sunt sigur: bară dreaptă sau EZ?'), findsOneWidget);
    await tapVisible(tester, find.text('Continuă cu 6 aparate'));
    expect(find.text('CE APARAT E?'), findsOneWidget);
    await tester.tap(find.text('Bară dreaptă'));
    await tester.pumpAndSettle();

    // Forță: valorile din design.
    expect(find.text('CE RIDICI ACUM?'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.bySemanticsLabel('Mai multe repetări la Presă piept'));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Pornești cu 3 × 10 la 20 kg'), findsOneWidget);
    expect(find.textContaining('maxim ~26,5 kg'), findsOneWidget);
    final unknown = find.text('Nu știu încă').last;
    await tapVisible(tester, unknown);
    expect(find.textContaining('Set de test'), findsOneWidget);

    // Zile → Plan.
    await tapVisible(tester, find.text('Continuă'));
    expect(find.text('CÂND TE ANTRENEZI?'), findsOneWidget);
    expect(find.text('Corp întreg A'), findsNWidgets(2));
    await tapVisible(tester, find.text('Construiește planul'));
    expect(find.text('CORP ÎNTREG · 3 ZILE'), findsOneWidget);
    // Titlul: spații obișnuite (nu lipit, nu U+00A0), pe un singur rând, cu spațiul în plus al titlurilor display
    // (perechea de kerning „P” + spațiu din Archivo îl făcea să se citească „CORPÎNTREG”).
    final hero = tester.renderObject<RenderParagraph>(find.text('CORP ÎNTREG · 3 ZILE'));
    expect(hero.text.toPlainText().codeUnits.where((c) => c == 0x20), hasLength(4));
    expect(hero.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(hero.size.width + 0.5));
    expect(hero.text.style!.wordSpacing, greaterThan(0));
    expect(find.text('6'), findsOneWidget, reason: 'aparatele confirmate');
    expect(find.textContaining('Am evitat exercițiile pentru genunchi.'), findsOneWidget);
    expect(find.text('2 × 6 kg · set de test'), findsOneWidget);

    await tapVisible(tester, find.text('Salvează și începe'));
    expect(find.text('SALUT!'), findsOneWidget, reason: 'Azi, după salvare');
    expect(find.text('Începe antrenamentul'), findsOneWidget);
    expect(find.bySemanticsLabel('Progres'), findsOneWidget, reason: 'bara de taburi');
    final saved = await container.read(planRepositoryProvider).load();
    expect(saved, isNotNull);
    expect(saved!.startedOn, DateTime(2026, 12, 18));
    expect(saved.input.injuries, {BodyArea.knee});
    expect(saved.input.strength[ExerciseId.dumbbellShoulderPress]?.unknown, isTrue);
    expect((await container.read(photoLibraryProvider.future)).map((p) => p.angle), PhotoAngle.values);
    expect(container.read(onboardingProvider).photos, isEmpty, reason: 'pozele sunt criptate pe disc, nu în memorie');
  });

  group('Pozele de start', () {
    testWidgets('pornesc cu camera frontală, cu comutare pe cea din spate', (tester) async {
      final services = TestServices();
      await pumpForma(tester, route: AppRoutes.capture(PhotoAngle.front), services: services);
      expect(services.camera.facing, CameraFacing.front);
      await tester.tap(find.bySemanticsLabel('Schimbă camera'));
      await tester.pumpAndSettle();
      expect(services.camera.facing, CameraFacing.back);
    });

    testWidgets('temporizatorul de 10 s numără invers, apoi face poza; se poate opri', (tester) async {
      final services = TestServices();
      await pumpForma(tester, route: AppRoutes.capture(PhotoAngle.front), services: services);
      expect(find.text('Sprijină telefonul și intră în cadru: ai 10 secunde.'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Fă poza'));
      await tester.pump();
      expect(find.text('10'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('7'), findsOneWidget);
      expect(find.bySemanticsLabel('Alege din galerie'), findsNothing, reason: 'nu în timpul numărătorii');
      // Oprirea numărătorii.
      await tester.tap(find.bySemanticsLabel('Oprește numărătoarea'));
      await tester.pump(const Duration(seconds: 10));
      expect(services.camera.captures, 0);

      await tester.tap(find.bySemanticsLabel('Fă poza'));
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(services.camera.captures, 1);
      expect(find.text('Folosește poza'), findsOneWidget);
    });

    testWidgets('„Refă” se întoarce la cameră fără să păstreze poza', (tester) async {
      final services = TestServices();
      final container = await pumpForma(tester, route: AppRoutes.capture(PhotoAngle.side), services: services);
      expect(find.text('Profil · 2/3'), findsOneWidget);
      await tester.tap(find.text('10 s'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Fă poza'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Refă'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Fă poza'), findsOneWidget);
      expect(container.read(onboardingProvider).photos, isEmpty);
    });

    testWidgets('o poză din galerie trece prin aceeași verificare, apoi urmează unghiul următor', (tester) async {
      final services = TestServices();
      final container = await pumpForma(tester, route: AppRoutes.capture(PhotoAngle.front), services: services);
      await tester.tap(find.bySemanticsLabel('Alege din galerie'));
      await tester.pumpAndSettle();
      expect(services.picker.picks, 1);
      expect(services.camera.captures, 0);
      expect(find.text('Folosește poza'), findsOneWidget);
      expect(find.text('Alege alta'), findsOneWidget);
      expect(find.text('Refă'), findsNothing);
      expect(find.text('Aplicația păstrează o copie privată. Originalul rămâne în galerie, neatins.'), findsOneWidget);
      expect(find.text('Poza nu se salvează în galeria telefonului.'), findsNothing);

      // „Alege alta” redeschide galeria.
      await tester.tap(find.text('Alege alta'));
      await tester.pumpAndSettle();
      expect(services.picker.picks, 2);

      await tester.tap(find.text('Folosește poza'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingProvider).photos.keys, {PhotoAngle.front});
      expect(find.text('Profil · 2/3'), findsOneWidget);
      expect(find.bySemanticsLabel('Fă poza'), findsOneWidget, reason: 'înapoi la cameră');
      expect(find.text('Aplicația păstrează o copie privată. Originalul rămâne în galerie, neatins.'), findsNothing);
    });

    testWidgets('dacă renunți la galerie, rămâi la cameră', (tester) async {
      final services = TestServices(picker: FakePhotoPicker(cancel: true));
      final container = await pumpForma(tester, route: AppRoutes.capture(PhotoAngle.front), services: services);
      await tester.tap(find.bySemanticsLabel('Alege din galerie'));
      await tester.pumpAndSettle();
      expect(services.picker.picks, 1);
      expect(find.text('Folosește poza'), findsNothing);
      expect(find.bySemanticsLabel('Fă poza'), findsOneWidget);
      expect(container.read(onboardingProvider).photos, isEmpty);
    });

    for (final (name, services, title) in [
      ('camera blocată', () => TestServices(permission: FakeCameraPermission(status: CameraAccess.blocked)), 'CAMERA E BLOCATĂ'),
      ('fără cameră', () => TestServices(camera: UnavailableCamera()), 'CAMERA NU E DISPONIBILĂ'),
    ]) {
      testWidgets('$name: pozele se pot alege din galerie', (tester) async {
        final s = services();
        final container = await pumpForma(tester, route: AppRoutes.capture(PhotoAngle.front), services: s);
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.text('Alege din galerie'));
        await tester.pumpAndSettle();
        expect(find.text('Față · 1/3'), findsOneWidget);
        await tester.tap(find.text('Folosește poza'));
        await tester.pumpAndSettle();
        expect(container.read(onboardingProvider).photos.keys, {PhotoAngle.front});
        expect(find.text(title), findsOneWidget, reason: 'următorul unghi, tot fără cameră');
      });
    }

    testWidgets('slotul cu poză arată poza și se poate reface', (tester) async {
      await pumpForma(
        tester,
        route: AppRoutes.photos,
        setup: (c) => c
            .read(onboardingProvider.notifier)
            .setPhoto(PhotoAngle.front, CapturedPhoto(SimulatedScanCamera.photoBytes)),
      );
      expect(find.bySemanticsLabel('Refă poza din față'), findsOneWidget);
      expect(find.bySemanticsLabel('Adaugă poza din profil'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('Scanare', () {
    testWidgets('explică permisiunea înainte de dialogul sistemului', (tester) async {
      final services = TestServices(permission: FakeCameraPermission(status: CameraAccess.askable));
      await pumpForma(tester, route: AppRoutes.scan, services: services);
      expect(find.text('PORNEȘTE CAMERA'), findsOneWidget);
      expect(services.permission.requests, 0);
      expect(services.camera.isOpen, isFalse);

      await tester.tap(find.text('Permite accesul la cameră'));
      await tester.pumpAndSettle();
      expect(services.permission.requests, 1);
      expect(services.camera.isOpen, isTrue);
      expect(find.bySemanticsLabel('Fotografiază'), findsOneWidget);
    });

    testWidgets('după refuz trimite în Setări și pornește camera la revenire', (tester) async {
      final services = TestServices(permission: FakeCameraPermission(status: CameraAccess.blocked));
      await pumpForma(tester, route: AppRoutes.scan, services: services);
      expect(find.text('CAMERA E BLOCATĂ'), findsOneWidget);
      await tester.tap(find.text('Deschide Setările'));
      await tester.pumpAndSettle();
      expect(services.permission.settingsOpened, 1);

      // Utilizatorul dă acces din Setări și revine în aplicație.
      services.permission.status = CameraAccess.granted;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(services.camera.isOpen, isTrue);
      expect(find.bySemanticsLabel('Fotografiază'), findsOneWidget);
    }, skip: onDevice); // pe telefon nu există cadre cât timp aplicația e „paused”

    testWidgets('fără cameră se pot adăuga aparatele manual', (tester) async {
      await pumpForma(tester, route: AppRoutes.scan, services: TestServices(camera: UnavailableCamera()));
      expect(find.text('CAMERA NU E DISPONIBILĂ'), findsOneWidget);
      await tester.tap(find.text('Adaugă aparatele manual'));
      await tester.pumpAndSettle();
      expect(find.text('NICIUN APARAT ÎNCĂ'), findsOneWidget);
    });

    testWidgets('o poză din galerie trece prin aceeași recunoaștere', (tester) async {
      final services = TestServices();
      final container = await pumpForma(tester, route: AppRoutes.scan, services: services);
      await tester.tap(find.bySemanticsLabel('Alege din galerie'));
      await tester.pumpAndSettle();
      expect(services.picker.picks, 1);
      expect(container.read(onboardingProvider).items.single.type, EquipmentType.chestPressMachine);
    });

    testWidgets('sugestia „Gantere?” atinsă adaugă ganterele', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.scan);
      await tester.tap(find.bySemanticsLabel('Fotografiază'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Gantere?'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingProvider).confirmedEquipment, contains(EquipmentType.dumbbells));
      expect(find.text('Gantere?'), findsNothing);
    });

    testWidgets('profilul Acasă are lista lui', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.scan);
      await tester.tap(find.text('Profil: Sală'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Acasă'));
      await tester.pumpAndSettle();
      expect(find.text('Profil: Acasă'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Fotografiază'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingProvider).items.single.type, EquipmentType.adjustableDumbbells);
    });

    testWidgets('blițul se aprinde doar cu camera din spate', (tester) async {
      final services = TestServices();
      await pumpForma(tester, route: AppRoutes.scan, services: services);
      await tester.tap(find.bySemanticsLabel('Pornește blițul'));
      await tester.pumpAndSettle();
      expect(services.camera.torchOn, isTrue);
      expect(find.bySemanticsLabel('Oprește blițul'), findsOneWidget);
    });
  });

  group('Echipament', () {
    testWidgets('„Adaugă manual” și „Nu am acest aparat”', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.equipment);
      expect(find.text('Continuă fără aparate'), findsOneWidget);
      await tapVisible(tester, find.text('Adaugă manual'));
      await tapVisible(tester, find.text('Presă picioare'));
      expect(container.read(onboardingProvider).confirmedEquipment, {EquipmentType.legPressMachine});
      expect(find.text('AM GĂSIT UN APARAT'), findsOneWidget);

      await tapVisible(tester, find.text('Presă picioare'));
      await tapVisible(tester, find.text('Nu am acest aparat'));
      expect(container.read(onboardingProvider).items, isEmpty);
    });

    testWidgets('fără aparate cu greutăți, Forță se sare', (tester) async {
      await pumpForma(tester, route: AppRoutes.equipment);
      await tapVisible(tester, find.text('Continuă fără aparate'));
      expect(find.text('CÂND TE ANTRENEZI?'), findsOneWidget);
    });
  });

  group('Plan', () {
    void designSetup(ProviderContainer container) {
      final notifier = container.read(onboardingProvider.notifier);
      for (final t in [
        EquipmentType.chestPressMachine,
        EquipmentType.cableStation,
        EquipmentType.adjustableBench,
        EquipmentType.dumbbells,
        EquipmentType.legPressMachine,
      ]) {
        notifier.addEquipment(t);
      }
    }

    testWidgets('taburile zilelor și „Generează alt plan”', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.onboardingPlan, setup: designSetup);
      expect(find.text('Presă piept la aparat'), findsOneWidget);
      await tester.tap(find.text('Miercuri'));
      await tester.pumpAndSettle();
      expect(find.text('Împins înclinat cu gantere'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Generează alt plan'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingProvider).planVariant, 1);
    });

    testWidgets('fără accidentări nu apare nota despre medic', (tester) async {
      await pumpForma(tester, route: AppRoutes.onboardingPlan, setup: designSetup);
      expect(find.textContaining('consultă un medic'), findsNothing);
    });
  });

  testWidgets('exercițiile principale apar în Forță în ordinea din design', (tester) async {
    final container = await pumpForma(
      tester,
      route: AppRoutes.strength,
      setup: (c) {
        final n = c.read(onboardingProvider.notifier);
        for (final t in [
          EquipmentType.chestPressMachine,
          EquipmentType.cableStation,
          EquipmentType.dumbbells,
          EquipmentType.legPressMachine,
        ]) {
          n.addEquipment(t);
        }
      },
    );
    expect(
      container.read(keyLiftsProvider).map((e) => e.id),
      [
        ExerciseId.machineChestPress,
        ExerciseId.legPress,
        ExerciseId.seatedCableRow,
        ExerciseId.dumbbellShoulderPress,
      ],
    );
    expect(find.text('Aparat presă piept'), findsOneWidget);
    expect(find.text('Aparat la 45°'), findsOneWidget);
    expect(find.byType(AppStepper), findsNWidgets(8));
  });
}
