import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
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
    expect(find.text('Ecranul vine într-o etapă următoare.'), findsOneWidget);

    await tester.tap(tab('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Împins înclinat cu gantere'), findsOneWidget, reason: 'ziua aleasă a rămas Miercuri');
  });

  testWidgets('„Resetează datele” din Profil șterge planul și revine la Bun venit', (tester) async {
    final repository = InMemoryPlanRepository(designSavedPlan());
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), planRepository: repository);
    await tester.tap(tab('Profil'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Resetează datele (versiunea de test)'));

    expect(currentPath(container), AppRoutes.welcome);
    expect(container.read(savedPlanProvider), isNull);
    expect(await repository.load(), isNull);
  });
}
