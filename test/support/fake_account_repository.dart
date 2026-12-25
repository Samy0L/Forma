import 'dart:async';

import 'package:forma/core/device/email_app.dart';
import 'package:forma/features/account/data/account_repository.dart';
import 'package:forma/features/account/domain/account_models.dart';

/// Contul în memorie, pentru testele ecranelor de cont.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({List<LegalDocument>? documents, this.localities = defaultLocalities})
    : documents = documents ?? defaultDocuments;

  static final List<LegalDocument> defaultDocuments = [
    for (final kind in ConsentKind.values)
      LegalDocument(kind: kind, version: 'test-1', url: Uri.parse('https://example.com/${kind.wire}')),
  ];

  static const List<Locality> defaultLocalities = [
    Locality(
      siruta: 54984,
      name: 'Cluj-Napoca',
      uatName: 'Cluj-Napoca',
      uatKind: UatKind.municipality,
      countyName: 'Cluj',
    ),
    Locality(siruta: 57706, name: 'Florești', uatName: 'Florești', uatKind: UatKind.commune, countyName: 'Cluj'),
  ];

  final List<LegalDocument> documents;
  final List<Locality> localities;
  final _changes = StreamController<AccountUser?>.broadcast();
  final _links = StreamController<AccountLinkEvent>.broadcast();

  AccountUser? _current;

  /// Ce s-a cerut, în ordine.
  final List<String> calls = [];
  SignUpRequest? lastSignUp;
  String? lastPassword;

  /// Următoarea operație eșuează cu această eroare.
  AccountFailure? failNext;

  /// Ca [failNext], cu toată excepția (de ex. data de la `locality_change_too_soon`).
  AccountException? failNextException;

  /// Ce întoarce crearea contului.
  SignUpOutcome signUpOutcome = SignUpOutcome.confirmationSent;

  /// Parola contului existent (pentru „Intră”).
  String password = 'parola-buna';

  void dispose() {
    unawaited(_changes.close());
    unawaited(_links.close());
  }

  void emitUser(AccountUser? user) {
    _current = user;
    _changes.add(user);
  }

  void emitLink(AccountLinkEvent event) => _links.add(event);

  void _maybeFail() {
    final failure = failNext;
    final exception = failNextException;
    failNext = null;
    failNextException = null;
    if (exception != null) throw exception;
    if (failure != null) throw AccountException(failure);
  }

  @override
  AccountUser? get current => _current;

  @override
  Stream<AccountUser?> get changes => _changes.stream;

  @override
  Stream<AccountLinkEvent> get links => _links.stream;

  @override
  Future<List<LegalDocument>> currentDocuments() async {
    calls.add('documents');
    _maybeFail();
    return documents;
  }

  @override
  Future<List<Locality>> searchLocalities(String query) async {
    calls.add('search:$query');
    _maybeFail();
    final q = query.toLowerCase();
    return [
      for (final l in localities)
        if (l.name.toLowerCase().contains(q)) l,
    ];
  }

  @override
  Future<SignUpOutcome> signUp(SignUpRequest request) async {
    calls.add('signUp:${request.email}');
    _maybeFail();
    lastSignUp = request;
    if (signUpOutcome == SignUpOutcome.signedIn) {
      emitUser(AccountUser(id: 'u1', email: request.email, emailConfirmed: true));
    }
    return signUpOutcome;
  }

  @override
  Future<void> resendConfirmation(String email) async {
    calls.add('resend:$email');
    _maybeFail();
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn:$email');
    _maybeFail();
    if (password != this.password) throw const AccountException(AccountFailure.invalidCredentials);
    emitUser(AccountUser(id: 'u1', email: email, emailConfirmed: true));
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    _maybeFail();
  }

  @override
  Future<void> updatePassword(String password) async {
    calls.add('updatePassword');
    _maybeFail();
    lastPassword = password;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    emitUser(null);
  }

  /// Profilul contului (pentru Profil).
  AccountProfile profile = AccountProfile(
    firstName: 'Andrei',
    lastName: 'Popescu',
    phone: '+40722123456',
    email: 'andrei@exemplu.ro',
    locality: defaultLocalities.first,
    avatar: 'silhouette-1',
    memberSince: DateTime(2026, 12, 1),
  );

  ConsentState consents = const ConsentState({
    ConsentKind.terms: true,
    ConsentKind.privacy: true,
    ConsentKind.healthData: false,
    ConsentKind.analytics: true,
  });

  final List<Map<ConsentKind, bool>> recorded = [];

  /// Documentele (cu versiunea textului) trimise la fiecare [recordConsents].
  final List<List<LegalDocument>> recordedDocuments = [];

  @override
  Future<AccountProfile> fetchProfile() async {
    calls.add('fetchProfile');
    _maybeFail();
    return profile;
  }

  @override
  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    int? localitySiruta,
    String? avatar,
    AgeGroup? ageGroup,
  }) async {
    calls.add(ageGroup == null ? 'updateProfile' : 'updateProfile:age=${ageGroup.wire}');
    _maybeFail();
    // Regula serverului (`private.check_profile_change`): prima dată și în jos oricând; de la
    // „sub 16” în sus o singură dată.
    var corrected = profile.ageCorrected;
    final old = profile.ageGroup;
    if (ageGroup != null && old != null && ageGroup.index > old.index) {
      if (old != AgeGroup.under16 || corrected) throw const AccountException(AccountFailure.ageLocked);
      corrected = true;
    }
    profile = AccountProfile(
      firstName: firstName ?? profile.firstName,
      lastName: lastName == null ? profile.lastName : (lastName.isEmpty ? null : lastName),
      phone: phone == null ? profile.phone : (phone.isEmpty ? null : phone),
      email: profile.email,
      locality: localitySiruta == null ? profile.locality : localities.firstWhere((l) => l.siruta == localitySiruta),
      avatar: avatar ?? profile.avatar,
      memberSince: profile.memberSince,
      ageGroup: ageGroup ?? profile.ageGroup,
      ageCorrected: corrected,
    );
  }

  @override
  Future<ConsentState> fetchConsents() async {
    calls.add('fetchConsents');
    _maybeFail();
    return consents;
  }

  @override
  Future<void> recordConsents(Map<ConsentKind, bool> changes, List<LegalDocument> documents) async {
    calls.add('recordConsents');
    _maybeFail();
    recorded.add(changes);
    recordedDocuments.add(documents);
    consents = ConsentState(
      {...consents.granted, ...changes},
      outdated: consents.outdated.difference(changes.keys.toSet()),
    );
  }

  @override
  Future<void> verifyPassword(String password) async {
    calls.add('verifyPassword');
    _maybeFail();
    if (password != this.password) throw const AccountException(AccountFailure.invalidCredentials);
  }

  /// Ce întoarce `export_my_data` (aceeași formă ca pe server).
  Map<String, Object?> exported = {
    'profile': {
      'first_name': 'Andrei',
      'last_name': 'Popescu',
      'email': 'andrei@exemplu.ro',
      'phone': '+40722123456',
      'locality': {'siruta': 54984, 'name': 'Cluj-Napoca', 'uat': 'Cluj-Napoca', 'county': 'Cluj'},
      'avatar': 'silhouette-1',
      'member_since': '2026-12-01T10:00:00+00:00',
    },
    'consents': [
      {'kind': 'terms', 'version': 'test-1', 'granted': true, 'at': '2026-12-01T10:00:00+00:00'},
      {'kind': 'privacy', 'version': 'test-1', 'granted': true, 'at': '2026-12-01T10:00:00+00:00'},
    ],
    'plan': null,
    'schedule': null,
    'workouts': <Object?>[],
  };

  @override
  Future<Map<String, Object?>> exportMyData() async {
    calls.add('exportMyData');
    _maybeFail();
    return exported;
  }

  @override
  Future<void> deleteAccount() async {
    calls.add('deleteAccount');
    _maybeFail();
    emitUser(null);
  }
}

class FakeEmailApp implements EmailApp {
  bool available = true;
  int opened = 0;

  @override
  Future<bool> open() async {
    opened++;
    return available;
  }
}

class FakeLinkOpener implements LinkOpener {
  FakeLinkOpener({this.opens = true});

  /// `false`: telefonul n-are o aplicație pentru link (de ex. niciun client de email).
  bool opens;
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return opens;
  }
}
