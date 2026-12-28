import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/plan/data/saved_plan_codec.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/plan_replacements.dart';
import 'package:forma/features/plan/domain/start_weight.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

List<ExerciseId> _ids(PlannedSession s) => [for (final e in s.exercises) e.exercise.id];

void main() {
  final input = designInput();
  final plan = PlanGenerator.generate(input);
  final monday = plan.sessions[0];
  final wednesday = plan.sessions[1];
  final friday = plan.sessions[2];

  test('o înlocuire care cere un aparat absent din profil nu se aplică', () {
    final r = PlanReplacements(
      permanent: const {ExerciseId.machineChestPress: ExerciseId.barbellBenchPress},
      nextTime: {fullBodyA: const {ExerciseId.seatedCableRow: ExerciseId.machineRow}},
    );
    expect(_ids(r.apply(plan).sessions[0]), _ids(monday));
  });

  group('Permanent în plan', () {
    final r = PlanReplacements.none.withPermanent(ExerciseId.machineChestPress, ExerciseId.dumbbellBenchPress);
    final replaced = r.apply(plan);

    test('înlocuiește exercițiul în toate sesiunile în care apare, pe același loc', () {
      expect(_ids(replaced.sessions[0])[0], ExerciseId.dumbbellBenchPress);
      expect(_ids(replaced.sessions[2])[0], ExerciseId.dumbbellBenchPress);
      expect(_ids(replaced.sessions[1]), _ids(wednesday), reason: 'Miercuri nu are presa de piept');
      expect(_ids(replaced.sessions[0]).skip(1), _ids(monday).skip(1));
    });

    test('exercițiul nou primește doza și greutatea pentru obiectivul și forța utilizatorului', () {
      final row = replaced.sessions[0].exercises[0];
      expect(row.prescription, const Prescription(3, RepsDose(10)));
      expect(row.load, isA<WeightLoad>());
      expect((row.load as WeightLoad).kind, LoadKind.dumbbellPair);
    });

    test('o a doua înlocuire pleacă tot de la exercițiul din plan', () {
      final again = r.withPermanent(ExerciseId.dumbbellBenchPress, ExerciseId.cableChestPress);
      expect(again.permanent, {ExerciseId.machineChestPress: ExerciseId.cableChestPress});
    });

    test('înlocuirea înapoi cu exercițiul din plan o anulează', () {
      final back = r.withPermanent(ExerciseId.dumbbellBenchPress, ExerciseId.machineChestPress);
      expect(back.isEmpty, isTrue);
      expect(_ids(back.apply(plan).sessions[0]), _ids(monday));
    });

    test('dacă exercițiul nou e deja în sesiune, sesiunea rămâne cu cel din plan', () {
      // Fandarea cu gantere e deja Luni; nu o punem de două ori.
      final dup = PlanReplacements.none.withPermanent(ExerciseId.legPress, ExerciseId.dumbbellLunge);
      expect(_ids(dup.apply(plan).sessions[0]), _ids(monday));
    });
  });

  group('Doar azi / Doar data viitoare', () {
    final r = PlanReplacements.none.withNextTime(fullBodyA, ExerciseId.legPress, ExerciseId.gobletSquat);

    test('se aplică doar sesiunii respective (Luni și Vineri sunt aceeași sesiune A)', () {
      final replaced = r.apply(plan);
      expect(_ids(replaced.sessions[0])[2], ExerciseId.gobletSquat);
      expect(_ids(replaced.sessions[2])[2], ExerciseId.gobletSquat);
      expect(_ids(replaced.sessions[1]), _ids(wednesday));
    });

    test('dispare după ce pornește antrenamentul cu sesiunea respectivă', () {
      final consumed = r.consumeNextTime(fullBodyA);
      expect(consumed.isEmpty, isTrue);
      expect(_ids(consumed.apply(plan).sessions[0]), _ids(monday));
      expect(r.consumeNextTime(fullBodyB), same(r));
    });

    test('are prioritate față de înlocuirea permanentă', () {
      final both = PlanReplacements.none
          .withPermanent(ExerciseId.legPress, ExerciseId.gobletSquat)
          .withNextTime(fullBodyA, ExerciseId.gobletSquat, ExerciseId.chairSquat);
      expect(both.nextTime[fullBodyA], {ExerciseId.legPress: ExerciseId.chairSquat});
      expect(_ids(both.apply(plan).sessions[0])[2], ExerciseId.chairSquat);
      expect(_ids(both.consumeNextTime(fullBodyA).apply(plan).sessions[0])[2], ExerciseId.gobletSquat);
    });

    test('înapoi la exercițiul obișnuit, înlocuirea de o dată dispare', () {
      final back = r.withNextTime(fullBodyA, ExerciseId.gobletSquat, ExerciseId.legPress);
      expect(back.nextTime, isEmpty);
    });

    test('exercițiul din plan din spatele celui afișat', () {
      expect(r.originalOf(ExerciseId.gobletSquat, fullBodyA), ExerciseId.legPress);
      expect(r.originalOf(ExerciseId.gobletSquat), ExerciseId.gobletSquat);
      expect(friday.key, fullBodyA);
    });
  });

  group('alegerea din Exercițiu', () {
    test('„Doar azi” e o înlocuire de o dată în sesiunea respectivă', () {
      final r = PlanReplacements.none.choose(
        session: fullBodyA,
        shown: ExerciseId.machineChestPress,
        replacement: ExerciseId.dumbbellBenchPress,
        scope: ReplacementScope.once,
      );
      expect(r.nextTime[fullBodyA], {ExerciseId.machineChestPress: ExerciseId.dumbbellBenchPress});
      expect(r.permanent, isEmpty);
    });

    test('„Permanent” peste o înlocuire de o dată: înlocuiește exercițiul generat și o anulează', () {
      final once = PlanReplacements.none.withNextTime(
        fullBodyA,
        ExerciseId.machineChestPress,
        ExerciseId.dumbbellBenchPress,
      );
      final r = once.choose(
        session: fullBodyA,
        shown: ExerciseId.dumbbellBenchPress,
        replacement: ExerciseId.cableChestPress,
        scope: ReplacementScope.permanent,
      );
      expect(r.permanent, {ExerciseId.machineChestPress: ExerciseId.cableChestPress});
      expect(r.nextTime, isEmpty);
      expect(_ids(r.apply(plan).sessions[0])[0], ExerciseId.cableChestPress);
    });
  });

  group('salvare (înlocuirile, din schema 2)', () {
    final saved = designSavedPlan().withReplacements(
      PlanReplacements.none
          .withPermanent(ExerciseId.machineChestPress, ExerciseId.dumbbellBenchPress)
          .withNextTime(fullBodyB, ExerciseId.gobletSquat, ExerciseId.legPress),
    );

    test('înlocuirile se păstrează la codificare și decodificare', () {
      final json = SavedPlanCodec.encode(saved);
      expect(json['replacements'], {
        'permanent': {'machineChestPress': 'dumbbellBenchPress'},
        'nextTime': [
          {
            'session': {'kind': 'fullBody', 'variant': 'b'},
            'swaps': {'gobletSquat': 'legPress'},
          },
        ],
      });
      final decoded = SavedPlanCodec.decode(json);
      expect(SavedPlanCodec.encode(decoded), json);
      expect(_ids(decoded.generate().sessions[0])[0], ExerciseId.dumbbellBenchPress);
    });

    test('migrarea de la schema 1 adaugă înlocuiri goale', () {
      final v1 = SavedPlanCodec.encode(designSavedPlan())..remove('replacements');
      final migrated = SavedPlanCodec.migrations[1]!(v1);
      expect(SavedPlanCodec.decode(migrated).replacements.isEmpty, isTrue);
    });

    test('un exercițiu necunoscut face documentul nevalid', () {
      final json = SavedPlanCodec.encode(saved);
      (json['replacements']! as Map<String, Object?>)['permanent'] = {'machineChestPress': 'jetpack'};
      expect(() => SavedPlanCodec.decode(json), throwsA(isA<StoreFormatException>()));
    });
  });
}
