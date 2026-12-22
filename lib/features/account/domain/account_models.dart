/// Acordurile din `consent_kind` (pe server).
enum ConsentKind {
  terms('terms'),
  privacy('privacy'),
  healthData('health_data'),
  analytics('analytics'),
  marketing('marketing');

  const ConsentKind(this.wire);

  /// Numele de pe server.
  final String wire;

  static ConsentKind? fromWire(String value) {
    for (final kind in values) {
      if (kind.wire == value) return kind;
    }
    return null;
  }
}

/// Versiunea în vigoare a unui document (Termeni, Politică, textul unui acord).
class LegalDocument {
  const LegalDocument({required this.kind, required this.version, required this.url});

  final ConsentKind kind;
  final String version;
  final Uri url;
}

/// Bifele din „Acordurile tale” (Consimtaminte.dc.html). Toate pornesc nebifate.
class ConsentChoices {
  const ConsentChoices({
    this.termsAndPrivacy = false,
    this.healthData = false,
    this.analytics = false,
    this.marketing = false,
  });

  /// „Termeni și confidențialitate”: obligatoriu (Termenii și Politica, împreună).
  final bool termsAndPrivacy;

  /// „Datele de sănătate în cont”: separat, explicit.
  final bool healthData;

  /// „Statistici anonime”.
  final bool analytics;

  /// „Noutăți prin notificări”.
  final bool marketing;

  bool get canCreateAccount => termsAndPrivacy;

  /// Acordurile date, în ordinea de pe server.
  List<ConsentKind> get granted => [
    if (termsAndPrivacy) ...[ConsentKind.terms, ConsentKind.privacy],
    if (healthData) ConsentKind.healthData,
    if (analytics) ConsentKind.analytics,
    if (marketing) ConsentKind.marketing,
  ];

  ConsentChoices copyWith({bool? termsAndPrivacy, bool? healthData, bool? analytics, bool? marketing}) =>
      ConsentChoices(
        termsAndPrivacy: termsAndPrivacy ?? this.termsAndPrivacy,
        healthData: healthData ?? this.healthData,
        analytics: analytics ?? this.analytics,
        marketing: marketing ?? this.marketing,
      );
}

/// Felul unității administrative (din SIRUTA).
enum UatKind { municipality, town, commune }

/// O localitate din lista oficială (SIRUTA), cu comuna / orașul și județul, ca să se deosebească
/// localitățile cu același nume.
class Locality {
  const Locality({
    required this.siruta,
    required this.name,
    required this.uatName,
    required this.uatKind,
    required this.countyName,
  });

  final int siruta;
  final String name;
  final String uatName;
  final UatKind uatKind;
  final String countyName;

  /// Localitatea e chiar orașul sau comuna (Cluj-Napoca), nu un sat al ei.
  bool get isSeat => name == uatName;

  @override
  bool operator ==(Object other) => other is Locality && other.siruta == siruta;

  @override
  int get hashCode => siruta.hashCode;
}

/// Contul cu care e autentificat telefonul.
class AccountUser {
  const AccountUser({required this.id, required this.email, required this.emailConfirmed});

  final String id;
  final String email;
  final bool emailConfirmed;

  @override
  bool operator ==(Object other) =>
      other is AccountUser && other.id == id && other.email == email && other.emailConfirmed == emailConfirmed;

  @override
  int get hashCode => Object.hash(id, email, emailConfirmed);
}

/// Ce trimite formularul de creare a contului.
class SignUpRequest {
  const SignUpRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.phone,
    required this.locality,
    required this.consents,
  });

  final String firstName;

  /// `null` dacă nu a fost completat.
  final String? lastName;
  final String email;
  final String password;

  /// Format internațional (+40…); `null` dacă nu a fost completat.
  final String? phone;
  final Locality locality;

  /// Doar acordurile date, cu versiunea în vigoare a fiecăruia.
  final List<LegalDocument> consents;
}

/// Rezultatul creării contului.
enum SignUpOutcome {
  /// Contul așteaptă confirmarea emailului (ConfirmaEmail).
  confirmationSent,

  /// Contul e deja activ (serverul nu cere confirmarea).
  signedIn,
}

/// De ce n-a mers o operație cu contul. Textele sunt în ARB.
enum AccountFailure {
  /// Email sau parolă greșite.
  invalidCredentials,

  /// Emailul încă nu e confirmat.
  emailNotConfirmed,

  /// Parola nu e acceptată de server (prea scurtă sau prea simplă).
  weakPassword,

  /// Prea multe încercări sau emailuri într-un timp scurt.
  rateLimited,

  /// Fără internet sau serverul nu răspunde.
  network,

  /// Serverul a refuzat datele (de ex. documentele s-au schimbat între timp).
  rejected,

  /// Linkul din email a expirat sau a fost deja folosit.
  linkExpired,

  /// Altă eroare.
  unknown,
}

class AccountException implements Exception {
  const AccountException(this.failure, [this.cause]);

  final AccountFailure failure;
  final Object? cause;

  @override
  String toString() => 'AccountException(${failure.name}${cause == null ? '' : ': $cause'})';
}

/// Profilul contului (tabelul `profiles`), cu localitatea și emailul contului.
class AccountProfile {
  const AccountProfile({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.locality,
    required this.avatar,
    required this.memberSince,
  });

  final String firstName;
  final String? lastName;

  /// Format internațional (+40…).
  final String? phone;
  final String email;
  final Locality locality;
  final String avatar;
  final DateTime memberSince;

  AccountProfile copyWith({String? avatar, Locality? locality}) => AccountProfile(
    firstName: firstName,
    lastName: lastName,
    phone: phone,
    email: email,
    locality: locality ?? this.locality,
    avatar: avatar ?? this.avatar,
    memberSince: memberSince,
  );
}

/// Acordurile date acum (ultimul răspuns pentru fiecare), ca în „Acordurile tale”.
class ConsentState {
  const ConsentState(this.granted);

  final Map<ConsentKind, bool> granted;

  bool isGranted(ConsentKind kind) => granted[kind] ?? false;

  ConsentChoices get choices => ConsentChoices(
    termsAndPrivacy: isGranted(ConsentKind.terms) && isGranted(ConsentKind.privacy),
    healthData: isGranted(ConsentKind.healthData),
    analytics: isGranted(ConsentKind.analytics),
    marketing: isGranted(ConsentKind.marketing),
  );

  /// Câte din cele 4 acorduri din „Acordurile tale” sunt date (Termenii și Politica: unul).
  int get activeCount {
    final c = choices;
    return [c.termsAndPrivacy, c.healthData, c.analytics, c.marketing].where((on) => on).length;
  }

  static const int total = 4;

  /// Ce s-a schimbat între [before] și [after], dintre acordurile care se pot schimba din Profil
  /// (Termenii și Politica se retrag doar ștergând contul).
  static Map<ConsentKind, bool> changes(ConsentChoices before, ConsentChoices after) => {
    if (before.healthData != after.healthData) ConsentKind.healthData: after.healthData,
    if (before.analytics != after.analytics) ConsentKind.analytics: after.analytics,
    if (before.marketing != after.marketing) ConsentKind.marketing: after.marketing,
  };
}
