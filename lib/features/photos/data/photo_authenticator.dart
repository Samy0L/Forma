import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart' show AndroidAuthMessages;

/// Cum își deblochează utilizatorul telefonul (pentru textele din Comparator).
enum PhotoLockKind {
  /// iPhone cu Face ID.
  faceId,

  /// iPhone cu Touch ID.
  touchId,

  /// Altă blocare: amprentă, față sau cod pe Android, doar codul pe iPhone.
  screenLock,

  /// Telefonul nu are nicio blocare: pozele se deschid fără verificare (decizia din Etapa 4).
  none,
}

/// Rezultatul unei încercări de deblocare.
enum UnlockOutcome {
  unlocked,

  /// Telefonul nu are nicio blocare; pozele se deschid, cu o notă.
  noLock,

  /// Utilizatorul a renunțat (sau sistemul a închis dialogul).
  canceled,

  /// Prea multe încercări greșite: biometria e blocată temporar.
  lockedOut,
  failed,
}

/// Textele dialogului de deblocare, în limba aplicației.
class UnlockTexts {
  const UnlockTexts({required this.reason, required this.title, required this.hint, required this.cancel});

  /// De ce cerem deblocarea (iOS: sub Touch ID / cod; Android: descrierea dialogului).
  final String reason;

  /// Titlul și subtitlul dialogului pe Android.
  final String title;
  final String hint;
  final String cancel;
}

/// Face ID / Touch ID / amprentă, cu codul telefonului ca alternativă.
abstract interface class PhotoAuthenticator {
  Future<PhotoLockKind> lockKind();

  Future<UnlockOutcome> unlock(UnlockTexts texts);
}

/// Deblocarea prin `local_auth`.
///
/// Cheia pozelor nu e legată de biometrie: deblocarea deschide ecranul, iar criptarea
/// protejează fișierele copiate de pe telefon (limită spusă la aprobarea planului).
class DevicePhotoAuthenticator implements PhotoAuthenticator {
  DevicePhotoAuthenticator([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<PhotoLockKind> lockKind() async {
    try {
      if (!await _auth.isDeviceSupported()) return PhotoLockKind.none;
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final biometrics = await _auth.getAvailableBiometrics();
        if (biometrics.contains(BiometricType.face)) return PhotoLockKind.faceId;
        if (biometrics.contains(BiometricType.fingerprint)) return PhotoLockKind.touchId;
      }
      return PhotoLockKind.screenLock;
    } on Object {
      // Nu știm: presupunem că telefonul are blocare, ca pozele să rămână protejate.
      return PhotoLockKind.screenLock;
    }
  }

  @override
  Future<UnlockOutcome> unlock(UnlockTexts texts) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: texts.reason,
        // Pe iOS textele implicite vin traduse de sistem; pe Android sunt în engleză.
        authMessages: [
          AndroidAuthMessages(signInTitle: texts.title, signInHint: texts.hint, cancelButton: texts.cancel),
        ],
      );
      return ok ? UnlockOutcome.unlocked : UnlockOutcome.canceled;
    } on LocalAuthException catch (error) {
      return outcomeFor(error.code);
    } on PlatformException {
      return UnlockOutcome.failed;
    }
  }

  /// Ce înseamnă pentru poze fiecare eroare din `local_auth`.
  @visibleForTesting
  static UnlockOutcome outcomeFor(LocalAuthExceptionCode code) => switch (code) {
    LocalAuthExceptionCode.noCredentialsSet => UnlockOutcome.noLock,
    LocalAuthExceptionCode.userCanceled ||
    LocalAuthExceptionCode.systemCanceled ||
    LocalAuthExceptionCode.timeout ||
    LocalAuthExceptionCode.userRequestedFallback ||
    LocalAuthExceptionCode.authInProgress => UnlockOutcome.canceled,
    LocalAuthExceptionCode.temporaryLockout || LocalAuthExceptionCode.biometricLockout => UnlockOutcome.lockedOut,
    LocalAuthExceptionCode.uiUnavailable ||
    LocalAuthExceptionCode.noBiometricsEnrolled ||
    LocalAuthExceptionCode.noBiometricHardware ||
    LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
    LocalAuthExceptionCode.deviceError ||
    LocalAuthExceptionCode.unknownError => UnlockOutcome.failed,
  };
}
