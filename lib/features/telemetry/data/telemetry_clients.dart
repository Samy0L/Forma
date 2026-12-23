import '../domain/telemetry_setup.dart';

/// Statisticile (PostHog). Implementarea reală e [PostHogAnalyticsClient]; testele folosesc
/// [RecordingAnalyticsClient], ca nimic să nu plece în rețea.
abstract interface class AnalyticsClient {
  /// Pornește SDK-ul. Cu [freshIdentity], id-ul anonim se înlocuiește înainte de primul eveniment.
  Future<void> start(PostHogTarget target, {required bool freshIdentity});

  Future<void> capture(String event, Map<String, Object> properties);

  /// Oprește trimiterea, șterge id-ul anonim și închide SDK-ul.
  Future<void> stop();
}

/// Rapoartele de erori (Sentry). Implementarea reală e [SentryCrashReporter].
abstract interface class CrashReporter {
  Future<void> start(SentryTarget target, {required String environment});

  Future<void> stop();
}

/// Fișierele SDK-urilor de pe telefon (id-ul de instalare Sentry, cozile de evenimente și
/// rapoartele salvate fără internet). Se șterg când telemetria se oprește.
abstract interface class TelemetryFiles {
  Future<void> wipe();
}

/// Ce ține minte telefonul între porniri: dacă telemetria a fost pornită data trecută și dacă
/// id-urile trebuie înlocuite la următoarea pornire.
class TelemetryMemory {
  const TelemetryMemory({this.wasOn = false, this.resetPending = false});

  final bool wasOn;
  final bool resetPending;

  TelemetryMemory copyWith({bool? wasOn, bool? resetPending}) =>
      TelemetryMemory(wasOn: wasOn ?? this.wasOn, resetPending: resetPending ?? this.resetPending);
}

abstract interface class TelemetryMemoryStore {
  Future<TelemetryMemory> read();

  Future<void> write(TelemetryMemory memory);
}

/// Pentru teste și pentru aplicația fără chei: doar înregistrează apelurile.
class RecordingAnalyticsClient implements AnalyticsClient {
  final List<String> calls = [];
  final List<(String, Map<String, Object>)> events = [];
  bool running = false;

  @override
  Future<void> start(PostHogTarget target, {required bool freshIdentity}) async {
    running = true;
    calls.add(freshIdentity ? 'start(fresh)' : 'start');
  }

  @override
  Future<void> capture(String event, Map<String, Object> properties) async {
    if (!running) throw StateError('capture fără start');
    events.add((event, properties));
  }

  @override
  Future<void> stop() async {
    running = false;
    calls.add('stop');
  }
}

class RecordingCrashReporter implements CrashReporter {
  final List<String> calls = [];
  bool running = false;

  @override
  Future<void> start(SentryTarget target, {required String environment}) async {
    running = true;
    calls.add('start($environment)');
  }

  @override
  Future<void> stop() async {
    running = false;
    calls.add('stop');
  }
}

class RecordingTelemetryFiles implements TelemetryFiles {
  int wipes = 0;

  @override
  Future<void> wipe() async => wipes++;
}

class InMemoryTelemetryMemoryStore implements TelemetryMemoryStore {
  InMemoryTelemetryMemoryStore([this.memory = const TelemetryMemory()]);

  TelemetryMemory memory;

  @override
  Future<TelemetryMemory> read() async => memory;

  @override
  Future<void> write(TelemetryMemory memory) async => this.memory = memory;
}
