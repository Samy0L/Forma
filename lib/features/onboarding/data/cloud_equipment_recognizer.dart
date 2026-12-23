import 'dart:typed_data';

import '../domain/cloud_answer.dart';
import '../domain/equipment.dart';
import '../domain/equipment_recognizer.dart';

/// De ce n-a mers apelul spre funcția `recognize-equipment`.
enum RecognitionFailure {
  /// Sesiunea lipsește sau a expirat (401).
  unauthorized,

  /// Serverul nu găsește acordul (403): retras din alt loc sau neînregistrat.
  consentRequired,

  /// Limita zilnică de scanări (429).
  dailyLimit,

  /// Fără rețea sau serverul nu răspunde.
  offline,

  /// Orice altceva: timp depășit, poză refuzată, eroarea modelului, funcția neconfigurată.
  failed;

  ManualReason get reason => switch (this) {
    RecognitionFailure.unauthorized => ManualReason.noAccount,
    RecognitionFailure.consentRequired => ManualReason.noConsent,
    RecognitionFailure.dailyLimit => ManualReason.dailyLimit,
    RecognitionFailure.offline => ManualReason.offline,
    RecognitionFailure.failed => ManualReason.failed,
  };
}

class RecognitionGatewayException implements Exception {
  const RecognitionGatewayException(this.failure);

  final RecognitionFailure failure;

  // Fără detaliile răspunsului: nu ajung în jurnale sau în rapoartele de erori.
  @override
  String toString() => 'RecognitionGatewayException(${failure.name})';
}

/// Legătura cu funcția `recognize-equipment`: trimite poza deja pregătită și întoarce JSON-ul
/// răspunsului, sau aruncă [RecognitionGatewayException].
abstract interface class RecognitionGateway {
  Future<Object?> recognize(Uint8List jpeg, {required EquipmentProfileKind profile});
}

/// Recunoașterea în cloud: poza se micșorează pe telefon (latura lungă ≤ 1024 px, JPEG, fără
/// EXIF), apoi pleacă spre funcția de pe server. Orice problemă duce la alegerea manuală.
class CloudEquipmentRecognizer implements EquipmentRecognizer {
  CloudEquipmentRecognizer({required this.gateway, required this.prepare});

  /// Latura lungă maximă (aceeași limită o verifică și funcția).
  static const int maxSide = 1024;

  final RecognitionGateway gateway;

  /// Micșorarea pozei (`preparePhoto` cu [maxSide]).
  final Future<Uint8List> Function(Uint8List) prepare;

  @override
  Future<Recognition> recognize(CapturedPhoto photo, {required EquipmentProfileKind profile}) async {
    final Uint8List jpeg;
    try {
      jpeg = await prepare(photo.bytes);
    } on Object {
      return const RecognitionManual(ManualReason.failed);
    }
    try {
      return CloudAnswer.parse(await gateway.recognize(jpeg, profile: profile));
    } on RecognitionGatewayException catch (e) {
      return RecognitionManual(e.failure.reason);
    } on FormatException {
      return const RecognitionManual(ManualReason.failed);
    }
  }
}
