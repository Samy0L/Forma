import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/app_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datele salvate se citesc înainte de primul ecran: ruta de pornire depinde de ele.
  final storage = await AppStorage.open();
  runApp(ProviderScope(overrides: await storage.load(), child: const FormaApp()));
}
