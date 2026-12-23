import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'telemetry_clients.dart';

/// Fișierele SDK-urilor pe telefon, șterse când telemetria se oprește:
/// - Sentry: id-ul de instalare (`INSTALLATION`, folosit la sesiuni și ca utilizator anonim) și
///   rapoartele salvate fără internet;
/// - PostHog: cozile de evenimente.
///
/// Căile sunt cele ale SDK-urilor native: pe Android `files/INSTALLATION`, `cache/sentry`,
/// `cache/posthog-disk-queue`; pe iOS echivalentele din `Library/Caches` (de verificat pe iPhone, în
/// TODO.md). Un fișier care lipsește se ignoră.
class DeviceTelemetryFiles implements TelemetryFiles {
  @override
  Future<void> wipe() async {
    final support = await getApplicationSupportDirectory();
    final cache = await getTemporaryDirectory();
    final targets = <FileSystemEntity>[
      File('${support.path}/INSTALLATION'),
      File('${cache.path}/INSTALLATION'),
      Directory('${cache.path}/sentry'),
      Directory('${cache.path}/io.sentry'),
      Directory('${cache.path}/posthog-disk-queue'),
      Directory('${cache.path}/posthog-disk-replay-queue'),
      Directory('${cache.path}/posthog-disk-logs-queue'),
    ];
    for (final target in targets) {
      try {
        if (await target.exists()) await target.delete(recursive: true);
      } on FileSystemException {
        // Mai încercăm la următoarea oprire.
      }
    }
  }
}

/// [TelemetryMemory] într-un fișier mic din folderul aplicației.
class FileTelemetryMemoryStore implements TelemetryMemoryStore {
  FileTelemetryMemoryStore([this._file]);

  File? _file;

  Future<File> _target() async =>
      _file ??= File('${(await getApplicationSupportDirectory()).path}/telemetry_state.json');

  @override
  Future<TelemetryMemory> read() async {
    try {
      final file = await _target();
      if (!await file.exists()) return const TelemetryMemory();
      final json = jsonDecode(await file.readAsString());
      if (json is! Map) return const TelemetryMemory();
      return TelemetryMemory(wasOn: json['was_on'] == true, resetPending: json['reset_pending'] == true);
    } on Object {
      // Un fișier stricat: ca la prima pornire, dar cu id-uri noi, din prudență.
      return const TelemetryMemory(resetPending: true);
    }
  }

  @override
  Future<void> write(TelemetryMemory memory) async {
    final file = await _target();
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode({'was_on': memory.wasOn, 'reset_pending': memory.resetPending}), flush: true);
    await temp.rename(file.path);
  }
}
