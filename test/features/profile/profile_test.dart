import 'dart:ui' show CheckedState;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/domain/avatars.dart';
import 'package:forma/features/account/presentation/consents_screen.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';
import 'package:forma/features/profile/presentation/avatar_screen.dart';
import 'package:forma/features/profile/presentation/personal_data_screen.dart';
import 'package:forma/features/profile/presentation/profile_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

void checkScreenTargets<T extends Widget>(WidgetTester tester) {
  final screen = find.byType(T);
  checkTouchTargets(
    tester,
    find.descendant(of: screen, matching: find.byType(Scrollable)).first,
    {},
    within: screen,
  );
}

Finder field(String label) =>
    find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

const signedIn = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

void main() {
  setUpAll(loadAppFonts);

  test('avatarele: 12, cu id-urile de pe server, în ordinea din design', () {
    expect(Avatars.all, hasLength(12));
    expect(Avatars.all.where((a) => !a.initials), hasLength(9));
    expect(Avatars.all.map((a) => a.id).toSet(), hasLength(12));
    for (final avatar in Avatars.all) {
      expect(RegExp(r'^(silhouette-[1-9]|initials-[1-3])$').hasMatch(avatar.id), isTrue, reason: avatar.id);
    }
    expect(Avatars.byId('initials-1').initials, isTrue);
    expect(Avatars.byId('necunoscut').id, Avatars.defaultId);
    expect(Avatars.initialsOf('andrei', 'popescu'), 'AP');
    expect(Avatars.initialsOf('Ștefan', null), 'Ș');
  });

  test('acordurile: „2 din 5 active” și doar schimbările', () {
    const state = ConsentState({ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.analytics: true});
    expect(state.activeCount, 2);
    expect(const ConsentState({ConsentKind.terms: true}).activeCount, 0, reason: 'fără Politică nu e complet');
    final changes = ConsentState.changes(
      state.choices,
      state.choices.copyWith(healthData: true, analytics: false, termsAndPrivacy: false),
    );
    expect(changes, {ConsentKind.healthData: true, ConsentKind.analytics: false});

    // Recunoașterea în cloud: al cincilea acord, schimbat doar din Profil.
    const withRecognition = ConsentState({
      ConsentKind.terms: true,
      ConsentKind.privacy: true,
      ConsentKind.equipmentRecognition: true,
    });
    expect(withRecognition.activeCount, 2);
    expect(withRecognition.choices.granted, [ConsentKind.terms, ConsentKind.privacy, ConsentKind.equipmentRecognition]);
    expect(
      ConsentState.changes(withRecognition.choices, withRecognition.choices.copyWith(equipmentRecognition: false)),
      {ConsentKind.equipmentRecognition: false},
    );
  });

  test('acordurile de prelucrare: „da” valabil doar pentru versiunea textului', () {
    const state = ConsentState(
      {
        ConsentKind.terms: true,
        ConsentKind.privacy: true,
        ConsentKind.healthData: true,
        ConsentKind.analytics: true,
        ConsentKind.marketing: true,
        ConsentKind.equipmentRecognition: true,
      },
      outdated: {
        ConsentKind.terms,
        ConsentKind.privacy,
        ConsentKind.healthData,
        ConsentKind.analytics,
        ConsentKind.marketing,
        ConsentKind.equipmentRecognition,
      },
    );
    expect(ConsentState.versionBound, {
      ConsentKind.healthData,
      ConsentKind.analytics,
      ConsentKind.marketing,
      ConsentKind.equipmentRecognition,
    });
    for (final kind in ConsentState.versionBound) {
      expect(state.isGranted(kind), isFalse, reason: '$kind: textul s-a schimbat');
      expect(state.needsRenewal(kind), isTrue);
      expect(state.awaitsAnswer(kind), isTrue);
    }
    // Termenii și Politica rămân valabili (LANSARE.md §3).
    expect(state.choices.termsAndPrivacy, isTrue);
    expect(state.needsRenewal(ConsentKind.terms), isFalse);
    expect(state.activeCount, 1);
    // Pe Azi se cer din nou sănătatea, statisticile și noutățile (recunoașterea, la Scanare).
    expect(state.pendingRenewals, [ConsentKind.healthData, ConsentKind.analytics, ConsentKind.marketing]);
    expect(const ConsentState({ConsentKind.marketing: true}).pendingRenewals, isEmpty);

    // Un refuz vechi rămâne refuz: nu se cere din nou.
    const refused = ConsentState(
      {ConsentKind.equipmentRecognition: false},
      outdated: {ConsentKind.equipmentRecognition},
    );
    expect(refused.needsRenewal(ConsentKind.equipmentRecognition), isFalse);
    expect(refused.awaitsAnswer(ConsentKind.equipmentRecognition), isFalse);
    // Fără niciun răspuns: se cere; cu „da” pentru textul în vigoare: nu.
    expect(const ConsentState({}).awaitsAnswer(ConsentKind.equipmentRecognition), isTrue);
    expect(const ConsentState({ConsentKind.analytics: true}).awaitsAnswer(ConsentKind.analytics), isFalse);
    expect(const ConsentState({ConsentKind.analytics: true}).isGranted(ConsentKind.analytics), isTrue);
  });

  late FakeAccountRepository account;
  setUp(() => account = FakeAccountRepository());
  tearDown(() => account.dispose());

  Future<ProviderContainer> pumpProfile(WidgetTester tester, {bool signIn = true}) async {
    if (signIn) account.emitUser(signedIn);
    return pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.profile, accountRepository: account);
  }

  testWidgets('fără server: setările de pe telefon, fără intrări spre cont', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.profile);
    expect(find.text('PROFIL'), findsOneWidget);
    expect(find.text('Fără cont · totul rămâne pe acest telefon'), findsOneWidget);
    expect(find.text('Creează-ți contul'), findsNothing);
    expect(find.text('Refă planul'), findsOneWidget);
    expect(find.text('Sală · din 14 dec.'), findsOneWidget);
    expect(find.text('Deconectează-te'), findsNothing);
    checkScreenTargets<ProfileScreen>(tester);
  });

  testWidgets('cu cont: numele, localitatea, grupurile și acordurile', (tester) async {
    await pumpProfile(tester);
    expect(find.text('ANDREI P.'), findsOneWidget);
    expect(find.text('Cluj-Napoca · membru din decembrie 2026'), findsOneWidget);
    expect(find.text('În comunitate se văd doar avatarul, prenumele și inițiala.'), findsOneWidget);
    for (final group in ['CONT', 'ANTRENAMENT', 'CONFIDENȚIALITATE']) {
      expect(find.text(group), findsOneWidget, reason: group);
    }
    expect(find.text('andrei@exemplu.ro'), findsOneWidget);
    expect(find.text('2 din 5 active'), findsOneWidget);
    expect(find.text('Oprit'), findsOneWidget, reason: 'calendarul');
    expect(find.text('Oprită'), findsOneWidget, reason: 'nutriția');
    checkScreenTargets<ProfileScreen>(tester);
    // Cu rândul „Nutriție”, butoanele de jos sunt sub marginea ecranului.
    await tester.scrollUntilVisible(
      find.text('Deconectează-te'),
      200,
      scrollable: find.descendant(of: find.byType(ProfileScreen), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('Deconectează-te'), findsOneWidget);
    expect(find.text('Șterge contul'), findsOneWidget);
    checkScreenTargets<ProfileScreen>(tester);
  });

  testWidgets('avatarul: alegerea se salvează și apare în Profil', (tester) async {
    final container = await pumpProfile(tester);
    await tapVisible(tester, find.bySemanticsLabel('Schimbă avatarul'));
    expect(currentPath(container), AppRoutes.profileAvatar);
    expect(find.text('Avatarul tău'), findsOneWidget);
    expect(find.text('ANDREI P.'), findsOneWidget);
    checkScreenTargets<AvatarScreen>(tester);

    final pick = find.bySemanticsLabel('Inițiale pe fundal negru');
    expect(pick, findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Siluetă, păr scurt, fundal lime')).flagsCollection.isChecked,
      CheckedState.isTrue,
    );
    await tapVisible(tester, pick);
    expect(tester.getSemantics(pick).flagsCollection.isChecked, CheckedState.isTrue);
    await tapVisible(tester, find.text('Salvează avatarul'));
    expect(account.profile.avatar, 'initials-2');
    expect(currentPath(container), AppRoutes.profile);
  });

  testWidgets('localitatea se schimbă din lista oficială', (tester) async {
    await pumpProfile(tester);
    await tapVisible(tester, find.bySemanticsLabel('Localitate, Cluj-Napoca'));
    final search = find.descendant(of: find.byType(LocalitySearchSheet), matching: find.byType(EditableText));
    await tester.enterText(search, 'flo');
    await tester.pump(LocalitySearchSheet.debounce);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Florești'));
    await tester.pumpAndSettle();
    expect(account.profile.locality.name, 'Florești');
    expect(find.text('Florești · membru din decembrie 2026', skipOffstage: false), findsOneWidget);
  });

  testWidgets('datele personale: numele și telefonul, cu validare', (tester) async {
    final container = await pumpProfile(tester);
    await tapVisible(tester, find.bySemanticsLabel('Date personale, andrei@exemplu.ro'));
    expect(currentPath(container), AppRoutes.profilePersonal);
    expect(
      tester.widget<EditableText>(field('Telefon · opțional, pentru recuperarea contului')).controller.text,
      '722 123 456',
    );
    checkScreenTargets<PersonalDataScreen>(tester);

    await tester.enterText(field('Prenume'), 'M4ria');
    await tester.pump();
    await tapVisible(tester, find.text('Salvează'));
    expect(find.text('Doar litere, spații, apostrof, punct și cratimă.'), findsOneWidget);
    expect(account.calls, isNot(contains('updateProfile')));

    await tester.enterText(field('Prenume'), 'Maria');
    await tester.enterText(field('Nume · opțional'), '');
    await tester.enterText(field('Telefon · opțional, pentru recuperarea contului'), '');
    await tester.pump();
    await tapVisible(tester, find.text('Salvează'));
    expect(account.profile.firstName, 'Maria');
    expect(account.profile.lastName, isNull);
    expect(account.profile.phone, isNull);
    expect(find.text('MARIA', skipOffstage: false), findsOneWidget);
  });

  testWidgets('acordurile: Termenii rămân, celelalte se schimbă', (tester) async {
    final container = await pumpProfile(tester);
    await tapVisible(tester, find.bySemanticsLabel('Acorduri, 2 din 5 active'));
    expect(currentPath(container), AppRoutes.profileConsents);
    expect(find.text('Acceptate la crearea contului. Le retragi doar ștergând contul.'), findsOneWidget);
    checkScreenTargets<ConsentsScreen>(tester);

    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded, isEmpty, reason: 'fără schimbări butonul e dezactivat');

    await tapVisible(tester, find.bySemanticsLabel('Accept Termenii și Politica de confidențialitate'));
    await tapVisible(tester, find.bySemanticsLabel('Sunt de acord ca datele de sănătate să fie salvate în cont'));
    await tapVisible(tester, find.bySemanticsLabel('Statistici anonime'));
    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded.single, {ConsentKind.healthData: true, ConsentKind.analytics: false});
    expect(currentPath(container), AppRoutes.profile);
    // Termenii și datele de sănătate (statisticile s-au oprit).
    expect(find.text('2 din 5 active'), findsOneWidget);
  });

  testWidgets('acordurile: recunoașterea în cloud se retrage din Profil, cu nota despre alegerea manuală', (tester) async {
    account.consents = const ConsentState({
      ConsentKind.terms: true,
      ConsentKind.privacy: true,
      ConsentKind.equipmentRecognition: true,
    });
    await pumpProfile(tester);
    await tapVisible(tester, find.bySemanticsLabel('Acorduri, 2 din 5 active'));
    expect(find.text('Recunoaștere aparate în cloud'), findsOneWidget);
    await tapVisible(tester, find.bySemanticsLabel('Recunoaștere aparate în cloud'));
    expect(
      find.text('Fără acord, la Scanare alegi aparatul din listă, iar pozele nu mai pleacă din telefon.'),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: false});
    expect(find.text('1 din 5 active'), findsOneWidget);
  });

  testWidgets('acordurile: după un refuz, recunoașterea în cloud se pornește din Profil', (tester) async {
    account.consents = const ConsentState({
      ConsentKind.terms: true,
      ConsentKind.privacy: true,
      ConsentKind.equipmentRecognition: false,
    });
    await pumpProfile(tester);
    await tapVisible(tester, find.bySemanticsLabel('Acorduri, 1 din 5 active'));
    await tapVisible(tester, find.bySemanticsLabel('Recunoaștere aparate în cloud'));
    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: true});
    expect(find.text('2 din 5 active'), findsOneWidget);
  });

  testWidgets('acordurile: cele cu text nou urcă în „Au text nou”; „Accept” și salvarea le scriu din nou', (tester) async {
    account.consents = const ConsentState(
      {
        ConsentKind.terms: true,
        ConsentKind.privacy: true,
        ConsentKind.healthData: true,
        ConsentKind.analytics: true,
        ConsentKind.marketing: true,
        ConsentKind.equipmentRecognition: true,
      },
      outdated: {
        ConsentKind.healthData,
        ConsentKind.analytics,
        ConsentKind.marketing,
        ConsentKind.equipmentRecognition,
      },
    );
    await pumpProfile(tester);
    await tapVisible(tester, find.bySemanticsLabel('Acorduri, 1 din 5 active'));
    expect(find.text('AU TEXT NOU · ALEGE DIN NOU'), findsOneWidget);
    expect(find.text('TEXT NOU', skipOffstage: false), findsNWidgets(4), reason: 'sănătate, statistici, noutăți, recunoaștere');
    const recognition = Key('consents-renewal-equipmentRecognition');
    await tapVisible(tester, find.descendant(of: find.byKey(recognition), matching: find.text('Accept')));
    expect(find.descendant(of: find.byKey(recognition), matching: find.text('Vei accepta textul nou.')), findsOneWidget);
    expect(find.text('TEXT NOU', skipOffstage: false), findsNWidgets(4), reason: 'cardul rămâne în grup până la salvare');
    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded.single, {ConsentKind.equipmentRecognition: true});
    expect(find.text('2 din 5 active'), findsOneWidget);
  });

  testWidgets('deconectarea și ștergerea contului (ecranul „Șterge contul”)', (tester) async {
    final container = await pumpProfile(tester);
    await tapVisible(tester, find.text('Șterge contul'));
    expect(currentPath(container), AppRoutes.profileDeleteAccount);
    expect(
      find.text(
        'Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar, ca să ștergem evenimentele Forma.',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Renunță'));
    expect(currentPath(container), AppRoutes.profile);
    expect(account.calls, isNot(contains('deleteAccount')));

    await tapVisible(tester, find.text('Șterge contul'));
    await enterVisible(tester, field('Scrie ȘTERGE ca să confirmi'), 'ȘTERGE');
    await tapVisible(tester, find.text('Șterge contul definitiv'));
    expect(account.calls, contains('deleteAccount'));
    expect(currentPath(container), AppRoutes.profile, reason: 'datele de pe telefon au rămas');
    expect(find.text('PROFIL'), findsOneWidget);
    expect(find.text('Creează-ți contul'), findsOneWidget);

    account.emitUser(signedIn);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Deconectează-te'));
    expect(find.text('ȘTERGI DATELE DE ANTRENAMENT DE PE ACEST TELEFON?'), findsOneWidget);
    await tapVisible(tester, find.text('Păstrează'));
    expect(account.calls, contains('signOut'));
    expect(find.text('Creează-ți contul'), findsOneWidget);
  });

  testWidgets('ecranele contului din Profil nu se deschid fără cont', (tester) async {
    final container = await pumpProfile(tester, signIn: false);
    container.read(routerProvider).go(AppRoutes.profileAvatar);
    await tester.pumpAndSettle();
    expect(currentPath(container), AppRoutes.profile);
  });
}
