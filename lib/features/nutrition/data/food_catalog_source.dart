import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_read.dart';
import '../domain/food.dart';

/// Formatul fișierului `assets/data/foods.json`, scris de `tool/foods/build_foods.py`.
abstract final class FoodCatalogFormat {
  static const int version = 1;

  static FoodCatalog parse(String text) {
    final json = asObject(jsonDecode(text));
    if (json.integer('version') != version) throw const FormatException('foods.json are altă versiune');
    return FoodCatalog([for (final f in json.list('foods')) _food(asObject(f))]);
  }

  static Food _food(Map<String, Object?> json) => Food(
    id: json.string('id'),
    name: _text(json.list('name')),
    detail: json.containsKey('detail') ? _text(json.list('detail')) : null,
    aliases: [for (final a in json.listOrEmpty('aliases')) a! as String],
    per100g: Nutrients(
      kcal: json.number('kcal'),
      protein: json.number('protein'),
      fat: json.number('fat'),
      carbs: json.number('carbs'),
    ),
    portions: [
      for (final p in json.listOrEmpty('portions').map(asObject))
        FoodPortion(
          unit: p.enumValue('unit', FoodUnit.values),
          grams: p.number('grams'),
          note: p.containsKey('note') ? _text(p.list('note')) : null,
        ),
    ],
    common: json.containsKey('common') && json.boolean('common'),
    listedPer: json.enumOrNull('listedPer', FoodUnit.values) ?? FoodUnit.gram,
  );

  /// `["Avocado", "Avocado"]`: română, apoi engleză.
  static FoodText _text(List<Object?> pair) => FoodText(ro: pair[0]! as String, en: pair[1]! as String);
}

const String foodCatalogAsset = 'assets/data/foods.json';

/// Setul de bază din aplicație (merge fără internet), citit o dată, la prima deschidere a jurnalului.
final foodCatalogProvider = FutureProvider<FoodCatalog>(
  (ref) async => FoodCatalogFormat.parse(await rootBundle.loadString(foodCatalogAsset, cache: false)),
);
