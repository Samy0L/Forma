import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/onboarding/domain/cloud_answer.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';

import '../../support/app_harness.dart';
import '../../support/scripted_recognizer.dart';

const _unsureBar = RecognitionUnsure(
  Detection(
    type: EquipmentType.barbell,
    confidence: 0.4,
    box: CloudAnswer.wholePhoto,
    alternatives: [EquipmentType.barbell, EquipmentType.ezBar],
  ),
);

Future<void> _shoot(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Fotografiază'));
  await tester.pumpAndSettle();
}

void main() {
  group('nesigur', () {
    testWidgets('alegerea manuală cu variantele primele; varianta aleasă intră confirmată', (tester) async {
      final container = await pumpForma(
        tester,
        route: AppRoutes.scan,
        services: TestServices(recognizer: ScriptedRecognizer([_unsureBar])),
      );
      await _shoot(tester);
      expect(find.text('CE APARAT E?'), findsOneWidget);
      expect(find.text('Nu sunt sigur ce aparat e. Alege varianta potrivită sau caută-l în listă.'), findsOneWidget);
      expect(find.text('VARIANTE'), findsOneWidget);
      expect(find.bySemanticsLabel('Poza aparatului'), findsOneWidget);
      await tester.tap(find.text('Bară EZ'));
      await tester.pumpAndSettle();
      expect(find.text('CE APARAT E?'), findsNothing);
      expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.ezBar)]);
    });

    testWidgets('închisă fără alegere: aparatul intră în listă cu „Confirmă”', (tester) async {
      final container = await pumpForma(
        tester,
        route: AppRoutes.scan,
        services: TestServices(recognizer: ScriptedRecognizer([_unsureBar])),
      );
      await _shoot(tester);
      await tester.tap(find.bySemanticsLabel('Închide').last);
      await tester.pumpAndSettle();
      expect(find.text('Nu sunt sigur ce aparat e. L-am pus în listă, cu „Confirmă”.'), findsOneWidget);
      expect(container.read(onboardingProvider).items, [
        const EquipmentItem.unsure(EquipmentType.barbell, [EquipmentType.barbell, EquipmentType.ezBar]),
      ]);
    });
  });

  group('manual', () {
    testWidgets('motivul deasupra, căutarea fără diacritice, aparatul ales intră confirmat', (tester) async {
      final container = await pumpForma(
        tester,
        route: AppRoutes.scan,
        services: TestServices(recognizer: ScriptedRecognizer([const RecognitionManual(ManualReason.offline)])),
      );
      await _shoot(tester);
      expect(find.text('Fără internet. Alege aparatul din listă.'), findsWidgets);
      expect(find.text('VARIANTE'), findsNothing);
      expect(find.text('TOATE APARATELE'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'romana');
      await tester.pumpAndSettle();
      expect(find.text('Bancă romană 45°'), findsOneWidget);
      expect(find.text('Gantere'), findsNothing);

      await tester.enterText(find.byType(EditableText), 'trambulină');
      await tester.pumpAndSettle();
      expect(find.text('Niciun aparat nu se potrivește. Încearcă alt cuvânt.'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'banca romana');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bancă romană 45°'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.romanChair)]);
    });

    testWidgets('închisă fără alegere: motivul rămâne pe ecran, nimic în listă', (tester) async {
      final container = await pumpForma(
        tester,
        route: AppRoutes.scan,
        services: TestServices(recognizer: ScriptedRecognizer([const RecognitionManual(ManualReason.dailyLimit)])),
      );
      await _shoot(tester);
      await tester.tap(find.bySemanticsLabel('Închide').last);
      await tester.pumpAndSettle();
      expect(find.text('Ai folosit toate scanările de azi. Alege aparatul din listă.'), findsOneWidget);
      expect(container.read(onboardingProvider).items, isEmpty);
    });
  });
}
