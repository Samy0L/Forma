import 'package:sentry_flutter/sentry_flutter.dart';

import '../domain/telemetry_setup.dart';
import 'sentry_privacy.dart';
import 'telemetry_clients.dart';

/// Sentry cu datele în UE, pornit din Dart doar după acord (pornirea nativă automată e oprită de
/// pachet). Fără date personale, capturi de ecran, arborele ecranului, înregistrare, tracing sau
/// profilare. „Release health” (sesiunile fără crash) e pornit, cu id-ul de instalare anonim pe
/// care [TelemetryService] îl șterge la oprire.
class SentryCrashReporter implements CrashReporter {
  @override
  Future<void> start(SentryTarget target, {required String environment}) => SentryFlutter.init((options) {
    options
      ..dsn = target.dsn
      ..environment = environment
      ..sendDefaultPii = false
      ..attachScreenshot = false
      ..attachViewHierarchy = false
      ..reportViewHierarchyIdentifiers = false
      ..enableAutoPerformanceTracing = false
      ..enableUserInteractionBreadcrumbs = false
      ..enableUserInteractionTracing = false
      ..enableAutoNativeBreadcrumbs = false
      ..enableFramesTracking = false
      ..enableTimeToFullDisplayTracing = false
      ..reportPackages = false
      ..enableAutoSessionTracking = true
      ..maxBreadcrumbs = 30
      ..beforeSend = SentryPrivacy.beforeSend
      ..beforeBreadcrumb = SentryPrivacy.beforeBreadcrumb;
  });

  @override
  Future<void> stop() => Sentry.close();
}
