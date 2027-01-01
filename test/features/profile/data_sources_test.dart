import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/profile/presentation/data_sources_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import 'profile_test.dart' show checkScreenTargets;

void main() {
  testWidgets('Profil › Surse de date: sursa, licența și linkurile, și fără cont', (tester) async {
    final links = FakeLinkOpener();
    await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.profile, linkOpener: links);
    expect(find.text('SIRUTA, Wikidata, USDA'), findsOneWidget);
    await tapVisible(tester, find.text('Surse de date'));
    expect(find.byType(DataSourcesScreen), findsOneWidget);
    expect(find.text('LISTA LOCALITĂȚILOR'), findsOneWidget);
    expect(find.text('INS, registrul SIRUTA 2025'), findsOneWidget);
    expect(find.text('COORDONATELE LOCALITĂȚILOR'), findsOneWidget);
    expect(find.textContaining('Folosite doar pe telefon'), findsOneWidget);

    await tapVisible(tester, find.text('INS, registrul SIRUTA 2025'));
    await tapVisible(tester, find.text('Licența CC BY 4.0'));
    await tapVisible(tester, find.text('Wikidata'));
    await tapVisible(tester, find.text('Licența CC0 1.0 (domeniu public)').first);
    await tapVisible(tester, find.text('USDA FoodData Central'));
    await tapVisible(tester, find.text('Licența CC0 1.0 (domeniu public)').last);
    expect(links.opened, [
      DataSourcesScreen.sirutaUrl,
      DataSourcesScreen.ccByUrl,
      DataSourcesScreen.wikidataUrl,
      DataSourcesScreen.cc0Url,
      DataSourcesScreen.usdaUrl,
      DataSourcesScreen.cc0Url,
    ]);
    checkScreenTargets<DataSourcesScreen>(tester);
  });

  testWidgets('ecran mic, text mărit, în engleză', (tester) async {
    await pumpForma(
      tester,
      route: AppRoutes.profileDataSources,
      size: const Size(320, 568),
      textScale: 1.3,
      locale: AppLocales.en,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Data sources'), findsWidgets);
    await tester.scrollUntilVisible(find.textContaining('The Romanian names are ours'), 120);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    checkScreenTargets<DataSourcesScreen>(tester);
  });
}
