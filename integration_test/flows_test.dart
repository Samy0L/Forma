import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/app/system_back_test.dart' as system_back;
import '../test/features/nutrition/food_catalog_bundle_test.dart' as food_catalog;
import '../test/features/nutrition/nutrition_screens_test.dart' as nutrition;
import '../test/features/onboarding/equipment_detail_test.dart' as equipment_detail;
import '../test/features/onboarding/onboarding_flow_test.dart' as onboarding;
import '../test/features/plan/bench_station_exercises_test.dart' as bench_exercises;
import '../test/features/stage4_flow_test.dart' as stage4;
import '../test/features/stage5_flow_test.dart' as stage5;
import '../test/features/sync/two_plans_test.dart' as two_plans;
import '../test/features/today/today_skip_undo_test.dart' as skip_undo;

/// Testele de flux din `test/`, rulate pe telefon sau emulator (Etapa 10B), ca să prindă ce nu se
/// vede pe mașina de test: codul compilat AOT (profile / release), fonturile din aplicație,
/// motorul grafic al telefonului. Serviciile rămân cele false din teste (fără server, fără cameră).
///
/// `flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/flows_test.dart`
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Pe telefon, `enterText` scrie în câmpuri doar cu tastatura simulată înregistrată; binding-ul de
  // integrare n-o înregistrează (`registerTestTextInput` e fals), ca să lase tastatura reală.
  setUp(binding.testTextInput.register);
  tearDown(binding.testTextInput.unregister);
  group('chestionarul', onboarding.main);
  group('imaginea aparatului', equipment_detail.flows);
  group('exercițiile băncilor noi', bench_exercises.main);
  group('Etapa 4', stage4.main);
  group('Etapa 5', stage5.main);
  group('Înapoi între file', system_back.main);
  group('Anulează după Sari peste', skip_undo.main);
  group('Ai două planuri', two_plans.main);
  group('Setul de alimente', food_catalog.main);
  group('Nutriția', nutrition.main);
}
