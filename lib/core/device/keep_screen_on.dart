import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Ține ecranul aprins (doar cât e deschis antrenamentul ghidat).
abstract interface class KeepScreenOn {
  Future<void> enable();
  Future<void> disable();
}

/// Implementarea cu `wakelock_plus`. O eroare a platformei nu oprește antrenamentul:
/// e doar raportată, iar ecranul se stinge ca de obicei.
class WakelockKeepScreenOn implements KeepScreenOn {
  const WakelockKeepScreenOn();

  @override
  Future<void> enable() => _guard(WakelockPlus.enable);

  @override
  Future<void> disable() => _guard(WakelockPlus.disable);

  static Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('ecranul aprins')),
      );
    }
  }
}

final keepScreenOnProvider = Provider<KeepScreenOn>((ref) => const WakelockKeepScreenOn());
