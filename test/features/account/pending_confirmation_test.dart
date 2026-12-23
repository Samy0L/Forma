import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/data/account_repository.dart';
import 'package:forma/features/account/data/pending_confirmation_repository.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/domain/pending_confirmation.dart';
import 'package:forma/features/account/presentation/pending_confirmation.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

String _path(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

Finder _field(String label) =>
    find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

/// Contul neconfirmat șters de pe server după 7 zile (pasul 16): telefonul numără 8 zile de la
/// ultimul email, spune că linkul a expirat și oferă crearea din nou; planul și istoricul rămân.
void main() {
  setUpAll(loadAppFonts);

  group('PendingConfirmation', () {
    final sent = DateTime(2026, 12, 10, 9, 30);
    final pending = PendingConfirmation(email: 'andrei@exemplu.ro', since: sent);

    test('expiră la 8 zile de la ultimul email (7 ale serverului + o zi pentru jobul de noapte)', () {
      expect(PendingConfirmation.lifetime, const Duration(days: 8));
      expect(pending.isExpiredAt(sent.add(const Duration(days: 7, hours: 23, minutes: 59))), isFalse);
      expect(pending.isExpiredAt(sent.add(const Duration(days: 8))), isTrue);
      expect(pending.isExpiredAt(sent.add(const Duration(days: 30))), isTrue);
    });

    test('„Retrimite emailul” numără din nou', () {
      final resent = pending.resentAt(sent.add(const Duration(days: 6)));
      expect(resent.email, pending.email);
      expect(resent.isExpiredAt(sent.add(const Duration(days: 9))), isFalse);
      expect(resent.isExpiredAt(sent.add(const Duration(days: 14))), isTrue);
    });
  });

  group('account.json', () {
    late Directory dir;
    final now = DateTime(2026, 12, 23, 10);

    setUp(() async => dir = await Directory.systemTemp.createTemp('forma_pending_'));
    tearDown(() async => dir.delete(recursive: true));

    JsonDocumentStore store() => JsonDocumentStore(
      directory: dir,
      name: 'account',
      schemaVersion: JsonPendingConfirmationRepository.schemaVersion,
    );

    test('emailul și data ultimului email se citesc înapoi', () async {
      final repository = JsonPendingConfirmationRepository(store());
      final pending = PendingConfirmation(email: 'andrei@exemplu.ro', since: DateTime(2026, 12, 20, 18, 45));
      await repository.save(pending);
      expect(await JsonPendingConfirmationRepository(store()).load(now: now), pending);
      await repository.clear();
      expect(await repository.load(now: now), isNull);
    });

    test('un fișier de dinainte, fără dată, primește data pornirii și o păstrează', () async {
      await store().write({'pendingEmail': 'andrei@exemplu.ro'});
      final loaded = await JsonPendingConfirmationRepository(store()).load(now: now);
      expect(loaded, PendingConfirmation(email: 'andrei@exemplu.ro', since: now));
      final later = await JsonPendingConfirmationRepository(store()).load(now: now.add(const Duration(days: 3)));
      expect(later?.since, now, reason: 'data scrisă la prima pornire rămâne');
      final raw = jsonDecode(await File('${dir.path}/account.json').readAsString()) as Map<String, Object?>;
      expect(jsonEncode(raw), contains('pendingSince'));
    });
  });

  group('pe ecrane', () {
    late FakeAccountRepository account;
    final plan = designSavedPlan();
    final history = WorkoutHistory([
      workoutOn(DateTime(2026, 12, 16, 18), [exerciseLog(ExerciseId.gobletSquat, weightKg: 12)]),
    ]);

    setUp(() {
      account = FakeAccountRepository();
      addTearDown(account.dispose);
    });

    Future<ProviderContainer> open(WidgetTester tester, {required Duration sentAgo, Locale locale = AppLocales.ro}) =>
        pumpForma(
          tester,
          accountRepository: account,
          savedPlan: plan,
          history: history,
          locale: locale,
          pendingConfirmation: PendingConfirmation(email: 'andrei@exemplu.ro', since: designNow.subtract(sentAgo)),
        );

    testWidgets('7 zile: tot „Confirmă-ți emailul”', (tester) async {
      await open(tester, sentAgo: const Duration(days: 7));
      expect(find.text('Confirmă-ți emailul'), findsOneWidget);
      expect(find.text('Linkul de confirmare a expirat'), findsNothing);
      await tapVisible(tester, find.text('Confirmă-ți emailul'));
      expect(find.text('VERIFICĂ-ȚI EMAILUL'), findsOneWidget);
    });

    testWidgets('8 zile: linkul a expirat → „Creează contul din nou” → ContNou cu emailul; planul și istoricul rămân', (
      tester,
    ) async {
      final container = await open(tester, sentAgo: const Duration(days: 8, hours: 2));
      expect(find.text('Linkul de confirmare a expirat'), findsOneWidget);
      expect(find.text('Creează contul din nou. Planul rămâne pe telefon.'), findsOneWidget);

      await tapVisible(tester, find.text('Linkul de confirmare a expirat'));
      expect(_path(container), AppRoutes.accountConfirm);
      expect(find.text('LINKUL A EXPIRAT'), findsOneWidget);
      expect(find.textContaining('nu a fost confirmat în 7 zile'), findsOneWidget);
      expect(find.textContaining('andrei@exemplu.ro'), findsOneWidget);
      expect(find.textContaining('Planul și antrenamentele de pe acest telefon rămân'), findsOneWidget);
      // Nimic de retrimis: contul nu mai există.
      expect(find.textContaining('Retrimite emailul'), findsNothing);

      await tapVisible(tester, find.text('Creează contul din nou'));
      expect(_path(container), AppRoutes.accountSignUp);
      final email = tester.widget<EditableText>(_field('Email'));
      expect(email.controller.text, 'andrei@exemplu.ro');
      expect(container.read(pendingConfirmationProvider), isNull);
      expect(await container.read(pendingConfirmationRepositoryProvider).load(now: designNow), isNull);
      expect(container.read(savedPlanProvider), plan);
      expect(container.read(workoutHistoryProvider), history);
      expect(account.calls.where((c) => c.startsWith('resend')), isEmpty);

      // „Înapoi” din ContNou duce la Azi, fără banner.
      container.read(routerProvider).go(AppRoutes.today);
      await tester.pumpAndSettle();
      expect(find.text('Linkul de confirmare a expirat'), findsNothing);
      expect(find.text('Confirmă-ți emailul'), findsNothing);
    });

    testWidgets('„Nu acum” lasă totul cum era', (tester) async {
      final container = await open(tester, sentAgo: const Duration(days: 10));
      await tapVisible(tester, find.text('Linkul de confirmare a expirat'));
      await tapVisible(tester, find.text('Nu acum'));
      expect(_path(container), AppRoutes.today);
      expect(container.read(pendingConfirmationProvider)?.email, 'andrei@exemplu.ro');
    });

    testWidgets('Comunitatea: linkul a expirat, iar butonul duce direct la ContNou', (tester) async {
      final container = await open(tester, sentAgo: const Duration(days: 9));
      container.read(routerProvider).go(AppRoutes.community);
      await tester.pumpAndSettle();
      expect(find.textContaining('a expirat, iar contul a fost șters'), findsOneWidget);
      await tapVisible(tester, find.text('Creează contul din nou'));
      expect(_path(container), AppRoutes.accountSignUp);
      expect(tester.widget<EditableText>(_field('Email')).controller.text, 'andrei@exemplu.ro');
      expect(container.read(pendingConfirmationProvider), isNull);
    });

    testWidgets('un link eșuat înainte de 8 zile: ConfirmaEmail explică, iar „Retrimite emailul” numără din nou', (
      tester,
    ) async {
      final container = await open(tester, sentAgo: const Duration(days: 3));
      account.emitLink(AccountLinkEvent.linkFailed);
      await tester.pumpAndSettle();
      expect(_path(container), AppRoutes.accountConfirm);
      expect(find.text('Linkul a expirat sau a fost deja folosit. Cere altul cu „Retrimite emailul”.'), findsOneWidget);
      // Fără așteptarea de un minut: linkul vechi nu mai merge.
      await tapVisible(tester, find.text('Retrimite emailul'));
      expect(account.calls, contains('resend:andrei@exemplu.ro'));
      expect(find.text('Ți-am trimis din nou emailul.'), findsOneWidget);
      expect(container.read(pendingConfirmationProvider)?.since, designNow);
    });

    testWidgets('un link eșuat după 8 zile: direct „Linkul a expirat”', (tester) async {
      final container = await open(tester, sentAgo: const Duration(days: 12));
      account.emitLink(AccountLinkEvent.linkFailed);
      await tester.pumpAndSettle();
      expect(_path(container), AppRoutes.accountConfirm);
      expect(find.text('LINKUL A EXPIRAT'), findsOneWidget);
    });

    testWidgets('fără cont în așteptare, un link eșuat duce tot la Autentificare (resetarea parolei)', (tester) async {
      final container = await pumpForma(tester, accountRepository: account, savedPlan: plan);
      account.emitLink(AccountLinkEvent.linkFailed);
      await tester.pumpAndSettle();
      expect(_path(container), AppRoutes.accountSignIn);
    });

    testWidgets('un cont confirmat între timp: nu mai e nimic expirat', (tester) async {
      await open(tester, sentAgo: const Duration(days: 20));
      account.emitUser(const AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true));
      await tester.pumpAndSettle();
      expect(find.text('Linkul de confirmare a expirat'), findsNothing);
    });

    for (final locale in AppLocales.supported) {
      testWidgets('„Linkul a expirat” încape pe 320×568 cu text 1,3× · ${locale.languageCode}', (tester) async {
        final container = await pumpForma(
          tester,
          accountRepository: account,
          savedPlan: plan,
          locale: locale,
          size: smallScreen,
          textScale: 1.3,
          pendingConfirmation: PendingConfirmation(
            email: 'andrei.popescu.foarte.lung@exemplu.ro',
            since: designNow.subtract(const Duration(days: 9)),
          ),
        );
        expect(tester.takeException(), isNull);
        container.read(routerProvider).push(AppRoutes.accountConfirm);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        container.read(routerProvider).go(AppRoutes.community);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
