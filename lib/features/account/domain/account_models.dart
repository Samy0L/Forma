/// Acordurile din `consent_kind` (pe server).
enum ConsentKind {
  terms('terms'),
  privacy('privacy'),
  healthData('health_data'),
  analytics('analytics'),
  marketing('marketing'),

  /// „Recunoaștere aparate în cloud”: cerut la prima scanare, separat de celelalte.
  equipmentRecognition('equipment_recognition');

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
    this.equipmentRecognition = false,
  });

  /// „Termeni și confidențialitate”: obligatoriu (Termenii și Politica, împreună).
  final bool termsAndPrivacy;

  /// „Datele de sănătate în cont”: separat, explicit.
  final bool healthData;

  /// „Statistici anonime”.
  final bool analytics;

  /// „Noutăți prin notificări”.
  final bool marketing;

  /// „Recunoaștere aparate în cloud”: se cere la prima scanare și apare doar în Profil › Acorduri,
  /// nu la crearea contului.
  final bool equipmentRecognition;

  bool get canCreateAccount => termsAndPrivacy;

  /// Acordurile date, în ordinea de pe server.
  List<ConsentKind> get granted => [
    if (termsAndPrivacy) ...[ConsentKind.terms, ConsentKind.privacy],
    if (healthData) ConsentKind.healthData,
    if (analytics) ConsentKind.analytics,
    if (marketing) ConsentKind.marketing,
    if (equipmentRecognition) ConsentKind.equipmentRecognition,
  ];

  ConsentChoices copyWith({
    bool? termsAndPrivacy,
    bool? healthData,
    bool? analytics,
    bool? marketing,
    bool? equipmentRecognition,
  }) => ConsentChoices(
    termsAndPrivacy: termsAndPrivacy ?? this.termsAndPrivacy,
    healthData: healthData ?? this.healthData,
    analytics: analytics ?? this.analytics,
    marketing: marketing ?? this.marketing,
    equipmentRecognition: equipmentRecognition ?? this.equipmentRecognition,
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

  /// Categoria de vârstă nu mai poate urca (corectura de la „sub 16” s-a folosit deja).
  ageLocked,

  /// Localitatea s-a schimbat în ultimele 30 de zile ([AccountException.until] spune de când se
  /// poate schimba din nou).
  localityTooSoon,

  /// Altă eroare.
  unknown,
}

class AccountException implements Exception {
  const AccountException(this.failure, [this.cause, this.until]);

  final AccountFailure failure;
  final Object? cause;

  /// La [AccountFailure.localityTooSoon]: de când se poate schimba din nou.
  final DateTime? until;

  @override
  String toString() => 'AccountException(${failure.name}${cause == null ? '' : ': $cause'})';
}

/// Categoria de vârstă din profil, pentru Comunitate (doar categoria, niciodată anul nașterii).
enum AgeGroup {
  under16('under_16'),
  from16to17('16_17'),
  atLeast18('18_plus');

  const AgeGroup(this.wire);

  /// Valoarea de pe server (`public.age_group`).
  final String wire;

  static AgeGroup? fromWire(String? value) => values.where((g) => g.wire == value).firstOrNull;

  /// Comunitatea e deschisă de la 16 ani.
  bool get allowsCommunity => this != under16;

  /// Categoria de azi: cine avea 16–17 ani acum cel puțin 2 ani are acum 18+ (ca
  /// `public.current_age_group` de pe server).
  static AgeGroup? current(AgeGroup? group, DateTime? setAt, DateTime now) {
    if (group != from16to17 || setAt == null) return group;
    final adult = DateTime.utc(setAt.year + 2, setAt.month, setAt.day, setAt.hour, setAt.minute, setAt.second);
    return now.isBefore(adult) ? group : atLeast18;
  }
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
    this.ageGroup,
    this.ageCorrected = false,
    this.communityStartedAt,
    this.communityChangedAt,
  });

  final String firstName;
  final String? lastName;

  /// Format internațional (+40…).
  final String? phone;
  final String email;
  final Locality locality;
  final String avatar;
  final DateTime memberSince;

  /// Categoria de azi (cu trecerea la 18+ deja aplicată); `null` dacă nu a răspuns încă.
  final AgeGroup? ageGroup;

  /// A folosit corectura unică de la „sub 16” în sus.
  final bool ageCorrected;

  /// Prima intrare în Comunitate (începutul celor 7 zile libere); `null` înainte de ea.
  final DateTime? communityStartedAt;

  /// Ultima schimbare care contează la regula de 30 de zile: intrare sau ieșire dintr-o comunitate ori
  /// schimbarea localității într-o altă zonă (`null`: niciuna).
  final DateTime? communityChangedAt;

  AccountProfile copyWith({String? avatar, Locality? locality}) => AccountProfile(
    firstName: firstName,
    lastName: lastName,
    phone: phone,
    email: email,
    locality: locality ?? this.locality,
    avatar: avatar ?? this.avatar,
    memberSince: memberSince,
    ageGroup: ageGroup,
    ageCorrected: ageCorrected,
    communityStartedAt: communityStartedAt,
    communityChangedAt: communityChangedAt,
  );
}

