import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/presentation/equipment_detail_sheet.dart';
import 'package:forma/features/onboarding/presentation/equipment_image.dart';
import 'package:forma/features/onboarding/presentation/equipment_screen.dart';
import 'package:forma/features/onboarding/presentation/manual_equipment_picker.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/onboarding/presentation/onboarding_l10n.dart';
import 'package:forma/features/onboarding/presentation/scan_screen.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/broken_images.dart';
import '../../support/touch_targets.dart';

const _box = NormalizedRect(0, 0, 1, 1);
const _unsureBar = Detection(
  type: EquipmentType.barbell,
  confidence: 0.4,
  box: _box,
  alternatives: [EquipmentType.barbell, EquipmentType.ezBar],
);

Finder _thumb(EquipmentType type) =>
    find.byWidgetPredicate((w) => w is EquipmentImageThumb && w.type == type).last;

Future<void> _tapThumb(WidgetTester tester, EquipmentType type) async {
  await tester.ensureVisible(_thumb(type));
  await tester.pumpAndSettle();
  await tester.tap(_thumb(type));
  await tester.pumpAndSettle();
  expect(find.byType(EquipmentDetailSheet), findsOneWidget);
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// Echipament, cu presa de piept confirmată și bara nesigură.
Future<ProviderContainer> _equipment(WidgetTester tester) => pumpForma(
  tester,
  route: AppRoutes.equipment,
  setup: (c) {
    c.read(onboardingProvider.notifier)
      ..addEquipment(EquipmentType.chestPressMachine)
      ..addDetection(_unsureBar);
  },
);

/// Alegerea manuală, deschisă direct; întoarce ce a ales omul.
Future<Future<EquipmentType?>> _picker(
  WidgetTester tester, {
  Size size = designScreen,
  double textScale = 1,
  Locale locale = AppLocales.ro,
}) async {
  await pumpForma(tester, route: AppRoutes.scan, size: size, textScale: textScale, locale: locale);
  final result = showManualEquipmentPicker(
    tester.element(find.byType(ScanScreen)),
    photo: Uint8List(0),
    lead: '',
  );
  await tester.pumpAndSettle();
  return result;
}

/// Foaia cu imaginea mare, cap-coadă; rulate și pe telefon (`integration_test/flows_test.dart`).
void flows() {
  testWidgets('fiecare imagine e în pachetul aplicației și se decodează (512 × 512)', (tester) async {
    await tester.runAsync(() async {
      for (final type in EquipmentType.values) {
        final asset = type.imageAsset;
        if (asset == null) continue;
        final image = await decodeImageFromList((await rootBundle.load(asset)).buffer.asUint8List());
        expect((image.width, image.height), (512, 512), reason: asset);
        image.dispose();
      }
    });
  });

  group('alegerea manuală', () {
    testWidgets('miniatura deschide foaia, nu alege; „Nu e acesta” și Închide lasă lista', (tester) async {
      EquipmentType? chosen;
      var closed = false;
      unawaited((await _picker(tester)).then((t) => (chosen, closed) = (t, true)));
      for (final close in [() => _tap(tester, 'Nu e acesta'), () async {
        await tester.tap(find.bySemanticsLabel('Închide').last);
        await tester.pumpAndSettle();
      }]) {
        await _tapThumb(tester, EquipmentType.shoulderPressMachine);
        await close();
        expect(find.byType(EquipmentDetailSheet), findsNothing);
        expect(find.byType(ManualEquipmentPicker), findsOneWidget);
      }
      expect(closed, isFalse);
      await _tapThumb(tester, EquipmentType.shoulderPressMachine);
      await _tap(tester, 'Am acest aparat');
      expect(find.byType(ManualEquipmentPicker), findsNothing);
      expect((chosen, closed), (EquipmentType.shoulderPressMachine, true));
    });

    testWidgets('rândul, în afara miniaturii, alege ca până acum', (tester) async {
      final result = await _picker(tester);
      await _tap(tester, 'Presă umeri');
      expect(find.byType(EquipmentDetailSheet), findsNothing);
      expect(await result, EquipmentType.shoulderPressMachine);
    });

    for (final (type, query, name) in [
      (EquipmentType.treadmill, 'alergat', 'Bandă de alergat'),
      (EquipmentType.benchPressStation, 'suport pentru', 'Bancă cu suport pentru împins'),
      (EquipmentType.sitUpBench, 'abdomene', 'Bancă pentru abdomene'),
    ]) {
      testWidgets('tipurile noi se găsesc la căutare și se aleg: $name', (tester) async {
        final result = await _picker(tester);
        await tester.enterText(find.byType(EditableText), query);
        await tester.pumpAndSettle();
        expect(find.byType(EquipmentListRow), findsOneWidget);
        await _tap(tester, name);
        expect(await result, type);
      });
    }

    testWidgets('miniatura e un buton separat pentru cititorul de ecran; rândul își păstrează numele', (tester) async {
      final semantics = tester.ensureSemantics();
      await _picker(tester);
      final thumb = tester.getSemantics(find.bySemanticsLabel('Cum arată: Presă piept'));
      expect(thumb, isSemantics(label: 'Cum arată: Presă piept', isButton: true, hasTapAction: true));
      expect(find.bySemanticsLabel(RegExp('^Presă piept')), findsOneWidget);
      semantics.dispose();
    });
  });

  group('Echipament', () {
    testWidgets('confirmat: „Am acest aparat” nu schimbă nimic; „Nu e acesta” deschide „Ce aparat e?”, fără să șteargă', (
      tester,
    ) async {
      final c = await _equipment(tester);
      final before = c.read(onboardingProvider).items;
      await _tapThumb(tester, EquipmentType.chestPressMachine);
      await _tap(tester, 'Am acest aparat');
      expect(c.read(onboardingProvider).items, before);
      expect(find.byType(EquipmentScreen), findsOneWidget);

      await _tapThumb(tester, EquipmentType.chestPressMachine);
      await _tap(tester, 'Nu e acesta');
      expect(find.text('CE APARAT E?'), findsOneWidget);
      expect(c.read(onboardingProvider).items, before);
      await _tap(tester, 'Presă umeri');
      expect(c.read(onboardingProvider).items.first, const EquipmentItem.confirmed(EquipmentType.shoulderPressMachine));
    });

    testWidgets('nesigur: „Am acest aparat” îl confirmă', (tester) async {
      final c = await _equipment(tester);
      await _tapThumb(tester, EquipmentType.barbell);
      expect(find.text('BARĂ DREAPTĂ'), findsOneWidget);
      await _tap(tester, 'Am acest aparat');
      expect(c.read(onboardingProvider).items.last, const EquipmentItem.confirmed(EquipmentType.barbell));
    });

    testWidgets('„Adaugă manual”: „Am acest aparat” îl adaugă și închide lista', (tester) async {
      final c = await _equipment(tester);
      await tapVisible(tester, find.text('Adaugă manual'));
      await _tapThumb(tester, EquipmentType.treadmill);
      await _tap(tester, 'Am acest aparat');
      expect(find.byType(EquipmentDetailSheet), findsNothing);
      expect(find.byType(AppBottomSheet), findsNothing);
      expect(c.read(onboardingProvider).items.last, const EquipmentItem.confirmed(EquipmentType.treadmill));
    });
  });
}

void main() {
  setUpAll(loadAppFonts);
  final ro = lookupAppLocalizations(AppLocales.ro);
  final en = lookupAppLocalizations(AppLocales.en);

  test('fiecare tip are „Cum îl recunoști” (2–3 propoziții, ro/en), imagine și descrierea ei', () {
    for (final l in [ro, en]) {
      final texts = {for (final t in EquipmentType.values) t.recognize(l)};
      expect(texts, hasLength(EquipmentType.values.length), reason: 'fiecare text e al lui');
      for (final text in texts) {
        expect('.'.allMatches(text).length, inInclusiveRange(2, 3), reason: text);
      }
      for (final t in EquipmentType.values) {
        expect(t.imageAsset, isNotNull, reason: '$t');
        expect(t.imageDescription(l), isNotEmpty, reason: '$t');
      }
    }
    expect(EquipmentType.chestPressMachine.placeDetail(ro), 'La sală · aparat cu greutăți pe ghidaj');
    expect(EquipmentType.seatedRowMachine.placeDetail(ro), 'La sală · cu sprijin la piept', reason: 'fără „șezând”');
    expect(EquipmentType.wallCable.placeDetail(ro), 'Acasă · cablu sus și jos, discuri pe tijă');
    expect(EquipmentType.treadmill.placeDetail(ro), 'La sală sau acasă · pentru încălzire');
  });

  testWidgets('foaia ca în AparatDetaliu: imaginea pătrată cu descriere, numele, locul, textul, butoanele', (tester) async {
    final semantics = tester.ensureSemantics();
    await _picker(tester);
    await _tapThumb(tester, EquipmentType.chestPressMachine);
    final sheet = tester.getRect(find.byType(EquipmentDetailSheet));
    expect((sheet.top, sheet.bottom), (44, 844));
    final image = find.bySemanticsLabel(
      'Presă piept: aparat cu scaun și spătar, cu mânere în fața pieptului și o coloană de greutăți în spate',
    );
    expect(image, findsOneWidget);
    expect(tester.getSize(image), const Size(350, 350));
    Finder inSheet(String text) => find.descendant(of: find.byType(EquipmentDetailSheet), matching: find.text(text));
    expect(inSheet('PRESĂ PIEPT'), findsOneWidget);
    expect(inSheet('La sală · aparat cu greutăți pe ghidaj'), findsOneWidget);
    expect(inSheet('CUM ÎL RECUNOȘTI'), findsOneWidget);
    expect(inSheet(ro.equipmentRecognizeChestPress), findsOneWidget);
    // Alăturate, ca în design.
    expect(tester.getCenter(find.text('Nu e acesta')).dy, tester.getCenter(find.text('Am acest aparat')).dy);
    expect(find.byKey(const Key('bottom-scroll-fade')), findsNothing, reason: 'la 390 textul încape întreg');
    semantics.dispose();
  });

  flows();

  testWidgets('o imagine care nu se poate citi: iconița mare, fără descriere de imagine, cu același text', (tester) async {
    final semantics = tester.ensureSemantics();
    await _picker(tester);
    unawaited(
      showAppBottomSheet<bool>(
        context: tester.element(find.byType(ManualEquipmentPicker)),
        builder: (context) => DefaultAssetBundle(
          bundle: BrokenImagesBundle(),
          child: const EquipmentDetailSheet(EquipmentType.seatedRowMachine),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final sheet = find.byType(EquipmentDetailSheet);
    final icon = find.descendant(of: sheet, matching: find.byWidgetPredicate((w) => w is AppIcon && w.size == 96));
    expect(tester.widget<AppIcon>(icon).icon, same(AppIcons.seatedRow));
    expect(find.descendant(of: sheet, matching: find.bySemanticsLabel(RegExp('^Aparat ramat:'))), findsNothing);
    expect(find.text(ro.equipmentRecognizeSeatedRow), findsOneWidget);
    semantics.dispose();
  });

  for (final (name, scale, size) in [
    ('390 · text 1×', 1.0, designScreen),
    ('390 · text 1,3×', 1.3, designScreen),
    ('320 · text 1×', 1.0, smallScreen),
    ('320 · text 1,3×', 1.3, smallScreen),
  ]) {
    for (final locale in AppLocales.supported) {
      testWidgets('foaia: încape, zone de 48, textul întreg la derulare · $name · ${locale.languageCode}', (tester) async {
        await _picker(tester, size: size, textScale: scale, locale: locale);
        final l = locale == AppLocales.ro ? ro : en;
        for (final type in EquipmentType.values) {
          unawaited(showEquipmentDetailSheet(tester.element(find.byType(ManualEquipmentPicker)), type));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$type');
          final sheet = find.byType(EquipmentDetailSheet);
          final scroll = find.descendant(of: sheet, matching: find.byType(SingleChildScrollView));
          checkTouchTargets(tester, scroll, {}, within: sheet);
          final heading = tester.getRect(find.text(l.equipmentRecognizeTitle.toUpperCase()));
          if (scale == 1) {
            expect(heading.bottom, lessThan(tester.getRect(scroll).bottom), reason: '$type: titlul textului se vede');
          }
          await tester.drag(scroll, const Offset(0, -1500));
          await tester.pumpAndSettle();
          final text = find.text(type.recognize(l));
          expect(tester.renderObject<RenderParagraph>(text).didExceedMaxLines, isFalse);
          expect(tester.getRect(text).bottom, lessThanOrEqualTo(tester.getRect(scroll).bottom + 0.5), reason: '$type');
          for (final label in [l.equipmentNotThis, l.equipmentHaveThis]) {
            expect(tester.renderObject<RenderParagraph>(find.text(label)).didExceedMaxLines, isFalse);
          }
          Navigator.of(tester.element(sheet)).pop();
          await tester.pumpAndSettle();
        }
      });

      testWidgets('Echipament și „Adaugă manual”: zone de 48 · $name · ${locale.languageCode}', (tester) async {
        await pumpForma(
          tester,
          route: AppRoutes.equipment,
          size: size,
          textScale: scale,
          locale: locale,
          setup: (c) {
            c.read(onboardingProvider.notifier)
              ..addEquipment(EquipmentType.chestPressMachine)
              ..addEquipment(EquipmentType.seatedRowMachine)
              ..addDetection(_unsureBar);
          },
        );
        expect(tester.takeException(), isNull);
        final page = find.byType(CustomScrollView);
        checkTouchTargets(tester, page, {}, within: find.byType(EquipmentScreen));
        final question = find.text(locale == AppLocales.ro ? ro.equipmentBarbellUnsure : en.equipmentBarbellUnsure);
        await tester.ensureVisible(question);
        await tester.pumpAndSettle();
        expect(tester.renderObject<RenderParagraph>(question).didExceedMaxLines, isFalse, reason: 'variantele se văd');
        final thumbs = find.byType(EquipmentImageThumb);
        expect(thumbs, findsNWidgets(3));
        for (final e in thumbs.evaluate()) {
          expect(e.size!.shortestSide, greaterThanOrEqualTo(48));
        }
        await tapVisible(tester, find.text(locale == AppLocales.ro ? 'Adaugă manual' : 'Add manually'));
        expect(tester.takeException(), isNull);
        final sheet = find.byType(AppBottomSheet);
        checkTouchTargets(
          tester,
          find.descendant(of: sheet, matching: find.byType(SingleChildScrollView)),
          {},
          within: sheet,
        );
      });
    }
  }
}
