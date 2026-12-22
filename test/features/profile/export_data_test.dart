import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/profile/presentation/export_data_screen.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_file_saver.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';
import '../../support/workout_fixtures.dart';

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

const user = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);
const download = 'Descarcă fișierul';
const photosNote = 'Pozele de progres nu sunt în cont, deci nu intră în fișier.';

void main() {
  setUpAll(loadAppFonts);

  late FakeAccountRepository account;
  late FakeFileSaver saver;
  setUp(() {
    account = FakeAccountRepository();
    saver = FakeFileSaver();
  });
  tearDown(() => account.dispose());

  final history = WorkoutHistory([
    workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'w1'),
    workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.legPress, weightKg: 42)], id: 'w2'),
  ]);

  Future<ProviderContainer> pumpExport(
    WidgetTester tester, {
    Size size = designScreen,
    double textScale = 1,
    Locale locale = const Locale('ro'),
  }) async {
    account.emitUser(user);
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      history: history,
      accountRepository: account,
      healthSyncOwner: user.id,
      fileSaver: saver,
      route: AppRoutes.profile,
      size: size,
      textScale: textScale,
      locale: locale,
    );
    container.read(routerProvider).push(AppRoutes.profileExport);
    await tester.pumpAndSettle();
    expect(find.byType(ExportDataScreen), findsOneWidget);
    return container;
  }

  testWidgets('Profil › Confidențialitate › „Exportă datele mele”: ce intră în fișier și nota despre poze', (
    tester,
  ) async {
    account.emitUser(user);
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      accountRepository: account,
      fileSaver: saver,
      route: AppRoutes.profile,
    );
    await tapVisible(tester, find.text('Exportă datele mele'));
    expect(currentPath(container), AppRoutes.profileExport);
    for (final text in [
      'DIN CONT',
      'Profilul: numele, emailul, telefonul, localitatea, avatarul și data înscrierii',
      'Jurnalul acordurilor: ce ai acceptat sau retras, cu versiunea documentului și data',
      'DE PE ACEST TELEFON',
      photosNote,
      'Fișierul conține date personale: păstrează-l într-un loc sigur și trimite-l doar cui ai încredere.',
    ]) {
      expect(find.text(text, skipOffstage: false), findsOneWidget, reason: text);
    }
    expect(saver.opened, 0, reason: 'nimic până la „Descarcă fișierul”');
  });

  testWidgets('„Descarcă fișierul”: „Salvează ca” cu forma-export-AAAA-LL-ZZ.json și cele două secțiuni', (
    tester,
  ) async {
    await pumpExport(tester);
    await tapVisible(tester, find.text(download));

    expect(account.calls, contains('exportMyData'));
    final file = saver.saved.single;
    expect(file.fileName, 'forma-export-2026-12-18.json');
    expect(file.mimeType, 'application/json');
    final json = saver.lastJson;
    expect(json['format'], 'forma-export');
    expect(json['account'], account.exported, reason: 'secțiunea din cont, neschimbată');
    final phone = json['phone']! as Map<String, Object?>;
    expect(phone['plan'], isNotNull);
    expect(phone['schedule'], isNotNull);
    expect((phone['workouts']! as List).map((w) => (w! as Map)['id']), ['w1', 'w2']);
    expect(phone['progress_photos_included'], isFalse);
    expect(file.bytes.length, lessThan(200 * 1024), reason: 'fără poze');
    expect(find.text('Am salvat forma-export-2026-12-18.json.', skipOffstage: false), findsOneWidget);
  });

  testWidgets('dialogul închis fără salvare: niciun mesaj', (tester) async {
    await pumpExport(tester);
    saver.accept = false;
    await tapVisible(tester, find.text(download));
    expect(saver.opened, 1);
    expect(saver.saved, isEmpty);
    expect(find.textContaining('Am salvat', skipOffstage: false), findsNothing);
    expect(find.textContaining('Fișierul nu', skipOffstage: false), findsNothing);
  });

  testWidgets('fără datele din cont, fișierul nu se face (nici pe jumătate)', (tester) async {
    await pumpExport(tester);
    account.failNext = AccountFailure.network;
    await tapVisible(tester, find.text(download));
    expect(saver.opened, 0);
    expect(find.textContaining('Fișierul nu s-a creat.', skipOffstage: false), findsOneWidget);

    // A doua încercare reușește.
    await tapVisible(tester, find.text(download));
    expect(saver.saved, hasLength(1));
    expect(find.textContaining('Fișierul nu s-a creat.', skipOffstage: false), findsNothing);
  });

  testWidgets('salvarea eșuează: mesaj, se poate încerca din nou', (tester) async {
    await pumpExport(tester);
    saver.failNext = true;
    await tapVisible(tester, find.text(download));
    expect(find.text('Fișierul nu s-a putut salva. Încearcă din nou.', skipOffstage: false), findsOneWidget);
  });

  testWidgets('fără cont, ecranul nu se deschide', (tester) async {
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      accountRepository: account,
      fileSaver: saver,
      route: AppRoutes.profile,
    );
    expect(find.text('Exportă datele mele'), findsNothing);
    container.read(routerProvider).go(AppRoutes.profileExport);
    await tester.pumpAndSettle();
    expect(currentPath(container), AppRoutes.profile);
  });

  for (final locale in [const Locale('ro'), const Locale('en')]) {
    testWidgets('320×568, text 1.3 (${locale.languageCode}): fără depășiri, zone de atingere de 44', (tester) async {
      await pumpExport(tester, size: const Size(320, 568), textScale: 1.3, locale: locale);
      final screen = find.byType(ExportDataScreen);
      final scrollable = find.descendant(of: screen, matching: find.byType(Scrollable)).first;
      checkTouchTargets(tester, scrollable, {}, within: screen);
      await tester.drag(scrollable, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      checkTouchTargets(tester, scrollable, {}, within: screen);
      expect(find.text(locale.languageCode == 'ro' ? download : 'Download the file'), findsOneWidget);
    });
  }
}
