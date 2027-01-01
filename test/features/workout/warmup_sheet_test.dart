import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/warmup.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';
import 'package:forma/features/workout/presentation/workout_l10n.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// Încălzirea de vineri, cu foaia „Altă variantă” deschisă.
Future<void> _open(
  WidgetTester tester,
  PlanInput input, {
  Locale locale = AppLocales.ro,
  Size? size,
  double? textScale,
}) async {
  await pumpForma(
    tester,
    savedPlan: designSavedPlan(input: input),
    route: '/workout?day=friday',
    locale: locale,
    size: size ?? const Size(390, 844),
    textScale: textScale ?? 1,
  );
  await _tap(tester, locale == AppLocales.en ? 'Another option' : 'Altă variantă');
}

List<String> _titles(WidgetTester tester) => [
  for (final card in tester.widgetList<ChoiceCard>(find.byType(ChoiceCard))) card.title,
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('fără aparat de cardio: doar variantele fără aparat; alegerea schimbă pasul din încălzire', (tester) async {
    await _open(tester, designInput());
    expect(find.text('ALTĂ VARIANTĂ'), findsOneWidget);
    expect(find.text('Cardio-ul din încălzire, cu echipamentul din profilul Sală sau fără aparat.'), findsOneWidget);
    expect(_titles(tester), ['Mers pe loc cu genunchii sus', 'Pași laterali cu brațele sus', 'Mers pe loc']);
    expect(find.text('Fără aparat · 3 min'), findsNWidgets(3));

    await _tap(tester, 'Pași laterali cu brațele sus');
    expect(find.text('Stai drept, cu genunchii ușor îndoiți.'), findsOneWidget, reason: 'ghidul variantei alese');
    await _tap(tester, 'Alege varianta');
    expect(find.byType(ChoiceCard), findsNothing);
    expect(find.text('3 minute de pași laterali cu brațele sus, într-un ritm ușor.'), findsOneWidget);
    expect(find.textContaining('genunchii sus'), findsNothing);
  });

  testWidgets('cu bicicletă în profil: e implicită și e printre variante', (tester) async {
    await _open(
      tester,
      designInput(
        profile: EquipmentProfileKind.home,
        equipment: const {EquipmentType.dumbbells, EquipmentType.exerciseBike},
      ),
    );
    expect(find.text('3 minute pe bicicletă, într-un ritm ușor.'), findsOneWidget);
    expect(_titles(tester), ['Bicicletă', 'Mers pe loc cu genunchii sus', 'Pași laterali cu brațele sus', 'Mers pe loc']);
    expect(find.text('Bicicletă · 3 min'), findsOneWidget);
    // Aparatul e ocupat: trece pe o variantă fără aparat.
    await _tap(tester, 'Mers pe loc');
    await _tap(tester, 'Alege varianta');
    expect(find.text('3 minute de mers pe loc, într-un ritm ușor.'), findsOneWidget);
  });

  testWidgets('cu bandă de alergat în profil: mers alert pe bandă, cu ghidul lui', (tester) async {
    await _open(tester, designInput(equipment: {...designGym, EquipmentType.treadmill}));
    expect(find.text('3 minute de mers alert pe bandă, fără să alergi.'), findsOneWidget);
    expect(_titles(tester).first, 'Mers alert pe bandă');
    expect(find.text('Bandă de alergat · 3 min'), findsOneWidget);
    expect(find.textContaining('coboară doar când banda s-a oprit'), findsOneWidget);
  });

  testWidgets('închisă fără alegere: rămâne varianta de dinainte', (tester) async {
    await _open(tester, designInput());
    await _tap(tester, 'Pași laterali cu brațele sus');
    await tester.tap(find.bySemanticsLabel('Închide').last);
    await tester.pumpAndSettle();
    expect(find.text('3 minute de mers pe loc cu genunchii sus, într-un ritm ușor.'), findsOneWidget);
  });

  testWidgets('dureri de genunchi și de umăr: doar mersul pe loc', (tester) async {
    await _open(tester, designInput(injuries: const {BodyArea.knee, BodyArea.shoulder}));
    expect(_titles(tester), ['Mers pe loc']);
  });

  for (final locale in [AppLocales.ro, AppLocales.en]) {
    for (final size in const [Size(390, 844), Size(320, 568)]) {
      testWidgets('încape, cu text 1,3× și ținte de atingere · ${locale.languageCode} ${size.width}', (tester) async {
        await _open(
          tester,
          designInput(equipment: {...designGym, EquipmentType.exerciseBike, EquipmentType.treadmill}),
          locale: locale,
          size: size,
          textScale: 1.3,
        );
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

  test('fiecare variantă are ghid complet în ro și en', () {
    for (final code in ['ro', 'en']) {
      final l = lookupAppLocalizations(Locale(code));
      for (final cardio in WarmupCardio.values) {
        final guide = warmupGuide(l, cardio);
        expect([warmupName(l, cardio), ...guide.steps, guide.mistake].where((t) => t.isEmpty), isEmpty);
        expect(guide.steps.toSet(), hasLength(3));
      }
    }
  });
}
