import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/cloud_answer.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';

/// Fișierul comun cu funcția `recognize-equipment` și cu `tool/vision_eval`.
Map<String, dynamic> _read(String name) =>
    jsonDecode(File('supabase/functions/_shared/$name').readAsStringSync()) as Map<String, dynamic>;

/// Ce trimite funcția spre aplicație după un răspuns valid (`toWire` din `handler.ts`).
Map<String, Object?> _wire(Map<String, dynamic> answer) => {
      'status': answer['status'],
      'type': answer['type'],
      'alternatives': answer['status'] == 'unsure' ? answer['alternatives'] : const <String>[],
      'confidence': answer['confidence'],
      'remaining': 12,
    };

void main() {
  final spec = _read('equipment_recognition.json');
  final cases = _read('equipment_recognition_cases.json');

  test('tipurile din fișierul comun sunt exact EquipmentType, în aceeași ordine', () {
    final ids = [for (final t in spec['types'] as List) (t as Map)['id']];
    expect(ids, [for (final t in EquipmentType.values) t.name]);
  });

  test('pragul și numărul de variante sunt aceleași', () {
    expect(spec['confident_threshold'], EquipmentRecognizer.confidentThreshold);
    expect(spec['max_alternatives'], CloudAnswer.maxAlternatives);
    expect(spec['statuses'], ['confident', 'unsure', 'none']);
  });

  test('fiecare răspuns valid, trimis de funcție, e primit de aplicație ca atare', () {
    for (final c in (cases['valid'] as List).cast<Map<String, dynamic>>()) {
      final answer = c['answer'] as Map<String, dynamic>;
      final recognition = CloudAnswer.parse(_wire(answer));
      final type = answer['type'] == null ? null : EquipmentType.values.byName(answer['type'] as String);
      final confidence = (answer['confidence'] as num).toDouble();
      switch (answer['status']) {
        case 'confident':
          final primary = (recognition as RecognitionFound).result.primary!;
          expect(primary.type, type, reason: c['name'] as String);
          final shown = confidence < EquipmentRecognizer.confidentThreshold
              ? EquipmentRecognizer.confidentThreshold
              : confidence;
          expect(primary.confidence, shown, reason: c['name'] as String);
        case 'unsure':
          final detection = (recognition as RecognitionUnsure).detection;
          expect(detection.type, type, reason: c['name'] as String);
          expect(
            detection.alternatives,
            [for (final a in answer['alternatives'] as List) EquipmentType.values.byName(a as String)],
          );
        case 'none':
          expect((recognition as RecognitionFound).result.detections, isEmpty, reason: c['name'] as String);
      }
    }
  });

  test('răspunsurile invalide pe care le-ar putea primi direct sunt refuzate și de aplicație', () {
    var checked = 0;
    for (final c in (cases['invalid'] as List).cast<Map<String, dynamic>>()) {
      final Object? decoded;
      try {
        decoded = jsonDecode(c['text'] as String);
      } on FormatException {
        continue; // Nu e JSON: funcția nu l-ar trimite, iar clientul HTTP oricum nu l-ar decoda.
      }
      expect(() => CloudAnswer.parse(decoded), throwsFormatException, reason: c['name'] as String);
      checked++;
    }
    expect(checked, greaterThan(15));
  });
}
