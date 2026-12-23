import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_config.dart';
import 'secure_session_storage.dart';

export 'backend_config.dart';

/// Clientul serverului, sau `null` când aplicația merge doar pe telefon (fără configurare,
/// configurare greșită, teste). Codul care îl folosește trebuie să meargă și cu `null`.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

/// Pornirea legăturii cu serverul, înainte de primul ecran.
abstract final class Backend {
  /// Pornește clientul pentru [setup] și întoarce override-urile pentru `ProviderScope`.
  ///
  /// Nu face cereri în rețea: doar citește din seif sesiunea salvată (reîmprospătarea ei
  /// se face în fundal). Orice eroare lasă aplicația să pornească fără server.
  static Future<List<Override>> start(BackendSetup setup, {SecretStore? secrets}) async {
    switch (setup) {
      case BackendOff():
        return const [];
      case BackendRejected(:final problem):
        final message = 'Forma: configurarea serverului e greșită ($problem); aplicația merge fără server.';
        // În debug oprim pornirea, ca greșeala să fie văzută; în release aplicația merge mai departe.
        if (kDebugMode) throw StateError(message);
        debugPrint(message);
        return const [];
      case BackendReady():
        try {
          final client = await _initialize(setup, secrets ?? KeychainSecretStore());
          return [supabaseClientProvider.overrideWithValue(client)];
        } on Object catch (error) {
          debugPrint('Forma: serverul nu a putut fi pornit: $error');
          return const [];
        }
    }
  }

  static Future<SupabaseClient> _initialize(BackendReady setup, SecretStore secrets) async {
    final supabase = await Supabase.initialize(
      url: setup.url.toString(),
      publishableKey: setup.publishableKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: SecureSessionStorage(secrets),
        pkceAsyncStorage: SecurePkceStorage(secrets),
        // Linkurile din emailuri (confirmare, parolă uitată) deschid aplicația prin
        // forma://auth-callback (PKCE: codul din link se schimbă pe sesiune doar pe acest telefon).
        detectSessionInUri: true,
      ),
      debug: false,
    );
    return supabase.client;
  }
}
