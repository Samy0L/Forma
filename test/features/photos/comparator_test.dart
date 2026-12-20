import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/notification_permission.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/data/photo_authenticator.dart';
import 'package:forma/features/photos/data/photo_processing.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/domain/body_photo.dart';
import 'package:forma/features/photos/presentation/comparator_screen.dart';
import 'package:forma/features/photos/presentation/photo_unlock.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

final Uint8List _jpeg = preparePhotoSync(SimulatedScanCamera.photoBytes);

/// Trei sesiuni: 1 octombrie (față), 2 noiembrie (față, profil), 1 decembrie (față, profil).
Future<InMemoryPhotoRepository> _threeSessions() async {
  final repo = InMemoryPhotoRepository();
  await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 10, 1, 9), image: _jpeg);
  for (final day in [DateTime(2026, 11, 2, 9), DateTime(2026, 12, 1, 9)]) {
    for (final angle in [PhotoAngle.front, PhotoAngle.side]) {
      await repo.save(angle: angle, takenAt: day, image: _jpeg);
    }
  }
  return repo;
}

/// Depozit în care prima salvare așteaptă [gate] și apoi eșuează (disc plin); următoarele merg.
class _FailOnceRepository extends InMemoryPhotoRepository {
  final Completer<void> gate = Completer<void>();
  bool failed = false;

  @override
  Future<BodyPhoto> save({required PhotoAngle angle, required DateTime takenAt, required Uint8List image}) async {
    if (!failed) {
      failed = true;
      await gate.future;
      throw StateError('disc plin');
    }
    return super.save(angle: angle, takenAt: takenAt, image: image);
  }
}

const _toBackground = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
const _toForeground = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];

