import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/data/cloud_equipment_recognizer.dart';
import 'package:forma/features/onboarding/data/supabase_recognition_gateway.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Un JWT nesemnat, valabil o oră: clientul îl citește doar ca să știe când expiră.
String _token() {
  String part(Map<String, Object?> json) => base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp = DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.${part({'sub': 'u1', 'role': 'authenticated', 'exp': exp})}.semnatura';
}

/// Fără funcția publicată (aplicația unită în `main` înainte de măsurătoare): serverul Supabase
/// răspunde 404 la `functions/v1/recognize-equipment`. Clientul real, cu sesiune, trebuie să ducă
/// poza la alegerea manuală, fără excepții. Serverul e unul local, pe 127.0.0.1, care imită
/// răspunsul gateway-ului Supabase.
void main() {
  late HttpServer server;
  late SupabaseClient client;
  final requests = <(String, String?)>[];

  setUp(() async {
    requests.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests.add((request.uri.path, request.headers.value('authorization')));
      await request.drain<void>();
      request.response
        ..statusCode = HttpStatus.notFound
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'code': 'NOT_FOUND', 'message': 'Requested function was not found'}));
      await request.response.close();
    });
    client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'cheie-publica-de-test',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final token = _token();
    await client.auth.recoverSession(
      jsonEncode({
        'access_token': token,
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'r',
        'user': {'id': 'u1', 'aud': 'authenticated', 'created_at': '2026-12-24T00:00:00Z'},
      }),
    );
  });

  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  test('gateway-ul: 404 de la server → „n-a mers”, nu o excepție necunoscută', () async {
    expect(client.auth.currentSession, isNotNull);
    final gateway = SupabaseRecognitionGateway(client);
    await expectLater(
      gateway.recognize(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]), profile: EquipmentProfileKind.gym),
      throwsA(isA<RecognitionGatewayException>().having((e) => e.failure, 'failure', RecognitionFailure.failed)),
    );
    expect(requests.single.$1, '/functions/v1/recognize-equipment');
    expect(requests.single.$2, startsWith('Bearer '), reason: 'cererea pleacă cu sesiunea contului');
  });

  test('recunoașterea în cloud: funcția lipsă → alegerea manuală, cu motivul „n-a mers”', () async {
    final recognizer = CloudEquipmentRecognizer(
      gateway: SupabaseRecognitionGateway(client),
      prepare: (bytes) async => bytes,
    );
    final result = await recognizer.recognize(
      CapturedPhoto(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9])),
      profile: EquipmentProfileKind.home,
    );
    expect(result, isA<RecognitionManual>().having((r) => r.reason, 'reason', ManualReason.failed));
    expect(requests, hasLength(1));
  });
}
