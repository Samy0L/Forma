import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/account_widgets.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/data/group_request_repository.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/group_request.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';

/// Cererea de grup (Etapa 5, pasul 11): `CerereGrup`, „În curs de aprobare”, `CerereTrimisa` și
/// răspunsul adminului.
void main() {
  setUpAll(loadAppFonts);
  const adult = CommunitySettings(age: AgeAnswer.atLeast18);
  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);
  const empty = CommunityZone(id: 'f', city: 'Florești', members: null, groups: []);
  final created = DateTime(2026, 12, 16, 10);

  GroupRequest mine(GroupRequestStatus status, {bool moderator = false, String? reason, bool seen = false}) =>
      GroupRequest(
        id: 'r1',
        status: status,
        wantsModerator: moderator,
        createdAt: created,
        decidedAt: status == GroupRequestStatus.pending ? null : DateTime.now().subtract(const Duration(hours: 1)),
        reason: reason,
        seen: seen,
      );

  FakeAccountRepository signedIn() {
    final account = FakeAccountRepository()
      ..emitUser(const AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true));
    final p = account.profile;
    account.profile = AccountProfile(
      firstName: p.firstName,
      lastName: p.lastName,
      phone: p.phone,
      email: p.email,
      locality: p.locality,
      avatar: p.avatar,
      memberSince: DateTime(2026, 10, 1),
      ageGroup: AgeGroup.atLeast18,
    );
    addTearDown(account.dispose);
    return account;
  }

  Future<void> open(
    WidgetTester tester,
    InMemoryGroupRequestRepository requests, {
    CommunityZone? zone = empty,
    CommunitySettings community = adult,
    FakeAccountRepository? account,
    String route = AppRoutes.community,
  }) => pumpForma(
    tester,
    route: route,
    savedPlan: designSavedPlan(),
    community: community,
    communityDirectory: TestCommunityDirectory(zone),
    groupRequestRepository: requests,
    accountRepository: account,
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('fără grup: cererea cu bifa de moderator, apoi cererea trimisă', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: const GroupRequestState(hasGroups: false, pendingByOther: false),
    );
    await open(tester, requests, community: inChat);
    expect(find.text('ÎNCĂ NU EXISTĂ UN GRUP ÎN FLOREȘTI'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Începători'), findsOneWidget);
    expect(find.text('Antrenament acasă'), findsOneWidget);
    expect(find.textContaining('Te anunțăm în aplicație'), findsOneWidget);
    expect(find.text('Intră în grup'), findsNothing);
    expect(find.text('Schimbă localitatea'), findsNothing, reason: 'fără server nu există profil');

    final checkbox = find.byType(AccountCheckbox);
    expect(tester.getSize(checkbox).height, greaterThanOrEqualTo(44));
    await tapVisible(tester, checkbox);
    await tapVisible(tester, find.text('Cere grupul Florești'));
    expect(requests.calls, ['request:true']);

    expect(find.text('GRUPUL FLOREȘTI'), findsOneWidget);
    expect(find.text('ÎN VERIFICARE'), findsOneWidget);
    expect(find.text('Cerere trimisă'), findsOneWidget);
    expect(find.textContaining('cu tine ca moderator local'), findsOneWidget);
    expect(find.text('Verificare de către un admin'), findsOneWidget);
    expect(find.text('Grupul apare în aplicație'), findsOneWidget);
    expect(find.textContaining('Ești moderatorul local', findRichText: true), findsOneWidget);
    expect(find.textContaining('Motivul îl scrie adminul', findRichText: true), findsOneWidget);
  });

  testWidgets('„Retrage cererea” cere confirmare; după retragere se poate cere din nou', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: GroupRequestState(hasGroups: false, pendingByOther: false, mine: mine(GroupRequestStatus.pending)),
    );
    await open(tester, requests);
    expect(find.text('GRUPUL FLOREȘTI'), findsOneWidget);
    expect(find.textContaining('cu tine ca moderator local'), findsNothing);
    expect(find.textContaining('Primul mesaj îl poți scrie tu.', findRichText: true), findsOneWidget);

    await tapVisible(tester, find.text('Retrage cererea'));
    expect(find.text('RETRAGI CEREREA?'), findsOneWidget);
    await tester.tap(find.text('Renunță'));
    await tester.pumpAndSettle();
    expect(requests.calls, isEmpty);

    await tapVisible(tester, find.text('Retrage cererea'));
    await tester.tap(find.descendant(of: find.byType(AppBottomSheet), matching: find.text('Retrage cererea')));
    await tester.pumpAndSettle();
    expect(requests.calls, ['withdraw']);
    expect(find.text('Cere grupul Florești'), findsOneWidget);
  });

  testWidgets('retragerea care nu merge: mesajul, cererea rămâne', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: GroupRequestState(hasGroups: false, pendingByOther: false, mine: mine(GroupRequestStatus.pending)),
    )..failNext = const GroupRequestException(GroupRequestFailure.network);
    await open(tester, requests);
    await tapVisible(tester, find.text('Retrage cererea'));
    await tester.tap(find.descendant(of: find.byType(AppBottomSheet), matching: find.text('Retrage cererea')));
    await tester.pumpAndSettle();
    expect(find.textContaining('n-a putut fi retrasă'), findsOneWidget);
    expect(find.text('GRUPUL FLOREȘTI'), findsOneWidget);
  });

  testWidgets('cererea altcuiva: „În curs de aprobare”, fără buton și fără bifă', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: const GroupRequestState(hasGroups: false, pendingByOther: true),
    );
    await open(tester, requests);
    expect(find.text('GRUPUL FLOREȘTI E ÎN CURS DE APROBARE'), findsOneWidget);
    expect(find.textContaining('Cineva din localitate'), findsOneWidget);
    expect(find.byType(AccountCheckbox), findsNothing);
    expect(find.textContaining('Cere grupul'), findsNothing);
  });

  testWidgets('refuzul serverului la trimitere: mesajul sub buton', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: const GroupRequestState(hasGroups: false, pendingByOther: false),
    )..failNext = GroupRequestException(GroupRequestFailure.tooSoon, DateTime.utc(2026, 12, 26));
    await open(tester, requests);
    await tapVisible(tester, find.text('Cere grupul Florești'));
    expect(find.text('Poți cere din nou grupul de pe 26 decembrie 2026.'), findsOneWidget);
    expect(find.text('Cere grupul Florești'), findsOneWidget);
    expect(requests.calls, ['request:false']);
  });

  testWidgets('cu cont: pastila localității și „Schimbă localitatea”', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: const GroupRequestState(hasGroups: false, pendingByOther: false),
    );
    await open(tester, requests, account: signedIn());
    expect(find.textContaining(', jud. '), findsOneWidget);
    expect(find.text('Schimbă localitatea'), findsOneWidget);
  });

  testWidgets('aprobarea: foaia o dată la deschidere, apoi marcată văzută', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: GroupRequestState(
        hasGroups: true,
        pendingByOther: false,
        mine: mine(GroupRequestStatus.approved, moderator: true),
      ),
    );
    await open(tester, requests, zone: CommunityTestData.zone, community: inChat);
    expect(find.text('GRUPUL CLUJ-NAPOCA A FOST APROBAT'), findsOneWidget);
    expect(find.textContaining('Ești moderatorul local'), findsOneWidget);
    await tester.tap(find.text('Am înțeles'));
    await tester.pumpAndSettle();
    expect(requests.calls, ['markSeen']);
    expect(find.text('GRUPUL CLUJ-NAPOCA A FOST APROBAT'), findsNothing);
    expect(requests.state?.unseenAnswer, isNull);
  });

  testWidgets('respingerea: foaia cu motivul, apoi cardul deasupra cererii', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: GroupRequestState(
        hasGroups: false,
        pendingByOther: false,
        mine: mine(GroupRequestStatus.rejected, reason: 'Localitatea e prea aproape de Cluj-Napoca.'),
      ),
    );
    await open(tester, requests, route: AppRoutes.today);
    expect(find.byKey(const ValueKey('tab-unread-dot')), findsOneWidget);
    expect(find.text('Cererea nu a fost aprobată'), findsNothing, reason: 'foaia apare doar pe Comunitate');

    await tester.tap(find.text('Comunitate'));
    await tester.pumpAndSettle();
    expect(find.text('CEREREA NU A FOST APROBATĂ'), findsOneWidget);
    expect(find.text('Motiv: Localitatea e prea aproape de Cluj-Napoca.'), findsOneWidget);
    await tester.tap(find.text('Am înțeles'));
    await tester.pumpAndSettle();
    expect(requests.calls, ['markSeen']);
    expect(find.textContaining('Cererea nu a fost aprobată', findRichText: true), findsOneWidget);
    expect(find.textContaining('Motiv: Localitatea e prea aproape', findRichText: true), findsOneWidget);
    expect(find.text('Cere grupul Florești'), findsOneWidget);

    await tester.tap(find.text('Azi'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tab-unread-dot')), findsNothing);
  });
}
