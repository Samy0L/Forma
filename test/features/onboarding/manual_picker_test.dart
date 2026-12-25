import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/onboarding/presentation/manual_equipment_picker.dart';
import 'package:forma/features/onboarding/presentation/onboarding_l10n.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_recognition_gateway.dart';
import '../../support/touch_targets.dart';

const _user = AccountUser(id: 'u1', email: 'ana@example.com', emailConfirmed: true);

/// Alegerea manuală: lista celor 21 de aparate, cu iconițele pe tip (Etapa 13).
void main() {
  setUpAll(loadAppFonts);
  late FakeAccountRepository account;

  setUp(() {
    account = FakeAccountRepository()
      ..consents = const ConsentState({
        ConsentKind.terms: true,
        ConsentKind.privacy: true,
        ConsentKind.equipmentRecognition: false,
      });
  });
  tearDown(() => account.dispose());

  /// Scanare cu acordul pentru cloud oprit: poza duce direct la alegerea manuală.
  Future<ProviderContainer> openPicker(
    WidgetTester tester, {
    Size size = designScreen,
    double textScale = 1,
    Locale locale = AppLocales.ro,
  }) async {
    account.emitUser(_user);
    final container = await pumpForma(
      tester,
      route: AppRoutes.scan,
      size: size,
      textScale: textScale,
      locale: locale,
      accountRepository: account,
      services: TestServices(realRecognizer: true, recognitionGateway: FakeRecognitionGateway()),
    );
    await tester.tap(find.bySemanticsLabel(lookupAppLocalizations(locale).scanShutter));
    await tester.pumpAndSettle();
    expect(find.byType(ManualEquipmentPicker), findsOneWidget);
    return container;
  }

  group('iconițele pe tip', () {
    testWidgets('fiecare din cele 21 de rânduri are iconița tipului lui, fără repetări', (tester) async {
      final ro = lookupAppLocalizations(const Locale('ro'));
      await openPicker(tester);
      final icons = tester.widgetList<ListRowIcon>(find.byType(ListRowIcon)).map((w) => w.icon).toList();
      expect(icons, hasLength(EquipmentType.values.length));
      expect(icons.toSet(), {for (final t in EquipmentType.values) t.icon});
      for (final t in EquipmentType.values) {
        final row = find.ancestor(of: find.text(t.variantName(ro)), matching: find.byType(ListRow));
        final icon = tester.widget<ListRowIcon>(find.descendant(of: row.first, matching: find.byType(ListRowIcon)));
        expect(icon.icon, same(t.icon), reason: EnumName(t).name);
      }
    });

    testWidgets('aparatul ales apare pe Scanare și în Echipament cu aceeași iconiță', (tester) async {
      final container = await openPicker(tester);
      await tester.enterText(find.byType(EditableText), 'reglabile');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gantere reglabile'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.adjustableDumbbells)]);
      expect(tester.widget<EquipmentThumb>(find.byType(EquipmentThumb)).icon, same(AppIcons.adjustableDumbbells));

      container.read(routerProvider).go(AppRoutes.equipment);
      await tester.pumpAndSettle();
      final row = find.ancestor(of: find.text('Gantere reglabile'), matching: find.byType(ListRow));
      expect(
        tester.widget<ListRowIcon>(find.descendant(of: row.first, matching: find.byType(ListRowIcon))).icon,
        same(AppIcons.adjustableDumbbells),
      );
    });
  });

  group('ecranele joase (AlegereManuala320)', () {
    const lead = 'Fără acordul pentru recunoașterea în cloud, alegi tu aparatul din listă.';
    Finder inSheet(Finder f) => find.descendant(of: find.byType(AppBottomSheet), matching: f);
    Finder photo() => inSheet(find.bySemanticsLabel('Poza aparatului'));
    // Primul Scrollable din foaie e câmpul de căutare; lista e cea din SingleChildScrollView.
    Finder list() => inSheet(find.descendant(of: find.byType(SingleChildScrollView), matching: find.byType(Scrollable))).first;

    /// Rândurile din listă care se văd întregi.
    int visibleRows(WidgetTester tester) {
      final viewport = tester.getRect(list());
      return tester
          .widgetList<ListRow>(inSheet(find.byType(ListRow)))
          .map((w) => tester.getRect(find.byWidget(w)))
          .where((r) => r.top >= viewport.top - 0.5 && r.bottom <= viewport.bottom + 0.5)
          .length;
    }

    testWidgets('la 320 × 568: miniatura de 56 lângă titlu, „Alege-l din listă.” și ~5 rânduri', (tester) async {
      final semantics = tester.ensureSemantics();
      await openPicker(tester, size: smallScreen);
      final thumb = tester.getRect(photo());
      expect(thumb.size, const Size(56, 56));
      final title = tester.getRect(find.text('CE APARAT E?'));
      expect(thumb.right, lessThan(title.left), reason: 'miniatura stă în stânga titlului');
      expect(thumb.top, lessThanOrEqualTo(title.top + 1));
      expect(find.text('Alege-l din listă.'), findsOneWidget);
      expect(inSheet(find.text(lead)), findsNothing);
      // Motivul întreg rămâne pentru TalkBack / VoiceOver.
      final short = inSheet(find.text('Alege-l din listă.'));
      expect(tester.widget<Text>(short).semanticsLabel, lead);
      expect(tester.getSemantics(short).label, lead);
      expect(visibleRows(tester), greaterThanOrEqualTo(5));
      // Foaia nu urcă mai sus de 12 px sub marginea de sus.
      expect(tester.getRect(find.byType(AppBottomSheet)).top, greaterThanOrEqualTo(12 - 0.5));
      semantics.dispose();
    });

    testWidgets('la 390 × 844 rămâne ca acum: poza mare deasupra, motivul întreg', (tester) async {
      await openPicker(tester);
      final big = tester.getRect(photo());
      expect(big.height, greaterThan(56));
      expect(big.width, greaterThan(300));
      expect(big.bottom, lessThan(tester.getRect(list()).top));
      expect(inSheet(find.text(lead)), findsOneWidget);
      expect(find.text('Alege-l din listă.'), findsNothing);
    });

    testWidgets('pragul: 700 de înălțime e încă mare, 699 e compact', (tester) async {
      await openPicker(tester, size: const Size(390, 700));
      expect(inSheet(find.text(lead)), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await openPicker(tester, size: const Size(390, 699));
      expect(find.text('Alege-l din listă.'), findsOneWidget);
      expect(tester.getSize(photo()), const Size(56, 56));
    });

    testWidgets('pragul nu ține cont de tastatură: cu ea deschisă, aranjarea rămâne aceeași', (tester) async {
      await openPicker(tester);
      tester.view.viewInsets = FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(inSheet(find.text(lead)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('linkul „Recunoaștere automată: activează” are iconița camerei, în ambele aranjări', (tester) async {
      for (final size in [designScreen, smallScreen]) {
        await openPicker(tester, size: size);
        final link = find.ancestor(of: find.text('Recunoaștere automată: activează'), matching: find.byType(Pressable)).first;
        final icon = tester.widget<AppIcon>(find.descendant(of: link, matching: find.byType(AppIcon)));
        expect(icon.icon, same(AppIcons.camera));
        expect(icon.size, 16);
        expect(
          tester.getRect(find.descendant(of: link, matching: find.byType(AppIcon))).right,
          lessThan(tester.getRect(find.text('Recunoaștere automată: activează')).left),
          reason: 'iconița în fața textului',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('numele lungi se taie pe un rând, dar se citesc întregi', (tester) async {
      final semantics = tester.ensureSemantics();
      await openPicker(tester, size: smallScreen, textScale: 1.3);
      const name = 'Atașament picioare la bancă';
      final text = find.text(name);
      await tester.scrollUntilVisible(text, 120, scrollable: list());
      final paragraph = tester.renderObject<RenderParagraph>(text);
      expect(paragraph.maxLines, 1);
      expect(paragraph.didExceedMaxLines, isTrue, reason: 'la 320 cu text mărit, numele nu încape');
      expect(find.bySemanticsLabel(RegExp('^${RegExp.escape(name)}')), findsOneWidget);
      semantics.dispose();
    });

    for (final (name, scale, size) in [
      ('390 · text 1×', 1.0, designScreen),
      ('390 · text 1,3×', 1.3, designScreen),
      ('320 · text 1×', 1.0, smallScreen),
      ('320 · text 1,3×', 1.3, smallScreen),
    ]) {
      for (final locale in AppLocales.supported) {
        testWidgets('încape și are zonele de 48 · $name · ${locale.languageCode}', (tester) async {
          await openPicker(tester, size: size, textScale: scale, locale: locale);
          expect(tester.takeException(), isNull);
          final sheet = find.byType(AppBottomSheet);
          final state = tester.state<ScrollableState>(list());
          while (true) {
            checkTouchTargets(tester, list(), {}, within: sheet);
            if (state.position.pixels >= state.position.maxScrollExtent) break;
            state.position.jumpTo((state.position.pixels + 200).clamp(0, state.position.maxScrollExtent));
            await tester.pump();
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
