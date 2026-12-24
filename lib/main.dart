import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/app_storage.dart';
import 'core/backend/backend.dart';
import 'core/device/installed_version.dart';
import 'features/calendar/data/calendar_gateway.dart';
import 'features/calendar/data/device_calendar_plus_gateway.dart';
import 'features/telemetry/data/device_telemetry_files.dart';
import 'features/telemetry/data/posthog_analytics_client.dart';
import 'features/telemetry/data/sentry_crash_reporter.dart';
import 'features/telemetry/domain/telemetry_setup.dart';
import 'features/telemetry/presentation/telemetry_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Versiunea instalată e o întrebare la sistem (pe Android ~0,2 s, cât restul pornirii la un loc):
  // pornește prima și se citește în paralel cu datele și serverul. E gata tot înainte de primul ecran.
  final installedVersion = InstalledVersion.read();
  // Datele salvate se citesc înainte de primul ecran: ruta de pornire depinde de ele.
  final storage = await AppStorage.open();
  // Serverul e opțional: fără `--dart-define-from-file=env/<mediu>.json`, totul rămâne pe telefon.
  final backend = await Backend.start(BackendSetup.fromEnvironment(allowLocal: kDebugMode));
  final saved = await storage.load();
  final version = await installedVersion;
  // Statistici și rapoarte de erori: doar cu chei din UE și doar după acord (pornesc din FormaApp).
  final telemetry = TelemetrySetup.fromEnvironment();
  if (kDebugMode && telemetry.problems.isNotEmpty) {
    debugPrint('Telemetria e oprită: ${telemetry.problems.map((p) => p.name).join(', ')}');
  }
  runApp(
    ProviderScope(
      overrides: [
        ...saved,
        ...backend,
        installedVersionProvider.overrideWithValue(version),
        // Calendarul telefonului; accesul se cere doar când utilizatorul pornește sincronizarea.
        calendarGatewayProvider.overrideWithValue(DeviceCalendarPlusGateway()),
        telemetrySetupProvider.overrideWithValue(telemetry),
        // Ștergerea id-urilor rămase merge și fără chei (fără rețea), de exemplu după un build cu chei.
        telemetryFilesProvider.overrideWithValue(DeviceTelemetryFiles()),
        telemetryMemoryStoreProvider.overrideWithValue(FileTelemetryMemoryStore()),
        if (telemetry.isConfigured) ...[
          analyticsClientProvider.overrideWithValue(PostHogAnalyticsClient()),
          crashReporterProvider.overrideWithValue(SentryCrashReporter()),
        ],
      ],
      child: const FormaApp(),
    ),
  );
}
