import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/notification_permission.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';

import '../support/app_harness.dart';
import '../support/plan_fixtures.dart';

Finder tab(String label) => find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('fără plan salvat, aplicația pornește la Bun venit, fără „Am deja cont”', (tester) async {
    final container = await pumpForma(tester);
    expect(currentPath(container), AppRoutes.welcome);
    expect(find.text('Am deja cont'), findsNothing);
    expect(find.byType(AppTabBar), findsNothing);
  });

  testWidgets('cu plan salvat, aplicația pornește pe Azi, cu bara de taburi', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    expect(currentPath(container), AppRoutes.today);
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(tab('Azi'), findsOneWidget);
  });

  testWidgets('taburile fără plan salvat duc la Bun venit', (tester) async {
    for (final route in AppRoutes.tabs) {
      final container = await pumpForma(tester, route: route);
      expect(currentPath(container), AppRoutes.welcome, reason: route);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('tabul Plan arată planul salvat, fără acțiunile din onboarding', (tester) async {
    // 17 zile de la start → săptămâna 3.
    final container = await pumpForma(tester, savedPlan: designSavedPlan(startedOn: DateTime(2026, 12, 1)));
    await tester.tap(tab('Plan'));
    await tester.pumpAndSettle();

    expect(currentPath(container), AppRoutes.plan);
    expect(find.text('Planul tău'), findsOneWidget);
    expect(find.text('SĂPTĂMÂNA 3 DIN 8'), findsOneWidget);
    expect(find.text('Presă piept la aparat'), findsOneWidget);
    expect(find.bySemanticsLabel('Înapoi'), findsNothing);
    expect(find.bySemanticsLabel('Generează alt plan'), findsNothing);
    expect(find.text('Salvează și începe'), findsNothing);
  });

  testWidgets('fiecare tab își păstrează starea', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await tester.tap(tab('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Miercuri'));
    await tester.pumpAndSettle();
    expect(find.text('Împins înclinat cu gantere'), findsOneWidget);

    await tester.tap(tab('Progres'));
    await tester.pumpAndSettle();
    expect(currentPath(container), AppRoutes.progress);
    expect(find.text('PROGRES'), findsOneWidget);

    await tester.tap(tab('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Împins înclinat cu gantere'), findsOneWidget, reason: 'ziua aleasă a rămas Miercuri');
  });

  testWidgets('„Resetează datele” din Profil șterge planul, pozele și revine la Bun venit', (tester) async {
    final repository = InMemoryPlanRepository(designSavedPlan());
    final photos = InMemoryPhotoRepository();
    await photos.save(angle: PhotoAngle.front, takenAt: designNow, image: Uint8List(4));
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      planRepository: repository,
      photoRepository: photos,
    );
    await container.read(photoLibraryProvider.future);
    expect(container.read(photoSessionDaysProvider), hasLength(1));
    await tester.tap(tab('Profil'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Resetează datele (versiunea de test)'));

    expect(currentPath(container), AppRoutes.welcome);
    expect(container.read(savedPlanProvider), isNull);
    expect(await repository.load(), isNull);
    expect(await photos.list(), isEmpty);
    expect(container.read(photoSessionDaysProvider), isEmpty);
  });

  testWidgets('„Resetează datele” lipsește când uneltele de test sunt oprite (ca în build-ul publicat)', (
    tester,
  ) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), debugTools: false);
    await tester.tap(tab('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Fără cont · totul rămâne pe acest telefon'), findsOneWidget);
    expect(find.text('Resetează datele (versiunea de test)'), findsNothing);
    expect(find.text('Trimite notificarea pozelor acum'), findsNothing);
  });

  group('„Trimite notificarea pozelor acum” din Profil (build-urile de test)', () {
    Future<void> send(WidgetTester tester, TestServices services, {Locale locale = AppLocales.ro}) async {
      await pumpForma(tester, services: services, savedPlan: designSavedPlan(), locale: locale);
      await tester.tap(tab(locale == AppLocales.en ? 'Profile' : 'Profil'));
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.text(locale == AppLocales.en ? 'Send the photo notification now' : 'Trimite notificarea pozelor acum'),
      );
    }

    testWidgets('arată notificarea pe loc, fără să schimbe reminderele programate', (tester) async {
      final services = TestServices();
      await send(tester, services);
      final scheduled = services.reminders.scheduled;
      expect(services.reminders.shownNow, hasLength(1));
      final texts = services.reminders.shownNow.single;
      expect(texts.title, 'Ziua pozelor');
      expect(texts.body, 'Fă pozele de progres: față, profil și spate, în aceeași lumină.');
      expect(services.reminders.scheduled, scheduled);
      expect(services.notifications.requests, 0);
    });

    testWidgets('permisiunea încă necerută: întâi dialogul sistemului', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      await send(tester, services);
      expect(services.notifications.requests, 1);
      expect(services.reminders.shownNow, hasLength(1));
    });

    testWidgets('permisiunea refuzată: se deschid Setările, fără notificare', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.blocked;
      await send(tester, services);
      expect(services.notifications.settingsOpened, 1);
      expect(services.reminders.shownNow, isEmpty);
    });

    testWidgets('în engleză', (tester) async {
      final services = TestServices();
      await send(tester, services, locale: AppLocales.en);
      expect(services.reminders.shownNow.single.title, 'Photo day');
    });
  });

  group('date stricate', () {
    const notice = 'Nu am putut citi datele salvate, așa că am pornit de la zero.';

    testWidgets('mesajul apare pe Bun venit o singură dată', (tester) async {
      final container = await pumpForma(tester, dataLoss: true);
      expect(find.text(notice), findsOneWidget);
      expect(find.text('Începe · durează 2 minute'), findsOneWidget);

      // Rămâne cât timp e deschis același ecran (ex. după întoarcerea din Chestionar)…
      await tester.tap(find.text('Începe · durează 2 minute'));
      await tester.pumpAndSettle();
      container.read(routerProvider).pop();
      await tester.pumpAndSettle();
      expect(find.text(notice), findsOneWidget);

      // …dar un Bun venit nou nu-l mai arată.
      container.read(routerProvider).go(AppRoutes.goal);
      await tester.pumpAndSettle();
      container.read(routerProvider).go(AppRoutes.welcome);
      await tester.pumpAndSettle();
      expect(find.text(notice), findsNothing);
    });

    testWidgets('fără date pierdute, mesajul nu apare', (tester) async {
      await pumpForma(tester);
      expect(find.text(notice), findsNothing);
    });
  });
}
