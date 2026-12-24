import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/onboarding/data/cloud_equipment_recognizer.dart';
import 'package:forma/features/onboarding/data/supabase_recognition_gateway.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_recognition_gateway.dart';

const _user = AccountUser(id: 'u1', email: 'ana@example.com', emailConfirmed: true);

void main() {
  late FakeAccountRepository account;
  late FakeRecognitionGateway gateway;
  setUp(() {
    account = FakeAccountRepository();
    gateway = FakeRecognitionGateway(reply: recognitionAnswer('confident', type: 'romanChair', confidence: 0.93));
  });
  tearDown(() => account.dispose());

  Future<ProviderContainer> scan(WidgetTester tester, {bool signIn = true}) async {
    if (signIn) account.emitUser(_user);
    return pumpForma(
      tester,
      route: AppRoutes.scan,
      accountRepository: account,
      services: TestServices(realRecognizer: true, recognitionGateway: gateway),
    );
  }

  Future<void> shoot(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Fotografiază'));
    await tester.pumpAndSettle();
  }

  testWidgets('pe ecranul camerei: „Fotografiază doar aparatul, fără oameni.”', (tester) async {
    await scan(tester);
    expect(find.text('Fotografiază doar aparatul, fără oameni.'), findsOneWidget);
  });

  testWidgets('prima scanare cere acordul; „Accept” îl scrie pe server, apoi poza pleacă', (tester) async {
    final container = await scan(tester);
    await shoot(tester);
    expect(find.text('RECUNOAȘTERE APARATE ÎN CLOUD'), findsOneWidget);
    expect(find.text('Ce pleacă: doar poza, micșorată, fără locație și fără numele tău.'), findsOneWidget);
    expect(find.text('Unde: Google Vertex AI, cu procesarea în Uniunea Europeană.'), findsOneWidget);
    expect(
      find.text('Poza nu se păstrează la noi: nu se salvează pe serverul Forma și nu apare în jurnale.'),
      findsOneWidget,
    );
    expect(gateway.calls, isEmpty, reason: 'nimic nu pleacă înainte de acord');

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: true});
    expect(gateway.calls, hasLength(1));
    // Poza pleacă pregătită: JPEG (fără EXIF), nu PNG-ul camerei simulate.
    expect(gateway.calls.single.$1.sublist(0, 2), [0xFF, 0xD8]);
    expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.romanChair)]);

    // A doua poză: fără foaie.
    await shoot(tester);
    expect(find.text('RECUNOAȘTERE APARATE ÎN CLOUD'), findsNothing);
    expect(gateway.calls, hasLength(2));
  });

  testWidgets('„Aleg manual”: refuzul rămâne pe server, poza nu pleacă, se alege din listă', (tester) async {
    final container = await scan(tester);
    await shoot(tester);
    await tester.tap(find.text('Aleg manual'));
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: false});
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(find.text('Fără acordul pentru recunoașterea în cloud, alegi tu aparatul din listă.'), findsWidgets);
    await tester.enterText(find.byType(EditableText), 'plata');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bancă plată'));
    await tester.pumpAndSettle();
    expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.flatBench)]);

    // Foaia de acord nu mai revine; alegerea manuală, direct.
    await shoot(tester);
    expect(find.text('RECUNOAȘTERE APARATE ÎN CLOUD'), findsNothing);
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('după refuz, linkul din alegerea manuală cere acordul și recunoaște aceeași poză', (tester) async {
    account.consents = const ConsentState({ConsentKind.equipmentRecognition: false});
    final container = await scan(tester);
    await shoot(tester);
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(gateway.calls, isEmpty);

    await tester.tap(find.text('Recunoaștere automată: activează'));
    await tester.pumpAndSettle();
    expect(find.text('CE APARAT E?'), findsNothing);
    expect(find.text('RECUNOAȘTERE APARATE ÎN CLOUD'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: true});
    expect(gateway.calls, hasLength(1), reason: 'aceeași poză, fără o a doua fotografie');
    expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.romanChair)]);

    // De acum, direct în cloud.
    await shoot(tester);
    expect(find.text('CE APARAT E?'), findsNothing);
    expect(gateway.calls, hasLength(2));
  });

  testWidgets('linkul de activare: „Aleg manual” redeschide lista, fără un răspuns nou', (tester) async {
    account.consents = const ConsentState({ConsentKind.equipmentRecognition: false});
    final container = await scan(tester);
    await shoot(tester);
    await tester.tap(find.text('Recunoaștere automată: activează'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aleg manual'));
    await tester.pumpAndSettle();
    expect(account.recorded, isEmpty);
    expect(gateway.calls, isEmpty);
    expect(find.text('CE APARAT E?'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'plata');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bancă plată'));
    await tester.pumpAndSettle();
    expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.flatBench)]);
  });

  testWidgets('linkul de activare: acordul nu se poate scrie, lista revine cu „Fără internet”', (tester) async {
    account.consents = const ConsentState({ConsentKind.equipmentRecognition: false});
    await scan(tester);
    await shoot(tester);
    await tester.tap(find.text('Recunoaștere automată: activează'));
    await tester.pumpAndSettle();
    account.failNext = AccountFailure.network;
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(find.text('Fără internet. Alege aparatul din listă.'), findsWidgets);
    expect(find.text('Recunoaștere automată: activează'), findsNothing);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('„da” pentru un text vechi: poza nu pleacă, foaia cere din nou acordul', (tester) async {
    account.consents = const ConsentState(
      {ConsentKind.equipmentRecognition: true},
      outdated: {ConsentKind.equipmentRecognition},
    );
    await scan(tester);
    await shoot(tester);
    expect(
      find.text('Am schimbat textul acestui acord. Până răspunzi din nou, poza nu pleacă din telefon.'),
      findsOneWidget,
    );
    expect(gateway.calls, isEmpty);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: true});
    expect(gateway.calls, hasLength(1));
  });

  testWidgets('„da” pentru un text vechi, apoi „Aleg manual”: refuzul se scrie, foaia nu revine', (tester) async {
    account.consents = const ConsentState(
      {ConsentKind.equipmentRecognition: true},
      outdated: {ConsentKind.equipmentRecognition},
    );
    await scan(tester);
    await shoot(tester);
    await tester.tap(find.text('Aleg manual'));
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: false});
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('serverul refuză un acord vechi (403): lista, apoi acordurile se citesc din nou', (tester) async {
    account.consents = const ConsentState({ConsentKind.equipmentRecognition: true});
    gateway.failure = RecognitionFailure.consentRequired;
    await scan(tester);
    final reads = account.calls.where((c) => c == 'fetchConsents').length;
    await shoot(tester);
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(find.text('Recunoaștere automată: activează'), findsOneWidget);
    expect(account.calls.where((c) => c == 'fetchConsents').length, greaterThan(reads));
  });

  testWidgets('acordul retras din Profil: fără foaie, alegerea manuală', (tester) async {
    account.consents = const ConsentState({
      ConsentKind.terms: true,
      ConsentKind.privacy: true,
      ConsentKind.equipmentRecognition: false,
    });
    await scan(tester);
    await shoot(tester);
    expect(find.text('RECUNOAȘTERE APARATE ÎN CLOUD'), findsNothing);
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('fără cont: fără foaie, alegerea manuală cu motivul', (tester) async {
    await scan(tester, signIn: false);
    await shoot(tester);
    expect(find.text('RECUNOAȘTERE APARATE ÎN CLOUD'), findsNothing);
    expect(find.text('Recunoașterea automată merge doar cu un cont. Alege aparatul din listă.'), findsWidgets);
    expect(find.text('Recunoaștere automată: activează'), findsNothing);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('acordul nu se poate scrie (fără internet): alegerea manuală, „Fără internet”', (tester) async {
    await scan(tester);
    await shoot(tester);
    account.failNext = AccountFailure.network;
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Fără internet. Alege aparatul din listă.'), findsWidgets);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('funcția nepublicată (404): cu acord, poza ajunge curat la alegerea manuală', (tester) async {
    account.consents = const ConsentState({ConsentKind.equipmentRecognition: true});
    gateway.failure = SupabaseRecognitionGateway.failureFor(404);
    final container = await scan(tester);
    await shoot(tester);
    expect(tester.takeException(), isNull);
    expect(gateway.calls, hasLength(1));
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(find.text('Recunoașterea n-a mers acum. Alege aparatul din listă.'), findsWidgets);
    expect(find.text('Recunoaștere automată: activează'), findsNothing, reason: 'acordul e dat');
    await tester.enterText(find.byType(EditableText), 'plata');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bancă plată'));
    await tester.pumpAndSettle();
    expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.flatBench)]);
    expect(find.text('Recunoașterea n-a mers acum. Alege aparatul din listă.'), findsNothing);
  });

  testWidgets('documentul acordului lipsește pe server: „Accept” nu se poate scrie, alegerea manuală', (tester) async {
    await scan(tester);
    await shoot(tester);
    account.failNext = AccountFailure.rejected;
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('CE APARAT E?'), findsOneWidget);
    expect(find.text('Recunoașterea n-a mers acum. Alege aparatul din listă.'), findsWidgets);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('limita zilnică de pe server: alegerea manuală cu motivul', (tester) async {
    account.consents = const ConsentState({ConsentKind.equipmentRecognition: true});
    gateway.failure = RecognitionFailure.dailyLimit;
    await scan(tester);
    await shoot(tester);
    expect(find.text('Ai folosit toate scanările de azi. Alege aparatul din listă.'), findsWidgets);
    expect(find.text('Recunoaștere automată: activează'), findsNothing);
    expect(gateway.calls, hasLength(1));
  });
}
