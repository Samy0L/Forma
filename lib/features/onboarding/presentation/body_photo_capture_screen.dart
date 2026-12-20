import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/device/secure_screen.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/time/clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../photos/presentation/photo_providers.dart';
import '../../plan/presentation/body_figure_provider.dart';
import '../data/scan_camera.dart';
import '../domain/equipment_recognizer.dart';
import '../domain/onboarding_answers.dart';
import 'camera_session.dart';
import 'onboarding_controller.dart';
import 'onboarding_l10n.dart';
import 'onboarding_services.dart';

/// Pentru ce sunt pozele.
enum CapturePurpose {
  /// Pozele de start: stau în memorie până la „Salvează și începe” (Plan).
  onboarding,

  /// O sesiune foto nouă din Comparator: fiecare poză se salvează criptat la „Folosește poza”.
  session,
}

/// Pozele corpului: față, profil, spate. Pornește cu camera frontală și temporizatorul de 10 s
/// (oamenii își fac singuri pozele), cu comutare pe camera din spate. Fiecare poză se poate alege
/// și din galerie (și când camera nu e permisă sau lipsește); intră în sesiunea de azi.
///
/// Pozele făcute aici nu ajung niciodată în galeria telefonului; cele alese din galerie rămân acolo
/// neatinse, iar aplicația păstrează doar copia ei.
class BodyPhotoCaptureScreen extends ConsumerStatefulWidget {
  const BodyPhotoCaptureScreen({
    super.key,
    this.startAngle = PhotoAngle.front,
    this.purpose = CapturePurpose.onboarding,
  });

  final PhotoAngle startAngle;
  final CapturePurpose purpose;

  static const int timerSeconds = 10;

  @override
  ConsumerState<BodyPhotoCaptureScreen> createState() => _BodyPhotoCaptureScreenState();
}

class _BodyPhotoCaptureScreenState extends ConsumerState<BodyPhotoCaptureScreen> {
  late final CameraSession _session = CameraSession(
    camera: ref.read(scanCameraFactoryProvider)(),
    permission: ref.read(cameraPermissionProvider),
    initialFacing: CameraFacing.front,
  )..addListener(_onSessionChanged);

  late PhotoAngle _angle = widget.startAngle;
  bool _timerOn = true;
  int? _remaining;
  Timer? _countdown;
  bool _capturing = false;
  CapturedPhoto? _review;

  /// Poza de verificat vine din galerie (nu din cameră); [_picking] = alegerea e deschisă.
  bool _fromGallery = false;
  bool _picking = false;

  /// O sesiune nouă: unghiurile salvate în sesiunea asta, salvarea în curs și eroarea ei.
  final Set<PhotoAngle> _saved = {};
  bool _saving = false;
  bool _saveFailed = false;

  bool get _savesEach => widget.purpose == CapturePurpose.session;

  @override
  void initState() {
    super.initState();
    _session.start();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _session
      ..removeListener(_onSessionChanged)
      ..dispose();
    super.dispose();
  }

  /// Camera închisă (aplicația în fundal) oprește numărătoarea.
  void _onSessionChanged() {
    if (!_session.isReady && _countdown != null) _cancelCountdown();
  }

