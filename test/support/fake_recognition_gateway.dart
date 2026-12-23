import 'dart:typed_data';

import 'package:forma/features/onboarding/data/cloud_equipment_recognizer.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';

/// Răspunsul funcției `recognize-equipment`, ca JSON.
Map<String, Object?> recognitionAnswer(
  String status, {
  String? type,
  List<String> alternatives = const [],
  num confidence = 0.9,
}) => {'status': status, 'type': type, 'alternatives': alternatives, 'confidence': confidence};

/// Funcția de pe server, falsă: întoarce [reply] sau aruncă [failure]; ține minte pozele primite.
class FakeRecognitionGateway implements RecognitionGateway {
  FakeRecognitionGateway({this.reply, this.failure});

  Object? reply;
  RecognitionFailure? failure;
  final List<(Uint8List, EquipmentProfileKind)> calls = [];

  @override
  Future<Object?> recognize(Uint8List jpeg, {required EquipmentProfileKind profile}) async {
    calls.add((jpeg, profile));
    if (failure case final f?) throw RecognitionGatewayException(f);
    return reply;
  }
}
