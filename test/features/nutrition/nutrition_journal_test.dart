import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/nutrition/domain/food.dart';
import 'package:forma/features/nutrition/domain/food_search.dart';
import 'package:forma/features/nutrition/domain/nutrition_journal.dart';

import '../../support/nutrition_fixtures.dart';

void main() {
  final day = DateTime(2026, 12, 18);
  final avocado = designFoods.byId('avocado')!;

  group('cantitatea', () {
    test('jumătate de avocado: 100 g, cu valorile la 100 g', () {
      expect(avocado.gramsOf(FoodUnit.piece, 0.5), 100);
      expect(avocado.nutrientsFor(100), avocado.per100g);
    });

    test('bucata merge din ½ în ½, gramele din 10 în 10, fără să coboare sub un pas', () {
      expect(avocado.stepFrom(FoodUnit.piece, 1, up: true), 1.5);
      expect(avocado.stepFrom(FoodUnit.piece, 1, up: false), 0.5);
      expect(avocado.stepFrom(FoodUnit.piece, 0.5, up: false), isNull);
      expect(avocado.stepFrom(FoodUnit.gram, 100, up: true), 110);
      // Gramele scrise de mână trec pe zecea vecină.
      expect(avocado.stepFrom(FoodUnit.gram, 247, up: true), 250);
      expect(avocado.stepFrom(FoodUnit.gram, 247, up: false), 240);
      expect(avocado.stepFrom(FoodUnit.gram, 15, up: false), 10);
      expect(avocado.stepFrom(FoodUnit.gram, 5, up: false), isNull);
      expect(avocado.stepFrom(FoodUnit.gram, 1995, up: true), 2000);
      expect(avocado.stepFrom(FoodUnit.gram, 20, up: false), 10);
      expect(avocado.stepFrom(FoodUnit.gram, 10, up: false), isNull);
    });

    test('felia și lingura merg din 1 în 1', () {
      final bread = designFoods.byId('bread-whole-wheat')!;
      expect(bread.stepFrom(FoodUnit.slice, 1, up: true), 2);
      expect(bread.stepFrom(FoodUnit.slice, 1, up: false), isNull);
    });

    test('cel mult 2 000 g într-o intrare', () {
      expect(avocado.stepFrom(FoodUnit.gram, 2000, up: true), isNull);
      expect(avocado.stepFrom(FoodUnit.piece, 10, up: true), isNull);
      expect(avocado.stepFrom(FoodUnit.piece, 9.5, up: true), 10);
    });

    test('unitățile: cele ușoare, apoi gramele; un aliment fără ele are doar grame', () {
      expect(avocado.units, [FoodUnit.piece, FoodUnit.gram]);
      expect(designFoods.byId('guacamole')!.units, [FoodUnit.gram]);
    });
  });

  test('gramele scrise de mână: un număr întreg între 1 și 2 000', () {
    expect(['1', '247', ' 30 ', '2000'].map(Food.parseGrams), [1, 247, 30, 2000]);
    expect(['', '0', '2001', '1,5', '-5', 'abc'].map(Food.parseGrams), everyElement(isNull));
  });

  test('după o ștergere rămân doar alimentele și ținta scrise după ea', () {
    final before = DateTime(2026, 12, 18, 9);
    final moment = DateTime(2026, 12, 18, 10);
    final later = DateTime(2026, 12, 18, 11);
    DayTarget target(DateTime at) => DayTarget(kcal: 2460, protein: 125, fat: 74, carbs: 324, savedAt: at);
    final journal = NutritionJournal.empty
        .withDay(NutritionDay(date: DateTime(2026, 12, 17), entries: designJournal().days.values.single.entries))
        .withDay(
          NutritionDay(
            date: day,
            entries: [
              foodEntry('banana', Meal.snacks, FoodUnit.piece, 1, id: 'veche', at: before),
              foodEntry('banana', Meal.snacks, FoodUnit.piece, 2, id: 'noua', at: later),
            ],
            target: target(before),
          ),
        );
    final kept = journal.after(moment);
    expect(kept.days.keys, [day]);
    expect(kept.dayOf(day).entries.map((e) => e.id), ['noua']);
    expect(kept.dayOf(day).target, isNull);
    expect(journal.withDay(journal.dayOf(day).withTarget(target(later))).after(moment).dayOf(day).target, isNotNull);
    expect(designJournal().after(later).isEmpty, isTrue);
  });

  group('ziua', () {
    test('totalul e suma rândurilor, iar fiecare masă are suma ei', () {
      final today = designJournal().dayOf(day);
      expect(today.kcalOf(Meal.breakfast), 155 + 141 + 112);
      expect(today.kcalOf(Meal.lunch), 248 + 260);
      expect(today.kcalOf(Meal.dinner), 0);
      expect(today.total.kcal, today.entries.fold<int>(0, (sum, e) => sum + e.kcal));
    });

    test('o intrare schimbată rămâne pe locul ei', () {
      final before = designJournal().dayOf(day);
      final changed = foodEntry('egg-boiled', Meal.breakfast, FoodUnit.piece, 3);
      final after = before.withEntry(changed);
      expect(after.entries.length, before.entries.length);
      expect(after.entries.first.amount, 3);
    });

    test('o zi fără nimic scris e goală', () {
      final empty = designJournal().dayOf(DateTime(2026, 12, 1, 14));
      expect(empty.date, DateTime(2026, 12, 1));
      expect(empty.entries, isEmpty);
      expect(empty.total, Nutrients.zero);
    });
  });

  group('unirea a două telefoane', () {
    final egg = foodEntry('egg-boiled', Meal.breakfast, FoodUnit.piece, 2, at: DateTime(2026, 12, 18, 8));
    final rice = foodEntry('rice-white-boiled', Meal.lunch, FoodUnit.gram, 200, at: DateTime(2026, 12, 18, 13));

    test('intrările se adună, în ordinea adăugării, indiferent de ordinea telefoanelor', () {
      final a = NutritionDay(date: day, entries: [rice]);
      final b = NutritionDay(date: day, entries: [egg]);
      for (final merged in [NutritionDay.merge(a, b), NutritionDay.merge(b, a)]) {
        expect([for (final e in merged.entries) e.id], [egg.id, rice.id]);
      }
    });

    test('o intrare ștearsă pe un telefon nu revine de pe celălalt', () {
      final a = NutritionDay(date: day, entries: [egg, rice]).without(egg.id);
      final b = NutritionDay(date: day, entries: [egg, rice]);
      for (final merged in [NutritionDay.merge(a, b), NutritionDay.merge(b, a)]) {
        expect([for (final e in merged.entries) e.id], [rice.id]);
        expect(merged.deleted, {egg.id});
      }
    });

    test('aceeași intrare schimbată pe ambele: câștigă schimbarea cea mai nouă', () {
      final older = foodEntry('egg-boiled', Meal.breakfast, FoodUnit.piece, 1, updatedAt: DateTime(2026, 12, 18, 10));
      final newer = foodEntry('egg-boiled', Meal.breakfast, FoodUnit.piece, 3, updatedAt: DateTime(2026, 12, 18, 11));
      final a = NutritionDay(date: day, entries: [older]);
      final b = NutritionDay(date: day, entries: [newer]);
      expect(NutritionDay.merge(a, b).entries.single.amount, 3);
      expect(NutritionDay.merge(b, a).entries.single.amount, 3);
    });

    test('ținta zilei: cea salvată ultima', () {
      DayTarget target(int kcal, int hour) =>
          DayTarget(kcal: kcal, protein: 1, fat: 1, carbs: 1, savedAt: DateTime(2026, 12, 18, hour));
      final a = NutritionDay(date: day, target: target(2000, 9));
      final b = NutritionDay(date: day, target: target(2100, 10));
      expect(NutritionDay.merge(a, b).target?.kcal, 2100);
      expect(NutritionDay.merge(b, a).target?.kcal, 2100);
      expect(NutritionDay.merge(a, NutritionDay(date: day)).target?.kcal, 2000);
    });
  });

  test('masa propusă după oră', () {
    Meal at(int hour) => Meal.suggestedAt(DateTime(2026, 12, 18, hour));
    expect([at(4), at(8), at(10)], everyElement(Meal.breakfast));
    expect([at(11), at(15)], everyElement(Meal.lunch));
    expect([at(16), at(17), at(23), at(2)], everyElement(Meal.snacks));
    expect([at(18), at(22)], everyElement(Meal.dinner));
  });

  group('căutarea', () {
    List<String> ids(String query, {Map<String, FoodUse> uses = const {}}) => [
      for (final f in FoodSearch.search(designFoods, query, uses: uses)) f.id,
    ];

    test('„avocado”: numele exact, apoi celelalte nume potrivite (ca în design)', () {
      expect(ids('avocado'), ['avocado', 'oil-avocado', 'guacamole']);
    });

    test('fără diacritice și majuscule, în română și engleză', () {
      expect(ids('paine'), ['bread-whole-wheat']);
      expect(ids('PÂINE'), ['bread-whole-wheat']);
      expect(ids('bread'), ['bread-whole-wheat']);
      expect(ids('orez fiert'), ['rice-white-boiled']);
      expect(ids('boiled'), ['egg-boiled', 'rice-white-boiled']);
    });

    test('ce nu există nu aduce nimic', () => expect(ids('xyz'), isEmpty));

    test('goală: cele folosite des sus, apoi cele obișnuite', () {
      final now = DateTime(2026, 12, 18);
      final list = ids('', uses: {'guacamole': (count: 1, last: now), 'banana': (count: 3, last: now)});
      expect(list.take(2), ['banana', 'guacamole']);
      expect(list, containsAll(['egg-boiled', 'rice-white-boiled']));
      expect(list, isNot(contains('avocado')));
    });

    test('un aliment folosit urcă și la căutare', () {
      final now = DateTime(2026, 12, 18);
      expect(ids('avocado', uses: {'guacamole': (count: 1, last: now)}).first, 'guacamole');
    });

    test('folosirile se numără din ultimele 30 de zile', () {
      final journal = NutritionJournal.empty
          .withDay(NutritionDay(date: day, entries: [foodEntry('banana', Meal.snacks, FoodUnit.piece, 1)]))
          .withDay(
            NutritionDay(
              date: DateTime(2026, 11, 1),
              entries: [foodEntry('avocado', Meal.snacks, FoodUnit.gram, 50, at: DateTime(2026, 11, 1))],
            ),
          );
      expect(FoodSearch.usesIn(journal, day).keys, ['banana']);
    });
  });
}