/// Acordurile date acum (ultimul răspuns pentru fiecare), ca în „Acordurile tale”.
class ConsentState {
  const ConsentState(this.granted, {this.outdated = const {}});

  /// Ultimul răspuns la fiecare acord, așa cum a fost dat.
  final Map<ConsentKind, bool> granted;

  /// Acordurile al căror ultim răspuns e dat pentru o versiune mai veche a textului.
  final Set<ConsentKind> outdated;

  /// Acordurile de prelucrare legate de versiunea textului (hotărârile din 24.12.2026): un „da” e
  /// valabil doar pentru textul la care s-a dat. Termenii și Politica rămân acceptate și după o
  /// versiune nouă (LANSARE.md §3).
  static const Set<ConsentKind> versionBound = {
    ConsentKind.healthData,
    ConsentKind.analytics,
    ConsentKind.marketing,
    ConsentKind.equipmentRecognition,
  };

  /// Acordurile cerute din nou de pe Azi (banner și foaie), în ordinea asta. Recunoașterea se cere
  /// la Scanare, unde e folosită.
  static const List<ConsentKind> renewedFromToday = [
    ConsentKind.healthData,
    ConsentKind.analytics,
    ConsentKind.marketing,
  ];

  /// Acordurile de pe Azi care așteaptă un răspuns la textul nou.
  List<ConsentKind> get pendingRenewals => [
    for (final kind in renewedFromToday)
      if (needsRenewal(kind)) kind,
  ];

  /// „Da” pentru un text care s-a schimbat de atunci: prelucrarea e oprită până la un răspuns nou.
  bool needsRenewal(ConsentKind kind) =>
      granted[kind] == true && versionBound.contains(kind) && outdated.contains(kind);

  /// Acordul e valabil acum.
  bool isGranted(ConsentKind kind) => (granted[kind] ?? false) && !needsRenewal(kind);

  /// Aplicația trebuie să ceară acordul: n-a primit niciodată un răspuns sau „da”-ul e pentru un
  /// text vechi. Un refuz rămâne refuz și la un text nou (acordul se poate da oricând din Profil).
  bool awaitsAnswer(ConsentKind kind) => !granted.containsKey(kind) || needsRenewal(kind);

  ConsentChoices get choices => ConsentChoices(
    termsAndPrivacy: isGranted(ConsentKind.terms) && isGranted(ConsentKind.privacy),
    healthData: isGranted(ConsentKind.healthData),
    analytics: isGranted(ConsentKind.analytics),
    marketing: isGranted(ConsentKind.marketing),
    equipmentRecognition: isGranted(ConsentKind.equipmentRecognition),
  );

  /// Câte din cele 5 acorduri din „Acordurile tale” sunt date (Termenii și Politica: unul).
  int get activeCount {
    final c = choices;
    return [
      c.termsAndPrivacy,
      c.healthData,
      c.analytics,
      c.marketing,
      c.equipmentRecognition,
    ].where((on) => on).length;
  }

  static const int total = 5;

  /// Ce s-a schimbat între [before] și [after], dintre acordurile care se pot schimba din Profil
  /// (Termenii și Politica se retrag doar ștergând contul).
  static Map<ConsentKind, bool> changes(ConsentChoices before, ConsentChoices after) => {
    if (before.healthData != after.healthData) ConsentKind.healthData: after.healthData,
    if (before.analytics != after.analytics) ConsentKind.analytics: after.analytics,
    if (before.marketing != after.marketing) ConsentKind.marketing: after.marketing,
    if (before.equipmentRecognition != after.equipmentRecognition)
      ConsentKind.equipmentRecognition: after.equipmentRecognition,
  };

  /// Acordurile din „Acordurile tale” cu „da” pentru un text vechi, în ordinea de pe ecran
  /// (grupul „Au text nou”): sănătate, statistici, noutăți, recunoaștere.
  List<ConsentKind> get renewals => [
    for (final kind in const [
      ConsentKind.healthData,
      ConsentKind.analytics,
      ConsentKind.marketing,
      ConsentKind.equipmentRecognition,
    ])
      if (needsRenewal(kind)) kind,
  ];

  /// Ce scrie „Salvează acordurile” când unele acorduri au text nou: schimbările comutatoarelor
  /// ([changes]) pentru celelalte, plus răspunsul ales pentru fiecare acord cu text nou. Un „Nu
  /// accept” se scrie și el (cu data și versiunea textului nou), chiar dacă acordul era deja oprit:
  /// altfel acordul ar rămâne „cu text nou” la nesfârșit. Acordurile cu text nou fără răspuns nu
  /// se scriu.
  static Map<ConsentKind, bool> changesWithRenewals(
    ConsentChoices before,
    ConsentChoices after,
    Map<ConsentKind, bool?> renewalAnswers,
  ) => {
    for (final MapEntry(:key, :value) in changes(before, after).entries)
      if (!renewalAnswers.containsKey(key)) key: value,
    for (final MapEntry(:key, :value) in renewalAnswers.entries) key: ?value,
  };
}
