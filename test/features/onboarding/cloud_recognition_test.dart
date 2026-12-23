import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/account/data/account_repository.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/account_providers.dart';
import 'package:forma/features/onboarding/data/cloud_equipment_recognizer.dart';
import 'package:forma/features/onboarding/data/manual_equipment_recognizer.dart';
import 'package:forma/features/onboarding/data/mock_equipment_recognizer.dart';
import 'package:forma/features/onboarding/data/supabase_recognition_gateway.dart';
import 'package:forma/features/onboarding/domain/cloud_answer.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/presentation/onboarding_services.dart';

import '../../support/fake_account_repository.dart';

Map<String, Object?> answer(
  String status, {
  String? type,
  List<String> alternatives = const [],
  num confidence = 0.9,
}) => {'status': status, 'type': type, 'alternatives': alternatives, 'confidence': confidence};

/// Funcția de pe server, falsă: întoarce [reply] sau aruncă [failure].
class FakeGateway implements RecognitionGateway {
  FakeGateway({this.reply, this.failure});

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

void main() {
  group('CloudAnswer', () {
    test('sigur: aparatul cu încrederea modelului', () {
      final r = CloudAnswer.parse(answer('confident', type: 'romanChair', confidence: 0.93)) as RecognitionFound;
      final primary = r.result.primary!;
      expect(primary.type, EquipmentType.romanChair);
      expect(primary.confidence, 0.93);
      expect(primary.toItem(), const EquipmentItem.confirmed(EquipmentType.romanChair));
    });

    test('sigur sub prag rămâne sigur pe ecran', () {
      final r = CloudAnswer.parse(answer('confident', type: 'abWheel', confidence: 0.4)) as RecognitionFound;
      expect(r.result.primary!.confidence, EquipmentRecognizer.confidentThreshold);
    });

    test('nesigur: variantele, cu prima drept tip când lipsește', () {
      final r =
          CloudAnswer.parse(answer('unsure', alternatives: ['barbell', 'ezBar'], confidence: 0.4)) as RecognitionUnsure;
      expect(r.detection.type, EquipmentType.barbell);
      expect(r.detection.alternatives, [EquipmentType.barbell, EquipmentType.ezBar]);
      expect(
        r.detection.toItem(),
        const EquipmentItem.unsure(EquipmentType.barbell, [EquipmentType.barbell, EquipmentType.ezBar]),
      );
    });

    test('nimic: „N-am recunoscut”', () {
      final r = CloudAnswer.parse(answer('none', confidence: 0.8)) as RecognitionFound;
      expect(r.result.detections, isEmpty);
    });

    test('câmpul „remaining” al funcției e acceptat', () {
      expect(CloudAnswer.parse({...answer('none'), 'remaining': 12}), isA<RecognitionFound>());
    });

    test('răspunsurile care nu respectă regulile sunt refuzate', () {
      final cases = <String, Object?>{
        'nu e obiect': [1],
        'câmp în plus': {...answer('none'), 'x': 1},
        'câmp lipsă': {'status': 'none', 'type': null, 'alternatives': <String>[]},
        'tip necunoscut': answer('confident', type: 'treadmill'),
        'sigur fără tip': answer('confident'),
        'sigur cu variante': answer('confident', type: 'barbell', alternatives: ['barbell', 'ezBar']),
        'nesigur cu o variantă': answer('unsure', alternatives: ['barbell']),
        'nesigur cu patru': answer('unsure', alternatives: ['barbell', 'ezBar', 'dumbbells', 'flatBench']),
        'tip în afara variantelor': answer('unsure', type: 'abWheel', alternatives: ['barbell', 'ezBar']),
        'variante repetate': answer('unsure', alternatives: ['barbell', 'barbell']),
        'nimic cu tip': answer('none', type: 'barbell'),
        'încredere peste 1': answer('confident', type: 'barbell', confidence: 1.5),
        'încredere text': {...answer('confident', type: 'barbell'), 'confidence': '0.9'},
        'status necunoscut': answer('maybe', type: 'barbell'),
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        expect(() => CloudAnswer.parse(value), throwsFormatException, reason: key);
      }
    });
  });

  group('CloudEquipmentRecognizer', () {
    final photo = CapturedPhoto(Uint8List.fromList([1, 2, 3]));
    Future<Uint8List> prepare(Uint8List bytes) async => Uint8List.fromList([9, ...bytes]);

    test('trimite poza pregătită, cu profilul', () async {
      final gateway = FakeGateway(reply: answer('confident', type: 'wallCable'));
      final recognizer = CloudEquipmentRecognizer(gateway: gateway, prepare: prepare);
      final r = await recognizer.recognize(photo, profile: EquipmentProfileKind.home);
      expect((r as RecognitionFound).result.primary!.type, EquipmentType.wallCable);
      expect(gateway.calls.single.$1, [9, 1, 2, 3]);
      expect(gateway.calls.single.$2, EquipmentProfileKind.home);
    });

    test('erorile duc la alegerea manuală, cu motivul potrivit', () async {
      const expected = {
        RecognitionFailure.unauthorized: ManualReason.noAccount,
        RecognitionFailure.consentRequired: ManualReason.noConsent,
        RecognitionFailure.dailyLimit: ManualReason.dailyLimit,
        RecognitionFailure.offline: ManualReason.offline,
        RecognitionFailure.failed: ManualReason.failed,
      };
      for (final MapEntry(key: failure, value: reason) in expected.entries) {
        final recognizer = CloudEquipmentRecognizer(
          gateway: FakeGateway(failure: failure),
          prepare: prepare,
        );
        final r = await recognizer.recognize(photo, profile: EquipmentProfileKind.gym);
        expect((r as RecognitionManual).reason, reason, reason: failure.name);
      }
    });

    test('un răspuns invalid sau o poză care nu se poate citi: manual, fără apel în al doilea caz', () async {
      final invalid = CloudEquipmentRecognizer(
        gateway: FakeGateway(reply: answer('maybe')),
        prepare: prepare,
      );
      expect(
        ((await invalid.recognize(photo, profile: EquipmentProfileKind.gym)) as RecognitionManual).reason,
        ManualReason.failed,
      );

      final gateway = FakeGateway(reply: answer('none'));
      final unreadable = CloudEquipmentRecognizer(
        gateway: gateway,
        prepare: (_) async => throw const FormatException('poză'),
      );
      final r = await unreadable.recognize(photo, profile: EquipmentProfileKind.gym);
      expect((r as RecognitionManual).reason, ManualReason.failed);
      expect(gateway.calls, isEmpty);
    });

    test('codurile funcției', () {
      expect(SupabaseRecognitionGateway.failureFor(401), RecognitionFailure.unauthorized);
      expect(SupabaseRecognitionGateway.failureFor(403), RecognitionFailure.consentRequired);
      expect(SupabaseRecognitionGateway.failureFor(429), RecognitionFailure.dailyLimit);
      for (final status in [400, 413, 422, 500, 502, 503]) {
        expect(SupabaseRecognitionGateway.failureFor(status), RecognitionFailure.failed, reason: '$status');
      }
      expect(SupabaseRecognitionGateway.profileWire(EquipmentProfileKind.gym), 'sala');
      expect(SupabaseRecognitionGateway.profileWire(EquipmentProfileKind.home), 'acasa');
    });
  });

  group('equipmentRecognizerProvider', () {
    late FakeAccountRepository accounts;
    setUp(() => accounts = FakeAccountRepository());
    tearDown(() => accounts.dispose());

    ProviderContainer container({RecognitionGateway? gateway, bool server = true}) {
      final c = ProviderContainer(
        overrides: [
          recognitionGatewayProvider.overrideWithValue(server ? (gateway ?? FakeGateway()) : null),
          accountRepositoryProvider.overrideWithValue(server ? accounts : null),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    // Ca în Scanare: providerul e ascultat (fără ascultători, Riverpod îl pune pe pauză).
    Future<EquipmentRecognizer> pick(ProviderContainer c) {
      c.listen(equipmentRecognizerProvider, (_, _) {});
      return c.read(equipmentRecognizerProvider.future);
    }

    test('fără server: simulată', () async {
      expect(await pick(container(server: false)), isA<MockEquipmentRecognizer>());
    });

    test('fără cont: manuală', () async {
      final r = await pick(container());
      expect((r as ManualEquipmentRecognizer).reason, ManualReason.noAccount);
    });

    test('cu cont, fără acord: manuală; cu acord: în cloud', () async {
      accounts.emitUser(const AccountUser(id: 'u1', email: 'a@b.ro', emailConfirmed: true));
      final c = container();
      expect(((await pick(c)) as ManualEquipmentRecognizer).reason, ManualReason.noConsent);

      accounts.consents = const ConsentState({ConsentKind.equipmentRecognition: true});
      c.invalidate(accountConsentsProvider);
      expect(await pick(c), isA<CloudEquipmentRecognizer>());

      // Retras: imediat manual.
      accounts.consents = const ConsentState({ConsentKind.equipmentRecognition: false});
      c.invalidate(accountConsentsProvider);
      expect(((await pick(c)) as ManualEquipmentRecognizer).reason, ManualReason.noConsent);
    });

    test('acordurile nu se pot citi: manuală, „fără internet”', () async {
      accounts.dispose();
      accounts = _OfflineConsents()..emitUser(const AccountUser(id: 'u1', email: 'a@b.ro', emailConfirmed: true));
      final r = await pick(container());
      expect((r as ManualEquipmentRecognizer).reason, ManualReason.offline);
    });
  });
}

/// Contul există, dar acordurile nu se pot citi (Riverpod reîncearcă, deci eroarea e permanentă).
class _OfflineConsents extends FakeAccountRepository {
  @override
  Future<ConsentState> fetchConsents() async => throw const AccountException(AccountFailure.network);
}
