import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/data/account_repository.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/confirm_email_screen.dart';
import 'package:forma/features/account/presentation/consents_screen.dart';
import 'package:forma/features/account/presentation/new_password_screen.dart';
import 'package:forma/features/account/presentation/sign_in_screen.dart';
import 'package:forma/features/account/presentation/sign_up_screen.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

/// Ruta de sus (și cele deschise cu `push`).
String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

/// Câmpul de text cu eticheta [label] (EditableText din AppTextField).
Finder field(String label) =>
    find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

Future<void> enter(WidgetTester tester, String label, String text) async {
  final finder = field(label);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
  await tester.pump();
}

Future<void> fillSignUp(WidgetTester tester, {String phone = ''}) async {
  await enter(tester, 'Prenume', 'Andrei');
  await enter(tester, 'Nume · opțional', 'Popescu');
  await enter(tester, 'Email', 'Andrei@Exemplu.ro');
  await enter(tester, 'Parolă', 'parola-buna');
  if (phone.isNotEmpty) await enter(tester, 'Telefon · opțional, pentru recuperarea contului', phone);
  await tapVisible(tester, find.text('Caută, ex. Cluj-Napoca'));
  await tester.enterText(
    find.descendant(of: find.byType(LocalitySearchSheet), matching: find.byType(EditableText)),
    'cluj',
  );
  await tester.pump(LocalitySearchSheet.debounce);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Cluj-Napoca'));
  await tester.pumpAndSettle();
}

/// Zonele de atingere din ecranul de sus ([screen]); cel de dedesubt rămâne în arbore.
void checkScreenTargets<T extends Widget>(WidgetTester tester) {
  final screen = find.byType(T);
  checkTouchTargets(
    tester,
    find.descendant(of: screen, matching: find.byType(Scrollable)).first,
    <RenderMinTouchTarget>{},
    within: screen,
  );
}

