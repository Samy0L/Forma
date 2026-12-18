import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../core/widgets/camera_scene.dart';
import '../domain/equipment_recognizer.dart';
import 'device_access.dart';
import 'scan_camera.dart';

/// Cameră fără hardware: arată scena desenată din Scanare și „fotografiază” o imagine
/// de 1×1 px. Pentru teste și pentru platformele fără pluginul camerei (desktop).
class SimulatedScanCamera implements ScanCamera {
  SimulatedScanCamera({this.hasBothCameras = true, this.supportsTorch = true, WidgetBuilder? preview})
    : _preview = preview ?? ((_) => const ScanSceneIllustration());

  final bool hasBothCameras;
  final bool supportsTorch;
  final WidgetBuilder _preview;

  CameraFacing _facing = CameraFacing.back;
  bool _open = false;
  bool torchOn = false;

  /// Câte poze s-au făcut (pentru teste).
  int captures = 0;

  /// PNG 1×1, culoarea #2A2C31.
  static final Uint8List photoBytes = Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53,
    0xDE, 0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xD0, 0xD2, 0x31, 0x04,
    0x00, 0x01, 0x0B, 0x00, 0x88, 0x13, 0x17, 0x92, 0xDB, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E,
    0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  bool get isOpen => _open;

  @override
  CameraFacing get facing => _facing;

  @override
  bool get canSwitch => hasBothCameras;

  @override
  bool get hasTorch => supportsTorch && _facing == CameraFacing.back;

  @override
  Future<void> open(CameraFacing facing) async {
    _facing = hasBothCameras ? facing : CameraFacing.back;
    _open = true;
  }

  @override
  Future<void> setTorch(bool on) async => torchOn = on && hasTorch;

  @override
  Future<CapturedPhoto> capture() async {
    if (!_open) throw const CameraUnavailableException('not open');
    captures++;
    return CapturedPhoto(photoBytes);
  }

  @override
  Widget buildPreview(BuildContext context) => _preview(context);

  @override
  Future<void> close() async {
    _open = false;
    torchOn = false;
  }
}

/// Permisiune mereu acordată, pentru platformele fără dialog de permisiuni (desktop).
class GrantedCameraPermission implements CameraPermission {
  const GrantedCameraPermission();

  @override
  Future<CameraAccess> check() async => CameraAccess.granted;

  @override
  Future<CameraAccess> request() async => CameraAccess.granted;

  @override
  Future<bool> openSettings() async => false;
}
