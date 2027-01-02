import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/app_storage.dart';
import 'package:forma/app/data_loss_notice.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:forma/features/nutrition/data/nutrition_codecs.dart';
import 'package:forma/features/nutrition/domain/food.dart';
import 'package:forma/features/nutrition/domain/nutrition_calculator.dart';
import 'package:forma/features/nutrition/domain/nutrition_journal.dart';
import 'package:forma/features/nutrition/domain/nutrition_profile.dart';
import 'package:forma/features/nutrition/presentation/nutrition_controller.dart';
import 'package:forma/features/photos/data/photo_key_store.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';

import '../../support/nutrition_fixtures.dart';
import '../../support/plan_fixtures.dart';

void main() {
  late Directory dir;
  var now = DateTime(2026, 12, 18, 9, 30);

  setUp(() async {
    now = DateTime(2026, 12, 18, 9, 30);
    dir = await Directory.systemTemp.createTemp('forma_nutrition_');
  });
  tearDown(() => dir.delete(recursive: true));

  Future<ProviderContainer> start() async {
    final storage = AppStorage(
      dir,
      photosDirectory: Directory('${dir.path}/photos'),
      photoKeys: InMemoryPhotoKeyStore(),
    );
    final container = ProviderContainer(
      overrides: [...await storage.load(), clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);
    return container;
  }

  File file(String name) => File('${dir.path}${Platform.pathSeparator}$name.json');

  final settings = designNutrition();
  final today = DateTime(2026, 12, 18);

  test('codec: datele și jurnalul trec prin JSON fără pierderi', () {
    final body = settings.body;
    final decoded = NutritionSettingsCodec.decode(
      jsonDecode(jsonEncode(NutritionSettingsCodec.encode(settings))) as Map<String, Object?>,
    );
    expect(decoded.body, body);
    expect(decoded.goal, settings.goal);
    expect(decoded.enabled, isTrue);
    expect(decoded.updatedAt.isAtSameMomentAs(settings.updatedAt), isTrue);

    final encoded = jsonEncode(NutritionJournalCodec.encode(designJournal()));
    final journal = NutritionJournalCodec.decode(jsonDecode(encoded) as Map<String, Object?>);
    expect(jsonEncode(NutritionJournalCodec.encode(journal)), encoded);
    expect(journal.dayOf(today).total, designJournal().dayOf(today).total);
  });

  test('prima pornire: nutriția e oprită și nimic nu e scris pe disc', () async {
    final c = await start();
    expect(c.read(nutritionSettingsProvider), isNull);
    expect(c.read(nutritionEnabledProvider), isFalse);
    expect(c.read(nutritionTargetProvider), isNull);
    expect(file('nutrition').existsSync(), isFalse);
  });

  test('datele, ținta și jurnalul se citesc la pornirea următoare', () async {
    final first = await start();
    await first.read(savedPlanProvider.notifier).save(designSavedPlan());
    await first.read(nutritionSettingsProvider.notifier).save(body: settings.body, goal: NutritionGoal.lose);
    await first
        .read(nutritionJournalProvider.notifier)
        .add(day: now, food: designFoods.byId('avocado')!, meal: Meal.lunch, unit: FoodUnit.piece, amount: 0.5);

    final c = await start();
    expect(c.read(nutritionEnabledProvider), isTrue);
    expect(c.read(workoutsPerWeekProvider), 3);
    expect(c.read(nutritionTargetProvider)?.kcal, 2090);
    final entry = c.read(nutritionJournalProvider).dayOf(today).entries.single;
    expect((entry.grams, entry.kcal, entry.meal), (100, 160, Meal.lunch));
    expect(c.read(nutritionJournalProvider).dayOf(today).target?.kcal, 2090);
  });

  test('comutatorul oprește ținta, dar păstrează datele și jurnalul', () async {
    final c = await start();
    await c.read(nutritionSettingsProvider.notifier).save(body: settings.body, goal: NutritionGoal.maintain);
    await c.read(nutritionJournalProvider.notifier).mergeDays(designJournal().days.values.toList());
    await c.read(nutritionSettingsProvider.notifier).setEnabled(false);
    expect(c.read(nutritionEnabledProvider), isFalse);
    expect(c.read(nutritionTargetProvider), isNull);

    final again = await start();
    expect(again.read(nutritionEnabledProvider), isFalse);
    expect(again.read(nutritionSettingsProvider)?.body, settings.body);
    expect(again.read(nutritionJournalProvider).dayOf(today).entries, hasLength(6));
  });

  test('un fișier stricat: nutriția oprită, copia păstrată, fără mesajul despre plan', () async {
    await file('nutrition').writeAsString('{"schemaVersion": 1, "data": {');
    final c = await start();
    expect(c.read(nutritionSettingsProvider), isNull);
    expect(c.read(initialDataLossProvider), isFalse);
    expect(dir.listSync().whereType<File>().where((f) => f.path.contains('nutrition')), isNotEmpty);
  });

  test('date în afara limitelor în fișier: nu se calculează nicio țintă', () async {
    final data = NutritionSettingsCodec.encode(settings);
    (data['body']! as Map<String, Object?>)['weightKg'] = 12;
    await file('nutrition').writeAsString(jsonEncode({'schemaVersion': 1, 'data': data}));
    final c = await start();
    expect(c.read(nutritionSettingsProvider), isNull);
  });

  test('ștergerea scoate datele din memorie și de pe disc, și cu o scriere încă pornită', () async {
    final c = await start();
    await c.read(nutritionSettingsProvider.notifier).save(body: settings.body, goal: NutritionGoal.maintain);
    final write = c.read(nutritionJournalProvider.notifier).mergeDays(designJournal().days.values.toList());
    await c.read(clearNutritionProvider)();
    await write;
    expect(c.read(nutritionSettingsProvider), isNull);
    expect(c.read(nutritionJournalProvider).isEmpty, isTrue);
    expect(file('nutrition').existsSync(), isFalse);
    expect(file('nutrition_journal').existsSync(), isFalse);
  });

  test('o zi trecută își păstrează ținta; ziua de azi o ia pe cea nouă', () async {
    final c = await start();
    final journal = c.read(nutritionJournalProvider.notifier);
    final banana = designFoods.byId('banana')!;
    Future<void> eat(DateTime day) =>
        journal.add(day: day, food: banana, meal: Meal.snacks, unit: FoodUnit.piece, amount: 1);

    await c.read(nutritionSettingsProvider.notifier).save(body: settings.body, goal: NutritionGoal.maintain);
    final maintain = c.read(nutritionTargetProvider)!.kcal;
    await eat(now);

    now = DateTime(2026, 12, 19, 9);
    c.read(currentDayProvider.notifier).refresh();
    await eat(now);
    await c.read(nutritionSettingsProvider.notifier).save(body: settings.body, goal: NutritionGoal.lose);
    final lose = c.read(nutritionTargetProvider)!.kcal;
    await eat(DateTime(2026, 12, 18));

    final days = c.read(nutritionJournalProvider);
    expect(lose, lessThan(maintain));
    expect(days.dayOf(DateTime(2026, 12, 18)).target?.kcal, maintain);
    expect(days.dayOf(DateTime(2026, 12, 19)).target?.kcal, lose);
  });

  test('editarea: altă cantitate recalculează caloriile, altă masă le păstrează', () async {
    final c = await start();
    final journal = c.read(nutritionJournalProvider.notifier);
    await journal.mergeDays(designJournal().days.values.toList());
    JournalEntry egg() => c.read(nutritionJournalProvider).dayOf(today).entries.first;

    now = DateTime(2026, 12, 18, 20);
    await journal.edit(day: today, entry: egg(), meal: Meal.breakfast, food: designFoods.byId('egg-boiled'), amount: 1);
    expect((egg().amount, egg().kcal), (1, 78));
    expect(egg().updatedAt, now);

    await journal.edit(day: today, entry: egg(), meal: Meal.dinner);
    expect((egg().meal, egg().kcal), (Meal.dinner, 78));

    final id = egg().id;
    await journal.remove(day: today, id: id);
    final day = c.read(nutritionJournalProvider).dayOf(today);
    expect(day.entries.any((e) => e.id == id), isFalse);
    expect(day.deleted, {id});
  });

  test('vârsta declarată la Comunitate sub 18 ani: doar Menținere, orice vârstă ar fi scrisă aici', () async {
    final c = await start();
    await c.read(nutritionSettingsProvider.notifier).save(body: settings.body, goal: NutritionGoal.lose);
    expect(c.read(nutritionTargetProvider)?.goal, NutritionGoal.lose);

    final young = ProviderContainer(
      overrides: [
        initialNutritionSettingsProvider.overrideWithValue(designNutrition(goal: NutritionGoal.lose)),
        initialCommunitySettingsProvider.overrideWithValue(const CommunitySettings(age: AgeAnswer.from16to17)),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(young.dispose);
    final target = young.read(nutritionTargetProvider)!;
    expect(target.goal, NutritionGoal.maintain);
    expect(target.restriction, GoalRestriction.ageCategory);
    expect(target.movedToMaintenance, isTrue);
  });
}
