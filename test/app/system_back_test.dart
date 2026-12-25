import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';

import '../support/app_harness.dart';
import '../support/plan_fixtures.dart';

/// Butonul Înapoi al sistemului (Android) între file (Etapa 11, cu go_router 18; Etapa 12I: de pe o
/// filă alta decât Azi, Înapoi duce pe Azi, iar de pe Azi lasă aplicația în fundal).
///
/// `handlePopRoute` e drumul pe care vine apăsarea din Android (`popRoute` pe canalul de navigare);
/// aplicația nu folosește întoarcerea predictivă (`enableOnBackInvokedCallback` lipsește din manifest).
/// Când nicio rută nu se poate închide, Flutter cere sistemului să lase aplicația în fundal
/// (`SystemNavigator.pop`); aici cererea e doar numărată, ca aplicația să nu se închidă pe telefon.
///
/// Ecranele deschise dintr-o filă (exercițiu, setări) sunt rute de pe navigatorul de la rădăcină și
/// acoperă bara de file. Fiecare filă are o singură rută, deci cazul reparat în go_router 18.1.4
/// (o filă părăsită cu o rută proprie încă deschisă) nu apare acum; testele păzesc drumurile care există.
Finder _tab(String label) => find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

/// Ruta de deasupra, inclusiv ecranele deschise cu `push`.
String _path(ProviderContainer container) => container.read(routerProvider).state.uri.path;

void main() {
  setUpAll(loadAppFonts);

  late int systemPops;
  setUp(() {
    systemPops = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') systemPops++;
        return null;
      },
    );
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('de pe Azi, fără ecran deschis, Înapoi lasă aplicația în fundal', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    expect(_path(container), AppRoutes.today);
    await back(tester);
    expect(systemPops, 1);
    expect(_path(container), AppRoutes.today);
    expect(find.byType(AppTabBar), findsOneWidget);
  });

  testWidgets('de pe Plan, Progres, Comunitate și Profil, Înapoi duce pe Azi; încă un Înapoi iese', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    final tabs = {
      'Plan': AppRoutes.plan,
      'Progres': AppRoutes.progress,
      'Comunitate': AppRoutes.community,
      'Profil': AppRoutes.profile,
    };
    var expected = 0;
    for (final MapEntry(key: label, value: route) in tabs.entries) {
      await tap(tester, _tab(label));
      expect(_path(container), route);
      await back(tester);
      expect(systemPops, expected, reason: '$label: Înapoi n-a ieșit din aplicație');
      expect(_path(container), AppRoutes.today, reason: label);
      expect(find.byType(AppTabBar), findsOneWidget, reason: label);
      await back(tester);
      expect(systemPops, ++expected, reason: '$label: de pe Azi, Înapoi iese');
      expect(_path(container), AppRoutes.today, reason: label);
    }
  });

  testWidgets('fila părăsită cu Înapoi își păstrează starea (ziua aleasă în Plan)', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await tap(tester, _tab('Plan'));
    await tap(tester, find.text('Miercuri'));
    expect(find.text('Împins înclinat cu gantere'), findsOneWidget);
    await back(tester);
    expect(_path(container), AppRoutes.today);
    await tap(tester, _tab('Plan'));
    expect(find.text('Împins înclinat cu gantere'), findsOneWidget, reason: 'ziua aleasă a rămas Miercuri');
    expect(systemPops, 0);
  });

  testWidgets('pe o filă, o foaie deschisă se închide întâi; fila rămâne', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await tap(tester, _tab('Profil'));
    await tap(tester, find.byKey(const Key('profile-redo-plan')));
    expect(find.byKey(const Key('redo-plan-confirm')), findsOneWidget);
    await back(tester);
    expect(find.byKey(const Key('redo-plan-confirm')), findsNothing);
    expect(_path(container), AppRoutes.profile);
    expect(systemPops, 0);
    await back(tester);
    expect(_path(container), AppRoutes.today);
    expect(systemPops, 0);
  });

  testWidgets('un ecran deschis dintr-o filă se închide cu Înapoi și fila își păstrează starea', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await tap(tester, _tab('Plan'));
    await tap(tester, find.text('Miercuri'));
    await tap(tester, find.text('Împins înclinat cu gantere'));
    expect(_path(container), startsWith(AppRoutes.exercise));
    expect(find.byType(AppTabBar), findsNothing, reason: 'ecranul exercițiului acoperă bara de file');

    await back(tester);
    expect(systemPops, 0, reason: 'Înapoi a închis ecranul, nu aplicația');
    expect(_path(container), AppRoutes.plan);
    expect(find.text('Împins înclinat cu gantere'), findsOneWidget, reason: 'ziua aleasă a rămas Miercuri');

    // Nimic deschis peste Plan: Înapoi duce pe Azi.
    await back(tester);
    expect(systemPops, 0);
    expect(_path(container), AppRoutes.today);
  });

  testWidgets('după schimbarea filei, Înapoi închide ecranul filei noi, iar celelalte file rămân cum erau', (
    tester,
  ) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    // Pe Plan, ziua aleasă și un exercițiu deschis, apoi închis.
    await tap(tester, _tab('Plan'));
    await tap(tester, find.text('Miercuri'));
    await tap(tester, find.text('Împins înclinat cu gantere'));
    await back(tester);

    // Pe Profil, setările calendarului: Înapoi revine în Profil, nu în Plan.
    await tap(tester, _tab('Profil'));
    await tap(tester, find.text('Calendar'));
    expect(_path(container), AppRoutes.profileCalendar);
    await back(tester);
    expect(_path(container), AppRoutes.profile);
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(systemPops, 0);

    // Înapoi pe Plan: ziua aleasă a rămas, iar încă un Înapoi duce pe Azi.
    await tap(tester, _tab('Plan'));
    expect(find.text('Împins înclinat cu gantere'), findsOneWidget);
    await back(tester);
    expect(systemPops, 0);
    expect(_path(container), AppRoutes.today);
  });

  testWidgets('de pe Azi, exercițiul zilei se închide cu Înapoi, după o trecere prin altă filă', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await tap(tester, _tab('Progres'));
    await tap(tester, _tab('Azi'));
    await tap(tester, find.text('Vezi exercițiile'));
    expect(_path(container), startsWith(AppRoutes.exercise));
    await back(tester);
    expect(_path(container), AppRoutes.today);
    expect(systemPops, 0);
  });
}
