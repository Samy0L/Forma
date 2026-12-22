import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../features/community/domain/zone_code.dart';

/// Starea permisiunii de locație (doar „cât folosești aplicația”, doar aproximativă).
enum LocationAccess {
  granted,

  /// Încă nu a fost cerută (se poate cere).
  askable,

  /// Refuzată sau oprită din setări: se poate porni doar din Setări.
  blocked,
}

/// De ce nu s-a putut afla zona.
enum ZoneLookupFailure {
  /// Localizarea telefonului e oprită.
  serviceOff,

  /// Telefonul nu a dat o poziție (fără semnal, timp depășit).
  unavailable,
}

class ZoneLookupException implements Exception {
  const ZoneLookupException(this.failure);

  final ZoneLookupFailure failure;

  @override
  String toString() => 'ZoneLookupException($failure)';
}

/// Poziția aproximativă a telefonului, doar în memorie: nu se salvează și nu pleacă de pe telefon.
@immutable
class ApproximatePosition {
  const ApproximatePosition(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// Locația aproximativă a telefonului. Restul aplicației primește fie codul de zonă (Comunitatea),
/// fie poziția, folosită pe loc pentru localitățile din apropiere; coordonatele nu se păstrează.
abstract interface class ApproximateLocation {
  Future<LocationAccess> check();

  /// Dialogul sistemului (după explicația din aplicație).
  Future<LocationAccess> request();

  /// Zona de acum; [ZoneLookupException] dacă nu se poate afla.
  Future<ZoneCode> currentZone();

  /// Poziția de acum, aproximativă; [ZoneLookupException] dacă nu se poate afla.
  Future<ApproximatePosition> currentPosition();

  /// Deschide setările aplicației. `false` dacă nu s-a putut.
  Future<bool> openSettings();
}

/// Prin `permission_handler` (permisiunea, ca la cameră și notificări) și `geolocator` (poziția).
/// Pe Android aplicația are doar `ACCESS_COARSE_LOCATION`; pe iOS precizia e redusă implicit
/// (`NSLocationDefaultAccuracyReduced`).
class DeviceApproximateLocation implements ApproximateLocation {
  const DeviceApproximateLocation();

  static const Duration _timeout = Duration(seconds: 15);

  static LocationAccess _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return LocationAccess.granted;
    if (status.isPermanentlyDenied || status.isRestricted) return LocationAccess.blocked;
    return LocationAccess.askable;
  }

  @override
  Future<LocationAccess> check() async => _map(await Permission.locationWhenInUse.status);

  @override
  Future<LocationAccess> request() async => _map(await Permission.locationWhenInUse.request());

  @override
  Future<ZoneCode> currentZone() async {
    final position = await currentPosition();
    return ZoneCode.fromPosition(position.latitude, position.longitude);
  }

  @override
  Future<ApproximatePosition> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const ZoneLookupException(ZoneLookupFailure.serviceOff);
    }
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: _timeout),
      );
    } on TimeoutException {
      position = await Geolocator.getLastKnownPosition();
    } on LocationServiceDisabledException {
      throw const ZoneLookupException(ZoneLookupFailure.serviceOff);
    }
    if (position == null) throw const ZoneLookupException(ZoneLookupFailure.unavailable);
    return ApproximatePosition(position.latitude, position.longitude);
  }

  @override
  Future<bool> openSettings() => openAppSettings();
}

final approximateLocationProvider = Provider<ApproximateLocation>((ref) => const DeviceApproximateLocation());
