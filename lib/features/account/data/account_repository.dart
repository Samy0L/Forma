import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/backend.dart';
import '../domain/account_models.dart';

/// Ce aduce un link din email (prin `forma://auth-callback`).
enum AccountLinkEvent {
  /// Linkul de resetare a parolei: urmează „Parolă nouă”.
  passwordRecovery,

  /// Linkul a expirat sau a fost deja folosit.
  linkFailed,
}

/// Contul pe server. Fără server ([accountRepositoryProvider] e `null`), aplicația merge doar pe
/// telefon și ecranele de cont nu apar.
abstract interface class AccountRepository {
  AccountUser? get current;

  /// Contul la fiecare schimbare (autentificare, confirmare, deconectare).
  Stream<AccountUser?> get changes;

  /// Linkurile din emailuri (resetarea parolei, linkuri expirate).
  Stream<AccountLinkEvent> get links;

  /// Versiunile în vigoare ale documentelor (pentru „Acordurile tale”).
  Future<List<LegalDocument>> currentDocuments();

  /// Localitățile din lista oficială care se potrivesc cu [query] (cel puțin 2 litere).
  Future<List<Locality>> searchLocalities(String query);

  Future<SignUpOutcome> signUp(SignUpRequest request);

  Future<void> resendConfirmation(String email);

  Future<void> signIn({required String email, required String password});

  /// Linkul de resetare (valabil o oră).
  Future<void> sendPasswordReset(String email);

  /// După linkul de resetare (sesiunea e deja deschisă de link).
  Future<void> updatePassword(String password);

  Future<void> signOut();
}

/// Adresa la care trimit linkurile din emailuri (vezi AndroidManifest.xml și Info.plist).
const String authCallbackUrl = 'forma://auth-callback';

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  static AccountUser? _user(User? user) => user == null
      ? null
      : AccountUser(id: user.id, email: user.email ?? '', emailConfirmed: user.emailConfirmedAt != null);

  @override
  AccountUser? get current => _user(_auth.currentUser);

  @override
  Stream<AccountUser?> get changes =>
      _auth.onAuthStateChange.map((state) => _user(state.session?.user)).handleError((Object _) {});

  @override
  Stream<AccountLinkEvent> get links {
    late final StreamController<AccountLinkEvent> controller;
    StreamSubscription<AuthState>? subscription;
    controller = StreamController<AccountLinkEvent>(
      onListen: () => subscription = _auth.onAuthStateChange.listen(
        (state) {
          if (state.event == AuthChangeEvent.passwordRecovery) controller.add(AccountLinkEvent.passwordRecovery);
        },
        // Erorile din linkuri (expirate, deja folosite) vin pe același flux.
        onError: (Object _) => controller.add(AccountLinkEvent.linkFailed),
      ),
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<List<LegalDocument>> currentDocuments() => _guard(() async {
    final rows = await _client.from('current_legal_documents').select('kind, version, url');
    return [
      for (final row in rows)
        if (ConsentKind.fromWire(row['kind'] as String) case final kind?)
          LegalDocument(kind: kind, version: row['version'] as String, url: Uri.parse(row['url'] as String)),
    ];
  });

  @override
  Future<List<Locality>> searchLocalities(String query) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('search_localities', params: {'query': query, 'max_results': 20});
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        Locality(
          siruta: row['siruta'] as int,
          name: row['name'] as String,
          uatName: row['uat_name'] as String,
          uatKind: switch (row['uat_kind'] as String) {
            'municipiu' => UatKind.municipality,
            'oras' => UatKind.town,
            _ => UatKind.commune,
          },
          countyName: row['county_name'] as String,
        ),
    ];
  });

  @override
  // Un 500 la înregistrare vine din triggerul care verifică profilul și acordurile (codul SQL
  // lipsește din răspuns pe serverele mai vechi): datele au fost refuzate.
  Future<SignUpOutcome> signUp(SignUpRequest request) => _guard(serverError: AccountFailure.rejected, () async {
    final response = await _auth.signUp(
      email: request.email,
      password: request.password,
      emailRedirectTo: authCallbackUrl,
      // Se scot din cont imediat după ce serverul creează profilul (nu ajung în token).
      data: {
        'first_name': request.firstName,
        'last_name': ?request.lastName,
        'phone': ?request.phone,
        'locality_siruta': request.locality.siruta,
        'consents': [
          for (final document in request.consents) {'kind': document.kind.wire, 'version': document.version},
        ],
      },
    );
    return response.session == null ? SignUpOutcome.confirmationSent : SignUpOutcome.signedIn;
  });

  @override
  Future<void> resendConfirmation(String email) =>
      _guard(() => _auth.resend(type: OtpType.signup, email: email, emailRedirectTo: authCallbackUrl));

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.resetPasswordForEmail(email, redirectTo: authCallbackUrl));

  @override
  Future<void> updatePassword(String password) => _guard(() => _auth.updateUser(UserAttributes(password: password)));

  @override
  Future<void> signOut() => _guard(() => _auth.signOut());

  /// Erorile serverului, traduse în [AccountFailure].
  static Future<T> _guard<T>(Future<T> Function() call, {AccountFailure serverError = AccountFailure.unknown}) async {
    try {
      return await call();
    } on AccountException {
      rethrow;
    } on AuthWeakPasswordException catch (e) {
      throw AccountException(AccountFailure.weakPassword, e);
    } on AuthRetryableFetchException catch (e) {
      throw AccountException(AccountFailure.network, e);
    } on AuthException catch (e) {
      final failure = failureOf(e.code, e.statusCode);
      throw AccountException(failure == AccountFailure.unknown && e.statusCode == '500' ? serverError : failure, e);
    } on PostgrestException catch (e) {
      throw AccountException(AccountFailure.rejected, e);
    } on SocketException catch (e) {
      throw AccountException(AccountFailure.network, e);
    } on TimeoutException catch (e) {
      throw AccountException(AccountFailure.network, e);
    } on Exception catch (e) {
      // De ex. erorile de rețea ale cererilor către tabele (ClientException din `http`).
      throw AccountException(AccountFailure.unknown, e);
    }
  }

  /// Codurile din https://supabase.com/docs/guides/auth/debugging/error-codes.
  static AccountFailure failureOf(String? code, String? statusCode) => switch (code) {
    'invalid_credentials' => AccountFailure.invalidCredentials,
    'email_not_confirmed' => AccountFailure.emailNotConfirmed,
    'weak_password' => AccountFailure.weakPassword,
    'over_email_send_rate_limit' || 'over_request_rate_limit' => AccountFailure.rateLimited,
    'otp_expired' ||
    'flow_state_expired' ||
    'flow_state_not_found' ||
    'bad_code_verifier' => AccountFailure.linkExpired,
    // Regulile profilului sau ale acordurilor (de ex. o versiune nouă a documentelor). Erorile
    // din triggerul de înregistrare vin cu codul SQL (clasa 22: date greșite, 23: reguli încălcate).
    'unexpected_failure' || 'validation_failed' => AccountFailure.rejected,
    final sql? when RegExp(r'^2[23][0-9A-Z]{3}$').hasMatch(sql) => AccountFailure.rejected,
    _ when statusCode == '429' => AccountFailure.rateLimited,
    _ => AccountFailure.unknown,
  };
}

/// `null` când aplicația merge fără server.
final accountRepositoryProvider = Provider<AccountRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseAccountRepository(client);
});
