import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Deschide aplicația de email a telefonului (ConfirmaEmail), la inbox.
abstract interface class EmailApp {
  /// `false` dacă n-a putut fi deschisă (telefonul n-are o aplicație de email).
  Future<bool> open();
}

/// Android: canalul din `MainActivity.kt` (`CATEGORY_APP_EMAIL`). iOS: `message://` deschide Mail.
class PlatformEmailApp implements EmailApp {
  const PlatformEmailApp();

  static const MethodChannel channel = MethodChannel('forma/email_app');

  @override
  Future<bool> open() async {
    try {
      return switch (defaultTargetPlatform) {
        TargetPlatform.android => await channel.invokeMethod<bool>('open') ?? false,
        TargetPlatform.iOS => await launchUrl(Uri.parse('message://'), mode: LaunchMode.externalApplication),
        _ => false,
      };
    } on Object {
      return false;
    }
  }
}

final emailAppProvider = Provider<EmailApp>((ref) => const PlatformEmailApp());

/// Deschide un link (Termenii, Politica) în browser.
abstract interface class LinkOpener {
  Future<bool> open(Uri url);
}

class PlatformLinkOpener implements LinkOpener {
  const PlatformLinkOpener();

  @override
  Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}

final linkOpenerProvider = Provider<LinkOpener>((ref) => const PlatformLinkOpener());
