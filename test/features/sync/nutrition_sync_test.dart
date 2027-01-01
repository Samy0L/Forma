import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/nutrition/data/nutrition_codecs.dart';
import 'package:forma/features/nutrition/domain/food.dart';
import 'package:forma/features/nutrition/domain/nutrition_journal.dart';
import 'package:forma/features/nutrition/domain/nutrition_settings.dart';
import 'package:forma/features/nutrition/presentation/nutrition_controller.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/domain/nutrition_sync.dart';
import 'package:forma/features/sync/presentation/account_binding.dart';
import 'package:forma/features/sync/presentation/health_sync_controller.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_health_sync_repository.dart';
import '../../support/nutrition_fixtures.dart';
import '../../support/plan_fixtures.dart';

RemoteDocument settingsDocument(NutritionSettings settings, {int version = NutritionSettingsCodec.schemaVersion}) =>
    RemoteDocument(schemaVersion: version, payload: NutritionSettingsCodec.encode(settings));

NutritionDayUpload dayUpload(NutritionDay day) =>
    NutritionSyncPlanner.daysToUpload(NutritionJournal.empty.withDay(day), const {}).single;

const signedIn = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

ConsentState consentsWith({required bool health, bool outdated = false}) => ConsentState(
  {ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.healthData: health, ConsentKind.analytics: false},
  outdated: {if (outdated) ConsentKind.healthData},
);

