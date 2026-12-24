import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/backend.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../../photos/data/photo_processing.dart';
import '../data/cloud_equipment_recognizer.dart';
import '../data/device_access.dart';
import '../data/manual_equipment_recognizer.dart';
import '../data/mock_equipment_recognizer.dart';
import '../data/scan_camera.dart';
import '../data/simulated_scan_camera.dart';
import '../data/supabase_recognition_gateway.dart';
import '../domain/equipment_recognizer.dart';

/// Camera și permisiunile reale există doar pe telefon; pe desktop (dezvoltare) se folosesc
/// camera simulată și permisiunea acordată.
bool get _isPhone =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Legătura cu funcția `recognize-equipment` (`null` fără server).
final recognitionGatewayProvider = Provider<RecognitionGateway?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseRecognitionGateway(client);
});

/// Pregătirea pozei înainte să plece: latura lungă ≤ 1024 px, JPEG, fără EXIF (într-un isolate).
final recognitionPhotoPreparerProvider = Provider<Future<Uint8List> Function(Uint8List)>(
  (ref) => (bytes) => preparePhoto(bytes, maxSide: CloudEquipmentRecognizer.maxSide),
);

/// Recunoașterea aparatelor, aleasă după starea contului (varianta mai sigură pentru date):
/// - fără server: simulată (build-urile fără configurare);
/// - fără cont: manuală;
/// - contul sau acordurile nu se pot citi (de obicei fără internet): manuală;
/// - fără acordul „Recunoaștere aparate în cloud”: manuală (Scanare cere acordul la prima poză);
/// - cu acord: în cloud.
final equipmentRecognizerProvider = FutureProvider<EquipmentRecognizer>((ref) async {
  final gateway = ref.watch(recognitionGatewayProvider);
  if (gateway == null) return MockEquipmentRecognizer();
  // O eroare se vede întâi în starea providerului: Riverpod îl reîncearcă singur, iar `.future`
  // ar aștepta toate reîncercările. Cu eroarea deja acolo, alegerea e imediat manuală.
  if (ref.watch(accountUserProvider).hasError) return const ManualEquipmentRecognizer(ManualReason.offline);
  final AccountUser? user;
  try {
    user = await ref.watch(accountUserProvider.future);
  } on Object {
    return const ManualEquipmentRecognizer(ManualReason.offline);
  }
  if (user == null) return const ManualEquipmentRecognizer(ManualReason.noAccount);
  if (ref.watch(accountConsentsProvider).hasError) return const ManualEquipmentRecognizer(ManualReason.offline);
  final ConsentState? consents;
  try {
    consents = await ref.watch(accountConsentsProvider.future);
  } on Object {
    return const ManualEquipmentRecognizer(ManualReason.offline);
  }
  if (consents?.isGranted(ConsentKind.equipmentRecognition) != true) {
    return const ManualEquipmentRecognizer(ManualReason.noConsent);
  }
  return CloudEquipmentRecognizer(gateway: gateway, prepare: ref.watch(recognitionPhotoPreparerProvider));
});

/// Foaia de acord a fost deja arătată în această pornire a aplicației. Răspunsul rămâne pe server;
/// asta e doar plasa pentru cazul în care n-a putut fi scris (fără internet): foaia nu revine la
/// fiecare poză.
final recognitionConsentAskedProvider = NotifierProvider<RecognitionConsentAsked, bool>(RecognitionConsentAsked.new);

class RecognitionConsentAsked extends Notifier<bool> {
  @override
  bool build() => false;

  void markAsked() => state = true;
}

/// Creează o cameră nouă pentru fiecare ecran care o folosește (o închide ecranul).
final scanCameraFactoryProvider = Provider<ScanCamera Function()>(
  (ref) => _isPhone ? DeviceScanCamera.new : SimulatedScanCamera.new,
);

final cameraPermissionProvider = Provider<CameraPermission>(
  (ref) => _isPhone ? const DeviceCameraPermission() : const GrantedCameraPermission(),
);

final photoPickerProvider = Provider<PhotoPicker>((ref) => DevicePhotoPicker());
