import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/nutrition/domain/nutrition_calculator.dart';
import 'package:forma/features/nutrition/domain/nutrition_profile.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart' show Sex;

/// Fiecare formulă, factor și limită din `design/DESIGN-nutritie.md`.
void main() {
  final today = DateTime(2027);

  /// Exemplul din design: 78 kg, 180 cm, 24 de ani, bărbat, stă mai mult jos.
  NutritionBody body({
    double weightKg = 78,
    int heightCm = 180,
    int age = 24,
    Sex sex = Sex.male,
    DailyActivity activity = DailyActivity.sitting,
    DateTime? ageSetOn,
  }) => NutritionBody(
    weightKg: weightKg,
    heightCm: heightCm,
    age: age,
    ageSetOn: ageSetOn ?? today,
    sex: sex,
    activity: activity,
  );

  NutritionTarget target(
    NutritionBody body, {
    NutritionGoal goal = NutritionGoal.maintain,
    int workouts = 3,
    bool communityUnder18 = false,
  }) => NutritionCalculator.target(
    body: body,
    goal: goal,
    workoutsPerWeek: workouts,
    today: today,
    communityUnder18: communityUnder18,
  );

  group('metabolismul de repaus (Mifflin-St Jeor)', () {
    double resting(Sex sex) =>
        NutritionCalculator.restingMetabolism(weightKg: 78, heightCm: 180, age: 24, sex: sex);

    test('bărbat: + 5', () => expect(resting(Sex.male), 780 + 1125 - 120 + 5));
    test('femeie: − 161', () => expect(resting(Sex.female), 780 + 1125 - 120 - 161));
    test('„Nu specific”: media celor două, − 78', () {
      expect(resting(Sex.unspecified), 780 + 1125 - 120 - 78);
      expect(resting(Sex.unspecified), (resting(Sex.male) + resting(Sex.female)) / 2);
    });
  });

  group('factorul de activitate', () {
    const training = {0: 1.2, 1: 1.2, 2: 1.375, 3: 1.375, 4: 1.465, 5: 1.465, 6: 1.55, 7: 1.55};
    for (final MapEntry(key: workouts, value: base) in training.entries) {
      test('$workouts antrenamente pe săptămână', () {
        expect(NutritionCalculator.activityFactor(DailyActivity.sitting, workouts), closeTo(base, 1e-9));
        expect(NutritionCalculator.activityFactor(DailyActivity.standing, workouts), closeTo(base + 0.1, 1e-9));
        expect(NutritionCalculator.activityFactor(DailyActivity.physical, workouts), closeTo(base + 0.2, 1e-9));
      });
    }

    test('nu trece de plafonul de 1,9', () {
      for (final activity in DailyActivity.values) {
        for (var workouts = 0; workouts <= 14; workouts++) {
          expect(NutritionCalculator.activityFactor(activity, workouts), lessThanOrEqualTo(1.9));
        }
      }
      expect(NutritionCalculator.maxFactor, 1.9);
    });
  });

  group('scopurile, pe exemplul din design', () {
    test('Menținere: metabolismul × factorul, rotunjit la 10', () {
      final t = target(body());
      expect(t.restingKcal, 1790);
      expect(t.factor, 1.375);
      // 1 790 × 1,375 = 2 461,25.
      expect(t.maintenanceKcal, 2460);
      expect(t.kcal, 2460);
      expect(t.pace, isNull);
      expect(t.differenceKcal, 0);
    });

    test('Slăbire: − 15%', () {
      final t = target(body(), goal: NutritionGoal.lose);
      // 2 461,25 × 0,85 = 2 092,06.
      expect(t.kcal, 2090);
      expect(t.pace, (low: 0.3, high: 0.4));
    });

    test('Masă musculară: + 250 kcal', () {
      final t = target(body(), goal: NutritionGoal.gain);
      expect(t.kcal, 2710);
      expect(t.differenceKcal, 250);
      expect(t.pace, (low: 0.2, high: 0.3));
    });
  });

  group('deficitul', () {
    test('cel mult 500 kcal, când 15% ar fi mai mult', () {
      final big = body(weightKg: 150, heightCm: 200, activity: DailyActivity.physical);
      final t = target(big, goal: NutritionGoal.lose, workouts: 7);
      expect(t.maintenanceKcal * 0.15, greaterThan(500));
      expect(t.maintenanceKcal - t.kcal, lessThanOrEqualTo(500));
      expect(t.maintenanceKcal - t.kcal, greaterThan(480));
    });

    test('nu coboară sub metabolismul de repaus, nici când 15% ar trece de el', () {
      final wanted = NutritionCalculator.goalKcal(goal: NutritionGoal.lose, resting: 1500, maintenance: 1600);
      expect(wanted.kcal, 1500);
      expect(wanted.floor, 1500);
    });

    test('rotunjirea nu trece de podea: urcă la următoarea zece', () {
      expect(NutritionCalculator.roundKcal(1503.2, floor: 1503.2), 1510);
      expect(NutritionCalculator.roundKcal(1503.2), 1500);
      expect(NutritionCalculator.roundKcal(1500, floor: 1500), 1500);
      expect(NutritionCalculator.roundKcal(1496), 1500);
    });
  });

  test('limitele de siguranță țin oricare ar fi datele', () {
    for (final sex in Sex.values) {
      for (final activity in DailyActivity.values) {
        for (var workouts = 0; workouts <= 7; workouts++) {
          for (var age = 16; age <= 100; age += 7) {
            for (var kg = 30.0; kg <= 300; kg += 22.5) {
              for (var cm = 120; cm <= 230; cm += 11) {
                final b = body(weightKg: kg, heightCm: cm, age: age, sex: sex, activity: activity);
                final resting = NutritionCalculator.restingMetabolism(
                  weightKg: kg,
                  heightCm: cm,
                  age: age,
                  sex: sex,
                );
                for (final goal in NutritionGoal.values) {
                  final t = target(b, goal: goal, workouts: workouts);
                  final reason = '$kg kg, $cm cm, $age ani, $sex, $activity, $workouts, $goal';
                  expect(t.kcal, greaterThanOrEqualTo(resting - 1e-6), reason: reason);
                  expect(t.maintenanceKcal - t.kcal, lessThanOrEqualTo(500), reason: reason);
                  expect(t.kcal % 10, 0, reason: reason);
                  if (age < 18) expect(t.goal, NutritionGoal.maintain, reason: reason);
                  if (b.bmi < 18.5) expect(t.goal, isNot(NutritionGoal.lose), reason: reason);
                  expect(t.carbsG, greaterThanOrEqualTo(0), reason: reason);
                  expect(t.fatG, greaterThanOrEqualTo((0.6 * kg).round()), reason: reason);
                }
              }
            }
          }
        }
      }
    }
  });

  group('sub 18 ani', () {
    test('doar Menținere; la 18 ani, toate', () {
      for (final age in [16, 17]) {
        final t = target(body(age: age), goal: NutritionGoal.lose);
        expect(t.restriction, GoalRestriction.under18);
        expect(t.restriction.allowed, {NutritionGoal.maintain});
        expect(t.goal, NutritionGoal.maintain);
        expect(t.kcal, t.maintenanceKcal);
        expect(t.movedToMaintenance, isTrue);
      }
      final adult = target(body(age: 18), goal: NutritionGoal.lose);
      expect(adult.restriction, GoalRestriction.none);
      expect(adult.goal, NutritionGoal.lose);
      expect(adult.movedToMaintenance, isFalse);
    });

    test('Masa musculară nu e permisă nici ea', () {
      expect(target(body(age: 17), goal: NutritionGoal.gain).goal, NutritionGoal.maintain);
    });

    test('are întâietate față de indicele sub 18,5', () {
      final t = target(body(age: 17, weightKg: 50), goal: NutritionGoal.gain);
      expect(t.restriction, GoalRestriction.under18);
      expect(t.goal, NutritionGoal.maintain);
    });

    test('categoria din Comunitate sub 18 ani: doar Menținere, chiar dacă vârsta scrisă e mai mare', () {
      final t = target(body(), goal: NutritionGoal.lose, communityUnder18: true);
      expect(t.restriction, GoalRestriction.ageCategory);
      expect(t.goal, NutritionGoal.maintain);
    });

    test('vârsta crește abia după ani întregi de când a fost scrisă', () {
      final teen = body(age: 17, ageSetOn: DateTime(2027, 3, 10));
      expect(teen.ageOn(DateTime(2027, 12, 31)), 17);
      expect(teen.ageOn(DateTime(2028, 3, 9)), 17);
      expect(teen.ageOn(DateTime(2028, 3, 10)), 18);
      // Ceasul telefonului dat înapoi nu o scade.
      expect(teen.ageOn(DateTime(2020)), 17);
    });
  });

  group('indicele de masă corporală', () {
    test('sub 18,5: fără Slăbire; Menținerea și Masa musculară rămân', () {
      // 59 kg la 180 cm: 18,2.
      final thin = body(weightKg: 59);
      expect(thin.bmi, closeTo(18.21, 0.01));
      final lose = target(thin, goal: NutritionGoal.lose);
      expect(lose.restriction, GoalRestriction.lowBmi);
      expect(lose.goal, NutritionGoal.maintain);
      expect(lose.movedToMaintenance, isTrue);
      expect(target(thin, goal: NutritionGoal.gain).goal, NutritionGoal.gain);
    });

    test('exact 18,5 și peste: Slăbirea e permisă', () {
      expect(NutritionCalculator.restrictionOf(age: 30, bmi: 18.5), GoalRestriction.none);
      expect(NutritionCalculator.restrictionOf(age: 30, bmi: 18.49), GoalRestriction.lowBmi);
    });
  });

  group('macronutrienții', () {
    test('proteine 1,6 g/kg, grăsimi 27%, restul carbohidrați', () {
      final t = target(body());
      expect(t.proteinG, 125); // 124,8
      expect(t.fatG, 74); // 2 460 × 27% / 9 = 73,8
      expect(t.carbsG, 324); // (2 460 − 499,2 − 664,2) / 4 = 324,15
    });

    test('grăsimile nu scad sub 0,6 g/kg', () {
      // 27% din 1 800 = 54 g, sub minimul de 0,6 × 100 = 60 g.
      final m = NutritionCalculator.macros(kcal: 1800, weightKg: 100);
      expect(m.fat, 60);
      expect(m.protein, 160);
      expect(m.carbs, 155); // (1 800 − 640 − 540) / 4
    });

    test('carbohidrați sub 100 g: grăsimile se reduc doar cât să ajungă la 100', () {
      // 27% din 880 = 26,4 g de grăsimi ar lăsa 96,6 g de carbohidrați; cu 24,9 g sunt 100.
      final m = NutritionCalculator.macros(kcal: 880, weightKg: 40);
      expect(m.fat, 25);
      expect(m.carbs, 100);
    });

    test('carbohidrați sub 100 g: reducerea se oprește la minimul de grăsimi', () {
      // Pentru 100 g ar trebui 25,8 g de grăsimi, sub minimul de 27 g (0,6 × 45).
      final m = NutritionCalculator.macros(kcal: 920, weightKg: 45);
      expect(m.fat, 27);
      expect(m.carbs, 97);
    });

    test('carbohidrați peste 100 g: grăsimile rămân la 27%', () {
      final m = NutritionCalculator.macros(kcal: 1100, weightKg: 50);
      expect(m.fat, 33);
      expect(m.carbs, 121);
    });

    test('carbohidrații nu ies negativi', () {
      final m = NutritionCalculator.macros(kcal: 1000, weightKg: 150);
      expect(m.carbs, 0);
      expect(m.fat, 90);
    });
  });

  group('ritmul estimat', () {
    test('(diferența × 7) / 7 700, ca interval la 0,1 kg', () {
      expect(NutritionCalculator.weeklyPace(-370), (low: 0.3, high: 0.4)); // 0,336
      expect(NutritionCalculator.weeklyPace(250), (low: 0.2, high: 0.3)); // 0,227
      expect(NutritionCalculator.weeklyPace(-500), (low: 0.4, high: 0.5)); // 0,455
    });

    test('o zecime exactă rămâne o singură valoare; fără diferență, niciuna', () {
      expect(NutritionCalculator.weeklyPace(330), (low: 0.3, high: 0.3));
      expect(NutritionCalculator.weeklyPace(-110), (low: 0.1, high: 0.1));
      expect(NutritionCalculator.weeklyPace(0), isNull);
    });
  });

  group('câmpurile', () {
    test('greutatea: 30–300 kg, cel mult o zecimală, cu virgulă sau punct', () {
      expect(NutritionLimits.parseWeight('78'), 78);
      expect(NutritionLimits.parseWeight(' 78,5 '), 78.5);
      expect(NutritionLimits.parseWeight('78.5'), 78.5);
      expect(NutritionLimits.parseWeight('30'), 30);
      expect(NutritionLimits.parseWeight('300'), 300);
      for (final bad in ['', '29,9', '300,1', '78,55', 'abc', '-78', '7 8', ',5']) {
        expect(NutritionLimits.parseWeight(bad), isNull, reason: bad);
      }
    });

    test('înălțimea: 120–230 cm', () {
      expect(NutritionLimits.parseHeight('120'), 120);
      expect(NutritionLimits.parseHeight('230'), 230);
      for (final bad in ['', '119', '231', '1,80', '180cm']) {
        expect(NutritionLimits.parseHeight(bad), isNull, reason: bad);
      }
    });

    test('vârsta: 16–100 de ani', () {
      expect(NutritionLimits.parseAge('16'), 16);
      expect(NutritionLimits.parseAge('100'), 100);
      for (final bad in ['', '15', '101', '24,5']) {
        expect(NutritionLimits.parseAge(bad), isNull, reason: bad);
      }
    });
  });
}
