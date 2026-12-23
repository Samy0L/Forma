import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/catalog/domain/catalog_corrections.dart';
import 'package:forma/features/exercise/data/clip_cache.dart';
import 'package:forma/features/plan/domain/exercise.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

/// Ruta curentă, inclusiv cele deschise cu `push`.
String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

Finder _rich(String text) => find.text(text, findRichText: true);

void main() {
  setUpAll(loadAppFonts);

  const shoulderPress = '/exercise/dumbbellShoulderPress?day=friday';

  testWidgets('împins umeri din sesiunea de vineri: textele din Exercitiu.dc.html', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: shoulderPress);

    expect(find.text('05 / 06'), findsOneWidget);
    expect(find.text('UMERI · GANTERE · ÎN PICIOARE'), findsOneWidget);
    expect(find.text('ÎMPINS UMERI CU GANTERE'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Manechin în buclă')), findsOneWidget);
    expect(_rich('Principal\nUmeri (deltoid)'), findsOneWidget);
    expect(_rich('Secundar\nTriceps, spatele de sus'), findsOneWidget);
    expect(find.text('CUM SE FACE'), findsOneWidget);
    expect(_rich('2 × 6 kg · pauză 90 s'), findsOneWidget);
    expect(find.text('Ține ganterele la nivelul urechilor, cu coatele sub încheieturi.'), findsOneWidget);
    expect(find.text('Coboară controlat în 2 secunde, până la 90° la cot.'), findsOneWidget);
    expect(_rich('Greșeală frecventă: arcuiești spatele. Strânge abdomenul.'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Începe seria'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Înlocuiește'), findsOneWidget);
  });

  testWidgets('„Începe seria” pornește antrenamentul de la exercițiul arătat', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: shoulderPress);
    await tapVisible(tester, find.text('Începe seria'));
    expect(_path(c), '/workout?day=friday&start=4');
  });

  testWidgets('glisarea trece la exercițiul următor; plank-ul e o menținere, fără tempo', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: shoulderPress);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('06 / 06'), findsOneWidget);
    expect(find.text('PLANK'), findsWidgets);
    expect(find.bySemanticsLabel(RegExp(r'^Silueta cu mușchii lucrați evidențiați: abdomen')), findsOneWidget);
    final player = tester.widget<ExercisePlayer>(find.byType(ExercisePlayer));
    expect(player.showTempo, isFalse);
    expect(player.doseCaption, 'Serii × secunde');
    expect(player.dose, '3 × 30 s');
    expect(_rich('greutatea corpului · pauză 90 s'), findsOneWidget);
    expect(_rich('Greșeală frecventă: lași șoldurile să cadă. Strânge abdomenul și fesierii.'), findsOneWidget);
  });

  testWidgets('fără zi: doar exercițiul, fără număr și fără acțiuni', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: '/exercise/gobletSquat');
    // Titlul paginii și eticheta din player.
    expect(find.text('GENUFLEXIUNI GOBLET'), findsNWidgets(2));
    expect(find.textContaining(' / '), findsNothing);
    expect(find.text('Începe seria'), findsNothing);
    expect(find.text('Înlocuiește'), findsNothing);
  });

  testWidgets('ghidul și schema corectate de pe server; în engleză rămâne ghidul din aplicație', (tester) async {
    final catalog = CatalogCorrections.parse({
      'version': 2,
      'exercises': [
        {
          'id': 'dumbbell_shoulder_press',
          'sets': 2,
          'guide': {
            'ro': {
              'steps': ['Pasul unu, corectat.', 'Pasul doi.', 'Pasul trei.'],
              'mistake': 'ții coatele prea în spate.',
            },
          },
        },
      ],
    });
    await pumpForma(tester, savedPlan: designSavedPlan(), route: shoulderPress, catalog: catalog);
    expect(find.text('Pasul unu, corectat.'), findsOneWidget);
    expect(find.text('Ține ganterele la nivelul urechilor, cu coatele sub încheieturi.'), findsNothing);
    expect(_rich('Greșeală frecventă: ții coatele prea în spate.'), findsOneWidget);
    expect(tester.widget<ExercisePlayer>(find.byType(ExercisePlayer)).dose, '2 × 10');
  });

  testWidgets('în engleză, fără ghid englezesc de pe server: textele din aplicație', (tester) async {
    final catalog = CatalogCorrections.parse({
      'version': 2,
      'exercises': [
        {
          'id': 'dumbbell_shoulder_press',
          'guide': {
            'ro': {
              'steps': ['Unu.', 'Doi.', 'Trei.'],
              'mistake': 'greșeala.',
            },
          },
        },
      ],
    });
    await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      route: shoulderPress,
      catalog: catalog,
      locale: AppLocales.en,
    );
    expect(find.text('Unu.'), findsNothing);
  });

  group('clipul de pe server', () {
    final catalog = CatalogCorrections.parse({
      'version': 3,
      'exercises': [
        {
          'id': 'dumbbell_shoulder_press',
          'clip': {
            'revision': 2,
            'loop_ms': 8000,
            'reps': 2,
            'up_ms': 1000,
            'down_ms': 2000,
            'first_phase': 'up',
            'cues': [
              {'text': 'exhaleOnPush', 'start_ms': 0, 'end_ms': 1000},
              {'text': 'controlDown', 'start_ms': 1000, 'end_ms': 3000},
            ],
          },
        },
      ],
    });

    testWidgets('cu clipul pe telefon: bucla, tempo-ul și indicațiile lui; oprit cu „Reduce Motion”', (tester) async {
      final clips = InMemoryClipRepository({ExerciseId.dumbbellShoulderPress: File('dumbbell_shoulder_press_r2.mp4')});
      final shown = <_FakeClip>[];
      await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: shoulderPress,
        catalog: catalog,
        clipRepository: clips,
        clipAnimation: (file, fallback) => _FakeClip(file, shown),
      );
      await tester.pumpAndSettle();
      expect(clips.requests, [(ExerciseId.dumbbellShoulderPress, 2)]);
      final player = tester.widget<ExercisePlayer>(find.byType(ExercisePlayer));
      expect(player.clipLoop, const PlayerClipLoop(duration: Duration(seconds: 8), reps: 2));
      expect(player.cues.map((c) => c.text), ['Expiră când\nîmpingi', 'Coboară\ncontrolat']);
      expect(player.cues.every((c) => c.anchor == null), isTrue, reason: 'doar text, fără linie spre corp');
      expect(player.angleMarkers, isEmpty);
      expect(find.bySemanticsLabel(RegExp(r'^Clip în buclă')), findsOneWidget);
      expect(shown.last.file.path, 'dumbbell_shoulder_press_r2.mp4');
      expect(shown.last.loop!.playing, isFalse);
    });

    testWidgets('fără clip pe telefon (fără internet): manechinul din cod', (tester) async {
      final clips = InMemoryClipRepository();
      await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        route: shoulderPress,
        catalog: catalog,
        clipRepository: clips,
      );
      await tester.pumpAndSettle();
      expect(clips.requests, hasLength(1));
      expect(find.bySemanticsLabel(RegExp(r'^Manechin în buclă')), findsOneWidget);
      expect(tester.widget<ExercisePlayer>(find.byType(ExercisePlayer)).clipLoop, isNull);
    });
  });

  testWidgets('un exercițiu necunoscut duce la Azi', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: '/exercise/nuExista');
    expect(_path(c), AppRoutes.today);
  });

  testWidgets('în engleză', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: shoulderPress, locale: AppLocales.en);
    expect(find.text('SHOULDERS · DUMBBELLS · STANDING'), findsOneWidget);
    expect(_rich('Main\nShoulders (deltoids)'), findsOneWidget);
    expect(_rich('2 × 6 kg · rest 90 s'), findsOneWidget);
    expect(_rich('Common mistake: you arch your back. Brace your core.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Start the set'), 200, scrollable: find.byType(Scrollable).last);
  });

  testWidgets('„Înapoi” revine pe Azi', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan());
    await tapVisible(tester, find.text('Vezi exercițiile'));
    expect(find.text('01 / 06'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(_path(c), AppRoutes.today);
  });

  testWidgets('în tabul Plan, un rând de exercițiu deschide ecranul lui', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.plan);
    // „Presă picioare” e și numele aparatului, pe al doilea rând.
    await tapVisible(tester, find.text('Presă picioare').first);
    expect(_path(c), '/exercise/legPress?day=monday');
    expect(find.text('03 / 06'), findsOneWidget);
  });
}

/// În locul clipului adevărat (fără video în testele de widget): ține minte ce a primit.
class _FakeClip extends ExerciseAnimation {
  _FakeClip(this.file, this.shown);

  final File file;
  final List<_FakeClip> shown;
  ExerciseLoop? loop;

  @override
  Widget build(BuildContext context, ExerciseLoop loop) {
    this.loop = loop;
    shown.add(this);
    return const SizedBox.expand();
  }
}
