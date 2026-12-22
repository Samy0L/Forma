import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/app_storage.dart';
import 'core/backend/backend.dart';
import 'core/device/installed_version.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datele salvate se citesc înainte de primul ecran: ruta de pornire depinde de ele.
  final storage = await AppStorage.open();
  // Serverul e opțional: fără `--dart-define-from-file=env/<mediu>.json`, totul rămâne pe telefon.
  final backend = await Backend.start(BackendSetup.fromEnvironment(allowLocal: kDebugMode));
  final version = await InstalledVersion.read();
  runApp(
    ProviderScope(
      overrides: [
        ...await storage.load(),
        ...backend,
        installedVersionProvider.overrideWithValue(version),
      ],
      child: const FormaApp(),
    ),
  );
}
