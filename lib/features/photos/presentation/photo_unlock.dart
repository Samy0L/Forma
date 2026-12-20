import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../data/photo_authenticator.dart';
import '../domain/body_photo.dart';
import 'photo_providers.dart';

/// Face ID / amprentă. Testele pun un autentificator fals.
final photoAuthenticatorProvider = Provider<PhotoAuthenticator>((ref) => DevicePhotoAuthenticator());

/// Cum se deblochează telefonul (textele din Comparator). Se citește o dată pe sesiune.
final photoLockKindProvider = FutureProvider<PhotoLockKind>((ref) => ref.watch(photoAuthenticatorProvider).lockKind());

/// Starea accesului la poze.
class PhotoAccess {
  const PhotoAccess._({required this.open, this.withoutLock = false, this.busy = false, this.lastOutcome});

  const PhotoAccess.locked({UnlockOutcome? lastOutcome}) : this._(open: false, lastOutcome: lastOutcome);

  const PhotoAccess.unlocking() : this._(open: false, busy: true);

  const PhotoAccess.open({bool withoutLock = false}) : this._(open: true, withoutLock: withoutLock);

  /// Pozele se pot vedea.
  final bool open;

  /// Deschise fără verificare: telefonul nu are nicio blocare.
  final bool withoutLock;

  /// Dialogul de deblocare e deschis.
  final bool busy;

  /// De ce au rămas blocate (renunțare, prea multe încercări, eroare).
  final UnlockOutcome? lastOutcome;
}

/// Deblocarea pozelor (Etapa 4): ține până când aplicația trece în fundal.
class PhotoUnlockController extends Notifier<PhotoAccess> {
  /// Cât timp dialogul sistemului e deschis, aplicația poate trece prin „inactivă” sau chiar
  /// „ascunsă” (codul telefonului pe Android e altă activitate): nu blocăm atunci.
  bool _authenticating = false;

  @override
  PhotoAccess build() {
    final listener = AppLifecycleListener(onStateChange: _onLifecycle);
    ref.onDispose(listener.dispose);
    return const PhotoAccess.locked();
  }

  void _onLifecycle(AppLifecycleState lifecycle) {
    if (_authenticating) return;
    if (lifecycle == AppLifecycleState.hidden || lifecycle == AppLifecycleState.paused) lock();
  }

  /// Cere Face ID / amprenta (sau codul). Întoarce rezultatul, pentru teste și accesibilitate.
  Future<UnlockOutcome> unlock(UnlockTexts texts) async {
    if (state.open) return UnlockOutcome.unlocked;
    if (_authenticating) return UnlockOutcome.canceled;
    _authenticating = true;
    state = const PhotoAccess.unlocking();
    UnlockOutcome outcome;
    try {
      outcome = await ref.read(photoAuthenticatorProvider).unlock(texts);
    } on Object {
      outcome = UnlockOutcome.failed;
    } finally {
      _authenticating = false;
    }
    state = switch (outcome) {
      UnlockOutcome.unlocked => const PhotoAccess.open(),
      UnlockOutcome.noLock => const PhotoAccess.open(withoutLock: true),
      _ => PhotoAccess.locked(lastOutcome: outcome),
    };
    return outcome;
  }

  /// Blochează din nou și scoate imaginile decodate din memorie.
  void lock() {
    if (!state.open && !state.busy) return;
    state = const PhotoAccess.locked();
    final cache = PaintingBinding.instance.imageCache;
    cache
      ..clear()
      ..clearLiveImages();
  }
}

final photoUnlockProvider = NotifierProvider<PhotoUnlockController, PhotoAccess>(PhotoUnlockController.new);

/// Textele dialogului de deblocare, din ARB.
UnlockTexts unlockTexts(AppLocalizations l10n) => UnlockTexts(
  reason: l10n.photosUnlockReason,
  title: l10n.photosUnlockTitle,
  hint: l10n.photosUnlockHint,
  cancel: l10n.actionCancel,
);

/// Imaginea decriptată a unei poze, doar cât timp pozele sunt deblocate. La blocare se
/// recalculează la `null`, deci octeții nu mai stau în memorie.
final photoImageProvider = FutureProvider.autoDispose.family<Uint8List?, BodyPhoto>((ref, photo) async {
  if (!ref.watch(photoUnlockProvider.select((access) => access.open))) return null;
  return ref.read(photoLibraryProvider.notifier).read(photo);
});
