import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ecranul protejat: pe Android, fără capturi de ecran și fără imagine în lista aplicațiilor
/// recente (`FLAG_SECURE`). Pe iOS capturile nu pot fi blocate: nu face nimic.
abstract interface class SecureScreen {
  Future<void> enable();
  Future<void> disable();
}

/// `FLAG_SECURE` prin canalul din `MainActivity.kt`.
class PlatformSecureScreen implements SecureScreen {
  const PlatformSecureScreen();

  static const MethodChannel channel = MethodChannel('forma/secure_screen');

  @override
  Future<void> enable() => _call('enable');

  @override
  Future<void> disable() => _call('disable');

  static Future<void> _call(String method) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await channel.invokeMethod<void>(method);
    } on Object catch (error, stack) {
      // Fără protecție ecranul merge mai departe; eroarea doar se raportează.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'forma',
          context: ErrorDescription('ecranul protejat'),
        ),
      );
    }
  }
}

final secureScreenProvider = Provider<SecureScreen>((ref) => const PlatformSecureScreen());

/// Câte ecrane protejate sunt deschise (Comparatorul și captura de deasupra lui): protecția
/// pornește la primul și se oprește abia după ultimul.
class SecureScreenCounter {
  SecureScreenCounter(this._screen);

  final SecureScreen _screen;
  int _open = 0;

  bool get active => _open > 0;

  void acquire() {
    if (_open++ == 0) unawaited(_screen.enable());
  }

  void release() {
    assert(_open > 0, 'release fără acquire');
    if (_open == 0) return;
    if (--_open == 0) unawaited(_screen.disable());
  }
}

final secureScreenCounterProvider = Provider<SecureScreenCounter>(
  (ref) => SecureScreenCounter(ref.watch(secureScreenProvider)),
);

/// Protejează ecranul cât timp [child] e în arbore (Comparator, captura pozelor corpului).
class SecureContent extends ConsumerStatefulWidget {
  const SecureContent({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SecureContent> createState() => _SecureContentState();
}

class _SecureContentState extends ConsumerState<SecureContent> {
  late final SecureScreenCounter _counter = ref.read(secureScreenCounterProvider);

  @override
  void initState() {
    super.initState();
    _counter.acquire();
  }

  @override
  void dispose() {
    _counter.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
