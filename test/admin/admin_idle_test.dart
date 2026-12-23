import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/admin/data/admin_auth.dart';
import 'package:forma/admin/domain/admin_idle.dart';
import 'package:forma/admin/presentation/admin_auth_screens.dart';
import 'package:forma/admin/presentation/admin_shell.dart';

import '../support/app_harness.dart';
import '../support/touch_targets.dart';
import 'admin_test_support.dart';

void main() {
  group('AdminIdle', () {
    test('30 de minute, cu avertizare în ultimul minut', () {
      expect(AdminIdle.stateAfter(Duration.zero), const AdminIdleActive());
      expect(AdminIdle.stateAfter(const Duration(minutes: 28, seconds: 59)), const AdminIdleActive());
      expect(
        AdminIdle.stateAfter(const Duration(minutes: 29)),
        const AdminIdleWarning(60),
        reason: 'cu un minut înainte',
      );
      expect(AdminIdle.stateAfter(const Duration(minutes: 29, milliseconds: 500)), const AdminIdleWarning(60));
      expect(AdminIdle.stateAfter(const Duration(minutes: 29, seconds: 30)), const AdminIdleWarning(30));
      expect(
        AdminIdle.stateAfter(const Duration(minutes: 29, seconds: 59, milliseconds: 999)),
        const AdminIdleWarning(1),
      );
      expect(AdminIdle.stateAfter(const Duration(minutes: 30)), const AdminIdleExpired());
      expect(AdminIdle.stateAfter(const Duration(hours: 5)), const AdminIdleExpired(), reason: 'fila din fundal');
    });
  });

  group('ieșirea automată din panou', () {
    setUpAll(loadAppFonts);

    late DateTime now;
    setUp(() => now = designNow);

    Future<InMemoryAdminAuth> signedIn(WidgetTester tester, {Size size = adminScreen, double textScale = 1}) async {
      final auth = InMemoryAdminAuth(hasFactor: true);
      await pumpAdmin(
        tester,
        auth: auth,
        repository: designAdminData(),
        size: size,
        textScale: textScale,
        clock: () => now,
      );
      await signInAdmin(tester);
      expect(find.byType(AdminShell), findsOneWidget);
      return auth;
    }

    Future<void> wait(WidgetTester tester, Duration duration) async {
      now = now.add(duration);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    testWidgets('avertizarea cu un minut înainte, apoi ieșirea, cu motivul pe ecranul de intrare', (tester) async {
      final auth = await signedIn(tester);
      await wait(tester, const Duration(minutes: 28));
      expect(find.text('Rămân conectat'), findsNothing);

      await wait(tester, const Duration(minutes: 1, seconds: 1));
      expect(find.text('Nicio activitate de aproape 30 de minute. Te deconectăm în 59 s.'), findsOneWidget);
      expect(find.text('Rămân conectat'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Nicio activitate de aproape 30 de minute. Te deconectăm într-un minut.'),
        findsOneWidget,
      );
      checkTouchTargets(tester, find.byType(AdminShell), {});

      await wait(tester, const Duration(seconds: 30));
      expect(find.textContaining('Te deconectăm în 29 s.'), findsOneWidget);

      await wait(tester, const Duration(seconds: 29));
      expect(find.byType(AdminSignInScreen), findsOneWidget);
      expect(auth.signedIn, isFalse);
      expect(find.text('Te-am deconectat după 30 de minute fără activitate. Intră din nou, cu codul.'), findsOneWidget);

      await signInAdmin(tester);
      expect(find.byType(AdminShell), findsOneWidget, reason: 'intrarea din nou merge');
    });

    testWidgets('„Rămân conectat”, un clic sau o tastă o iau de la capăt', (tester) async {
      await signedIn(tester);
      await wait(tester, const Duration(minutes: 29, seconds: 10));
      await tester.tap(find.text('Rămân conectat'));
      await tester.pumpAndSettle();
      expect(find.text('Rămân conectat'), findsNothing);

      await wait(tester, const Duration(minutes: 29, seconds: 10));
      expect(find.text('Rămân conectat'), findsOneWidget);
      await tester.tapAt(const Offset(1200, 600));
      await tester.pumpAndSettle();
      expect(find.text('Rămân conectat'), findsNothing, reason: 'un clic oriunde în panou');

      await wait(tester, const Duration(minutes: 29, seconds: 10));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Rămân conectat'), findsNothing, reason: 'o tastă');

      await wait(tester, const Duration(minutes: 29, seconds: 10));
      await tester.sendEventToBinding(const PointerScrollEvent(position: Offset(800, 500), scrollDelta: Offset(0, 40)));
      await tester.pumpAndSettle();
      expect(find.text('Rămân conectat'), findsNothing, reason: 'derularea');
      await wait(tester, const Duration(minutes: 20));
      expect(find.byType(AdminShell), findsOneWidget, reason: 'activitatea a mutat termenul');
    });

    testWidgets('simpla mișcare a mouse-ului nu ține panoul deschis', (tester) async {
      final auth = await signedIn(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(700, 400));
      await wait(tester, const Duration(minutes: 29, seconds: 30));
      await mouse.moveTo(const Offset(900, 500));
      await tester.pumpAndSettle();
      expect(find.text('Rămân conectat'), findsOneWidget);
      await wait(tester, const Duration(seconds: 31));
      expect(auth.signedIn, isFalse);
    });

    testWidgets('banda pe ecran îngust, cu text mărit, în română', (tester) async {
      await signedIn(tester, size: adminNarrow, textScale: 1.3);
      await wait(tester, const Duration(minutes: 29, seconds: 5));
      expect(tester.takeException(), isNull);
      expect(find.text('Rămân conectat'), findsOneWidget);
      checkTouchTargets(tester, find.byType(AdminShell), {});
    });
  });
}
