import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/backend/backend_config.dart';
import 'admin_app.dart';
import 'data/admin_auth.dart';
import 'data/admin_repository.dart';
import 'presentation/admin_providers.dart';

/// Panoul de administrare: `flutter run -d chrome -t lib/admin/main.dart --dart-define-from-file=env/dev.json`
/// (vezi README, „Panoul de administrare, local”). Nu se publică nicăieri.
///
/// Primește doar cheia publică, ca aplicația: `BackendSetup.parse` refuză cheile secrete. Toate
/// acțiunile trec prin funcțiile de pe server, care cer rolul `admin` și sesiunea în doi pași.
/// Sesiunea stă doar în memorie (clientul Supabase simplu, fără `localStorage`): la reîncărcarea
/// paginii, adminul intră din nou, cu TOTP.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final setup = BackendSetup.fromEnvironment(allowLocal: kDebugMode);
  if (setup is! BackendReady) {
    debugPrint('Forma admin: configurarea serverului lipsește sau e greșită.');
    runApp(const ProviderScope(child: AdminApp(configured: false)));
    return;
  }
  final client = SupabaseClient(
    setup.url.toString(),
    setup.publishableKey,
    // Doar email + parolă: fără PKCE (n-ar avea unde păstra codul) și fără linkuri în URL.
    authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
  );
  runApp(
    ProviderScope(
      overrides: [
        adminAuthProvider.overrideWithValue(SupabaseAdminAuth(client)),
        adminRepositoryProvider.overrideWithValue(SupabaseAdminRepository(client)),
      ],
      child: const AdminApp(),
    ),
  );
}
