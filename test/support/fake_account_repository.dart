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
    failNext = null;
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
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return true;
  }
}
