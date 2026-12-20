import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/device_access.dart';
import '../data/scan_camera.dart';
import '../domain/equipment_recognizer.dart';

/// Starea camerei într-un ecran.
enum CameraPhase {
  starting,

  /// Explicăm de ce avem nevoie de cameră, înainte de dialogul sistemului (DESIGN.md §6).
  needsPermission,

  /// Refuzat definitiv: se poate porni doar din Setări.
  blocked,

  /// Nu există cameră sau nu a pornit.
  unavailable,
  ready,
}

/// Camera unui ecran: permisiunea, pornirea, comutarea față/spate, lanterna și ciclul de viață
/// al aplicației (se închide în fundal, se redeschide la revenire, inclusiv după Setări).
class CameraSession extends ChangeNotifier with WidgetsBindingObserver {
  CameraSession({required this.camera, required this.permission, required CameraFacing initialFacing})
    : _facing = initialFacing {
    WidgetsBinding.instance.addObserver(this);
  }

  final ScanCamera camera;
  final CameraPermission permission;

  CameraFacing _facing;
  CameraPhase _phase = CameraPhase.starting;
  bool _torch = false;
  bool _disposed = false;
  bool _paused = false;

  /// Pornirile se serializează: o pornire nouă o așteaptă pe cea în curs.
  Future<void> _pending = Future<void>.value();

  CameraPhase get phase => _phase;
  CameraFacing get facing => _facing;
  bool get torch => _torch;
  bool get isReady => _phase == CameraPhase.ready;
  bool get canSwitch => isReady && camera.canSwitch;
  bool get hasTorch => isReady && camera.hasTorch;

  /// Verifică permisiunea și pornește camera dacă e acordată.
  Future<void> start() => _enqueue(() async {
    final CameraAccess access;
    try {
      access = await permission.check();
    } on Exception {
      return _set(CameraPhase.unavailable);
    }
    switch (access) {
      case CameraAccess.granted:
        await _open();
      case CameraAccess.askable:
        _set(CameraPhase.needsPermission);
      case CameraAccess.blocked:
        _set(CameraPhase.blocked);
    }
  });

  /// „Permite accesul la cameră”: arată dialogul sistemului.
  Future<void> requestPermission() => _enqueue(() async {
    final access = await permission.request();
    switch (access) {
      case CameraAccess.granted:
        await _open();
      case CameraAccess.askable:
        _set(CameraPhase.needsPermission);
      case CameraAccess.blocked:
        _set(CameraPhase.blocked);
    }
  });

  Future<void> openSettings() => permission.openSettings();

  Future<void> switchCamera() => _enqueue(() async {
    if (!canSwitch) return;
    _facing = _facing == CameraFacing.back ? CameraFacing.front : CameraFacing.back;
    _torch = false;
    await _open();
  });

  Future<void> toggleTorch() async {
    if (!hasTorch) return;
    _torch = !_torch;
    notifyListeners();
    await camera.setTorch(_torch);
  }

  Future<CapturedPhoto> capture() => camera.capture();

  Future<void> _open() async {
    _set(CameraPhase.starting);
    try {
      await camera.open(_facing);
      if (_disposed) return;
      _facing = camera.facing;
      _torch = false;
      _set(CameraPhase.ready);
    } on CameraAccessDeniedException {
      _set(CameraPhase.blocked);
    } on CameraUnavailableException {
      _set(CameraPhase.unavailable);
    }
  }

  Future<void> _enqueue(Future<void> Function() task) {
    final next = _pending.then((_) => _disposed ? null : task());
    _pending = next.catchError((Object _) {});
    return next;
  }

  void _set(CameraPhase phase) {
    if (_disposed) return;
    _phase = phase;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive || AppLifecycleState.paused || AppLifecycleState.hidden:
        if (_paused) return;
        _paused = true;
        if (_phase == CameraPhase.ready) {
          _torch = false;
          unawaited(_enqueue(() async {
            await camera.close();
            _set(CameraPhase.starting);
          }));
        }
      case AppLifecycleState.resumed:
        if (!_paused) return;
        _paused = false;
        // Utilizatorul poate reveni din Setări cu permisiunea acordată.
        unawaited(start());
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(camera.close());
    super.dispose();
  }
}

/// Imaginea camerei sau, până pornește, mesajul potrivit (permisiune, Setări, lipsă).
///
/// Trebuie să stea într-un `AppPaletteScope.dark`.
class CameraView extends StatelessWidget {
  const CameraView({
    super.key,
    required this.session,
    required this.permissionBody,
    required this.fallbackLabel,
    required this.onFallback,
    this.galleryLabel,
    this.onGallery,
  });

  final CameraSession session;

  /// De ce cere ecranul camera.
  final String permissionBody;

  /// Alternativa fără cameră (ex. „Adaugă aparatele manual”, „Sari peste”).
  final String fallbackLabel;
  final VoidCallback onFallback;

  /// Fără cameră, poza se poate alege și din galerie (ex. pozele corpului).
  final String? galleryLabel;
  final VoidCallback? onGallery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final Widget? message = switch (session.phase) {
          CameraPhase.starting || CameraPhase.ready => null,
          CameraPhase.needsPermission => CameraMessage(
            title: l10n.cameraPermissionTitle,
            body: permissionBody,
            actionLabel: l10n.cameraPermissionAllow,
            onAction: session.requestPermission,
            extraLabel: galleryLabel,
            onExtra: onGallery,
            secondaryLabel: fallbackLabel,
            onSecondary: onFallback,
          ),
          CameraPhase.blocked => CameraMessage(
            icon: AppIcons.lock,
            title: l10n.cameraBlockedTitle,
            body: l10n.cameraBlockedBody,
            actionLabel: l10n.cameraOpenSettings,
            onAction: session.openSettings,
            extraLabel: galleryLabel,
            onExtra: onGallery,
            secondaryLabel: fallbackLabel,
            onSecondary: onFallback,
          ),
          CameraPhase.unavailable => CameraMessage(
            icon: AppIcons.alert,
            title: l10n.cameraUnavailableTitle,
            body: l10n.cameraUnavailableBody,
            actionLabel: fallbackLabel,
            onAction: onFallback,
            extraLabel: galleryLabel,
            onExtra: onGallery,
          ),
        };
        if (message != null) {
          return ColoredBox(
            color: AppColors.darkBg,
            child: SafeArea(child: Center(child: SingleChildScrollView(child: message))),
          );
        }
        return ColoredBox(
          color: AppColors.darkBg,
          child: session.isReady ? session.camera.buildPreview(context) : const SizedBox.expand(),
        );
      },
    );
  }
}
