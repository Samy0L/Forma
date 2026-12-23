import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/data/mock_equipment_recognizer.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/start_weight.dart';
import 'package:forma/features/plan/domain/weekday.dart';

import '../../support/plan_fixtures.dart';

void main() {
  late ProviderContainer container;
  OnboardingController notifier() => container.read(onboardingProvider.notifier);
  OnboardingState state() => container.read(onboardingProvider);

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  final photo = CapturedPhoto(Uint8List(0));

  Future<void> scanAll() async {
    final recognizer = MockEquipmentRecognizer(latency: Duration.zero);
    while (true) {
      final recognition = await recognizer.recognize(photo, profile: state().activeProfile);
      final primary = (recognition as RecognitionFound).result.primary;
      if (primary == null) break;
      notifier().addDetection(primary);
    }
  }

  test('valorile implicite sunt cele din Chestionar și Zile', () {
    expect(state().goal, Goal.strength);
    expect(state().level, ExperienceLevel.some);
    expect(state().sessionLength, SessionLength.min45);
    expect(state().days, designDays);
    expect(state().photosLocalOnly, isFalse);
    expect(state().photoReminder, isTrue);
    expect(state().activeProfile, EquipmentProfileKind.gym);
  });

  group('echipament', () {
    test('scanarea completă dă lista din Echipament, cu bara nesigură la final', () async {
      await scanAll();
      expect(state().items.map((i) => i.type), [
        EquipmentType.chestPressMachine,
        EquipmentType.cableStation,
        EquipmentType.adjustableBench,
        EquipmentType.dumbbells,
        EquipmentType.legPressMachine,
        EquipmentType.barbell,
      ]);
      expect(state().items.last.isConfirmed, isFalse);
      expect(state().hasUnsureEquipment, isTrue);
      expect(state().confirmedEquipment, designGym);
    });

    test('nu adaugă de două ori același aparat', () {
      const detection = Detection(
        type: EquipmentType.dumbbells,
        confidence: 0.9,
        box: MockEquipmentRecognizer.frameBox,
      );
      expect(notifier().addDetection(detection), isTrue);
      expect(notifier().addDetection(detection), isFalse);
      notifier().addEquipment(EquipmentType.dumbbells);
      expect(state().items, hasLength(1));
    });

    test('o alternativă a unui aparat nesigur contează ca acoperită', () async {
      await scanAll();
      notifier().addEquipment(EquipmentType.ezBar);
      expect(state().items.where((i) => i.type == EquipmentType.ezBar), isEmpty);
    });

    test('confirmarea păstrează poziția și intră în plan', () async {
      await scanAll();
      final unsure = state().items.last;
      notifier().confirmEquipment(unsure, EquipmentType.ezBar);
      expect(state().items.last, const EquipmentItem.confirmed(EquipmentType.ezBar));
      expect(state().hasUnsureEquipment, isFalse);
      expect(state().confirmedEquipment, contains(EquipmentType.ezBar));
    });

    test('„Nu am acest aparat” îl scoate', () async {
      await scanAll();
      notifier().removeEquipment(state().items.first);
      expect(state().confirmedEquipment, isNot(contains(EquipmentType.chestPressMachine)));
    });

    test('profilurile au liste separate', () async {
      await scanAll();
      notifier().setActiveProfile(EquipmentProfileKind.home);
      expect(state().items, isEmpty);
      await scanAll();
      expect(state().confirmedEquipment, {
        EquipmentType.adjustableDumbbells,
        EquipmentType.adjustableBench,
        EquipmentType.exerciseBike,
        EquipmentType.powerRack,
        EquipmentType.wallCable,
        EquipmentType.romanChair,
        EquipmentType.benchLegAttachment,
        EquipmentType.abWheel,
        EquipmentType.resistanceBands,
      });
      notifier().setActiveProfile(EquipmentProfileKind.gym);
      expect(state().items, hasLength(6));
    });
  });

  group('forță și plan', () {
    test('exercițiile principale urmează aparatele confirmate', () async {
      await scanAll();
      final ids = container.read(keyLiftsProvider).map((e) => e.id);
      expect(ids, [
        ExerciseId.machineChestPress,
        ExerciseId.legPress,
        ExerciseId.seatedCableRow,
        ExerciseId.dumbbellShoulderPress,
      ]);
    });

    test('fără aparate nu există exerciții principale (ecranul Forță se sare)', () {
      expect(container.read(keyLiftsProvider), isEmpty);
    });

    test('valorile de pornire: greutatea implicită după sex, cu 10 repetări', () async {
      await scanAll();
      // „Prefer să nu spun” (implicit) = valorile cele mai prudente, ca la „Femeie”.
      var entries = container.read(strengthEntriesProvider);
      expect(entries[ExerciseId.machineChestPress], const StrengthEntry(weightKg: 10, reps: 10));
      expect(entries[ExerciseId.legPress], const StrengthEntry(weightKg: 45, reps: 10));
      notifier().setSex(Sex.female);
      expect(container.read(strengthEntriesProvider), entries);
      // „Bărbat”: valorile din catalog (Forta.dc.html).
      notifier().setSex(Sex.male);
      entries = container.read(strengthEntriesProvider);
      expect(entries[ExerciseId.machineChestPress], const StrengthEntry(weightKg: 17.5, reps: 10));
      expect(entries[ExerciseId.legPress], const StrengthEntry(weightKg: 55, reps: 10));
    });

    test('ce a introdus utilizatorul în Forță nu se schimbă cu sexul', () async {
      await scanAll();
      notifier().setStrength(ExerciseId.machineChestPress, const StrengthEntry(weightKg: 30, reps: 8));
      notifier().setSex(Sex.female);
      expect(
        container.read(strengthEntriesProvider)[ExerciseId.machineChestPress],
        const StrengthEntry(weightKg: 30, reps: 8),
      );
    });

    test('sexul și accentul ajung în planul generat', () async {
      await scanAll();
      notifier()
        ..setSex(Sex.female)
        ..setFocus(TrainingFocus.lowerBody);
      final input = container.read(planInputProvider);
      expect((input.sex, input.focus), (Sex.female, TrainingFocus.lowerBody));
    });

    test('planul din valorile din design arată ca Plan.dc.html', () async {
      await scanAll();
      designStrength.forEach(notifier().setStrength);
      final plan = container.read(generatedPlanProvider);
      expect(plan.sessions.map((s) => s.schedule.day), designDays.toList());
      final monday = plan.sessions.first.exercises;
      expect(monday, hasLength(6));
      expect(monday.first.exercise.id, ExerciseId.machineChestPress);
      expect(monday.firstWhere((e) => e.exercise.id == ExerciseId.dumbbellShoulderPress).testSetFirst, isTrue);
      expect(plan.equipmentCount, 5);
    });

    test('accidentările și zilele schimbă planul', () async {
      await scanAll();
      notifier().setInjuries({BodyArea.knee});
      notifier().toggleDay(Weekday.friday);
      final plan = container.read(generatedPlanProvider);
      expect(plan.sessions, hasLength(2));
      expect(plan.avoidedAreas, contains(BodyArea.knee));
    });

    test('„Generează alt plan” schimbă varianta', () async {
      await scanAll();
      final before = container.read(generatedPlanProvider).sessions.first.exercises.map((e) => e.exercise.id);
      notifier().regeneratePlan();
      final after = container.read(generatedPlanProvider).sessions.first.exercises.map((e) => e.exercise.id);
      expect(after, isNot(orderedEquals(before)));
    });
  });

  test('pozele stau în memorie, pe unghi', () {
    notifier().setPhoto(PhotoAngle.front, photo);
    notifier().setPhoto(PhotoAngle.back, photo);
    expect(state().photos.keys, {PhotoAngle.front, PhotoAngle.back});
  });
}
