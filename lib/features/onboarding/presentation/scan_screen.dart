import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/scan_camera.dart';
import '../domain/equipment.dart';
import '../domain/equipment_recognizer.dart';
import '../../account/data/account_repository.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../data/cloud_equipment_recognizer.dart';
import '../data/manual_equipment_recognizer.dart';
import 'camera_session.dart';
import 'manual_equipment_picker.dart';
import 'onboarding_controller.dart';
import 'onboarding_l10n.dart';
import 'onboarding_services.dart';
import 'recognition_consent_sheet.dart';

/// Scanare aparate (Scanare.dc.html): camera din spate, recunoașterea prin
/// [EquipmentRecognizer] și aparatele salvate în profilul ales.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

enum _Status { idle, analyzing, nothingFound, unsure, manual }

class _ScanScreenState extends ConsumerState<ScanScreen> {
  late final CameraSession _session = CameraSession(
    camera: ref.read(scanCameraFactoryProvider)(),
    permission: ref.read(cameraPermissionProvider),
    initialFacing: CameraFacing.back,
  );

  _Status _status = _Status.idle;
  ManualReason _manualReason = ManualReason.failed;

  /// Foaia de acord e deschisă (o a doua atingere a declanșatorului nu mai face nimic).
  bool _askingConsent = false;

  /// Acordul nu s-a putut scrie pe server: motivul afișat la poza asta în locul lui „fără acord”.
  ManualReason? _consentFailure;
  Detection? _detected;
  List<Detection> _hints = const [];

  // Cadrul din design: 262×356, cu eticheta aparatului deasupra (28 + 8).
  static const Size _frame = Size(262, 356);
  static const double _tagSpace = 36;

  @override
  void initState() {
    super.initState();
    _session.start();
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  Future<void> _recognize(Future<CapturedPhoto?> Function() source) async {
    if (_status == _Status.analyzing || _askingConsent) return;
    _consentFailure = null;
    await _askConsentIfNeeded();
    if (!mounted) return;
    setState(() {
      _status = _Status.analyzing;
      _hints = const [];
    });
    var status = _Status.idle;
    CapturedPhoto? photo;
    Recognition? recognition;
    try {
      photo = await source();
      if (photo == null || !mounted) return;
      final profile = ref.read(onboardingProvider).activeProfile;
      final recognizer = await ref.read(equipmentRecognizerProvider.future);
      recognition = await recognizer.recognize(photo, profile: profile);
      if (!mounted) return;
      switch (recognition) {
        case RecognitionFound(:final result):
          final primary = result.primary;
          if (primary != null) ref.read(onboardingProvider.notifier).addDetection(primary);
          _detected = primary;
          _hints = result.hints;
          if (primary == null) status = _Status.nothingFound;
        case RecognitionUnsure():
          _detected = null;
          status = _Status.unsure;
        case RecognitionManual(:final reason):
          _detected = null;
          // Serverul nu găsește acordul (retras de pe alt telefon): acordurile se citesc din nou.
          if (reason == ManualReason.noConsent && recognizer is CloudEquipmentRecognizer) {
            ref.invalidate(accountConsentsProvider);
          }
          _manualReason = reason == ManualReason.noConsent ? (_consentFailure ?? reason) : reason;
          status = _Status.manual;
      }
    } on Exception {
      status = _Status.nothingFound;
    } finally {
      if (mounted) setState(() => _status = status);
    }
    // Nesigur sau fără recunoaștere automată: utilizatorul alege aparatul, cu poza deasupra.
    if (!mounted || photo == null) return;
    switch (recognition) {
      case RecognitionUnsure(:final detection):
        await _chooseUnsure(photo, detection);
      case RecognitionManual():
        await _chooseManually(photo, manualReasonText(AppLocalizations.of(context), _manualReason));
      case RecognitionFound() || null:
        break;
    }
  }

  /// La prima scanare cu cont: acordul „Recunoaștere aparate în cloud”, dacă n-a primit niciodată un
  /// răspuns sau dacă „da”-ul e pentru un text care s-a schimbat de atunci. Un refuz („Aleg manual”)
  /// sau o retragere din Profil rămân pe server, deci foaia nu revine; acordul se poate da oricând
  /// din Profil › Acordurile tale sau din linkul de sub alegerea manuală.
  Future<void> _askConsentIfNeeded() async {
    final EquipmentRecognizer recognizer;
    try {
      recognizer = await ref.read(equipmentRecognizerProvider.future);
    } on Object {
      return;
    }
    if (recognizer is! ManualEquipmentRecognizer || recognizer.reason != ManualReason.noConsent) return;
    final consents = ref.read(accountConsentsProvider).value;
    final repository = ref.read(accountRepositoryProvider);
    if (consents == null || repository == null) return;
    if (!consents.awaitsAnswer(ConsentKind.equipmentRecognition)) return;
    if (ref.read(recognitionConsentAskedProvider)) return;
    if (!mounted) return;
    _askingConsent = true;
    final accepted = await showRecognitionConsentSheet(
      context,
      renewal: consents.needsRenewal(ConsentKind.equipmentRecognition),
    );
    _askingConsent = false;
    ref.read(recognitionConsentAskedProvider.notifier).markAsked();
    try {
      final documents = await repository.currentDocuments();
      await repository.recordConsents({ConsentKind.equipmentRecognition: accepted}, documents);
      ref.invalidate(accountConsentsProvider);
    } on AccountException catch (e) {
      if (accepted) _consentFailure = e.failure == AccountFailure.network ? ManualReason.offline : ManualReason.failed;
    } on Object {
      if (accepted) _consentFailure = ManualReason.failed;
    }
  }

  Set<EquipmentType> get _owned => {for (final i in ref.read(onboardingProvider).items) ...[i.type, ...i.alternatives]};

  /// Variantele modelului primele. Închisă fără alegere: aparatul intră în listă cu „Confirmă”.
  Future<void> _chooseUnsure(CapturedPhoto photo, Detection detection) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showManualEquipmentPicker(
      context,
      photo: photo.bytes,
      lead: l10n.recognitionPickerUnsure,
      reason: l10n.recognitionReasonUnsure,
      variants: detection.alternatives,
      owned: _owned,
    );
    if (!mounted) return;
    final notifier = ref.read(onboardingProvider.notifier);
    if (picked != null) {
      notifier.addEquipment(picked);
      setState(() => _status = _Status.idle);
    } else {
      notifier.addDetection(detection);
    }
  }

