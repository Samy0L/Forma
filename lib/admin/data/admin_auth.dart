import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Cheia TOTP nouă: scanată din codul QR al lui [uri] sau introdusă de mână în aplicația de autentificare.
@immutable
class TotpSetup {
  const TotpSetup({required this.factorId, required this.secret, required this.uri});

  final String factorId;
  final String secret;

  /// `otpauth://totp/…`: conținutul codului QR, sau link pentru aplicațiile care îl acceptă.
  final String uri;
}

enum AdminAuthFailure { invalidCredentials, invalidCode, rateLimited, network }

class AdminAuthException implements Exception {
  const AdminAuthException(this.failure);

  final AdminAuthFailure failure;

  @override
  String toString() => 'AdminAuthException($failure)';
}

/// Intrarea în panou: emailul și parola contului, apoi codul TOTP (al doilea pas, `aal2`).
/// Sesiunea stă doar în memorie: la închiderea sau reîncărcarea paginii, adminul intră din nou.
abstract interface class AdminAuth {
  bool get signedIn;

  /// Sesiunea s-a încheiat (deconectare, token expirat).
  Stream<void> get sessionEnded;

  /// Aruncă [AdminAuthException].
  Future<void> signIn(String email, String password);

  /// Id-ul factorului TOTP confirmat, dacă există.
  Future<String?> verifiedTotpFactor();

  /// Un factor TOTP nou (cei neconfirmați rămași de la o încercare veche se șterg întâi).
  Future<TotpSetup> enrollTotp();

  /// Codul de 6 cifre; după el, sesiunea e `aal2`. Aruncă [AdminAuthException].
  Future<void> verifyTotp(String factorId, String code);

  Future<void> signOut();
}

class SupabaseAdminAuth implements AdminAuth {
  SupabaseAdminAuth(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  bool get signedIn => _auth.currentSession != null;

  @override
  Stream<void> get sessionEnded =>
      _auth.onAuthStateChange.where((state) => state.event == AuthChangeEvent.signedOut).map((_) {});

  static AdminAuthFailure _failure(AuthException e, {required AdminAuthFailure fallback}) => switch (e.code) {
    'over_request_rate_limit' ||
    'over_email_send_rate_limit' ||
    'too_many_enrolled_mfa_factors' => AdminAuthFailure.rateLimited,
    'invalid_credentials' || 'email_not_confirmed' || 'user_banned' => AdminAuthFailure.invalidCredentials,
    'mfa_verification_failed' || 'mfa_challenge_expired' || 'mfa_factor_not_found' => AdminAuthFailure.invalidCode,
    _ => e.statusCode == '429' ? AdminAuthFailure.rateLimited : fallback,
  };

  Future<T> _guard<T>(Future<T> Function() call, {required AdminAuthFailure fallback}) async {
    try {
      return await call();
    } on AuthException catch (e) {
      throw AdminAuthException(_failure(e, fallback: fallback));
    } on Exception {
      throw const AdminAuthException(AdminAuthFailure.network);
    }
  }

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithPassword(email: email.trim(), password: password),
    fallback: AdminAuthFailure.invalidCredentials,
  );

  @override
  Future<String?> verifiedTotpFactor() => _guard(() async {
    final factors = await _auth.mfa.listFactors();
    return factors.totp.isEmpty ? null : factors.totp.first.id;
  }, fallback: AdminAuthFailure.network);

  @override
  Future<TotpSetup> enrollTotp() => _guard(() async {
    final factors = await _auth.mfa.listFactors();
    for (final factor in factors.all) {
      if (factor.factorType == FactorType.totp && factor.status == FactorStatus.unverified) {
        await _auth.mfa.unenroll(factor.id);
      }
    }
    final enrolled = await _auth.mfa.enroll(issuer: 'Forma Admin');
    final totp = enrolled.totp!;
    return TotpSetup(factorId: enrolled.id, secret: totp.secret, uri: totp.uri);
  }, fallback: AdminAuthFailure.network);

  @override
  Future<void> verifyTotp(String factorId, String code) => _guard(
    () => _auth.mfa.challengeAndVerify(factorId: factorId, code: code.trim()),
    fallback: AdminAuthFailure.invalidCode,
  );

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on Object catch (error) {
      // Fără rețea, sesiunea locală dispare oricum.
      debugPrint('Forma admin: deconectarea pe server nu a mers ($error)');
    }
  }
}

/// Pentru teste: un cont cu [password], cu sau fără factor TOTP confirmat, și codul [validCode].
class InMemoryAdminAuth implements AdminAuth {
  InMemoryAdminAuth({this.password = 'parola-buna', this.hasFactor = false, this.validCode = '123456'});

  final String password;
  bool hasFactor;
  final String validCode;
  bool aal2 = false;
  int enrollments = 0;
  final _ended = StreamController<void>.broadcast();

  @override
  bool signedIn = false;

  /// Următorul apel aruncă asta.
  AdminAuthFailure? failNext;

  void _check() {
    if (failNext case final failure?) {
      failNext = null;
      throw AdminAuthException(failure);
    }
  }

  /// Sesiunea expiră (ca un token care nu mai poate fi reîmprospătat).
  void expire() {
    signedIn = false;
    aal2 = false;
    _ended.add(null);
  }

  @override
  Stream<void> get sessionEnded => _ended.stream;

  @override
  Future<void> signIn(String email, String password) async {
    _check();
    if (password != this.password) throw const AdminAuthException(AdminAuthFailure.invalidCredentials);
    signedIn = true;
    aal2 = false;
  }

  @override
  Future<String?> verifiedTotpFactor() async {
    _check();
    return hasFactor ? 'factor-1' : null;
  }

  @override
  Future<TotpSetup> enrollTotp() async {
    _check();
    enrollments++;
    return const TotpSetup(factorId: 'factor-nou', secret: 'JBSWY3DPEHPK3PXP', uri: enrollUri);
  }

  /// Linkul factorului nou (o cheie de exemplu, nu una reală).
  static const enrollUri = 'otpauth://totp/Forma%20Admin:sami?secret=JBSWY3DPEHPK3PXP&issuer=Forma%20Admin';

  @override
  Future<void> verifyTotp(String factorId, String code) async {
    _check();
    if (code.trim() != validCode) throw const AdminAuthException(AdminAuthFailure.invalidCode);
    hasFactor = true;
    aal2 = true;
  }

  @override
  Future<void> signOut() async {
    signedIn = false;
    aal2 = false;
  }
}
