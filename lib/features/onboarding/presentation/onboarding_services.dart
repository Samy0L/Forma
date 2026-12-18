import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/device_access.dart';
import '../data/mock_equipment_recognizer.dart';
import '../data/scan_camera.dart';
import '../data/simulated_scan_camera.dart';
import '../domain/equipment_recognizer.dart';

/// Camera și permisiunile reale există doar pe telefon; pe desktop (dezvoltare) se folosesc
/// camera simulată și permisiunea acordată.
bool get _isPhone =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Recunoașterea aparatelor. Un serviciu real înlocuiește doar acest provider.
final equipmentRecognizerProvider = Provider<EquipmentRecognizer>((ref) => MockEquipmentRecognizer());

/// Creează o cameră nouă pentru fiecare ecran care o folosește (o închide ecranul).
final scanCameraFactoryProvider = Provider<ScanCamera Function()>(
  (ref) => _isPhone ? DeviceScanCamera.new : SimulatedScanCamera.new,
);

final cameraPermissionProvider = Provider<CameraPermission>(
  (ref) => _isPhone ? const DeviceCameraPermission() : const GrantedCameraPermission(),
);

final photoPickerProvider = Provider<PhotoPicker>((ref) => DevicePhotoPicker());