  /// Fără recunoaștere automată. Închisă fără alegere: rămâne motivul pe ecran, nimic nu se adaugă.
  /// Fără acord (refuzat, retras sau dat pentru un text vechi), cu cont: linkul discret
  /// „Recunoaștere automată: activează”.
  Future<void> _chooseManually(CapturedPhoto photo, String lead) async {
    final canEnable = _manualReason == ManualReason.noConsent && ref.read(accountRepositoryProvider) != null;
    final picked = await showManualEquipmentPicker(
      context,
      photo: photo.bytes,
      lead: lead,
      reason: manualReasonShort(AppLocalizations.of(context), _manualReason),
      owned: _owned,
      onEnableRecognition: canEnable ? () => unawaited(_enableRecognition(photo)) : null,
    );
    if (!mounted || picked == null) return;
    ref.read(onboardingProvider.notifier).addEquipment(picked);
    setState(() => _status = _Status.idle);
  }

  /// „Recunoaștere automată: activează”: foaia de acord, apoi aceeași poză pleacă spre recunoaștere.
  /// „Aleg manual” redeschide lista, fără să scrie un răspuns nou.
  Future<void> _enableRecognition(CapturedPhoto photo) async {
    final repository = ref.read(accountRepositoryProvider);
    if (repository == null || _askingConsent || !mounted) return;
    _askingConsent = true;
    final renewal = ref.read(accountConsentsProvider).value?.needsRenewal(ConsentKind.equipmentRecognition) ?? false;
    final accepted = await showRecognitionConsentSheet(context, renewal: renewal);
    _askingConsent = false;
    if (!mounted) return;
    if (accepted) {
      ManualReason? failure;
      try {
        await repository.recordConsents({ConsentKind.equipmentRecognition: true}, await repository.currentDocuments());
        ref.invalidate(accountConsentsProvider);
      } on AccountException catch (e) {
        failure = e.failure == AccountFailure.network ? ManualReason.offline : ManualReason.failed;
      } on Object {
        failure = ManualReason.failed;
      }
      if (!mounted) return;
      if (failure == null) return _recognize(() async => photo);
      setState(() => _manualReason = failure!);
    }
    await _chooseManually(photo, manualReasonText(AppLocalizations.of(context), _manualReason));
  }

