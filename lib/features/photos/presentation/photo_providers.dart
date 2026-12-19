import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../onboarding/domain/equipment_recognizer.dart' show CapturedPhoto;
import '../../onboarding/domain/onboarding_answers.dart' show PhotoAngle;
import '../data/photo_processing.dart';
import '../data/photo_repository.dart';
import '../domain/body_photo.dart';

/// Unde stau pozele. Implicit în memorie (teste); `AppStorage.load` pune depozitul criptat.
final photoRepositoryProvider = Provider<PhotoRepository>((ref) => InMemoryPhotoRepository());

/// Pregătirea unei poze înainte de criptare (micșorare, fără EXIF). Testele de widget o fac pe
/// firul curent: un isolate nu se termină în timpul fals al testului.
final photoPreparerProvider = Provider<Future<Uint8List> Function(Uint8List bytes)>((ref) => preparePhoto);

/// Pozele salvate: cea mai nouă pentru fiecare lună și unghi.
class PhotoLibraryController extends AsyncNotifier<List<BodyPhoto>> {
  @override
  Future<List<BodyPhoto>> build() => ref.watch(photoRepositoryProvider).list();

  /// Pregătește și salvează o poză; înlocuiește poza din aceeași lună cu același unghi.
  Future<BodyPhoto> save(PhotoAngle angle, Uint8List bytes, DateTime takenAt) async {
    final image = await ref.read(photoPreparerProvider)(bytes);
    final photo = await ref.read(photoRepositoryProvider).save(angle: angle, takenAt: takenAt, image: image);
    state = AsyncData(await ref.read(photoRepositoryProvider).list());
    return photo;
  }

  /// Salvează pozele de start din onboarding (toate cu data [takenAt]). Întoarce `false` dacă
  /// vreuna n-a putut fi salvată (celelalte rămân salvate).
  Future<bool> importAll(Map<PhotoAngle, CapturedPhoto> photos, DateTime takenAt) async {
    var ok = true;
    for (final MapEntry(key: angle, value: photo) in photos.entries) {
      try {
        await save(angle, photo.bytes, takenAt);
      } on Object catch (error, stack) {
        ok = false;
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'forma',
            context: ErrorDescription('salvarea pozei ${angle.name}'),
          ),
        );
      }
    }
    return ok;
  }

  /// Imaginea unei poze; `null` dacă fișierul lipsește sau e stricat.
  Future<Uint8List?> read(BodyPhoto photo) => ref.read(photoRepositoryProvider).read(photo);

  /// Șterge toate pozele și cheia lor (resetarea datelor).
  Future<void> deleteAll() async {
    await ref.read(photoRepositoryProvider).deleteAll();
    state = const AsyncData([]);
  }
}

final photoLibraryProvider = AsyncNotifierProvider<PhotoLibraryController, List<BodyPhoto>>(PhotoLibraryController.new);

/// Lunile care au poze ale corpului, de la cea mai veche (subtitlul „Compară pozele” din Progres).
/// Gol cât timp pozele se citesc sau dacă nu pot fi citite.
final photoMonthsProvider = Provider<List<DateTime>>(
  (ref) => BodyPhotos.months(ref.watch(photoLibraryProvider).value ?? const []),
);

/// Pozele de start n-au putut fi salvate (Plan → „Salvează și începe”): Azi spune asta o dată.
class PhotoSaveNotice {
  bool _pending = false;

  void raise() => _pending = true;

  /// `true` doar la primul apel după [raise].
  bool take() {
    final pending = _pending;
    _pending = false;
    return pending;
  }
}

final photoSaveNoticeProvider = Provider<PhotoSaveNotice>((ref) => PhotoSaveNotice());
