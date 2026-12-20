import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/data/photo_authenticator.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/photos/presentation/photo_unlock.dart';
import 'package:local_auth/local_auth.dart';

import '../../support/app_harness.dart';

/// Autentificator care aruncă (plugin lipsă, activitate închisă).
class _ThrowingAuthenticator implements PhotoAuthenticator {
  @override
  Future<PhotoLockKind> lockKind() async => PhotoLockKind.screenLock;

  @override
  Future<UnlockOutcome> unlock(UnlockTexts texts) async => throw StateError('fără activitate');
}

const _texts = UnlockTexts(reason: 'r', title: 't', hint: 'h', cancel: 'c');

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));

  late FakePhotoAuthenticator auth;
  late InMemoryPhotoRepository photos;

  ProviderContainer start([PhotoAuthenticator? authenticator]) {
    final c = ProviderContainer(
      overrides: [
        photoAuthenticatorProvider.overrideWithValue(authenticator ?? auth),
        photoRepositoryProvider.overrideWithValue(photos),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    auth = FakePhotoAuthenticator();
    photos = InMemoryPhotoRepository();
  });

  void lifecycle(List<AppLifecycleState> states) {
    for (final state in states) {
      binding.handleAppLifecycleStateChanged(state);
    }
  }

  test('pornește blocat; deblocarea reușită deschide pozele', () async {
    final c = start();
    expect(c.read(photoUnlockProvider).open, isFalse);
    expect(await c.read(photoUnlockProvider.notifier).unlock(_texts), UnlockOutcome.unlocked);
    expect(c.read(photoUnlockProvider).open, isTrue);
    expect(c.read(photoUnlockProvider).withoutLock, isFalse);
    expect(auth.lastTexts, same(_texts));
  });

  test('o a doua deblocare când e deja deschis nu mai cere nimic', () async {
    final c = start();
    await c.read(photoUnlockProvider.notifier).unlock(_texts);
    await c.read(photoUnlockProvider.notifier).unlock(_texts);
    expect(auth.requests, 1);
  });

  test('telefon fără blocare: deschis, marcat „fără blocare”', () async {
    auth.outcome = UnlockOutcome.noLock;
    final c = start();
    await c.read(photoUnlockProvider.notifier).unlock(_texts);
    expect(c.read(photoUnlockProvider).open, isTrue);
    expect(c.read(photoUnlockProvider).withoutLock, isTrue);
  });

  test('renunțare, prea multe încercări, eroare: rămâne blocat, cu motivul', () async {
    for (final outcome in [UnlockOutcome.canceled, UnlockOutcome.lockedOut, UnlockOutcome.failed]) {
      auth.outcome = outcome;
      final c = start();
      await c.read(photoUnlockProvider.notifier).unlock(_texts);
      expect(c.read(photoUnlockProvider).open, isFalse, reason: outcome.name);
      expect(c.read(photoUnlockProvider).lastOutcome, outcome);
    }
  });

  test('un autentificator care aruncă lasă pozele blocate (eroare)', () async {
    final c = start(_ThrowingAuthenticator());
    expect(await c.read(photoUnlockProvider.notifier).unlock(_texts), UnlockOutcome.failed);
    expect(c.read(photoUnlockProvider).open, isFalse);
  });

  test('cât e deschis dialogul, o a doua cerere nu deschide alt dialog', () async {
    auth.gate = Completer<void>();
    final c = start();
    final first = c.read(photoUnlockProvider.notifier).unlock(_texts);
    expect(c.read(photoUnlockProvider).busy, isTrue);
    expect(await c.read(photoUnlockProvider.notifier).unlock(_texts), UnlockOutcome.canceled);
    auth.gate!.complete();
    expect(await first, UnlockOutcome.unlocked);
    expect(auth.requests, 1);
  });

  test('trecerea în fundal blochează; „inactivă” (Centrul de control) nu', () async {
    final c = start();
    await c.read(photoUnlockProvider.notifier).unlock(_texts);
    lifecycle(const [AppLifecycleState.inactive]);
    expect(c.read(photoUnlockProvider).open, isTrue);
    lifecycle(const [AppLifecycleState.hidden, AppLifecycleState.paused]);
    expect(c.read(photoUnlockProvider).open, isFalse);
  });

  test('aplicația ascunsă de dialogul de deblocare nu anulează deblocarea', () async {
    auth.gate = Completer<void>();
    final c = start();
    final pending = c.read(photoUnlockProvider.notifier).unlock(_texts);
    lifecycle(const [AppLifecycleState.inactive, AppLifecycleState.hidden]);
    auth.gate!.complete();
    await pending;
    lifecycle(const [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(c.read(photoUnlockProvider).open, isTrue);
  });

  test('la blocare, imaginile decodate ies din memorie', () async {
    final c = start();
    await c.read(photoUnlockProvider.notifier).unlock(_texts);
    final cache = PaintingBinding.instance.imageCache;
    cache.putIfAbsent(Object(), () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future));
    expect(cache.pendingImageCount, 1);
    c.read(photoUnlockProvider.notifier).lock();
    expect(cache.pendingImageCount, 0);
  });

  test('imaginea unei poze se citește doar cât pozele sunt deblocate', () async {
    final image = Uint8List.fromList([1, 2, 3]);
    final photo = await photos.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 1), image: image);
    final c = start();
    final sub = c.listen(photoImageProvider(photo), (_, _) {});
    addTearDown(sub.close);

    expect(await c.read(photoImageProvider(photo).future), isNull);
    await c.read(photoUnlockProvider.notifier).unlock(_texts);
    expect(await c.read(photoImageProvider(photo).future), image);
    c.read(photoUnlockProvider.notifier).lock();
    expect(await c.read(photoImageProvider(photo).future), isNull);
  });

  test('erorile din local_auth: fără blocare, renunțare, blocare temporară, eroare', () {
    UnlockOutcome of(LocalAuthExceptionCode code) => DevicePhotoAuthenticator.outcomeFor(code);
    expect(of(LocalAuthExceptionCode.noCredentialsSet), UnlockOutcome.noLock);
    for (final code in [
      LocalAuthExceptionCode.userCanceled,
      LocalAuthExceptionCode.systemCanceled,
      LocalAuthExceptionCode.timeout,
      LocalAuthExceptionCode.userRequestedFallback,
    ]) {
      expect(of(code), UnlockOutcome.canceled, reason: code.name);
    }
    expect(of(LocalAuthExceptionCode.temporaryLockout), UnlockOutcome.lockedOut);
    expect(of(LocalAuthExceptionCode.biometricLockout), UnlockOutcome.lockedOut);
    expect(of(LocalAuthExceptionCode.deviceError), UnlockOutcome.failed);
    expect(of(LocalAuthExceptionCode.uiUnavailable), UnlockOutcome.failed);
  });
}
