import 'package:flutter/gestures.dart' show HitTestResult;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/fake_account_repository.dart';
import '../support/fake_recognition_gateway.dart';
import '../support/plan_fixtures.dart';
import '../support/touch_targets.dart';

const _user = AccountUser(id: 'u1', email: 'ana@example.com', emailConfirmed: true);
const _fade = Key('bottom-scroll-fade');

/// Umbra de jos a zonei care se derulează în foile de acord (DESIGN-ajustari-2.md, „Rămân cum sunt”).
void main() {
  setUpAll(loadAppFonts);

  Widget host(double contentHeight, {double height = 300}) => Directionality(
    textDirection: TextDirection.ltr,
    child: AppPaletteScope(
      palette: AppPalette.light,
      child: Center(
        child: SizedBox(
          width: 200,
          height: height,
          child: BottomScrollFade(
            child: SingleChildScrollView(child: SizedBox(height: contentHeight, width: 200)),
          ),
        ),
      ),
    ),
  );

  group('BottomScrollFade', () {
    testWidgets('textul nu încape: umbra de 16 jos, din fundal transparent în opac', (tester) async {
      await tester.pumpWidget(host(600));
      await tester.pump();
      final fade = find.byKey(_fade);
      expect(fade, findsOneWidget);
      final rect = tester.getRect(fade);
      final area = tester.getRect(find.byType(SingleChildScrollView));
      expect(rect.height, 16);
      expect(rect.bottom, area.bottom);
      expect(rect.width, area.width);
      final decoration = tester.widget<DecoratedBox>(fade).decoration as BoxDecoration;
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.colors, [AppColors.bg.withValues(alpha: 0), AppColors.bg]);
      expect(gradient.begin, Alignment.topCenter);
      expect(gradient.end, Alignment.bottomCenter);
    });

    testWidgets('textul încape: fără umbră', (tester) async {
      await tester.pumpWidget(host(200));
      await tester.pump();
      expect(find.byKey(_fade), findsNothing);
    });

    testWidgets('la capăt umbra dispare, iar la urcare revine', (tester) async {
      await tester.pumpWidget(host(600));
      await tester.pump();
      final position = tester.state<ScrollableState>(find.byType(Scrollable)).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(find.byKey(_fade), findsNothing);
      position.jumpTo(100);
      await tester.pump();
      expect(find.byKey(_fade), findsOneWidget);
    });

    testWidgets('nu oprește atingerile și nu se citește', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(600));
      await tester.pump();
      expect(find.ancestor(of: find.byKey(_fade), matching: find.byType(IgnorePointer)), findsWidgets);
      expect(find.ancestor(of: find.byKey(_fade), matching: find.byType(ExcludeSemantics)), findsWidgets);
      // Atingerea din zona umbrei ajunge la conținut, nu la umbră.
      final result = HitTestResult();
      tester.binding.hitTestInView(result, tester.getRect(find.byKey(_fade)).center, tester.view.viewId);
      final fadeBox = tester.renderObject(find.byKey(_fade));
      expect(result.path.where((e) => identical(e.target, fadeBox)), isEmpty);
      semantics.dispose();
    });
  });

  group('foile de acord', () {
    late FakeAccountRepository account;
    setUp(() => account = FakeAccountRepository());
    tearDown(() => account.dispose());

    /// Foaia de acord la prima scanare (01).
    Future<void> openRecognition(
      WidgetTester tester, {
      Size size = smallScreen,
      double textScale = 1,
      Locale locale = AppLocales.ro,
    }) async {
      account.emitUser(_user);
      await pumpForma(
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
      expect(find.text(lookupAppLocalizations(locale).recognitionConsentTitle.toUpperCase()), findsOneWidget);
    }

    /// Foaia cu textul nou al datelor de sănătate (06), din Acordurile tale.
    Future<void> openRenewal(
      WidgetTester tester, {
      Size size = smallScreen,
      double textScale = 1,
      Locale locale = AppLocales.ro,
    }) async {
      account
        ..consents = const ConsentState(
          {ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.healthData: true},
          outdated: {ConsentKind.healthData},
        )
        ..emitUser(_user);
      await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        size: size,
        textScale: textScale,
        locale: locale,
        accountRepository: account,
      );
      await tapVisible(tester, find.byKey(const Key('today-consent-renewals')));
      await tapVisible(tester, find.text(lookupAppLocalizations(locale).consentsRenewalRead));
      expect(find.byType(AppBottomSheet), findsOneWidget);
    }

    Finder sheetList() => find.descendant(of: find.byType(AppBottomSheet), matching: find.byType(Scrollable)).first;

    for (final (name, open) in [('acord la prima scanare', openRecognition), ('textul nou, sănătate', openRenewal)]) {
      testWidgets('$name · 320 cu text mărit: umbra jos; la capăt dispare; butoanele rămân fixe', (tester) async {
        await open(tester, textScale: 1.3);
        final fade = find.descendant(of: find.byType(AppBottomSheet), matching: find.byKey(_fade));
        expect(fade, findsOneWidget, reason: 'textul nu încape la 320');
        final list = tester.getRect(sheetList());
        expect(tester.getRect(fade).bottom, moreOrLessEquals(list.bottom, epsilon: 0.5));
        // Butonul de jos: „Accept” la prima scanare, „Închide” la textul nou (doar pentru citit).
        final button = find
            .descendant(
              of: find.byType(AppBottomSheet),
              matching: find.byWidgetPredicate((w) => w is PrimaryButton || w is SecondaryButton),
            )
            .first;
        final before = tester.getRect(button);
        final position = tester.state<ScrollableState>(sheetList()).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
        expect(fade, findsNothing);
        expect(tester.getRect(button), before);
      });

      testWidgets('$name · 390: textul încape, fără umbră', (tester) async {
        await open(tester, size: designScreen);
        expect(tester.state<ScrollableState>(sheetList()).position.maxScrollExtent, 0);
        expect(find.descendant(of: find.byType(AppBottomSheet), matching: find.byKey(_fade)), findsNothing);
      });

      for (final (sizeName, scale, size) in [
        ('390 · text 1,3×', 1.3, designScreen),
        ('320 · text 1×', 1.0, smallScreen),
        ('320 · text 1,3×', 1.3, smallScreen),
      ]) {
        for (final locale in AppLocales.supported) {
          testWidgets('$name · încape și are zonele de 48 · $sizeName · ${locale.languageCode}', (tester) async {
            await open(tester, size: size, textScale: scale, locale: locale);
            expect(tester.takeException(), isNull);
            final position = tester.state<ScrollableState>(sheetList()).position;
            while (true) {
              checkTouchTargets(tester, sheetList(), {}, within: find.byType(AppBottomSheet));
              if (position.pixels >= position.maxScrollExtent) break;
              position.jumpTo((position.pixels + 150).clamp(0, position.maxScrollExtent));
              await tester.pump();
            }
          });
        }
      }
    }
  });
}
