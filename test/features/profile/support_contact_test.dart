import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/profile/domain/support_contact.dart';
import 'package:forma/features/profile/presentation/profile_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import 'profile_test.dart' show checkScreenTargets, signedIn;

final _contact = SupportContact.parse(email: 'ajutor@forma-app.ro', page: 'https://www.forma-app.ro/ajutor');

void main() {
  group('SupportContact', () {
    test('adresa: doar nume@domeniu.tld, fără spații', () {
      expect(SupportContact.validEmail(' ajutor@forma-app.ro '), 'ajutor@forma-app.ro');
      expect(SupportContact.validEmail('suport+forma@mail.exemplu.ro'), 'suport+forma@mail.exemplu.ro');
      for (final bad in [
        '',
        'ajutor',
        'ajutor@',
        '@forma.ro',
        'ajutor@forma',
        'aju tor@forma.ro',
        'ajutor@forma..ro',
        'ajutor@-forma.ro',
        'a@b@forma.ro',
        'mailto:ajutor@forma.ro',
      ]) {
        expect(SupportContact.validEmail(bad), isNull, reason: bad);
      }
    });

    test('pagina: doar https, cu domeniu, fără nume și parolă', () {
      expect(SupportContact.validPage('https://forma-app.ro/ajutor'), Uri.parse('https://forma-app.ro/ajutor'));
      for (final bad in [
        '',
        'forma-app.ro',
        'http://forma-app.ro',
        'https://',
        'https://localhost/ajutor',
        'https://admin:parola@forma-app.ro',
        'javascript:alert(1)',
        'mailto:ajutor@forma-app.ro',
      ]) {
        expect(SupportContact.validPage(bad), isNull, reason: bad);
      }
    });

    test('o valoare greșită ascunde doar rândul ei', () {
      final onlyPage = SupportContact.parse(email: 'nu-e-email', page: 'https://forma-app.ro');
      expect(onlyPage.email, isNull);
      expect(onlyPage.page, isNotNull);
      expect(onlyPage.isEmpty, isFalse);
      expect(SupportContact.parse(email: '', page: 'http://forma-app.ro').isEmpty, isTrue);
      expect(SupportContact.none.isEmpty, isTrue);
    });

    test('mailto cu subiectul (spațiu ca %20) și domeniul paginii fără www', () {
      final mailto = _contact.mailto('Forma: ajutor')!;
      expect(mailto.toString(), 'mailto:ajutor@forma-app.ro?subject=Forma%3A%20ajutor');
      expect(_contact.pageLabel, 'forma-app.ro');
      expect(SupportContact.none.mailto('Forma'), isNull);
    });

    test('fără variabile în build (testele), nimic', () {
      expect(SupportContact.fromEnvironment(), SupportContact.none);
    });
  });

  group('Profil › Ajutor și contact', () {
    setUpAll(loadAppFonts);

    testWidgets('fără adresă și pagină, grupul lipsește', (tester) async {
      await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.profile);
      expect(find.text('AJUTOR ȘI CONTACT'), findsNothing);
      expect(find.text('Scrie-ne'), findsNothing);
    });

    testWidgets('fără cont: „Scrie-ne” deschide emailul, „Pagina de suport” browserul', (tester) async {
      final links = FakeLinkOpener();
      await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: AppRoutes.profile,
        linkOpener: links,
        support: _contact,
      );
      await tester.scrollUntilVisible(find.text('Pagina de suport'), 120);
      await tester.pumpAndSettle();
      expect(find.text('AJUTOR ȘI CONTACT'), findsOneWidget);
      expect(find.text('ajutor@forma-app.ro'), findsOneWidget);
      expect(find.text('forma-app.ro'), findsOneWidget);
      expect(find.bySemanticsLabel('Scrie-ne, ajutor@forma-app.ro'), findsOneWidget);

      await tapVisible(tester, find.text('Scrie-ne'));
      await tapVisible(tester, find.text('Pagina de suport'));
      expect(links.opened, [
        Uri.parse('mailto:ajutor@forma-app.ro?subject=Forma%3A%20ajutor'),
        Uri.parse('https://www.forma-app.ro/ajutor'),
      ]);
      expect(find.textContaining('Am copiat adresa'), findsNothing);
      checkScreenTargets<ProfileScreen>(tester);
    });

    testWidgets('fără aplicație de email: adresa se copiază, cu nota', (tester) async {
      final clipboard = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') clipboard.add((call.arguments as Map)['text'] as String);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final account = FakeAccountRepository()..emitUser(signedIn);
      addTearDown(account.dispose);
      await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: AppRoutes.profile,
        accountRepository: account,
        linkOpener: FakeLinkOpener(opens: false),
        support: _contact,
      );
      await tester.scrollUntilVisible(find.text('Scrie-ne'), 120);
      await tapVisible(tester, find.text('Scrie-ne'));
      expect(clipboard, ['ajutor@forma-app.ro']);
      expect(find.text('Nu am găsit o aplicație de email. Am copiat adresa: ajutor@forma-app.ro'), findsOneWidget);
    });

    testWidgets('doar pagina; ecran mic, text mărit, în engleză', (tester) async {
      await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: AppRoutes.profile,
        size: const Size(320, 568),
        textScale: 1.3,
        locale: AppLocales.en,
        support: SupportContact.parse(email: '', page: 'https://forma-app.ro/help'),
      );
      await tester.scrollUntilVisible(find.text('Support page'), 120);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('HELP AND CONTACT'), findsOneWidget);
      expect(find.text('Email us'), findsNothing);
      checkScreenTargets<ProfileScreen>(tester);
    });
  });
}
