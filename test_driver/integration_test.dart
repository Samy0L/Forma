import 'package:integration_test/integration_test_driver.dart';

/// Pornește testele din `integration_test/` pe telefon sau emulator:
/// `flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/flows_test.dart`
Future<void> main() => integrationDriver();
