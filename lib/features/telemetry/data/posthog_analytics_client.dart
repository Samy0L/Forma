import 'package:posthog_flutter/posthog_flutter.dart';

import '../domain/telemetry_event.dart';
import '../domain/telemetry_setup.dart';
import 'telemetry_clients.dart';

/// PostHog Cloud EU, doar cu evenimentele din [TelemetryEvent.schema].
///
/// Totul automat e oprit: captura automată, ecranele, înregistrarea sesiunii, sondajele, feature
/// flags, erorile (le trimite Sentry), evenimentele de ciclu de viață, push-ul și rage-click-urile.
/// Fără profiluri de persoane și fără GeoIP. Pornirea nativă automată e oprită în
/// `AndroidManifest.xml` și `Info.plist` (`com.posthog.posthog.AUTO_INIT`).
class PostHogAnalyticsClient implements AnalyticsClient {
  PostHogAnalyticsClient([Posthog? posthog]) : _posthog = posthog ?? Posthog();

  final Posthog _posthog;

  @override
  Future<void> start(PostHogTarget target, {required bool freshIdentity}) async {
    final config = PostHogConfig(target.projectKey)
      ..host = target.host
      ..personProfiles = PostHogPersonProfiles.never
      ..disableGeoIp = true
      ..preloadFeatureFlags = false
      ..sendFeatureFlagEvent = false
      ..captureApplicationLifecycleEvents = false
      ..sessionReplay = false
      ..surveys = false
      ..capturePushNotificationSubscriptions = false
      ..capturePushNotificationOpened = false
      ..optOut = false
      ..beforeSend = [onlyApproved];
    config.rageClickConfig.enabled = false;
    config.errorTrackingConfig
      ..captureFlutterErrors = false
      ..captureSilentFlutterErrors = false
      ..capturePlatformDispatcherErrors = false
      ..captureNativeExceptions = false
      ..captureNativeCrashes = false
      ..captureIsolateErrors = false;
    await _posthog.setup(config);
    // Retragerea acordului a făcut `optOut`, pe care SDK-ul nativ îl ține minte între porniri.
    await _posthog.optIn();
    if (freshIdentity) await _posthog.reset();
  }

  @override
  Future<void> capture(String event, Map<String, Object> properties) =>
      _posthog.capture(eventName: event, properties: properties);

  @override
  Future<void> stop() async {
    await _posthog.optOut();
    await _posthog.reset();
    await _posthog.close();
  }

  /// Ultima plasă: orice eveniment din afara listei (de la SDK) se aruncă, iar proprietățile de
  /// sistem care pot identifica telefonul (nume, model, operator, fus orar...) se scot.
  static PostHogEvent? onlyApproved(PostHogEvent event) {
    if (!TelemetryEvent.schema.containsKey(event.event)) return null;
    event.properties = PostHogProperties.filter(event.event, event.properties ?? const {});
    event.userProperties = null;
    event.userPropertiesSetOnce = null;
    return event;
  }
}