void main() {
  setUpAll(loadAppFonts);

  final older = designNutrition(weightKg: 78, updatedAt: DateTime(2026, 12, 17, 8));
  final newer = designNutrition(weightKg: 77, updatedAt: DateTime(2026, 12, 18, 8));
  final friday = designJournal().days.values.single;
  const fridayKey = '2026-12-18';

  group('NutritionSyncPlanner: datele și scopul', () {
    test('doar pe telefon: se trimit; doar în cont: se aduc; nicăieri: nimic', () {
      expect(NutritionSyncPlanner.settingsToUpload(older, null), NutritionSettingsCodec.encode(older));
      expect(NutritionSyncPlanner.settingsToRestore(older, null), isNull);
      expect(NutritionSyncPlanner.settingsToRestore(null, settingsDocument(older))?.body.weightKg, 78);
      expect(NutritionSyncPlanner.settingsToUpload(null, settingsDocument(older)), isNull);
      expect(NutritionSyncPlanner.settingsToUpload(null, null), isNull);
      expect(NutritionSyncPlanner.settingsToRestore(null, null), isNull);
    });

    test('câștigă varianta salvată ultima, de pe oricare parte', () {
      expect(NutritionSyncPlanner.settingsToRestore(older, settingsDocument(newer))?.body.weightKg, 77);
      expect(NutritionSyncPlanner.settingsToUpload(older, settingsDocument(newer)), isNull);
      expect(NutritionSyncPlanner.settingsToRestore(newer, settingsDocument(older)), isNull);
      expect(NutritionSyncPlanner.settingsToUpload(newer, settingsDocument(older)), isNotNull);
    });

    test('la fel în ambele locuri: nimic de făcut', () {
      expect(NutritionSyncPlanner.settingsToRestore(newer, settingsDocument(newer)), isNull);
      expect(NutritionSyncPlanner.settingsToUpload(newer, settingsDocument(newer)), isNull);
    });

    test('scrise de o versiune mai nouă: nici citite, nici suprascrise; stricate: le înlocuiește telefonul', () {
      final future = settingsDocument(older, version: NutritionSettingsCodec.schemaVersion + 1);
      expect(NutritionSyncPlanner.settingsToRestore(null, future), isNull);
      expect(NutritionSyncPlanner.settingsToUpload(newer, future), isNull);
      const broken = RemoteDocument(schemaVersion: NutritionSettingsCodec.schemaVersion, payload: {'enabled': true});
      expect(NutritionSyncPlanner.settingsToRestore(older, broken), isNull);
      expect(NutritionSyncPlanner.settingsToUpload(older, broken), isNotNull);
    });
  });

  group('NutritionSyncPlanner: jurnalul', () {
    test('se citesc doar zilele care lipsesc de pe telefon sau diferă', () {
      final hash = dayUpload(friday).hash;
      expect(NutritionSyncPlanner.daysToFetch(designJournal(), {fridayKey: hash}), isEmpty);
      expect(NutritionSyncPlanner.daysToFetch(designJournal(), {fridayKey: 'alta', '2026-12-17': 'x'}), [
        '2026-12-17',
        fridayKey,
      ]);
      expect(NutritionSyncPlanner.daysToFetch(NutritionJournal.empty, const {}), isEmpty);
    });

    test('se trimit doar zilele schimbate, niciodată peste una scrisă de o versiune mai nouă', () {
      final hash = dayUpload(friday).hash;
      expect(NutritionSyncPlanner.daysToUpload(designJournal(), {fridayKey: hash}), isEmpty);
      expect(NutritionSyncPlanner.daysToUpload(designJournal(), {fridayKey: 'alta'}).single.day, fridayKey);
      expect(
        NutritionSyncPlanner.daysToUpload(designJournal(), {fridayKey: 'alta'}, untouchable: {fridayKey}),
        isEmpty,
      );
    });

    test('ziua citită înapoi din cont are aceeași amprentă', () {
      final upload = dayUpload(friday);
      final decoded = NutritionSyncPlanner.decodeDay(
        RemoteDocument(schemaVersion: NutritionJournalCodec.schemaVersion, payload: upload.payload),
      )!;
      expect(dayUpload(decoded).hash, upload.hash);
    });
  });

  group('cu contul', () {
    late FakeAccountRepository account;
    late FakeHealthSyncRepository remote;
    setUp(() {
      account = FakeAccountRepository();
      remote = FakeHealthSyncRepository();
    });
    tearDown(() => account.dispose());

    Future<ProviderContainer> pumpSignedIn(
      WidgetTester tester, {
      bool health = true,
      bool outdated = false,
      NutritionSettings? nutrition,
      NutritionJournal? journal,
    }) async {
      account
        ..consents = consentsWith(health: health, outdated: outdated)
        ..emitUser(signedIn);
      final container = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: AppRoutes.profile,
        nutrition: nutrition,
        nutritionJournal: journal,
        accountRepository: account,
        healthSyncRepository: remote,
      );
      await tester.pump(healthSyncDebounce);
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('fără acord: nimic nu pleacă de pe telefon', (tester) async {
      await pumpSignedIn(tester, health: false, nutrition: designNutrition(), journal: designJournal());
      expect(remote.documents, isEmpty);
      expect(remote.nutritionDays, isEmpty);
    });

    testWidgets('acordul pentru un text vechi nu ajunge', (tester) async {
      final container = await pumpSignedIn(
        tester,
        outdated: true,
        nutrition: designNutrition(),
        journal: designJournal(),
      );
      expect(remote.documents, isEmpty);
      expect(remote.nutritionDays, isEmpty);
      expect(container.read(nutritionJournalProvider).isEmpty, isFalse);
    });

    testWidgets('cu acord: datele și zilele ajung în cont o singură dată, apoi doar ce se schimbă', (tester) async {
      final container = await pumpSignedIn(tester, nutrition: designNutrition(), journal: designJournal());
      expect(remote.documents[HealthDocumentKind.nutrition], isNotNull);
      expect(remote.nutritionDays.keys, [fridayKey]);

      remote.calls.clear();
      await container.read(healthSyncProvider.notifier).syncNow();
      expect(remote.calls, ['fetch']);

      await container.read(nutritionJournalProvider.notifier).remove(day: friday.date, id: friday.entries.first.id);
      await tester.pump(healthSyncDebounce);
      await tester.pumpAndSettle();
      expect(remote.calls, ['fetch', 'fetch', 'fetchNutritionDays:$fridayKey', 'putNutritionDays:$fridayKey']);
      expect(container.read(nutritionJournalProvider).dayOf(friday.date).entries, hasLength(5), reason: 'nu revine');
    });

    testWidgets('fără nutriție pornită: nimic despre ea în cont', (tester) async {
      await pumpSignedIn(tester);
      expect(remote.documents.keys, isNot(contains(HealthDocumentKind.nutrition)));
      expect(remote.nutritionDays, isEmpty);
    });

    testWidgets('două telefoane: aceeași zi se unește, datele mai noi din cont câștigă', (tester) async {
      final onOtherPhone = NutritionDay(
        date: friday.date,
        entries: [foodEntry('banana', Meal.dinner, FoodUnit.piece, 2, id: 'altul', at: DateTime(2026, 12, 18, 20))],
        deleted: {friday.entries.first.id},
      );
      await remote.putNutritionDays(NutritionJournalCodec.schemaVersion, [dayUpload(onOtherPhone)]);
      remote.documents[HealthDocumentKind.nutrition] = settingsDocument(newer);

      final container = await pumpSignedIn(tester, nutrition: older, journal: designJournal());
      final merged = container.read(nutritionJournalProvider).dayOf(friday.date);
      expect(merged.entries.map((e) => e.id), contains('altul'));
      expect(merged.entries.map((e) => e.id), isNot(contains(friday.entries.first.id)), reason: 'șters pe celălalt');
      expect(merged.entries, hasLength(6));
      expect(container.read(nutritionSettingsProvider)?.body.weightKg, 77);
      expect(remote.nutritionHashes[fridayKey], dayUpload(merged).hash, reason: 'ziua unită ajunge și în cont');
      expect(container.read(healthSyncProvider).state, HealthSyncState.synced);

      // Nu se mai plimbă între telefoane.
      remote.calls.clear();
      await container.read(healthSyncProvider.notifier).syncNow();
      expect(remote.calls, ['fetch']);
    });

    testWidgets('un aliment adăugat în timpul sincronizării nu se pierde', (tester) async {
      await remote.putNutritionDays(NutritionJournalCodec.schemaVersion, [dayUpload(friday)]);
      final container = await pumpSignedIn(tester, nutrition: designNutrition());
      expect(container.read(nutritionJournalProvider).dayOf(friday.date).entries, hasLength(6));

      // A doua rundă: ziua se schimbă pe alt telefon, iar aici se adaugă ceva în timpul cererii.
      final changed = friday.withEntry(foodEntry('avocado', Meal.dinner, FoodUnit.gram, 50, id: 'alt-telefon'));
      await remote.putNutritionDays(NutritionJournalCodec.schemaVersion, [dayUpload(changed)]);
      remote.whileFetchingDays = () => container
          .read(nutritionJournalProvider.notifier)
          .add(day: friday.date, food: designFoods.byId('banana')!, meal: Meal.dinner, unit: FoodUnit.piece, amount: 1);
      await container.read(healthSyncProvider.notifier).syncNow();
      final entries = container.read(nutritionJournalProvider).dayOf(friday.date).entries;
      expect(entries, hasLength(8));
      expect(entries.map((e) => e.id), contains('alt-telefon'));
      await tester.pump(healthSyncDebounce);
      await tester.pumpAndSettle();
    });

    testWidgets('datele șterse de pe telefon în timpul sincronizării nu revin', (tester) async {
      final container = await pumpSignedIn(tester, nutrition: designNutrition(), journal: designJournal());
      final changed = friday.withEntry(foodEntry('avocado', Meal.dinner, FoodUnit.gram, 50, id: 'alt-telefon'));
      await remote.putNutritionDays(NutritionJournalCodec.schemaVersion, [dayUpload(changed)]);
      remote.whileFetchingDays = () => container.read(accountBindingProvider.notifier).wipeLocalData();
      await container.read(healthSyncProvider.notifier).syncNow();
      expect(container.read(nutritionSettingsProvider), isNull);
      expect(container.read(nutritionJournalProvider).isEmpty, isTrue);
      expect(remote.nutritionDays.keys, [fridayKey], reason: 'copia din cont rămâne');
      remote.whileFetchingDays = null;
      account.emitUser(null);
      await tester.pumpAndSettle();
    });

    testWidgets('server fără tabela de nutriție: restul se sincronizează, nutriția rămâne pe telefon', (tester) async {
      remote.hasNutrition = false;
      final container = await pumpSignedIn(tester, nutrition: designNutrition(), journal: designJournal());
      expect(container.read(healthSyncProvider).state, HealthSyncState.synced);
      expect(remote.documents.keys, unorderedEquals([HealthDocumentKind.plan, HealthDocumentKind.schedule]));
      expect(container.read(nutritionJournalProvider).isEmpty, isFalse);
    });

    testWidgets('serverul nu răspunde la nutriție: „Nesincronizate încă”, apoi se reîncearcă', (tester) async {
      remote.failNutrition = true;
      final container = await pumpSignedIn(tester, nutrition: designNutrition(), journal: designJournal());
      expect(container.read(healthSyncProvider).state, HealthSyncState.failed);
      expect(container.read(nutritionJournalProvider).isEmpty, isFalse);
      await container.read(healthSyncProvider.notifier).syncNow();
      expect(container.read(healthSyncProvider).state, HealthSyncState.synced);
      expect(remote.nutritionDays.keys, [fridayKey]);
    });
  });
}
