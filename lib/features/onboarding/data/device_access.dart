import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../domain/equipment_recognizer.dart';

/// Starea accesului la cameră.
enum CameraAccess {
  granted,

  /// Încă nu a fost cerut, sau a fost refuzat o dată (se mai poate cere).
  askable,

  /// Refuzat definitiv sau restricționat: se poate porni doar din Setări.
  blocked,
}

/// Permisiunea camerei. Aplicația explică întâi de ce are nevoie de ea, apoi cere dialogul
/// sistemului (DESIGN.md §6).
abstract class CameraPermission {
  Future<CameraAccess> check();
  Future<CameraAccess> request();

  /// Deschide setările aplicației. `false` dacă nu s-a putut.
  Future<bool> openSettings();
}

class DeviceCameraPermission implements CameraPermission {
  const DeviceCameraPermission();

  static CameraAccess _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited || status.isProvisional) return CameraAccess.granted;
    if (status.isPermanentlyDenied || status.isRestricted) return CameraAccess.blocked;
    return CameraAccess.askable;
  }

  @override
  Future<CameraAccess> check() async => _map(await Permission.camera.status);

  @override
  Future<CameraAccess> request() async => _map(await Permission.camera.request());

  @override
  Future<bool> openSettings() => openAppSettings();
}

/// „Alege din galerie” (Scanare). Întoarce `null` dacă utilizatorul renunță.
abstract class PhotoPicker {
  Future<CapturedPhoto?> pickFromGallery();
}

class DevicePhotoPicker implements PhotoPicker {
  DevicePhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<CapturedPhoto?> pickFromGallery() async {
    // Fără metadate complete: pe iOS nu mai cere acces la toată biblioteca.
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    // Pluginul lucrează pe o copie temporară: o ștergem, originalul din galerie rămâne neatins.
    try {
      await File(file.path).delete();
    } on FileSystemException {
      // Copia temporară e curățată oricum de sistem.
    }
    return CapturedPhoto(bytes);
  }
}
