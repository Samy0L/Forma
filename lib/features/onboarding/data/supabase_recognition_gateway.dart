import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/equipment.dart';
import 'cloud_equipment_recognizer.dart';

/// Apelul spre funcția `recognize-equipment` prin clientul Supabase (cu sesiunea contului).
class SupabaseRecognitionGateway implements RecognitionGateway {
  SupabaseRecognitionGateway(this._client, {this.timeout = const Duration(seconds: 25)});

  static const String function = 'recognize-equipment';

  final SupabaseClient _client;

  /// După atât, poza trece la alegerea manuală (funcția are propria limită, mai mică).
  final Duration timeout;

  /// Profilul, cu numele din `equipment_recognition.json`.
  static String profileWire(EquipmentProfileKind profile) => switch (profile) {
    EquipmentProfileKind.gym => 'sala',
    EquipmentProfileKind.home => 'acasa',
  };

  @override
  Future<Object?> recognize(Uint8List jpeg, {required EquipmentProfileKind profile}) async {
    if (_client.auth.currentSession == null) throw const RecognitionGatewayException(RecognitionFailure.unauthorized);
    try {
      final response = await _client.functions
          .invoke(function, body: {'image': base64Encode(jpeg), 'profile': profileWire(profile)})
          .timeout(timeout);
      final data = response.data;
      return data is String ? jsonDecode(data) : data;
    } on FunctionsFetchException {
      // Cererea n-a plecat sau n-a primit răspuns (fără rețea, server oprit).
      throw const RecognitionGatewayException(RecognitionFailure.offline);
    } on FunctionException catch (e) {
      throw RecognitionGatewayException(failureFor(e.status));
    } on TimeoutException {
      throw const RecognitionGatewayException(RecognitionFailure.failed);
    } on FormatException {
      throw const RecognitionGatewayException(RecognitionFailure.failed);
    }
  }

  /// Codul HTTP al funcției → ce vede utilizatorul.
  static RecognitionFailure failureFor(int status) => switch (status) {
    401 => RecognitionFailure.unauthorized,
    403 => RecognitionFailure.consentRequired,
    429 => RecognitionFailure.dailyLimit,
    _ => RecognitionFailure.failed,
  };
}
