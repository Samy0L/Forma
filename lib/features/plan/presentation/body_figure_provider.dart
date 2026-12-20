import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/body_figure.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import 'saved_plan_controller.dart';

extension SexFigure on Sex {
  BodyFigure get figure => switch (this) {
    Sex.female => BodyFigure.female,
    Sex.male => BodyFigure.male,
    Sex.unspecified => BodyFigure.neutral,
  };
}

/// Figura din siluete și din manechin: sexul din planul salvat sau, în onboarding, cel ales acum.
final bodyFigureProvider = Provider<BodyFigure>((ref) {
  final Sex? saved = ref.watch(savedPlanProvider.select((plan) => plan?.input.sex));
  final Sex current = ref.watch(onboardingProvider.select((s) => s.sex));
  return (saved ?? current).figure;
});
