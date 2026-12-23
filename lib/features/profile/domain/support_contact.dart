import 'package:flutter/foundation.dart';

/// „Ajutor și contact” din Profil: adresa și pagina de suport, citite la compilare din
/// `env/<mediu>.json` (vezi README). O valoare lipsă sau greșită ascunde doar rândul ei.
@immutable
class SupportContact {
  const SupportContact({this.email, this.page});

  static const String emailVariable = 'FORMA_SUPPORT_EMAIL';
  static const String pageVariable = 'FORMA_SUPPORT_URL';

  /// Fără adresă și fără pagină: grupul nu apare.
  static const SupportContact none = SupportContact();

  factory SupportContact.fromEnvironment() => SupportContact.parse(
    email: const String.fromEnvironment(emailVariable),
    page: const String.fromEnvironment(pageVariable),
  );

  factory SupportContact.parse({required String email, required String page}) =>
      SupportContact(email: validEmail(email), page: validPage(page));

  /// Adresa de suport, de forma `nume@domeniu.tld`.
  final String? email;

  /// Pagina de suport, doar `https://`.
  final Uri? page;

  bool get isEmpty => email == null && page == null;

  static final RegExp _email = RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$');

  /// `null` pentru o adresă goală sau greșită.
  static String? validEmail(String value) {
    final email = value.trim();
    if (email.length > 254 || !_email.hasMatch(email)) return null;
    final domain = email.substring(email.indexOf('@') + 1);
    if (domain.split('.').any((label) => label.isEmpty || label.startsWith('-') || label.endsWith('-'))) return null;
    return email;
  }

  /// `null` pentru o adresă goală, fără `https://`, fără domeniu sau cu nume și parolă în ea.
  static Uri? validPage(String value) {
    final page = Uri.tryParse(value.trim());
    if (page == null || page.scheme != 'https' || page.host.isEmpty || page.userInfo.isNotEmpty) return null;
    if (!page.host.contains('.')) return null;
    return page;
  }

  /// Linkul `mailto:` cu subiectul dat (de ex. „Forma”).
  Uri? mailto(String subject) => email == null ? null : Uri(scheme: 'mailto', path: email, query: _query(subject));

  /// `Uri(queryParameters:)` pune `+` în loc de spațiu, pe care unele aplicații de email îl lasă așa.
  static String _query(String subject) => 'subject=${Uri.encodeComponent(subject)}';

  /// Domeniul paginii, pentru valoarea din dreapta rândului (fără `www.`).
  String? get pageLabel {
    final host = page?.host;
    if (host == null) return null;
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  @override
  bool operator ==(Object other) => other is SupportContact && other.email == email && other.page == page;

  @override
  int get hashCode => Object.hash(email, page);
}
