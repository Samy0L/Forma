import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/domain/body_photo.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/plan/data/plan_repository.dart';

import '../../support/app_harness.dart';

/// Depozit care așteaptă [gate] înainte de fiecare salvare (ca să vedem indicatorul).
class _GatedPhotoRepository extends InMemoryPhotoRepository {
  final Completer<void> gate = Completer<void>();
  final List<Uint8List> saved = [];

  @override
  Future<BodyPhoto> save({required PhotoAngle angle, required DateTime takenAt, required Uint8List image}) async {
    await gate.future;
    saved.add(image);
    return super.save(angle: angle, takenAt: takenAt, image: image);
  }
}

/// Depozit în care nicio poză nu poate fi salvată (disc plin, seif blocat).
class _FailingPhotoRepository extends InMemoryPhotoRepository {
  @override
  Future<BodyPhoto> save({required PhotoAngle angle, required DateTime takenAt, required Uint8List image}) =>
      Future.error(const FileSystemFullException());
}

class FileSystemFullException implements Exception {
  const FileSystemFullException();
}

void main() {
  setUpAll(loadAppFonts);

  const savingLabel = 'Se salvează în siguranță…';
  const failedNotice = 'Pozele de start nu au putut fi salvate pe telefon.';

  /// Răspunsurile din design (aparatele confirmate) și, opțional, pozele de start.
  void Function(ProviderContainer) answers({Set<PhotoAngle> photos = const {}}) => (container) {
    final notifier = container.read(onboardingProvider.notifier);
    for (final t in [
      EquipmentType.chestPressMachine,
      EquipmentType.cableStation,
      EquipmentType.adjustableBench,
      EquipmentType.dumbbells,
      EquipmentType.legPressMachine,
    ]) {
      notifier.addEquipment(t);
    }
    for (final angle in photos) {
      notifier.setPhoto(angle, CapturedPhoto(SimulatedScanCamera.photoBytes));
    }
  };

  testWidgets('„Salvează și începe” criptează pozele de start, cu „Se salvează în siguranță…”', (tester) async {
    final photos = _GatedPhotoRepository();
    final plans = InMemoryPlanRepository();
    final container = await pumpForma(
      tester,
      route: AppRoutes.onboardingPlan,
      setup: answers(photos: PhotoAngle.values.toSet()),
      photoRepository: photos,
      planRepository: plans,
    );

    await tapVisible(tester, find.text('Salvează și începe'));
    expect(find.text(savingLabel), findsOneWidget);
    expect(find.text('Salvează și începe'), findsNothing);
    await tester.tap(find.text(savingLabel));
    await tester.pump();

    photos.gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('SALUT!'), findsOneWidget, reason: 'Azi, după salvare');
    expect(find.text(failedNotice), findsNothing);

    final saved = await photos.list();
    expect(
      saved.map((p) => p.angle),
      PhotoAngle.values,
      reason: 'o singură dată, deși butonul a fost atins de două ori',
    );
    expect(photos.saved, hasLength(3));
    expect(saved.map((p) => p.takenAt).toSet(), {designNow});
    expect(
      photos.saved.map((bytes) => bytes.sublist(0, 3)),
      everyElement([0xFF, 0xD8, 0xFF]),
      reason: 'pregătite (JPEG fără EXIF) înainte de salvare',
    );
    expect(container.read(onboardingProvider).photos, isEmpty, reason: 'pozele nu mai stau în memorie');
    expect(container.read(photoSessionDaysProvider), [DateTime(2026, 12, 18)]);
    expect(await plans.load(), isNotNull);
  });

  testWidgets('Progres arată data sesiunii salvate', (tester) async {
    await pumpForma(
      tester,
      route: AppRoutes.onboardingPlan,
      setup: answers(photos: {PhotoAngle.front}),
    );
    await tapVisible(tester, find.text('Salvează și începe'));
    await tester.tap(find.bySemanticsLabel('Progres'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('· privat'), 200);
    expect(find.text('18 decembrie · privat'), findsOneWidget);
  });

  testWidgets('fără poze de start nu apare indicatorul și nu se salvează nicio poză', (tester) async {
    final photos = _GatedPhotoRepository();
    final plans = InMemoryPlanRepository();
    await pumpForma(
      tester,
      route: AppRoutes.onboardingPlan,
      setup: answers(),
      photoRepository: photos,
      planRepository: plans,
    );
    await tapVisible(tester, find.text('Salvează și începe'));
    expect(find.text(savingLabel), findsNothing);
    expect(find.text('SALUT!'), findsOneWidget);
    expect(photos.saved, isEmpty);
    expect(await plans.load(), isNotNull);
  });

  testWidgets('dacă pozele nu pot fi salvate, planul se salvează și Azi spune asta o dată', (tester) async {
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);

    final plans = InMemoryPlanRepository();
    final container = await pumpForma(
      tester,
      route: AppRoutes.onboardingPlan,
      setup: answers(photos: {PhotoAngle.front, PhotoAngle.side}),
      photoRepository: _FailingPhotoRepository(),
      planRepository: plans,
    );
    await tapVisible(tester, find.text('Salvează și începe'));
    FlutterError.onError = previous;

    expect(find.text('SALUT!'), findsOneWidget);
    expect(find.text(failedNotice), findsOneWidget);
    expect(await plans.load(), isNotNull);
    expect(errors.map((e) => e.exception), everyElement(isA<FileSystemFullException>()));
    expect(errors, hasLength(2));
    expect(container.read(photoSessionDaysProvider), isEmpty);

    // Azi l-a preluat: nu mai apare când ecranul e construit din nou.
    expect(container.read(photoSaveNoticeProvider).take(), isFalse);
  });
}