  void _onShutter() {
    if (_countdown != null) return _cancelCountdown();
    if (!_timerOn) return unawaited(_takePhoto());
    setState(() => _remaining = BodyPhotoCaptureScreen.timerSeconds);
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = (_remaining ?? 1) - 1;
      if (next <= 0) {
        _cancelCountdown();
        unawaited(_takePhoto());
      } else {
        setState(() => _remaining = next);
      }
    });
  }

  void _cancelCountdown() {
    _countdown?.cancel();
    _countdown = null;
    if (mounted) setState(() => _remaining = null);
  }

  Future<void> _takePhoto() async {
    if (_capturing || !_session.isReady) return;
    setState(() => _capturing = true);
    try {
      HapticFeedback.lightImpact();
      final photo = await _session.capture();
      if (mounted) setState(() => _review = photo);
    } on Exception {
      // Poza nu s-a putut face: utilizatorul încearcă din nou.
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  /// „Alege din galerie”: poza aleasă trece prin aceeași verificare („Folosește poza”). Dacă
  /// utilizatorul renunță, rămâne ce era pe ecran.
  Future<void> _pickFromGallery() async {
    if (_picking || _saving) return;
    setState(() => _picking = true);
    try {
      final photo = await ref.read(photoPickerProvider).pickFromGallery();
      if (photo != null && mounted) {
        setState(() {
          _review = photo;
          _fromGallery = true;
          _saveFailed = false;
        });
      }
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'forma',
          context: ErrorDescription('alegerea pozei din galerie'),
        ),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _usePhoto() async {
    final photo = _review;
    if (photo == null || _saving) return;
    final Set<PhotoAngle> taken;
    if (_savesEach) {
      setState(() {
        _saving = true;
        _saveFailed = false;
      });
      try {
        await ref.read(photoLibraryProvider.notifier).save(_angle, photo.bytes, ref.read(clockProvider)());
      } on Object catch (error, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'forma',
            context: ErrorDescription('salvarea pozei din sesiune'),
          ),
        );
        if (mounted) setState(() => _saveFailed = true);
        return;
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      if (!mounted) return;
      taken = _saved..add(_angle);
    } else {
      ref.read(onboardingProvider.notifier).setPhoto(_angle, photo);
      taken = ref.read(onboardingProvider).photos.keys.toSet();
    }
    // Următorul unghi lipsă, în ordinea față → profil → spate, pornind de la cel curent.
    final order = [
      for (var i = 1; i <= PhotoAngle.values.length; i++)
        PhotoAngle.values[(_angle.index + i) % PhotoAngle.values.length],
    ];
    final next = order.where((a) => !taken.contains(a)).firstOrNull;
    if (next == null) {
      context.pop();
      return;
    }
    setState(() {
      _angle = next;
      _review = null;
      _fromGallery = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final padding = MediaQuery.paddingOf(context);
    final bottom = math.max(padding.bottom, AppSpacing.s16) + 9;
    // Pe Android: fără capturi de ecran și fără imagine în aplicațiile recente.
    return SecureContent(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: AppPaletteScope.dark(
          child: ColoredBox(
            color: AppColors.darkBg,
            child: ListenableBuilder(
              listenable: _session,
              builder: (context, _) {
                final cameraOn = _session.phase == CameraPhase.ready || _session.phase == CameraPhase.starting;
                final review = _review;
                return Stack(
                  children: [
                    if (review != null)
                      Positioned.fill(
                        child: Image.memory(review.bytes, fit: BoxFit.cover, gaplessPlayback: true),
                      )
                    else
                      Positioned.fill(
                        child: CameraView(
                          session: _session,
                          permissionBody: l10n.cameraPermissionPhotosBody,
                          fallbackLabel: _savesEach ? l10n.actionBack : l10n.photosSkip,
                          onFallback: _savesEach ? () => context.pop() : () => context.pushReplacement(AppRoutes.scan),
                          galleryLabel: l10n.scanGallery,
                          onGallery: _picking ? null : () => unawaited(_pickFromGallery()),
                        ),
                      ),
                    if (cameraOn || review != null)
                      Positioned.fill(
                        child: Column(
                          children: [
                            SizedBox(height: padding.top + AppSpacing.s8 + AppSizes.control + AppSpacing.s16),
                            if (review == null) _hint(l10n),
                            Expanded(
                              child: Center(
                                child: switch ((review, _remaining)) {
                                  (null, final int seconds) => CountdownBadge(seconds: seconds),
                                  (null, null) => ExcludeSemantics(
                                    child: BodySilhouette(
                                      color: AppColors.onDark3,
                                      filled: false,
                                      width: 150,
                                      figure: ref.watch(onboardingProvider.select((s) => s.sex)).figure,
                                    ),
                                  ),
                                  _ => const SizedBox.shrink(),
                                },
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s16, AppSpacing.s20, bottom),
                              decoration: const BoxDecoration(
                                color: AppColors.darkBg,
                                border: Border(top: BorderSide(color: AppColors.scanTrayLine)),
                              ),
                              child: review == null ? _controls(l10n) : _reviewActions(l10n),
                            ),
                          ],
                        ),
                      ),
                    Positioned(
                      left: AppSpacing.s16,
                      right: AppSpacing.s16,
                      top: padding.top + AppSpacing.s8,
                      child: _topBar(l10n, cameraOn || review != null),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppLocalizations l10n, bool showTitle) {
    final index = _angle.index + 1;
    final total = PhotoAngle.values.length;
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.close,
          semanticLabel: l10n.actionClose,
          variant: AppIconButtonVariant.glass,
          shape: AppIconButtonShape.circle,
          onPressed: () => context.pop(),
        ),
        Expanded(
          child: showTitle
              ? Semantics(
                  header: true,
                  child: Text(
                    l10n.captureTitle(_angle.label(l10n), index, total),
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyStrong.withColor(AppColors.onDark),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (_review == null && _session.canSwitch && _remaining == null)
          AppIconButton(
            icon: AppIcons.switchCamera,
            semanticLabel: l10n.captureSwitchCamera,
            variant: AppIconButtonVariant.glass,
            shape: AppIconButtonShape.circle,
            onPressed: _session.switchCamera,
          )
        else
          const SizedBox(width: AppSizes.control),
      ],
    );
  }

  Widget _hint(AppLocalizations l10n) {
    final style = AppTypography.inter(size: 15, lineHeight: 21).withColor(AppColors.scanHint);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageOnboarding),
      child: Column(
        children: [
          Text(_angle.hint(l10n), textAlign: TextAlign.center, style: style),
          if (_timerOn)
            Text(
              l10n.captureHintTimer(BodyPhotoCaptureScreen.timerSeconds),
              textAlign: TextAlign.center,
              style: style.withColor(AppColors.onDark3),
            ),
        ],
      ),
    );
  }

  Widget _controls(AppLocalizations l10n) {
    final counting = _remaining != null;
    return SizedBox(
      height: 76,
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: counting
                  ? const SizedBox.shrink()
                  : GlassPill(
                      icon: AppIcons.timer,
                      label: _timerOn
                          ? l10n.captureTimerShort(BodyPhotoCaptureScreen.timerSeconds)
                          : l10n.captureTimerOffShort,
                      semanticLabel:
                          '${_timerOn ? l10n.captureTimerOn(BodyPhotoCaptureScreen.timerSeconds) : l10n.captureTimerOff}. '
                          '${l10n.captureTimerToggle}',
                      onPressed: () => setState(() => _timerOn = !_timerOn),
                    ),
            ),
          ),
          ShutterButton(
            semanticLabel: counting ? l10n.captureCancelTimer : l10n.captureShutter,
            busy: _capturing,
            onPressed: _session.isReady && !_capturing && !_picking ? _onShutter : null,
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: counting
                  ? const SizedBox.shrink()
                  // Ca „Alege din galerie” din Scanare.
                  : AppIconButton(
                      icon: AppIcons.image,
                      semanticLabel: l10n.scanGallery,
                      variant: AppIconButtonVariant.tile,
                      size: 48,
                      iconSize: 20,
                      iconStrokeWidth: 1.8,
                      onPressed: _capturing || _picking ? null : () => unawaited(_pickFromGallery()),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewActions(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_saveFailed)
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.alert, text: l10n.captureSaveFailed),
          )
        else
          InlineNote(icon: AppIcons.lock, text: _fromGallery ? l10n.captureGalleryCopy : l10n.captureNotSaved),
        const SizedBox(height: AppSpacing.s12),
        // Cât se micșorează și se criptează poza, butonul spune asta pe toată lățimea.
        if (_saving)
          PrimaryButton.centered(label: l10n.photosSavingSecurely, onPressed: null)
        else
          Row(
            children: [
              Expanded(
                // Din galerie: „Alege alta” redeschide galeria; din cameră: „Refă” revine la cameră.
                child: _fromGallery
                    ? SecondaryButton(
                        label: l10n.captureChooseAnother,
                        height: AppSizes.primaryButton,
                        onPressed: _picking ? null : () => unawaited(_pickFromGallery()),
                      )
                    : SecondaryButton(
                        label: l10n.captureRetake,
                        height: AppSizes.primaryButton,
                        onPressed: () => setState(() {
                          _review = null;
                          _saveFailed = false;
                        }),
                      ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: PrimaryButton.centered(label: l10n.captureUse, onPressed: _usePhoto),
              ),
            ],
          ),
      ],
    );
  }
}
