import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/community/domain/community_settings.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';

void main() {
  const adult = CommunitySettings(age: AgeAnswer.atLeast18);
  const rule =
      'Fii respectuos: fără insulte, hărțuire sau discriminare. '
      'Detalii în Termeni, la „Conținut interzis și urmări”.';

  testWidgets('fără server: regula trimite la Termeni, dar linkul lipsește (nu există documente)', (tester) async {
    await pumpForma(tester, route: AppRoutes.community, savedPlan: designSavedPlan(), community: adult);
    expect(find.text(rule), findsOneWidget);
    expect(find.text('Deschide Termenii'), findsNothing);
  });

  testWidgets('cu server: „Deschide Termenii” deschide Termenii în vigoare', (tester) async {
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
    final links = FakeLinkOpener();
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: adult,
      accountRepository: account,
      linkOpener: links,
    );
    expect(find.text(rule), findsOneWidget);
    await tapVisible(tester, find.text('Deschide Termenii'));
    expect(links.opened, [Uri.parse('https://example.com/terms')]);
  });
}
