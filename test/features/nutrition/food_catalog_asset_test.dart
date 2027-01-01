import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/nutrition/data/food_catalog_source.dart';
import 'package:forma/features/nutrition/domain/food.dart';

/// Setul de alimente din aplicație, așa cum l-a scris `tool/foods/build_foods.py`. Scriptul verifică
/// valorile față de USDA; aici se verifică fișierul pe care îl citește aplicația.
void main() {
  final file = File(foodCatalogAsset);
  // Setul se construiește din fișierele USDA, care se descarcă de mână (README › „Alimentele”).
  final skip = file.existsSync() ? null : '$foodCatalogAsset nu e construit încă';

  test('setul de alimente: citit de aplicație, cu id-uri, nume și unități bune', () {
    final foods = FoodCatalogFormat.parse(file.readAsStringSync()).foods;
    expect(foods.length, greaterThanOrEqualTo(200));
    expect(foods.map((f) => f.id).toSet(), hasLength(foods.length));
    expect(foods.where((f) => f.common).length, inInclusiveRange(8, 40));
    for (final locale in ['ro', 'en']) {
      final names = [for (final f in foods) '${f.name.of(locale)}; ${f.detail?.of(locale)}'.toLowerCase()];
      expect(names.toSet(), hasLength(names.length), reason: locale);
    }
    for (final f in foods) {
      expect(f.name.ro.isNotEmpty && f.name.en.isNotEmpty, isTrue, reason: f.id);
      expect(f.per100g.kcal, inInclusiveRange(0, 902), reason: f.id);
      expect(f.per100g.protein + f.per100g.fat + f.per100g.carbs, lessThanOrEqualTo(101), reason: f.id);
      expect(f.units.toSet(), hasLength(f.units.length), reason: f.id);
      expect(f.units, contains(f.listedPer), reason: f.id);
      for (final p in f.portions) {
        expect(p.grams * p.unit.step, inExclusiveRange(0, Food.maxGrams), reason: f.id);
      }
    }
  }, skip: skip);
}
