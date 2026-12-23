import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/core/domain/app_version.dart';
import 'package:forma/features/app_update/data/app_requirements_repository.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

/// Versiunea minimă din panoul de administrare (Etapa 5, pasul 13).
void main() {
  setUpAll(loadAppFonts);
  const installed = AppVersion(1, 2, 0, 7);
  const lead =
      'Versiunea 1.2.0 nu mai e acceptată. Instalează cea mai nouă versiune din magazinul de aplicații ca să '
      'continui.';

  testWidgets('sub versiunea minimă: „Actualizează aplicația” peste toată aplicația', (tester) async {
    final requirements = InMemoryAppRequirementsRepository(android: '1.3.0');
    await pumpForma(tester, savedPlan: designSavedPlan(), appRequirements: requirements, installedVersion: installed);
    expect(find.text('ACTUALIZEAZĂ APLICAȚIA'), findsOneWidget);
    expect(find.text(lead), findsOneWidget);
    expect(find.text('Planul, antrenamentele și pozele rămân pe telefon.'), findsOneWidget);
    // Aplicația de dedesubt nu se vede și nu se poate atinge.
    expect(find.text('Azi'), findsNothing);

    // Minimul a fost coborât din panou: „Verifică din nou” deblochează.
    requirements.android = '1.2.0';
    await tester.tap(find.text('Verifică din nou'));
    await tester.pumpAndSettle();
    expect(find.text('ACTUALIZEAZĂ APLICAȚIA'), findsNothing);
    expect(find.text('Azi'), findsOneWidget);
  });

  testWidgets('la zi, fără minim, fără internet sau cu versiunea necunoscută: nimic nu se blochează', (tester) async {
    for (final (requirements, version) in [
      (InMemoryAppRequirementsRepository(android: '1.2.0'), installed),
      (InMemoryAppRequirementsRepository(ios: '9.0.0'), installed),
      (InMemoryAppRequirementsRepository(android: '9.0.0', fail: true), installed),
      (InMemoryAppRequirementsRepository(android: '9.0.0'), null),
    ]) {
      await pumpForma(tester, savedPlan: designSavedPlan(), appRequirements: requirements, installedVersion: version);
      expect(find.text('ACTUALIZEAZĂ APLICAȚIA'), findsNothing);
      expect(find.text('Azi'), findsOneWidget);
      if (version == null) expect(requirements.calls, 0, reason: 'fără versiunea instalată nu se întreabă serverul');
    }
  });

  testWidgets('la revenirea în aplicație se verifică din nou', (tester) async {
    final requirements = InMemoryAppRequirementsRepository();
    await pumpForma(tester, savedPlan: designSavedPlan(), appRequirements: requirements, installedVersion: installed);
    expect(find.text('ACTUALIZEAZĂ APLICAȚIA'), findsNothing);

    requirements.android = '2.0.0';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('ACTUALIZEAZĂ APLICAȚIA'), findsOneWidget);
  });

  for (final locale in AppLocales.supported) {
    for (final (name, size, textScale) in [('320×568 · text 1,3×', smallScreen, 1.3), ('390×844', designScreen, 1.0)]) {
      testWidgets('ecranul încape · ${locale.languageCode} · $name', (tester) async {
        await pumpForma(
          tester,
          size: size,
          textScale: textScale,
          locale: locale,
          savedPlan: designSavedPlan(),
          appRequirements: InMemoryAppRequirementsRepository(android: '9.0.0'),
          installedVersion: installed,
        );
        expect(tester.takeException(), isNull);
        final retry = find.text(locale == AppLocales.ro ? 'Verifică din nou' : 'Check again');
        await tester.ensureVisible(retry);
        await tester.pumpAndSettle();
        expect(retry.hitTestable(), findsOneWidget);
      });
    }
  }
}
