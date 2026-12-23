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

void main() {
  testWidgets('nesigur: aparatul intră în listă cu „Confirmă”', (tester) async {
    final recognizer = ScriptedRecognizer([_unsureBar]);
    final container = await pumpForma(
      tester,
      route: AppRoutes.scan,
      services: TestServices(recognizer: recognizer),
    );
    await tester.tap(find.bySemanticsLabel('Fotografiază'));
    await tester.pumpAndSettle();
    expect(find.text('Nu sunt sigur ce aparat e. L-am pus în listă, cu „Confirmă”.'), findsOneWidget);
    expect(container.read(onboardingProvider).items, [
      const EquipmentItem.unsure(EquipmentType.barbell, [EquipmentType.barbell, EquipmentType.ezBar]),
    ]);
  });

  testWidgets('manual: motivul apare, nimic nu intră în listă', (tester) async {
    final recognizer = ScriptedRecognizer([const RecognitionManual(ManualReason.offline)]);
    final container = await pumpForma(
      tester,
      route: AppRoutes.scan,
      services: TestServices(recognizer: recognizer),
    );
    await tester.tap(find.bySemanticsLabel('Fotografiază'));
    await tester.pumpAndSettle();
    expect(find.text('Fără internet. Alege aparatul din listă.'), findsOneWidget);
    expect(container.read(onboardingProvider).items, isEmpty);
  });
}
