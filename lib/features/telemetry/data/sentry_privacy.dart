import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/privacy_scrubber.dart';

/// Filtrele Sentry: rapoartele de erori pleacă fără date personale.
///
/// - fără utilizator, cerere sau numele serverului;
/// - erorile Supabase doar cu tipul și codul (mesajul și detaliile pot conține ce a scris
///   utilizatorul); celelalte mesaje trec prin [PrivacyScrubber];
/// - telefonul: rămân modelul și sistemul; numele dispozitivului, id-ul lui, fusul orar și
///   hash-ul dispozitivului se scot;
/// - breadcrumbs: rutele și adresele fără parametri; fără consola și atingerile pe ecran.
///
/// Crash-urile native (Java/Kotlin/Swift) nu trec pe aici: pentru ele, regula din consola Sentry
/// („Advanced Data Scrubbing”, în TODO.md).
abstract final class SentryPrivacy {
  static const Set<String> _droppedCategories = {
    'console',
    'ui.click',
    'ui.tap',
    'ui.input',
    'user',
    'device.orientation',
  };

  static SentryEvent? beforeSend(SentryEvent event, Hint hint) {
    event
      ..user = null
      ..request = null
      ..serverName = null;
    final topSummary = serverErrorSummary(event.throwable);
    for (final exception in event.exceptions ?? const <SentryException>[]) {
      final summary = serverErrorSummary(exception.throwable) ?? topSummary;
      final value = exception.value;
      if (summary != null) {
        exception.value = summary;
      } else if (value != null) {
        exception.value = PrivacyScrubber.scrub(value);
      }
    }
    final message = event.message;
    if (message != null) {
      message
        ..formatted = PrivacyScrubber.scrub(message.formatted)
        ..template = message.template == null ? null : PrivacyScrubber.scrub(message.template!)
        ..params = null;
    }
    final device = event.contexts.device;
    if (device != null) {
      device
        ..name = null
        ..deviceUniqueIdentifier = null;
    }
    event.contexts.culture?.timezone = null;
    event.contexts.app?.deviceAppHash = null;
    event.breadcrumbs = [for (final crumb in event.breadcrumbs ?? const <Breadcrumb>[]) ?breadcrumb(crumb)];
    return event;
  }

  static Breadcrumb? beforeBreadcrumb(Breadcrumb? crumb, Hint hint) => crumb == null ? null : breadcrumb(crumb);

  static Breadcrumb? breadcrumb(Breadcrumb crumb) {
    final category = crumb.category ?? '';
    if (_droppedCategories.contains(category) || category.startsWith('ui.')) return null;
    final message = crumb.message;
    if (message != null) crumb.message = PrivacyScrubber.scrub(message);
    final data = crumb.data;
    if (data == null) return crumb;
    if (category == 'navigation') {
      crumb.data = {
        for (final key in const ['from', 'to', 'state'])
          if (data[key] is String) key: PrivacyScrubber.sanitizeRoute(data[key] as String),
      };
    } else if (crumb.type == 'http' || category == 'http') {
      crumb.data = {
        if (data['method'] is String) 'method': data['method'],
        if (data['status_code'] is int) 'status_code': data['status_code'],
        if (data['url'] is String) 'url': PrivacyScrubber.sanitizeUrl(data['url'] as String),
      };
    } else {
      crumb.data = {
        for (final MapEntry(:key, :value) in data.entries)
          if (value is num || value is bool) key: value else if (value is String) key: PrivacyScrubber.scrub(value),
      };
    }
    return crumb;
  }

  /// Erorile Supabase: doar codul, fără mesaj sau detalii.
  static String? serverErrorSummary(Object? error) => switch (error) {
    PostgrestException(:final code) => 'PostgrestException code ${code ?? '-'}',
    AuthException(:final code, :final statusCode) => 'AuthException code ${code ?? statusCode ?? '-'}',
    StorageException(:final statusCode) => 'StorageException status ${statusCode ?? '-'}',
    FunctionException(:final status) => 'FunctionException status $status',
    _ => null,
  };
}
