import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/store_link.dart';

/// Ce cere serverul de la aplicație pe o platformă.
class AppRequirement {
  const AppRequirement({this.minimum, this.store});

  /// Versiunea minimă, de ex. „1.3.0”; `null` = fără minim.
  final String? minimum;

  /// Pagina aplicației din magazin, validată ([StoreLink]); `null` = încă nepublicată.
  final Uri? store;
}

/// Versiunea minimă a aplicației (din panoul de administrare) și linkul spre magazin.
abstract interface class AppRequirementsRepository {
  /// Pentru [platform] (`android` / `ios`).
  Future<AppRequirement> requirement(String platform);
}

/// `public.app_requirements()`: `{android, ios, android_store, ios_store}`, fiecare valoare sau null.
/// Merge și fără cont.
class SupabaseAppRequirementsRepository implements AppRequirementsRepository {
  SupabaseAppRequirementsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AppRequirement> requirement(String platform) async {
    final data = await _client.rpc<Object?>('app_requirements');
    return data is Map ? parse(data.cast<String, Object?>(), platform) : const AppRequirement();
  }

  static AppRequirement parse(Map<String, Object?> data, String platform) => AppRequirement(
    minimum: switch (data[platform]) {
      final String version when version.trim().isNotEmpty => version.trim(),
      _ => null,
    },
    store: StoreLink.parse(data['${platform}_store'], platform),
  );
}

/// În memorie (teste): versiunea minimă și linkul date; [fail] simulează lipsa internetului.
class InMemoryAppRequirementsRepository implements AppRequirementsRepository {
  InMemoryAppRequirementsRepository({this.android, this.ios, this.androidStore, this.iosStore, this.fail = false});

  String? android;
  String? ios;
  String? androidStore;
  String? iosStore;
  bool fail;
  int calls = 0;

  @override
  Future<AppRequirement> requirement(String platform) async {
    calls++;
    if (fail) throw Exception('offline');
    return SupabaseAppRequirementsRepository.parse({
      'android': android,
      'ios': ios,
      'android_store': androidStore,
      'ios_store': iosStore,
    }, platform);
  }
}
