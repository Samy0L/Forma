import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/app.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/photos/presentation/monthly_reminder_sync.dart';

import 'support/app_harness.dart';
import 'support/touch_targets.dart';

/// Fără notificări reale (pluginul nu există în teste).
final _noNotifications = reminderNotificationsProvider.overrideWithValue(FakeReminderNotifications());

/// Aplicația pornită direct pe galeria de componente.
Widget _galleryApp() => ProviderScope(
  overrides: [initialLocationProvider.overrideWithValue(AppRoutes.gallery), _noNotifications],
  child: const FormaApp(),
);

void main() {
  testWidgets('aplicația pornește în română, pe ecranul de bun venit', (tester) async {
    await tester.pumpWidget(ProviderScope(overrides: [_noNotifications], child: const FormaApp()));
    await tester.pump();
    expect(find.text('ȘTII EXACT CE SĂ FACI ÎN SALĂ.'), findsOneWidget);
    expect(find.text('RO · EN'), findsOneWidget);
  });

  testWidgets('galeria de componente se deschide în română', (tester) async {
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    expect(find.text('GALERIE COMPONENTE'), findsOneWidget);
    expect(find.text('Fundal deschis'), findsOneWidget);
  });

  testWidgets('comutatorul RO · EN schimbă limba', (tester) async {
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Schimbă limba'));
    await tester.pump();
    expect(find.text('COMPONENT GALLERY'), findsOneWidget);
    final container = ProviderScope.containerOf(tester.element(find.byType(FormaApp)));
    expect(container.read(localeProvider), AppLocales.en);
  });

  testWidgets('galeria trece pe fundal închis', (tester) async {
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    await tester.tap(find.text('Fundal închis'));
    await tester.pump();
    expect(find.textContaining('derivate din tokenuri'), findsOneWidget);
  });

  testWidgets('galeria se poate derula până la capăt fără erori', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    for (var i = 0; i < 40; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('BEFOREAFTERSLIDER'), findsOneWidget);
  });

  testWidgets(
    'în galerie, orice element apăsabil are o zonă de minim 44×44 care primește atingerea, '
    'fără suprapuneri, pe fundal deschis și închis',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_galleryApp());
      await tester.pump();

      final list = find.byType(Scrollable).first;
      for (final dark in [false, true]) {
        if (dark) {
          await tester.drag(list, const Offset(0, 100000));
          await tester.pump();
          await tester.tap(find.text('Fundal închis'));
          await tester.pump(AppMotion.press);
        }
        final seen = <RenderMinTouchTarget>{};
        for (var step = 0; step < 80; step++) {
          checkTouchTargets(tester, list, seen);
          final position = tester.state<ScrollableState>(list).position;
          final before = position.pixels;
          await tester.drag(list, const Offset(0, -400), kind: PointerDeviceKind.touch);
          await tester.pump(const Duration(milliseconds: 50));
          if (position.pixels == before) break;
        }
        expect(seen.length, greaterThan(80), reason: 'zone verificate (închis: $dark)');
      }
    },
  );
}
