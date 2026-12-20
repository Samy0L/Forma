import 'dart:io';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/app_storage.dart';
import 'package:forma/app/data_loss_notice.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/zone_code.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:forma/features/photos/data/photo_key_store.dart';
import 'package:forma/features/photos/domain/photo_schedule.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/plan_replacements.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../support/plan_fixtures.dart';
import '../support/workout_fixtures.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('forma_storage_'));
  tearDown(() => dir.delete(recursive: true));

  Future<ProviderContainer> start() async {
    final storage = AppStorage(
      dir,
      photosDirectory: Directory('${dir.path}/photos'),
      photoKeys: InMemoryPhotoKeyStore(),
    );
    final container = ProviderContainer(overrides: await storage.load());
    addTearDown(container.dispose);
    return container;
  }

  test('prima pornire: fără plan, fără mesaj, la Bun venit', () async {
    final c = await start();
    expect(c.read(savedPlanProvider), isNull);
    expect(c.read(initialDataLossProvider), isFalse);
    expect(c.read(initialLocationProvider), AppRoutes.welcome);
  });

  test('planul salvat e citit la pornire și aplicația începe pe Azi', () async {
    final first = await start();
    await first.read(planRepositoryProvider).save(designSavedPlan(variant: 2));

    final c = await start();
    expect(c.read(savedPlanProvider)?.variant, 2);
    expect(c.read(initialDataLossProvider), isFalse);
    expect(c.read(initialLocationProvider), AppRoutes.today);
  });

  test('un plan stricat: pornire curată, copie păstrată și mesajul pe Bun venit', () async {
    await File('${dir.path}${Platform.pathSeparator}plan.json').writeAsString('{"schemaVersion": 1, "data": {');

    final c = await start();
    expect(c.read(savedPlanProvider), isNull);
    expect(c.read(initialLocationProvider), AppRoutes.welcome);
    expect(c.read(dataLossNoticeProvider).take(), isTrue);
    expect(c.read(dataLossNoticeProvider).take(), isFalse, reason: 'o singură dată');
    expect(
      dir.listSync().map((f) => f.uri.pathSegments.last),
      [startsWith('plan.corrupt-')],
    );

    // La pornirea următoare copia nu mai e citită: fără mesaj.
    final next = await start();
    expect(next.read(initialDataLossProvider), isFalse);
  });

  test('istoricul și înlocuirile se păstrează între porniri', () async {
    final first = await start();
    await first.read(savedPlanProvider.notifier).save(designSavedPlan());
    await first
        .read(savedPlanProvider.notifier)
        .setReplacements(PlanReplacements.none.withPermanent(ExerciseId.legPress, ExerciseId.gobletSquat));
    final workout = workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.machineChestPress, weightKg: 20)]);
    await first.read(workoutHistoryProvider.notifier).save(workout);

    final c = await start();
    expect(c.read(savedPlanProvider)!.replacements.permanent, {ExerciseId.legPress: ExerciseId.gobletSquat});
    expect(c.read(workoutHistoryProvider).workouts.single.id, workout.id);
    expect(c.read(initialDataLossProvider), isFalse);
  });

  test('un istoric stricat: planul rămâne, istoricul pornește gol, mesajul apare', () async {
    final first = await start();
    await first.read(planRepositoryProvider).save(designSavedPlan());
    await File('${dir.path}${Platform.pathSeparator}history.json').writeAsString('[]');

    final c = await start();
    expect(c.read(savedPlanProvider), isNotNull);
    expect(c.read(workoutHistoryProvider).workouts, isEmpty);
    expect(c.read(initialDataLossProvider), isTrue);
    expect(dir.listSync().map((f) => f.uri.pathSegments.last), contains(startsWith('history.corrupt-')));
  });

  test('setările Comunității se păstrează între porniri, fără coordonate în fișier', () async {
    final first = await start();
    final community = first.read(communitySettingsProvider.notifier);
    await community.answerAge(AgeAnswer.atLeast16);
    await community.setZone(ZoneCode.fromPosition(46.7784, 23.6175), ZoneSource.location);
    await community.acceptRules();
    await community.block(CommunityTestData.radu);

    final c = await start();
    final settings = c.read(communitySettingsProvider);
    expect(settings.step, CommunityStep.chat);
    expect(settings.zone, ZoneCode.parse('u82f1'));
    expect(settings.canPost, isTrue);
    expect(settings.blockedIds, {'radu'});
    final text = await File('${dir.path}${Platform.pathSeparator}community.json').readAsString();
    expect(text, isNot(contains('46.7')));
    expect(text, isNot(contains('23.6')));
  });

  test(
    'un community.json stricat: Comunitatea o ia de la capăt, cu anunțul ei, fără mesajul de date pierdute',
    () async {
      final first = await start();
      await first.read(planRepositoryProvider).save(designSavedPlan());
      await File('${dir.path}${Platform.pathSeparator}community.json')
          .writeAsString('{"schemaVersion": 1, "data": {"age": 7}}');

      final c = await start();
      expect(c.read(savedPlanProvider), isNotNull);
      expect(c.read(communitySettingsProvider).step, CommunityStep.age);
      expect(c.read(communitySettingsProvider).resetNotice, isTrue);
      expect(c.read(initialDataLossProvider), isFalse);

      // Anunțul rămâne salvat până e văzut, chiar dacă tabul nu e deschis la pornirea asta.
      final next = await start();
      expect(next.read(communitySettingsProvider).resetNotice, isTrue);
      await next.read(communitySettingsProvider.notifier).dismissResetNotice();
      expect((await start()).read(communitySettingsProvider).resetNotice, isFalse);
      expect(dir.listSync().map((f) => f.uri.pathSegments.last), contains(startsWith('community.corrupt-')));
    },
  );

  test('un plan din schema 1 e migrat la pornire', () async {
    await File('${dir.path}${Platform.pathSeparator}plan.json').writeAsString(
      '{"schemaVersion": 1, "data": {"input": {"goal": "strength", "level": "some", "sessionLength": "min45", '
      '"days": ["monday"], "profile": "gym", "equipment": [], "strength": {}, "injuries": []}, '
      '"variant": 0, "startedOn": "2026-12-14", "monthlyReminder": true, "photosLocalOnly": false}}',
    );
    final c = await start();
    final plan = c.read(savedPlanProvider)!;
    expect(plan.replacements.isEmpty, isTrue);
    expect((plan.photoReminder, plan.photoInterval, plan.photoDay), (true, PhotoInterval.fourWeeks, Weekday.monday));
    expect(c.read(initialDataLossProvider), isFalse);
  });

  test('un plan din schema 3 primește 4 săptămâni și ziua de start; la salvare e rescris în schema 5', () async {
    final file = File('${dir.path}${Platform.pathSeparator}plan.json');
    await file.writeAsString(
      '{"schemaVersion": 3, "data": {"input": {"goal": "strength", "level": "some", "sessionLength": "min45", '
      '"days": ["monday"], "profile": "gym", "equipment": [], "strength": {}, "injuries": []}, '
      '"variant": 0, "startedOn": "2026-12-17", "monthlyReminder": false, "reminderTime": "07:30", '
      '"photosLocalOnly": true, "replacements": {"permanent": {}, "nextTime": []}}}',
    );
    final c = await start();
    final plan = c.read(savedPlanProvider)!;
    expect(
      (plan.photoReminder, plan.photoInterval, plan.photoDay, plan.photosLocalOnly),
      (false, PhotoInterval.fourWeeks, Weekday.thursday, true),
    );
    expect(c.read(initialDataLossProvider), isFalse);

    await c.read(savedPlanProvider.notifier).setPhotoSettings(photoInterval: PhotoInterval.twoWeeks);
    final raw = jsonDecode(await file.readAsString()) as Map<String, Object?>;
    expect(raw['schemaVersion'], 5);
    final data = raw['data']! as Map<String, Object?>;
    expect(((data['input']! as Map)['sex'], (data['input']! as Map)['focus']), ('unspecified', 'balanced'));
    expect((data['photoInterval'], data['photoDay'], data['photoReminder']), ('twoWeeks', 'thursday', false));
    expect(data.containsKey('reminderTime'), isFalse);
  });
}
