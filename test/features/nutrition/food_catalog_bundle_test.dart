import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/nutrition/data/food_catalog_source.dart';
import 'package:forma/features/nutrition/domain/food.dart';

/// Setul de alimente citit din aplicația împachetată (și pe telefon, din `integration_test/`), nu din
/// fișierul proiectului.
void main() {
  testWidgets('setul de alimente se încarcă din aplicație', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final catalog = (await tester.runAsync(() => container.read(foodCatalogProvider.future)))!;
    expect(catalog.foods.length, greaterThanOrEqualTo(200));
    final egg = catalog.byId('egg-boiled')!;
    expect((egg.per100g.kcal, egg.gramsOf(FoodUnit.piece, 1)), (155, 50));
  });
}
