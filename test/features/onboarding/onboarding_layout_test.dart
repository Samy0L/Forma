import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/cloud_answer.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/scripted_recognizer.dart';

/// Starea din design: sala cu 6 aparate (bara nesigură), forța din Forta.dc.html,
/// o poză și durere de genunchi (ca să apară și nota din Plan).
void designState(ProviderContainer container) {
  final n = container.read(onboardingProvider.notifier);
  for (final t in designGym) {
    n.addEquipment(t);
  }
  n.addDetection(
    const Detection(
      type: EquipmentType.barbell,
      confidence: 0.71,
      box: NormalizedRect(0, 0, 1, 1),
      alternatives: [EquipmentType.barbell, EquipmentType.ezBar],
    ),
  );
  designStrength.forEach(n.setStrength);
  n.setInjuries({BodyArea.knee, BodyArea.shoulder});
  n.setPhoto(PhotoAngle.front, CapturedPhoto(SimulatedScanCamera.photoBytes));
}

void main() {
  setUpAll(loadAppFonts);

  const routes = [
    AppRoutes.welcome,
    AppRoutes.goal,
    AppRoutes.photos,
    '${AppRoutes.photosCapture}?angle=front',
    AppRoutes.scan,
    AppRoutes.equipment,
    AppRoutes.strength,
    AppRoutes.days,
    AppRoutes.onboardingPlan,
    ...AppRoutes.tabs,
  ];

  for (final locale in AppLocales.supported) {
    for (final (sizeName, size) in [('390×844', designScreen), ('320×568', smallScreen)]) {
      testWidgets('ecranele încap fără erori · ${locale.languageCode} · $sizeName', (tester) async {
        for (final route in routes) {
          final container = await pumpForma(
            tester,
            route: route,
            size: size,
            locale: locale,
            setup: designState,
            savedPlan: designSavedPlan(),
            // Bun venit cu mesajul despre datele pierdute (varianta cea mai înaltă).
            dataLoss: route == AppRoutes.welcome,
          );
          // Cu planul salvat, taburile nu redirecționează la Bun venit.
          final shown = container.read(routerProvider).routerDelegate.currentConfiguration.uri.path;
          expect(shown, route.split('?').first);
          // Derulăm până jos, ca să se construiască și acțiunile de la bază.
          final scroll = find.byType(CustomScrollView);
          if (scroll.evaluate().isNotEmpty) {
            await tester.drag(scroll.first, const Offset(0, -3000));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull, reason: route);
          // Ecranul următor pornește de la zero.
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });

      testWidgets('foile modale încap · ${locale.languageCode} · $sizeName', (tester) async {
        final ro = locale == AppLocales.ro;

        await pumpForma(tester, route: AppRoutes.goal, size: size, locale: locale, setup: designState);
        await tapVisible(tester, find.textContaining(ro ? 'Dureri:' : 'Pain:'));
        expect(find.text(ro ? 'ACCIDENTĂRI SAU DURERI' : 'INJURIES OR PAIN'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await pumpForma(tester, route: AppRoutes.equipment, size: size, locale: locale, setup: designState);
        await tapVisible(tester, find.text(ro ? 'Confirmă' : 'Confirm'));
        expect(find.text(ro ? 'CE APARAT E?' : 'WHICH MACHINE IS IT?'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await pumpForma(tester, route: AppRoutes.equipment, size: size, locale: locale);
        await tapVisible(tester, find.text(ro ? 'Adaugă manual' : 'Add manually'));
        expect(tester.takeException(), isNull);

        await pumpForma(tester, route: AppRoutes.scan, size: size, locale: locale);
        await tapVisible(tester, find.text(ro ? 'Profil: Sală' : 'Profile: Gym'));
        expect(tester.takeException(), isNull);

        // Alegerea manuală ajutată de poză (rezultat nesigur: cu variante).
        final unsure = TestServices(
          recognizer: ScriptedRecognizer([
            const RecognitionUnsure(
              Detection(
                type: EquipmentType.barbell,
                confidence: 0.4,
                box: CloudAnswer.wholePhoto,
                alternatives: [EquipmentType.barbell, EquipmentType.ezBar, EquipmentType.powerRack],
              ),
            ),
          ]),
        );
        await pumpForma(tester, route: AppRoutes.scan, size: size, locale: locale, services: unsure);
        await tester.tap(find.bySemanticsLabel(ro ? 'Fotografiază' : 'Take photo'));
        await tester.pumpAndSettle();
        expect(find.text(ro ? 'CE APARAT E?' : 'WHICH MACHINE IS IT?'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