void main() {
  setUpAll(loadAppFonts);

  late FakeAccountRepository account;
  setUp(() => account = FakeAccountRepository());
  tearDown(() => account.dispose());

  testWidgets('fără server, ecranele de cont nu se deschid', (tester) async {
    final container = await pumpForma(tester, route: AppRoutes.accountSignIn);
    expect(currentPath(container), AppRoutes.welcome);
    expect(find.text('Am deja cont'), findsNothing);
  });

  testWidgets('cu server, Bun venit are „Am deja cont”, care duce la Autentificare', (tester) async {
    final container = await pumpForma(tester, accountRepository: account);
    await tapVisible(tester, find.text('Am deja cont'));
    expect(currentPath(container), AppRoutes.accountSignIn);
    expect(find.text('BINE AI REVENIT'), findsOneWidget);
    checkScreenTargets<SignInScreen>(tester);
  });

  group('ContNou', () {
    testWidgets('arată erorile după „Continuă” și nu merge mai departe', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.accountSignUp, accountRepository: account);
      expect(find.text('CREEAZĂ-ȚI CONTUL'), findsOneWidget);
      expect(find.text('În comunitate apari ca „Andrei P.”'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);
      checkScreenTargets<SignUpScreen>(tester);

      await tapVisible(tester, find.text('Continuă'));
      expect(currentPath(container), AppRoutes.accountSignUp);
      expect(find.text('Scrie-ți prenumele.'), findsOneWidget);
      expect(find.text('Scrie adresa de email.'), findsOneWidget);
      expect(find.text('Scrie parola.'), findsOneWidget);
      expect(find.text('Alege localitatea din listă.'), findsOneWidget);

      await enter(tester, 'Prenume', 'Maria');
      await enter(tester, 'Nume · opțional', 'Ionescu');
      expect(find.text('Scrie-ți prenumele.'), findsNothing, reason: 'eroarea dispare pe loc');
      expect(find.text('În comunitate apari ca „Maria I.”'), findsOneWidget);
      await enter(tester, 'Parolă', 'scurt');
      expect(find.text('Parola are nevoie de minimum 8 caractere.'), findsOneWidget);
      await enter(tester, 'Telefon · opțional, pentru recuperarea contului', '123');
      expect(find.text('Scrie un număr românesc, ex. 722 123 456.'), findsOneWidget);
    });

    testWidgets('parola se poate arăta și ascunde', (tester) async {
      await pumpForma(tester, route: AppRoutes.accountSignUp, accountRepository: account);
      final password = tester.widget<EditableText>(field('Parolă'));
      expect(password.obscureText, isTrue);
      await tapVisible(tester, find.bySemanticsLabel('Arată parola'));
      expect(tester.widget<EditableText>(field('Parolă')).obscureText, isFalse);
      expect(find.bySemanticsLabel('Ascunde parola'), findsOneWidget);
    });

    testWidgets('localitatea se caută după 2 litere și apare cu comuna și județul', (tester) async {
      await pumpForma(tester, route: AppRoutes.accountSignUp, accountRepository: account);
      await tapVisible(tester, find.text('Caută, ex. Cluj-Napoca'));
      expect(find.text('LOCALITATEA TA'), findsOneWidget);
      expect(find.text('Scrie cel puțin 2 litere.'), findsOneWidget);
      final search = find.descendant(of: find.byType(LocalitySearchSheet), matching: find.byType(EditableText));

      await tester.enterText(search, 'f');
      await tester.pump(LocalitySearchSheet.debounce);
      expect(account.calls.where((c) => c.startsWith('search')), isEmpty);

      await tester.enterText(search, 'flo');
      await tester.pump(LocalitySearchSheet.debounce);
      await tester.pumpAndSettle();
      expect(account.calls, contains('search:flo'));
      expect(find.text('Florești'), findsOneWidget);
      expect(find.text('Comună · Cluj'), findsOneWidget);
      checkTouchTargets(tester, find.byType(Scrollable).last, {}, within: find.byType(LocalitySearchSheet));

      await tester.enterText(search, 'xyz');
      await tester.pump(LocalitySearchSheet.debounce);
      await tester.pumpAndSettle();
      expect(find.text('Nicio localitate găsită. Verifică numele sau caută comuna.'), findsOneWidget);

      account.failNext = AccountFailure.network;
      await tester.enterText(search, 'cluj');
      await tester.pump(LocalitySearchSheet.debounce);
      await tester.pumpAndSettle();
      expect(find.text('Lista nu s-a încărcat. Verifică internetul și încearcă din nou.'), findsOneWidget);

      await tester.enterText(search, 'clu');
      await tester.pump(LocalitySearchSheet.debounce);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cluj-Napoca'));
      await tester.pumpAndSettle();
      expect(find.byType(LocalitySearchSheet), findsNothing);
      expect(find.text('Cluj-Napoca · Cluj'), findsOneWidget);
    });

    testWidgets('„Ai deja cont? Intră” duce la Autentificare', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.accountSignUp, accountRepository: account);
      await tapVisible(tester, find.bySemanticsLabel('Ai deja cont? Intră'));
      expect(currentPath(container), AppRoutes.accountSignIn);
    });
  });

  group('Acordurile tale', () {
    testWidgets('„Creează contul” cere Termenii și trimite versiunea fiecărui acord', (tester) async {
      final links = FakeLinkOpener();
      final container = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: AppRoutes.accountSignUp,
        accountRepository: account,
        linkOpener: links,
      );
      await fillSignUp(tester, phone: '0722 123 456');
      await tapVisible(tester, find.text('Continuă'));
      expect(currentPath(container), AppRoutes.accountConsents);
      expect(find.text('ACORDURILE TALE'), findsOneWidget);
      expect(find.text('2/3'), findsOneWidget);
      expect(find.text('Bifează Termenii și confidențialitatea ca să continui.'), findsOneWidget);
      checkScreenTargets<ConsentsScreen>(tester);

      await tapVisible(tester, find.text('Creează contul'));
      expect(account.lastSignUp, isNull, reason: 'fără Termeni butonul e dezactivat');

      // Linkul spre Termeni deschide documentul.
      await tester.tapOnText(find.textRange.ofSubstring('Termenii de utilizare'));
      await tester.pumpAndSettle();
      expect(links.opened.single.path, '/terms');

      await tapVisible(tester, find.bySemanticsLabel('Accept Termenii și Politica de confidențialitate'));
      expect(find.text('Salvăm data și versiunea fiecărui acord.'), findsOneWidget);
      await tapVisible(tester, find.bySemanticsLabel('Statistici anonime'));
      await tapVisible(tester, find.text('Creează contul'));

      final request = account.lastSignUp!;
      expect(request.firstName, 'Andrei');
      expect(request.lastName, 'Popescu');
      expect(request.email, 'andrei@exemplu.ro');
      expect(request.phone, '+40722123456');
      expect(request.locality.siruta, 54984);
      expect(request.consents.map((d) => d.kind), [ConsentKind.terms, ConsentKind.privacy, ConsentKind.analytics]);
      expect(request.consents.map((d) => d.version).toSet(), {'test-1'});
      expect(currentPath(container), AppRoutes.accountConfirm);
    });

    testWidgets('datele de sănătate se trimit doar bifate, separat', (tester) async {
      await pumpForma(tester, route: AppRoutes.accountSignUp, accountRepository: account);
      await fillSignUp(tester);
      await tapVisible(tester, find.text('Continuă'));
      await tapVisible(tester, find.bySemanticsLabel('Accept Termenii și Politica de confidențialitate'));
      await tapVisible(tester, find.bySemanticsLabel('Sunt de acord ca datele de sănătate să fie salvate în cont'));
      await tapVisible(tester, find.text('Creează contul'));
      expect(account.lastSignUp!.consents.map((d) => d.kind), contains(ConsentKind.healthData));
      expect(account.lastSignUp!.phone, isNull);
    });

    testWidgets('o eroare de la server apare deasupra butonului, iar formularul rămâne', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.accountSignUp, accountRepository: account);
      await fillSignUp(tester);
      await tapVisible(tester, find.text('Continuă'));
      await tapVisible(tester, find.bySemanticsLabel('Accept Termenii și Politica de confidențialitate'));
      account.failNext = AccountFailure.rateLimited;
      await tapVisible(tester, find.text('Creează contul'));
      expect(find.text('Prea multe încercări. Mai încearcă peste un minut.'), findsOneWidget);
      expect(currentPath(container), AppRoutes.accountConsents);
    });

    testWidgets('fără formular complet, acordurile trimit înapoi la ContNou', (tester) async {
      final container = await pumpForma(tester, route: AppRoutes.accountConsents, accountRepository: account);
      expect(currentPath(container), AppRoutes.accountSignUp);
    });
  });

  group('ConfirmaEmail', () {
    Future<ProviderContainer> openConfirm(WidgetTester tester, {FakeEmailApp? emailApp}) async {
      final container = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: AppRoutes.accountSignUp,
        accountRepository: account,
        emailApp: emailApp,
      );
      await fillSignUp(tester);
      await tapVisible(tester, find.text('Continuă'));
      await tapVisible(tester, find.bySemanticsLabel('Accept Termenii și Politica de confidențialitate'));
      await tapVisible(tester, find.text('Creează contul'));
      return container;
    }

    testWidgets('arată emailul, iar „Retrimite” așteaptă un minut', (tester) async {
      await openConfirm(tester);
      expect(find.text('VERIFICĂ-ȚI EMAILUL'), findsOneWidget);
      expect(find.textContaining('andrei@exemplu.ro'), findsOneWidget);
      expect(find.text('3/3'), findsOneWidget);
      expect(find.text('Retrimite emailul · 1:00'), findsOneWidget);
      checkScreenTargets<ConfirmEmailScreen>(tester);

      await tester.tap(find.text('Retrimite emailul · 1:00'));
      await tester.pump();
      expect(account.calls.where((c) => c.startsWith('resend')), isEmpty);

      await tester.pump(const Duration(seconds: 15));
      expect(find.text('Retrimite emailul · 0:45'), findsOneWidget);
      await tester.pump(ConfirmEmailScreen.resendDelay);
      await tapVisible(tester, find.text('Retrimite emailul'));
      expect(account.calls, contains('resend:andrei@exemplu.ro'));
      expect(find.text('Ți-am trimis din nou emailul.'), findsOneWidget);
      expect(find.text('Retrimite emailul · 1:00'), findsOneWidget);
    });

    testWidgets('deschide aplicația de email sau explică de ce nu poate', (tester) async {
      final emailApp = FakeEmailApp();
      await openConfirm(tester, emailApp: emailApp);
      await tapVisible(tester, find.text('Deschide aplicația de email'));
      expect(emailApp.opened, 1);
      emailApp.available = false;
      await tapVisible(tester, find.text('Deschide aplicația de email'));
      expect(
        find.text('Nu am găsit o aplicație de email pe telefon. Deschide emailul de pe alt dispozitiv.'),
        findsOneWidget,
      );
    });

    testWidgets('după confirmare (linkul din email), aplicația trece la Azi', (tester) async {
      final container = await openConfirm(tester);
      account.emitUser(const AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true));
      await tester.pumpAndSettle();
      expect(currentPath(container), AppRoutes.today);
    });

    testWidgets('„Am greșit adresa” revine la formular, fără parolă', (tester) async {
      final container = await openConfirm(tester);
      await tapVisible(tester, find.text('Am greșit adresa'));
      expect(currentPath(container), AppRoutes.accountSignUp);
      expect(tester.widget<EditableText>(field('Email')).controller.text, 'Andrei@Exemplu.ro');
      expect(tester.widget<EditableText>(field('Parolă')).controller.text, isEmpty);
    });
  });

  group('Autentificare', () {
    testWidgets('verifică emailul și parola, apoi intră', (tester) async {
      final container = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: AppRoutes.accountSignIn,
        accountRepository: account,
      );
      await tapVisible(tester, find.text('Intră'));
      expect(find.text('Scrie adresa de email.'), findsOneWidget);
      expect(find.text('Scrie parola.'), findsOneWidget);

      await enter(tester, 'Email', 'andrei@exemplu.ro');
      await enter(tester, 'Parolă', 'greșită');
      await tapVisible(tester, find.text('Intră'));
      expect(find.text('Emailul sau parola nu se potrivesc.'), findsOneWidget);
      expect(currentPath(container), AppRoutes.accountSignIn);

      await enter(tester, 'Parolă', 'parola-buna');
      await tapVisible(tester, find.text('Intră'));
      expect(currentPath(container), AppRoutes.today);
    });

    testWidgets('„Ai uitat parola?” trimite linkul la emailul scris', (tester) async {
      await pumpForma(tester, route: AppRoutes.accountSignIn, accountRepository: account);
      expect(find.text('Resetează parola'), findsNothing);
      await tapVisible(tester, find.text('Ai uitat parola?'));
      expect(find.text('Resetează parola'), findsOneWidget);
      checkScreenTargets<SignInScreen>(tester);

      await tapVisible(tester, find.text('Trimite linkul'));
      expect(find.text('Scrie adresa de email.'), findsOneWidget);
      await enter(tester, 'Email', ' Andrei@Exemplu.ro ');
      await tapVisible(tester, find.text('Trimite linkul'));
      expect(account.calls, contains('reset:andrei@exemplu.ro'));
      expect(find.textContaining('Dacă există un cont cu andrei@exemplu.ro'), findsOneWidget);
    });

    testWidgets('un link expirat duce aici, cu explicație și cardul de resetare deschis', (tester) async {
      final container = await pumpForma(tester, accountRepository: account);
      account.emitLink(AccountLinkEvent.linkFailed);
      await tester.pumpAndSettle();
      expect(currentPath(container), AppRoutes.accountSignIn);
      expect(find.text('Linkul a expirat sau a fost deja folosit. Cere unul nou.'), findsOneWidget);
      expect(find.text('Resetează parola'), findsOneWidget);
    });
  });

  testWidgets('linkul de resetare deschide „Parolă nouă”, care salvează parola', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), accountRepository: account);
    account.emitLink(AccountLinkEvent.passwordRecovery);
    await tester.pumpAndSettle();
    expect(currentPath(container), AppRoutes.accountNewPassword);
    expect(find.text('PAROLĂ NOUĂ'), findsOneWidget);
    checkScreenTargets<NewPasswordScreen>(tester);

    await enter(tester, 'Parola nouă', 'scurt');
    await tapVisible(tester, find.text('Salvează parola'));
    expect(find.text('Parola are nevoie de minimum 8 caractere.'), findsOneWidget);
    await enter(tester, 'Parola nouă', 'parola-noua-1');
    await tapVisible(tester, find.text('Salvează parola'));
    expect(account.lastPassword, 'parola-noua-1');
    expect(currentPath(container), AppRoutes.today);
  });

  testWidgets('Profil (temporar): intrările spre cont și deconectarea', (tester) async {
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      route: AppRoutes.profile,
      accountRepository: account,
    );
    expect(find.text('Creează-ți contul'), findsOneWidget);
    await tapVisible(tester, find.text('Intră în cont'));
    expect(currentPath(container), AppRoutes.accountSignIn);

    container.read(routerProvider).go(AppRoutes.profile);
    account.emitUser(const AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true));
    await tester.pumpAndSettle();
    expect(find.text('Cont: andrei@exemplu.ro'), findsOneWidget);
    await tapVisible(tester, find.text('Deconectează-te'));
    expect(account.calls, contains('signOut'));
    expect(find.text('Creează-ți contul'), findsOneWidget);
  });
}
