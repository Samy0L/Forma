import 'package:supabase_flutter/supabase_flutter.dart';

/// Versiunea minimă a aplicației, stabilită din panoul de administrare.
abstract interface class AppRequirementsRepository {
  /// Versiunea minimă pentru [platform] (`android` / `ios`), de ex. „1.3.0”; `null` = fără minim.
  Future<String?> minimumVersion(String platform);
}

/// `public.app_requirements()`: `{android, ios}`, fiecare versiunea minimă sau null. Merge și fără cont.
class SupabaseAppRequirementsRepository implements AppRequirementsRepository {
  SupabaseAppRequirementsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String?> minimumVersion(String platform) async {
    final data = await _client.rpc<Object?>('app_requirements');
    return data is Map ? parse(data.cast<String, Object?>(), platform) : null;
  }

  static String? parse(Map<String, Object?> data, String platform) => switch (data[platform]) {
    final String version when version.trim().isNotEmpty => version.trim(),
    _ => null,
  };
}

/// În memorie (teste): versiunea minimă dată; [fail] simulează lipsa internetului.
class InMemoryAppRequirementsRepository implements AppRequirementsRepository {
  InMemoryAppRequirementsRepository({this.android, this.ios, this.fail = false});

  String? android;
  String? ios;
  bool fail;
  int calls = 0;

  @override
  Future<String?> minimumVersion(String platform) async {
    calls++;
    if (fail) throw Exception('offline');
    return platform == 'ios' ? ios : android;
  }
}
