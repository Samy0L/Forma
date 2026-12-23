import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/domain/account_rules.dart';
import 'package:forma/features/account/presentation/account_providers.dart';
import 'package:forma/features/account/presentation/consents_screen.dart';
import 'package:forma/features/profile/presentation/avatar_screen.dart';
import 'package:forma/features/profile/presentation/personal_data_screen.dart';

import '../support/app_harness.dart';
import '../support/fake_account_repository.dart';
import '../support/plan_fixtures.dart';
import '../support/touch_targets.dart';

/// Ecranele contului și ale Profilului din Etapa 5 pe ecranul mic și cu text mare (pasul 16):
/// nimic nu depășește ecranul, totul se poate derula până jos, iar zonele de atingere au 44×44.
void main() {
  setUpAll(loadAppFonts);

  const user = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

  /// Derulează lista ecranului până jos, verificând zonele de atingere pe drum.
  /// [screen]: ecranul de deasupra (cel de dedesubt rămâne construit, dar acoperit).
  Future<void> check(WidgetTester tester, String reason, {Finder? screen}) async {
    expect(tester.takeException(), isNull, reason: '$reason (la deschidere)');
    final scrollables = find.byType(Scrollable).hitTestable();
    final list = screen == null ? scrollables.first : find.descendant(of: screen, matching: scrollables).first;
    final seen = <RenderMinTouchTarget>{};
    checkTouchTargets(tester, list, seen, within: screen);
    for (var i = 0; i < 8; i++) {
      await tester.drag(list, const Offset(0, -300), warnIfMissed: false);
      await tester.pumpAndSettle();
      checkTouchTargets(tester, list, seen, within: screen);
    }
    expect(tester.takeException(), isNull, reason: reason);
  }

  for (final locale in AppLocales.supported) {
    final ro = locale == AppLocales.ro;
    for (final (name, size, textScale) in [
      ('320×568', smallScreen, 1.0),
      ('390×844 · text 1,3×', designScreen, 1.3),
      ('320×568 · text 1,3×', smallScreen, 1.3),
    ]) {
      final tag = '${locale.languageCode} · $name';

      testWidgets('ContNou cu erori, Acorduri, Autentificare cu linkul expirat, Parolă nouă · $tag', (tester) async {
        final account = FakeAccountRepository();
        addTearDown(account.dispose);
        final container = await pumpForma(
          tester,
          route: AppRoutes.accountSignUp,
          accountRepository: account,
          size: size,
          textScale: textScale,
          locale: locale,
        );
        // Erorile de sub câmpuri, după „Continuă” cu formularul gol.
        await tapVisible(tester, find.text(ro ? 'Continuă' : 'Continue'));
        await check(tester, 'ContNou cu erori');

        container
            .read(signUpDraftProvider.notifier)
            .update(
              SignUpDraft(
                firstName: 'Andrei',
                email: 'andrei@exemplu.ro',
                password: 'parola-buna',
                locality: FakeAccountRepository.defaultLocalities.first,
              ),
            );
        final router = container.read(routerProvider);
        for (final route in [
          AppRoutes.accountConsents,
          AppRoutes.accountSignInLinkExpired,
          AppRoutes.accountNewPassword,
        ]) {
          router.go(route);
          await tester.pumpAndSettle();
          await check(tester, route);
        }
      });

      testWidgets('Profil, Date personale, Avatar, Acordurile din Profil · $tag', (tester) async {
        final account = FakeAccountRepository()..emitUser(user);
        addTearDown(account.dispose);
        final container = await pumpForma(
          tester,
          route: AppRoutes.profile,
          savedPlan: designSavedPlan(),
          accountRepository: account,
          size: size,
          textScale: textScale,
          locale: locale,
        );
        await check(tester, 'Profil');
        final router = container.read(routerProvider);
        for (final (route, screen) in [
          (AppRoutes.profilePersonal, PersonalDataScreen),
          (AppRoutes.profileAvatar, AvatarScreen),
          (AppRoutes.profileConsents, ConsentsScreen),
        ]) {
          router.push(route);
          await tester.pumpAndSettle();
          await check(tester, route, screen: find.byType(screen));
          router.pop();
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