Future<void> _lifecycle(WidgetTester tester, List<AppLifecycleState> states) async {
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

Future<ProviderContainer> _open(
  WidgetTester tester, {
  TestServices? services,
  PhotoRepository? photos,
  Size size = designScreen,
  Locale locale = AppLocales.ro,
  DateTime? now,
}) async {
  addTearDown(() => tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
  return pumpForma(
    tester,
    route: AppRoutes.comparator,
    services: services,
    savedPlan: designSavedPlan(),
    photoRepository: photos ?? await _threeSessions(),
    size: size,
    locale: locale,
    clock: now == null ? null : () => now,
  );
}

String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

Finder get _photoImages => find.byType(Image);

void main() {
  setUpAll(loadAppFonts);

  group('deblocarea', () {
    testWidgets('Face ID apare singur la deschidere; după deblocare se văd pozele', (tester) async {
      final services = TestServices();
      await _open(tester, services: services);

      expect(services.authenticator.requests, 1);
      final texts = services.authenticator.lastTexts!;
      expect(
        (texts.reason, texts.title, texts.hint, texts.cancel),
        ('Deschide pozele private', 'Pozele private', 'Confirmă că ești tu', 'Renunță'),
      );
      expect(find.text('Înainte / după'), findsOneWidget);
      expect(find.text('Privat'), findsOneWidget);
      // Data apare sub poză și pe butonul care alege sesiunea; implicit prima față de ultima.
      expect(find.text('1 octombrie'), findsNWidgets(2));
      expect(find.text('1 decembrie'), findsNWidgets(2));
      expect(find.widgetWithText(SelectButton, '1 octombrie'), findsOneWidget);
      expect(find.widgetWithText(SelectButton, '1 decembrie'), findsOneWidget);
      expect(_photoImages, findsNWidgets(2));
      expect(find.text('Doar tu vezi aceste poze. Criptate și deschise cu Face\u00a0ID.'), findsOneWidget);
      expect(find.text('Fă pozele acum'), findsOneWidget);
      expect(find.bySemanticsLabel('Față, înainte 1 octombrie, după 1 decembrie'), findsOneWidget);
    });

    testWidgets('după „Renunță” pozele rămân blocate; „Deblochează” cere din nou', (tester) async {
      final services = TestServices();
      services.authenticator.outcome = UnlockOutcome.canceled;
      final c = await _open(tester, services: services);

      expect(find.text('Pozele sunt blocate'), findsOneWidget);
      expect(find.text('Deschide-le cu Face\u00a0ID.'), findsOneWidget);
      expect(_photoImages, findsNothing);
      expect(find.text('1 octombrie'), findsNothing);
      expect(find.text('Fă pozele acum'), findsNothing);
      expect(c.read(photoUnlockProvider).open, isFalse);

      services.authenticator.outcome = UnlockOutcome.unlocked;
      await tapVisible(tester, find.text('Deblochează'));
      expect(services.authenticator.requests, 2);
      expect(find.text('Pozele sunt blocate'), findsNothing);
      expect(_photoImages, findsNWidgets(2));
    });

    testWidgets('cât e deschis dialogul, „Deblochează” nu-l deschide a doua oară', (tester) async {
      final services = TestServices();
      services.authenticator.gate = Completer<void>();
      await _open(tester, services: services);
      expect(services.authenticator.requests, 1);
      await tester.tap(find.text('Deblochează'));
      await tester.pump();
      expect(services.authenticator.requests, 1);
      services.authenticator.gate!.complete();
      await tester.pumpAndSettle();
      expect(_photoImages, findsNWidgets(2));
    });

    testWidgets('prea multe încercări și erorile au mesajul lor', (tester) async {
      for (final (outcome, message) in [
        (UnlockOutcome.lockedOut, 'Prea multe încercări. Deblochează telefonul, apoi încearcă din nou.'),
        (UnlockOutcome.failed, 'Nu am putut verifica deblocarea. Încearcă din nou.'),
      ]) {
        final services = TestServices();
        services.authenticator.outcome = outcome;
        await _open(tester, services: services);
        expect(find.text(message), findsOneWidget, reason: outcome.name);
        expect(_photoImages, findsNothing);
      }
    });

    testWidgets('Touch ID și blocarea telefonului (Android) au textele lor', (tester) async {
      for (final (kind, locked, note) in [
        (
          PhotoLockKind.touchId,
          'Deschide-le cu Touch\u00a0ID.',
          'Doar tu vezi aceste poze. Criptate și deschise cu Touch\u00a0ID.',
        ),
        (
          PhotoLockKind.screenLock,
          'Deschide-le cu deblocarea telefonului.',
          'Doar tu vezi aceste poze. Criptate și deschise cu deblocarea telefonului.',
        ),
      ]) {
        final services = TestServices();
        services.authenticator
          ..kind = kind
          ..outcome = UnlockOutcome.canceled;
        await _open(tester, services: services);
        expect(find.text(locked), findsOneWidget, reason: kind.name);

        services.authenticator.outcome = UnlockOutcome.unlocked;
        await tapVisible(tester, find.text('Deblochează'));
        expect(find.text(note), findsOneWidget, reason: kind.name);
      }
    });

    testWidgets('telefon fără blocare: pozele se deschid, cu nota despre blocare', (tester) async {
      final services = TestServices();
      services.authenticator
        ..kind = PhotoLockKind.none
        ..outcome = UnlockOutcome.noLock;
      await _open(tester, services: services);
      expect(_photoImages, findsNWidgets(2));
      expect(find.text('Doar tu vezi aceste poze. Criptate pe telefon.'), findsOneWidget);
      expect(find.text('Pune o blocare pe telefon ca să-ți protejezi pozele.'), findsOneWidget);
    });

    testWidgets('deblocarea ține între deschideri, până când aplicația trece în fundal', (tester) async {
      final services = TestServices();
      final c = await _open(tester, services: services);
      expect(services.authenticator.requests, 1);

      // Înapoi și din nou în Comparator: fără alt Face ID.
      await tester.tap(find.bySemanticsLabel('Înapoi'));
      await tester.pumpAndSettle();
      c.read(routerProvider).push(AppRoutes.comparator);
      await tester.pumpAndSettle();
      expect(services.authenticator.requests, 1);
      expect(_photoImages, findsNWidgets(2));

      // În fundal: se blochează; la revenire, Face ID apare singur.
      services.authenticator.outcome = UnlockOutcome.canceled;
      await _lifecycle(tester, _toBackground);
      expect(c.read(photoUnlockProvider).open, isFalse);
      await _lifecycle(tester, _toForeground);
      expect(services.authenticator.requests, 2);
      expect(find.text('Pozele sunt blocate'), findsOneWidget);
      expect(_photoImages, findsNothing);
    });

    testWidgets('pozele se acoperă cât aplicația nu e în prim-plan (comutatorul de aplicații)', (tester) async {
      final services = TestServices();
      await _open(tester, services: services);
      expect(_photoImages, findsNWidgets(2));

      await _lifecycle(tester, const [AppLifecycleState.inactive]);
      expect(_photoImages, findsNothing);
      expect(find.widgetWithText(SelectButton, '1 octombrie'), findsOneWidget, reason: 'restul ecranului rămâne');

      await _lifecycle(tester, const [AppLifecycleState.resumed]);
      expect(_photoImages, findsNWidgets(2));
      expect(services.authenticator.requests, 1, reason: '„inactivă” nu blochează');
    });

    testWidgets('dialogul de deblocare poate ascunde aplicația fără s-o blocheze (codul pe Android)', (tester) async {
      final services = TestServices();
      services.authenticator.gate = Completer<void>();
      final c = await _open(tester, services: services);

      await _lifecycle(tester, _toBackground);
      services.authenticator.gate!.complete();
      await _lifecycle(tester, _toForeground);
      expect(c.read(photoUnlockProvider).open, isTrue);
      expect(services.authenticator.requests, 1);
      expect(_photoImages, findsNWidgets(2));
    });
  });

  group('comparația', () {
    testWidgets('Profil: sesiunea fără poză arată silueta și „fără poză”', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('1 octombrie · fără poză'), findsOneWidget);
      expect(find.text('1 decembrie'), findsNWidgets(2));
      expect(_photoImages, findsOneWidget);
      expect(find.bySemanticsLabel('Profil, înainte 1 octombrie · fără poză, după 1 decembrie'), findsOneWidget);
    });

    testWidgets('sesiunile se aleg din foaie, după dată, cea mai nouă sus', (tester) async {
      await _open(tester);
      await tester.tap(find.bySemanticsLabel('Înainte: 1 octombrie. Schimbă data'));
      await tester.pumpAndSettle();
      expect(find.text('ÎNAINTE'), findsOneWidget);
      final rows = [
        for (final m in ['1 decembrie', '2 noiembrie', '1 octombrie'])
          tester.getTopLeft(find.descendant(of: find.byType(AppBottomSheet), matching: find.text(m))).dy,
      ];
      expect(rows, orderedEquals([...rows]..sort()));
      expect(find.descendant(of: find.byType(AppBottomSheet), matching: find.byType(ListRow)), findsNWidgets(3));

      await tester.tap(find.descendant(of: find.byType(AppBottomSheet), matching: find.text('2 noiembrie')));
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsNothing);
      expect(find.text('2 noiembrie'), findsNWidgets(2));
      expect(find.text('1 octombrie'), findsNothing);
      expect(find.bySemanticsLabel('Înainte: 2 noiembrie. Schimbă data'), findsOneWidget);

      // Unghiul schimbat păstrează sesiunile alese.
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('2 noiembrie'), findsNWidgets(2));
    });

    testWidgets('sesiunile din ani diferiți au și anul', (tester) async {
      final repo = InMemoryPhotoRepository();
      await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 1), image: _jpeg);
      await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2027, 1, 3), image: _jpeg);
      await _open(tester, photos: repo, now: DateTime(2027, 1, 10));
      expect(find.widgetWithText(SelectButton, '1 dec. 2026'), findsOneWidget);
      expect(find.widgetWithText(SelectButton, '3 ian. 2027'), findsOneWidget);
    });

    testWidgets('fără poze: siluetele și un text scurt', (tester) async {
      await _open(tester, photos: InMemoryPhotoRepository());
      expect(find.text('Încă nicio poză. Fă primele poze, apoi le compari cu următoarele.'), findsOneWidget);
      expect(find.byType(SegmentedControl<PhotoAngle>), findsNothing);
      expect(find.byType(SelectButton), findsNothing);
      expect(_photoImages, findsNothing);
    });

    testWidgets('o singură sesiune: poza unghiului ales, fără slider, cu textul despre următoarele poze', (tester) async {
      final one = InMemoryPhotoRepository();
      await one.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 18, 9), image: _jpeg);
      await _open(tester, photos: one);
      expect(find.text('Comparația apare după următoarele poze.'), findsOneWidget);
      expect(find.text('18 decembrie'), findsOneWidget);
      expect(_photoImages, findsOneWidget);
      expect(find.bySemanticsLabel('Față, 18 decembrie'), findsOneWidget);
      expect(find.byType(BeforeAfterSlider), findsNothing);
      expect(find.byType(SelectButton), findsNothing);

      // Profilul n-a fost făcut: silueta și „fără poză”.
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('18 decembrie · fără poză'), findsOneWidget);
      expect(_photoImages, findsNothing);

      // Acoperită și ea cât aplicația nu e în prim-plan.
      await tester.tap(find.text('Față'));
      await tester.pumpAndSettle();
      await _lifecycle(tester, const [AppLifecycleState.inactive]);
      expect(_photoImages, findsNothing);
      await _lifecycle(tester, const [AppLifecycleState.resumed]);
      expect(_photoImages, findsOneWidget);
    });

    testWidgets('în engleză', (tester) async {
      await _open(tester, locale: AppLocales.en);
      expect(find.text('Before / after'), findsOneWidget);
      expect(find.text('Private'), findsOneWidget);
      expect(find.widgetWithText(SelectButton, 'October 1'), findsOneWidget);
      expect(find.widgetWithText(SelectButton, 'December 1'), findsOneWidget);
      expect(find.bySemanticsLabel('Before: October 1. Change date'), findsOneWidget);
      expect(find.text('Take photos now'), findsOneWidget);
      expect(find.text('Only you can see these photos. Encrypted and opened with Face\u00a0ID.'), findsOneWidget);
    });
  });

  group('o sesiune nouă', () {
    Future<void> takeAll(WidgetTester tester, {int count = 3}) async {
      await tester.tap(find.text('10 s'));
      await tester.pumpAndSettle();
      for (var i = 0; i < count; i++) {
        await tester.tap(find.bySemanticsLabel('Fă poza'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Folosește poza'));
        await tester.pumpAndSettle();
      }
    }

    testWidgets('„Fă pozele acum” face cele trei poze și le salvează criptat, cu data de azi', (tester) async {
      final repo = InMemoryPhotoRepository();
      await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 10, 1, 9), image: _jpeg);
      final c = await _open(tester, photos: repo);
      expect(find.text('Comparația apare după următoarele poze.'), findsOneWidget);
      expect(find.text('1 octombrie'), findsOneWidget);

      await tapVisible(tester, find.text('Fă pozele acum'));
      expect(_path(c), AppRoutes.sessionCapture(PhotoAngle.front));
      expect(find.text('Față · 1/3'), findsOneWidget);
      await takeAll(tester);

      expect(_path(c), AppRoutes.comparator, reason: 'după ultima poză, înapoi în Comparator');
      final saved = await repo.list();
      expect(saved.where((p) => p.day == DateTime(2026, 12, 18)).map((p) => p.angle), PhotoAngle.values);
      expect(saved.where((p) => p.day == DateTime(2026, 12, 18)).map((p) => p.takenAt).toSet(), {designNow});
      expect(find.text('1 octombrie'), findsNWidgets(2));
      expect(find.text('18 decembrie'), findsNWidgets(2));
    });

    testWidgets('o poză aleasă din galerie se salvează criptat în sesiunea de azi', (tester) async {
      final repo = InMemoryPhotoRepository();
      final services = TestServices();
      final c = await _open(tester, photos: repo, services: services);
      await tapVisible(tester, find.text('Fă pozele acum'));
      await tester.tap(find.bySemanticsLabel('Alege din galerie'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Folosește poza'));
      await tester.pumpAndSettle();
      expect(services.picker.picks, 1);
      final saved = await repo.list();
      expect(saved.map((p) => (p.angle, p.takenAt)), [(PhotoAngle.front, designNow)]);
      expect(find.text('Profil · 2/3'), findsOneWidget);
      expect(_path(c), AppRoutes.sessionCapture(PhotoAngle.front));
    });

    testWidgets('pozele refăcute la mai puțin de 7 zile înlocuiesc sesiunea dinainte', (tester) async {
      final repo = InMemoryPhotoRepository();
      for (final day in [DateTime(2026, 10, 1, 9), DateTime(2026, 12, 14, 9)]) {
        for (final angle in PhotoAngle.values) {
          await repo.save(angle: angle, takenAt: day, image: _jpeg);
        }
      }
      final c = await _open(tester, photos: repo);
      expect(find.text('14 decembrie'), findsNWidgets(2));

      await tapVisible(tester, find.text('Fă pozele acum'));
      await takeAll(tester, count: 1);
      expect(BodyPhotos.sessionDays(await repo.list()), [DateTime(2026, 10, 1), DateTime(2026, 12, 18)]);
      c.read(routerProvider).pop();
      await tester.pumpAndSettle();

      expect(_path(c), AppRoutes.comparator);
      expect(find.text('14 decembrie'), findsNothing, reason: 'sesiunea din 14 decembrie a fost înlocuită');
      expect(find.text('18 decembrie'), findsNWidgets(2));
    });

    testWidgets('cât se salvează: „Se salvează în siguranță…”; dacă nu merge, poza rămâne și se reîncearcă', (
      tester,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final repo = _FailOnceRepository();
      final c = await _open(tester, photos: repo);
      c.read(routerProvider).push(AppRoutes.sessionCapture(PhotoAngle.side));
      await tester.pumpAndSettle();
      expect(find.text('Profil · 2/3'), findsOneWidget);
      await tester.tap(find.text('10 s'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Fă poza'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Folosește poza'));
      await tester.pump();
      final saving = find.text('Se salvează în siguranță…').evaluate().length;
      final retakeWhileSaving = find.text('Refă').evaluate().length;
      repo.gate.complete();
      await tester.pumpAndSettle();
      FlutterError.onError = previous;
      expect(saving, 1);
      expect(retakeWhileSaving, 0, reason: 'cât se salvează, nu se poate reface');
      expect(errors, hasLength(1));
      expect(find.text('Poza nu a putut fi salvată. Încearcă din nou.'), findsOneWidget);
      expect(find.text('Profil · 2/3'), findsOneWidget, reason: 'aceeași poză, gata de salvat din nou');

      await tester.tap(find.text('Folosește poza'));
      await tester.pumpAndSettle();
      expect(find.text('Spate · 3/3'), findsOneWidget);
      expect((await repo.list()).map((p) => p.angle), [PhotoAngle.side]);
    });

    testWidgets('X închide captura; pozele deja folosite rămân salvate', (tester) async {
      final repo = InMemoryPhotoRepository();
      final c = await _open(tester, photos: repo);
      await tapVisible(tester, find.text('Fă pozele acum'));
      await takeAll(tester, count: 1);
      expect(find.text('Profil · 2/3'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Închide'));
      await tester.pumpAndSettle();
      expect(_path(c), AppRoutes.comparator);
      expect((await repo.list()).map((p) => p.angle), [PhotoAngle.front]);
    });
  });

  group('layout', () {
    setUpAll(loadAppFonts);

    Rect footerButton(WidgetTester tester) =>
        tester.getRect(find.ancestor(of: find.text('Fă pozele acum'), matching: find.byType(PrimaryButton)));

    double frameHeight(WidgetTester tester) => tester.getSize(find.byType(BeforeAfterSlider)).height;

    /// Bara de stare (sus) și bara de gesturi (jos) ale telefonului.
    void systemBars(WidgetTester tester, {required double top, double bottom = 0}) {
      final ratio = tester.view.devicePixelRatio;
      tester.view.padding = FakeViewPadding(top: top * ratio, bottom: bottom * ratio);
      addTearDown(tester.view.resetPadding);
    }

    // Pe ecranele obișnuite butonul de jos încape fără derulare: cadrul se micșorează.
    for (final (name, size, top, bottom) in [
      ('390×844', designScreen, 47.0, 34.0),
      ('360×740', const Size(360, 740), 24.0, 0.0),
      ('375×667 (iPhone SE)', const Size(375, 667), 20.0, 0.0),
    ]) {
      testWidgets('zonele de atingere și butonul de jos pe ecran · $name', (tester) async {
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        systemBars(tester, top: top, bottom: bottom);
        await _open(tester, size: size);
        final list = find.byType(Scrollable).first;
        checkTouchTargets(tester, list, <RenderMinTouchTarget>{});
        expect(footerButton(tester).bottom, lessThanOrEqualTo(size.height - bottom), reason: 'încape fără derulare');
        expect(frameHeight(tester), inInclusiveRange(ComparatorScreen.minFrameHeight, ComparatorScreen.frameHeight));
        expect(tester.takeException(), isNull);

        await tester.drag(find.byType(BeforeAfterSlider), const Offset(-60, 0), kind: PointerDeviceKind.touch);
        await tester.pumpAndSettle();
        expect(find.byType(BeforeAfterSlider), findsOneWidget);
      });
    }

    testWidgets('pe 320×568 cadrul rămâne de 240 și ecranul se derulează până la buton', (tester) async {
      tester.view.physicalSize = smallScreen * tester.view.devicePixelRatio;
      systemBars(tester, top: 20);
      final c = await _open(tester, size: smallScreen);
      expect(frameHeight(tester), ComparatorScreen.minFrameHeight);
      checkTouchTargets(tester, find.byType(Scrollable).first, <RenderMinTouchTarget>{});
      await tapVisible(tester, find.text('Fă pozele acum'));
      expect(_path(c), AppRoutes.sessionCapture(PhotoAngle.front));
      expect(tester.takeException(), isNull);
    });

    testWidgets('cadrul e de 380 pe ecranul din design; când cardul crește, cadrul scade și butonul rămâne pe ecran', (
      tester,
    ) async {
      const size = Size(360, 740);
      await _open(tester);
      expect(frameHeight(tester), ComparatorScreen.frameHeight);

      await _open(tester, size: size);
      final normal = frameHeight(tester);
      expect(normal, lessThan(ComparatorScreen.frameHeight));

      // Cu notificările oprite, sub card apare încă un buton: cadrul îi face loc.
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      await _open(tester, size: size, services: services);
      expect(find.text('Pornește notificările'), findsOneWidget);
      expect(frameHeight(tester), lessThan(normal));
      expect(footerButton(tester).bottom, lessThanOrEqualTo(size.height));
    });
  });
}
