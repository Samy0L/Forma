import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Uneltele de test (ex. „Resetează datele” din Profil).
///
/// Ecranele le arată doar cu `kDebugMode && ref.watch(debugToolsEnabledProvider)`:
/// `kDebugMode` e o constantă, `false` în build-urile release și profile, deci acolo codul
/// uneltelor nici nu ajunge în aplicație. Providerul există ca testele (care rulează mereu
/// în debug) să poată verifica și varianta fără unelte.
final debugToolsEnabledProvider = Provider<bool>((ref) => kDebugMode);
