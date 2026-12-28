import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/warmup.dart';
import 'package:forma/features/workout/presentation/workout_l10n.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/plan_fixtures.dart';

void main() {
  final noCardio = EquipmentType.values.toSet().difference({EquipmentType.exerciseBike});
  final ro = lookupAppLocalizations(const Locale('ro'));
  final en = lookupAppLocalizations(const Locale('en'));

  WarmupCardio warmup(EquipmentProfileKind profile, Set<EquipmentType> equipment) =>
      PlanGenerator.generate(designInput(profile: profile, equipment: equipment)).sessions.first.warmup;

  test('fără aparat de cardio în profil: nicio variantă cu aparat, în Sală și Acasă', () {
    for (final equipment in [noCardio, designGym, <EquipmentType>{}]) {
      final options = WarmupPlanner.options(equipment: equipment);
      expect(options, [WarmupCardio.highKneesMarch, WarmupCardio.sideSteps, WarmupCardio.easyMarch]);
      for (final profile in EquipmentProfileKind.values) {
        expect(warmup(profile, equipment).gear, isNull, reason: '$profile');
      }
      for (final option in options) {
        final text = [...warmupSteps(ro, option), ...warmupSteps(en, option)].join(' ').toLowerCase();
        expect(text, isNot(matches('biciclet|band[aă]|alerg|bike|treadmill|run')), reason: '$option');
      }
    }
  });

  test('cu bicicletă în profil: bicicleta e prima, urmată de variantele fără aparat', () {
    for (final profile in EquipmentProfileKind.values) {
      expect(warmup(profile, {EquipmentType.exerciseBike}), WarmupCardio.exerciseBike);
    }
    expect(WarmupPlanner.options(equipment: {EquipmentType.exerciseBike}), WarmupCardio.values);
  });

  test('Acasă: fără sărituri', () {
    for (final equipment in [noCardio, <EquipmentType>{}, EquipmentType.values.toSet()]) {
      final cardio = warmup(EquipmentProfileKind.home, equipment);
      final text = [...warmupSteps(ro, cardio), ...warmupSteps(en, cardio)].join(' ').toLowerCase();
      expect(text, isNot(matches('săr|sar[ie]|jump|hop')));
    }
  });

  test('durerile scot variantele care solicită zona; rămâne mereu una', () {
    for (final area in BodyArea.values) {
      final options = WarmupPlanner.options(equipment: noCardio, injuries: {area});
      expect(options.any((o) => o.stresses.contains(area)), isFalse);
    }
    expect(WarmupPlanner.options(equipment: const {}, injuries: BodyArea.values.toSet()), [WarmupCardio.easyMarch]);
    expect(
      WarmupPlanner.defaultFor(equipment: const {}, injuries: {BodyArea.knee}),
      WarmupCardio.sideSteps,
    );
  });
}