  void _capture() {
    HapticFeedback.lightImpact();
    _recognize(_session.capture);
  }

  void _pickFromGallery() => _recognize(ref.read(photoPickerProvider).pickFromGallery);

  void _chooseProfile() {
    showAppBottomSheet<void>(context: context, builder: (context) => const _ProfileSheet());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingProvider);
    // Ascultat cât e deschisă Scanarea: alegerea recunoașterii e gata la prima poză și urmează
    // contul și acordul (fără ascultători, Riverpod ar pune providerul pe pauză).
    ref.watch(equipmentRecognizerProvider);
    final items = state.items;
    final padding = MediaQuery.paddingOf(context);
    final trayBottom = math.max(padding.bottom, AppSpacing.s16) + 9;
    final trayHeight = AppSpacing.s16 + 48 + AppSpacing.s16 + 76 + trayBottom + 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: AppPaletteScope.dark(
        child: ColoredBox(
          color: AppColors.darkBg,
          child: ListenableBuilder(
            listenable: _session,
            builder: (context, _) {
              final cameraOn = _session.phase == CameraPhase.ready || _session.phase == CameraPhase.starting;
              return LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  final trayTop = size.height - trayHeight;
                  return Stack(
                    children: [
                      // Camera umple tot ecranul; tava de jos stă peste ea (ca în design).
                      Positioned.fill(
                        child: CameraView(
                          session: _session,
                          permissionBody: l10n.cameraPermissionScanBody,
                          fallbackLabel: l10n.scanAddManually,
                          onFallback: () => context.push(AppRoutes.equipment),
                        ),
                      ),
                      if (cameraOn) ...[
                        for (final hint in _hints) _hintBox(l10n, hint, size, trayTop),
                        Positioned.fill(
                          bottom: trayHeight,
                          child: Column(
                            children: [
                              SizedBox(height: padding.top + AppSpacing.s8 + AppSizes.control + AppSpacing.s16),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageOnboarding),
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    switch (_status) {
                                      _Status.idle => l10n.scanHint,
                                      _Status.analyzing => l10n.scanAnalyzing,
                                      _Status.nothingFound => l10n.scanNothingFound,
                                      _Status.unsure => l10n.scanUnsure,
                                      _Status.manual => manualReasonText(l10n, _manualReason),
                                    },
                                    textAlign: TextAlign.center,
                                    style: AppTypography.inter(size: 15, lineHeight: 21).withColor(AppColors.scanHint),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageOnboarding),
                                child: Text(
                                  l10n.scanPeopleHint,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.inter(size: 13, lineHeight: 18).withColor(AppColors.onDark3),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s2),
                              Expanded(child: _frameArea(l10n)),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: trayHeight,
                          child: _tray(l10n, items, trayBottom),
                        ),
                      ],
                      Positioned(
                        left: AppSpacing.s16,
                        right: AppSpacing.s16,
                        top: padding.top + AppSpacing.s8,
                        child: _topBar(l10n, state, cameraOn),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppLocalizations l10n, OnboardingState state, bool cameraOn) {
    final profile = state.activeProfile.label(l10n);
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.close,
          semanticLabel: l10n.actionClose,
          variant: AppIconButtonVariant.glass,
          shape: AppIconButtonShape.circle,
          onPressed: () => context.pop(),
        ),
        const Spacer(),
        if (cameraOn) ...[
          GlassPill(
            label: l10n.scanProfile(profile),
            semanticLabel: '${l10n.equipmentProfileLabel}: $profile',
            dropdown: true,
            onPressed: _chooseProfile,
          ),
          const Spacer(),
          AppIconButton(
            icon: AppIcons.flash,
            semanticLabel: _session.torch ? l10n.scanFlashOff : l10n.scanFlashOn,
            variant: _session.torch ? AppIconButtonVariant.filled : AppIconButtonVariant.glass,
            shape: AppIconButtonShape.circle,
            onPressed: _session.hasTorch ? _session.toggleTorch : null,
          ),
        ],
      ],
    );
  }

  /// Cadrul cu eticheta aparatului recunoscut. Pe ecrane joase cadrul se micșorează proporțional.
  Widget _frameArea(AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight - _tagSpace - AppSpacing.s8;
        final scale = (available / _frame.height).clamp(0.0, 1.0);
        final frame = _frame * scale;
        final detected = _detected;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: math.max(frame.width, 0),
            height: math.max(frame.height + _tagSpace, 0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: _tagSpace,
                  height: frame.height,
                  child: const ScanFrame(),
                ),
                if (detected != null && _status != _Status.analyzing)
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Semantics(
                      liveRegion: true,
                      child: AppTag(
                        label: detected.type.scanLabel(l10n),
                        detail: l10n.scanConfidence((detected.confidence * 100).round()),
                        size: AppTagSize.detection,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Sugestie nesigură („Gantere?”) la poziția ei din poză; atinsă, aparatul intră în listă.
  Widget _hintBox(AppLocalizations l10n, Detection hint, Size screen, double trayTop) {
    final box = Size(hint.box.width * screen.width, hint.box.height * screen.height);
    final top = math.min(hint.box.top * screen.height, trayTop - box.height - 24);
    final label = l10n.scanSuggestion(hint.type.name(l10n));
    return Positioned(
      left: hint.box.left * screen.width,
      top: top,
      child: Pressable(
        onTap: () {
          ref.read(onboardingProvider.notifier).addEquipment(hint.type);
          setState(() => _hints = [..._hints]..remove(hint));
        },
        semanticLabel: label,
        excludeChildSemantics: true,
        child: DetectionHintBox(label: label, size: box),
      ),
    );
  }

  Widget _tray(AppLocalizations l10n, List<EquipmentItem> items, double bottomPadding) {
    final count = items.length;
    final recent = items.length > 3 ? items.sublist(items.length - 3) : items;
    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s16, AppSpacing.s20, bottomPadding),
      decoration: const BoxDecoration(
        color: AppColors.darkBg,
        border: Border(top: BorderSide(color: AppColors.scanTrayLine)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                for (final item in recent) ...[
                  EquipmentThumb(item.type.icon),
                  const SizedBox(width: AppSpacing.s8),
                ],
                if (count > 0) ...[
                  const SizedBox(width: AppSpacing.s6),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: l10n.scanSavedCount(count),
                            style: const TextStyle(color: AppColors.onDark).merge(AppTypography.inter(size: 14, weight: 700)),
                          ),
                          TextSpan(text: ' ${l10n.scanSavedSuffix(count)}'),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.inter(size: 14).withColor(AppColors.onDark3),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          SizedBox(
            height: 76,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppIconButton(
                  icon: AppIcons.image,
                  semanticLabel: l10n.scanGallery,
                  variant: AppIconButtonVariant.tile,
                  size: 48,
                  iconSize: 20,
                  iconStrokeWidth: 1.8,
                  onPressed: _status == _Status.analyzing ? null : _pickFromGallery,
                ),
                ShutterButton(
                  semanticLabel: l10n.scanShutter,
                  busy: _status == _Status.analyzing,
                  onPressed: _session.isReady && _status != _Status.analyzing ? _capture : null,
                ),
                CameraActionButton(
                  label: l10n.scanDone(count),
                  onPressed: () => context.push(AppRoutes.equipment),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Alegerea profilului de echipament („Profil: Sală ▾”).
class _ProfileSheet extends ConsumerWidget {
  const _ProfileSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingProvider);
    return AppBottomSheet(
      title: l10n.equipmentProfileLabel,
      subtitle: l10n.scanProfileSubtitle,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s16),
        child: Semantics(
          label: l10n.equipmentProfileLabel,
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final profile in EquipmentProfileKind.values) ...[
                if (profile.index > 0) const SizedBox(height: AppSpacing.s8),
                ChoiceCard.radio(
                  title: profile.label(l10n),
                  subtitle: () {
                    final n = state.equipment[profile]?.length ?? 0;
                    return '${l10n.scanSavedCount(n)} ${l10n.scanSavedSuffix(n)}';
                  }(),
                  selected: state.activeProfile == profile,
                  onTap: () {
                    ref.read(onboardingProvider.notifier).setActiveProfile(profile);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
