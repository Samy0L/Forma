import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import '../domain/equipment_recognizer.dart';

enum CameraFacing { back, front }

/// Camera nu există sau nu a putut porni.
class CameraUnavailableException implements Exception {
  const CameraUnavailableException([this.message]);

  final String? message;

  @override
  String toString() => 'CameraUnavailableException($message)';
}

/// Utilizatorul a refuzat accesul la cameră în dialogul sistemului.
class CameraAccessDeniedException implements Exception {
  const CameraAccessDeniedException();
}

/// Camera folosită de Scanare și de captura pozelor de start.
///
/// Implementarea reală e [DeviceScanCamera]; testele folosesc una simulată.
/// Pozele stau doar în memorie: nimic nu ajunge în galeria telefonului.
abstract class ScanCamera {
  /// Pornește camera cu orientarea cerută (sau cea disponibilă, dacă lipsește).
  /// Aruncă [CameraAccessDeniedException] sau [CameraUnavailableException].
  Future<void> open(CameraFacing facing);

  CameraFacing get facing;

  /// Telefonul are și cealaltă cameră.
  bool get canSwitch;

  /// Lanterna există doar la camera din spate.
  bool get hasTorch;

  Future<void> setTorch(bool on);

  Future<CapturedPhoto> capture();

  /// Imaginea camerei, umple spațiul primit (decupată, nu deformată).
  Widget buildPreview(BuildContext context);

  Future<void> close();
}

/// Camera reală, prin pachetul `camera`.
class DeviceScanCamera implements ScanCamera {
  List<CameraDescription>? _cameras;
  CameraController? _controller;
  CameraFacing _facing = CameraFacing.back;

  @override
  CameraFacing get facing => _facing;

  @override
  bool get canSwitch {
    final directions = {for (final c in _cameras ?? const <CameraDescription>[]) c.lensDirection};
    return directions.contains(CameraLensDirection.back) && directions.contains(CameraLensDirection.front);
  }

  @override
  bool get hasTorch => _controller?.description.lensDirection == CameraLensDirection.back;

  @override
  Future<void> open(CameraFacing facing) async {
    try {
      _cameras ??= await availableCameras();
    } on CameraException catch (e) {
      throw CameraUnavailableException(e.code);
    } on Exception catch (e) {
      // Ex. pluginul lipsește pe platforma curentă.
      throw CameraUnavailableException('$e');
    }
    final cameras = _cameras!;
    if (cameras.isEmpty) throw const CameraUnavailableException('no cameras');
    final wanted = facing == CameraFacing.back ? CameraLensDirection.back : CameraLensDirection.front;
    final description = cameras.firstWhere((c) => c.lensDirection == wanted, orElse: () => cameras.first);

    await _controller?.dispose();
    final controller = CameraController(description, ResolutionPreset.high, enableAudio: false);
    _controller = controller;
    try {
      await controller.initialize();
    } on CameraException catch (e) {
      _controller = null;
      await controller.dispose();
      if (e.code == 'CameraAccessDenied' || e.code == 'CameraAccessDeniedWithoutPrompt') {
        throw const CameraAccessDeniedException();
      }
      throw CameraUnavailableException(e.code);
    }
    _facing = description.lensDirection == CameraLensDirection.front ? CameraFacing.front : CameraFacing.back;
  }

  @override
  Future<void> setTorch(bool on) async {
    final controller = _controller;
    if (controller == null || !hasTorch) return;
    await controller.setFlashMode(on ? FlashMode.torch : FlashMode.off);
  }

  @override
  Future<CapturedPhoto> capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw const CameraUnavailableException('not open');
    }
    final file = await controller.takePicture();
    final bytes = await file.readAsBytes();
    // Pluginul scrie poza într-un fișier temporar: îl ștergem imediat, poza rămâne doar în memorie.
    try {
      await File(file.path).delete();
    } on FileSystemException {
      // Fișierul temporar e curățat oricum de sistem.
    }
    return CapturedPhoto(bytes);
  }

  @override
  Widget buildPreview(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return const SizedBox.expand();
    final size = controller.value.previewSize;
    if (size == null) return SizedBox.expand(child: CameraPreview(controller));
    // previewSize e în orientarea senzorului (peisaj); pe telefon în portret laturile se inversează.
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(controller)),
      ),
    );
  }

  @override
  Future<void> close() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}
