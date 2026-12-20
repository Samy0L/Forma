import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/secure_screen.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/data/photo_repository.dart';

import '../support/app_harness.dart';
import '../support/plan_fixtures.dart';

String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

void main() {
  setUpAll(loadAppFonts);

  group('PlatformSecureScreen', () {
    final calls = <String>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        PlatformSecureScreen.channel,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        PlatformSecureScreen.channel,
        null,
      );
      debugDefaultTargetPlatformOverride = null;
    });

    test('pe Android pornește și oprește FLAG_SECURE prin canalul din MainActivity', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await const PlatformSecureScreen().enable();
      await const PlatformSecureScreen().disable();
      expect(calls, ['enable', 'disable']);
    });

    test('pe iOS nu face nimic (capturile nu pot fi blocate)', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await const PlatformSecureScreen().enable();
      await const PlatformSecureScreen().disable();
      expect(calls, isEmpty);
    });
  });

  test('protecția rămâne cât e deschis măcar un ecran protejat', () {
    final screen = FakeSecureScreen();
    final counter = SecureScreenCounter(screen);
    counter.acquire();
    expect(screen.enabled, isTrue);
    counter.acquire();
    counter.release();
    expect(screen.enabled, isTrue, reason: 'Comparatorul e încă deschis sub captură');
    counter.release();
    expect(screen.enabled, isFalse);
    expect(screen.enables, 1);
  });

  group('în aplicație', () {
    testWidgets('Comparatorul și captura de deasupra lui sunt protejate; restul aplicației nu', (tester) async {
      final services = TestServices();
      final secure = services.secureScreen;
      final repo = InMemoryPhotoRepository();
      final c = await pumpForma(tester, services: services, savedPlan: designSavedPlan(), photoRepository: repo);
      expect(secure.enabled, isFalse, reason: 'Azi');

      await tester.tap(find.bySemanticsLabel('Progres'));
      await tester.pumpAndSettle();
      expect(secure.enabled, isFalse, reason: 'Progres');

      c.read(routerProvider).push(AppRoutes.comparator);
      await tester.pumpAndSettle();
      expect(secure.enabled, isTrue, reason: 'Comparator');

      await tapVisible(tester, find.text('Fă pozele acum'));
      expect(_path(c), AppRoutes.monthlyCapture(PhotoAngle.front));
      expect(secure.enabled, isTrue, reason: 'captura');

      await tester.tap(find.bySemanticsLabel('Închide'));
      await tester.pumpAndSettle();
      expect(_path(c), AppRoutes.comparator);
      expect(secure.enabled, isTrue, reason: 'înapoi în Comparator');

      await tester.tap(find.bySemanticsLabel('Înapoi'));
      await tester.pumpAndSettle();
      expect(_path(c), AppRoutes.progress);
      expect(secure.enabled, isFalse, reason: 'Progres, după Comparator');
    });

    testWidgets('captura pozelor de start e protejată; Poze și Scanare nu', (tester) async {
      final services = TestServices();
      final secure = services.secureScreen;
      final c = await pumpForma(tester, route: AppRoutes.photos, services: services);
      expect(secure.enabled, isFalse, reason: 'Poze');

      c.read(routerProvider).push(AppRoutes.capture(PhotoAngle.front));
      await tester.pumpAndSettle();
      expect(secure.enabled, isTrue, reason: 'captura de start');

      await tester.tap(find.bySemanticsLabel('Închide'));
      await tester.pumpAndSettle();
      expect(secure.enabled, isFalse, reason: 'înapoi pe Poze');

      c.read(routerProvider).push(AppRoutes.scan);
      await tester.pumpAndSettle();
      expect(secure.enabled, isFalse, reason: 'Scanare (aparate, nu corpul)');
    });
  });
}
