import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../domain/app_version.dart';

/// Versiunea instalată, citită la pornire; `null` dacă nu se știe (teste, eroare).
/// Actualizarea forțată nu blochează niciodată o versiune necunoscută.
final installedVersionProvider = Provider<AppVersion?>((ref) => null);

abstract final class InstalledVersion {
  static Future<AppVersion?> read() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return AppVersion.tryParse(info.version, buildNumber: info.buildNumber);
    } on Object catch (error) {
      debugPrint('Forma: versiunea aplicației nu poate fi citită: $error');
      return null;
    }
  }
}
