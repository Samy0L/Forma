import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/device/secure_screen.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/onboarding_answers.dart' show PhotoAngle;
import '../../onboarding/presentation/onboarding_l10n.dart';
import '../../plan/presentation/body_figure_provider.dart';
import '../../today/presentation/today_l10n.dart';
import '../data/photo_authenticator.dart';
import '../domain/body_photo.dart';
import 'frame_column.dart';
import 'photo_providers.dart';
import 'photo_unlock.dart';
import 'reminder_widgets.dart';

/// Comparatorul de poze (Comparator.dc.html): Față / Profil / Spate, sliderul înainte / după
/// și lunile comparate. Se deschide cu Face ID / amprentă (sau codul telefonului); deblocarea
/// ține până când aplicația trece în fundal.
class ComparatorScreen extends ConsumerStatefulWidget {
  const ComparatorScreen({super.key});

  /// Înălțimea cadrului din design; pe ecranele mici scade până la [minFrameHeight], ca butonul
  /// de jos să rămână pe ecran (sub minim, ecranul se derulează).
  static const double frameHeight = 380;
  static const double minFrameHeight = 240;

  /// Înălțimea dintre antet și butonul de jos: ecranul fără zonele sistemului, fără spațiul de sus
  /// și antet (8 + 44) și fără buton și spațiul de deasupra lui (16 + 56). Cadrul primește ce
  /// rămâne din ea după restul conținutului ([FrameColumn]).
  static double contentHeightFor(BuildContext context) {
    final mq = MediaQuery.of(context);
    return mq.size.height - mq.padding.top - math.max(mq.padding.bottom, AppSpacing.s16) - (8 + 44) - (16 + 56);
  }

  /// Conținutul ecranului, cu cadrul pozelor (construit de [frame] la înălțimea lui) după [before].
  static Widget _layout(
    BuildContext context, {
    required List<Widget> before,
    required Widget Function(double height) frame,
    required List<Widget> after,
  }) => FrameColumn(
    height: contentHeightFor(context),
    frameIndex: before.length,
    minFrame: minFrameHeight,
    maxFrame: frameHeight,
    children: [
      ...before,
      LayoutBuilder(builder: (context, constraints) => frame(constraints.maxHeight)),
      ...after,
    ],
  );

  @override
  ConsumerState<ComparatorScreen> createState() => _ComparatorScreenState();
}

class _ComparatorScreenState extends ConsumerState<ComparatorScreen> {
  PhotoAngle _angle = PhotoAngle.front;

  /// Sesiunile alese (după zi); `null` = implicit (prima și ultima sesiune).
  DateTime? _before;
  DateTime? _after;

  late final AppLifecycleListener _lifecycle;

  /// Aplicația nu e în prim-plan (comutatorul de aplicații, Centrul de control): pozele se
  /// acoperă, ca să nu apară în captura pe care sistemul o face ecranului.
  bool _obscured = false;

  /// Aplicația a trecut în fundal cu ecranul deschis: la revenire cerem din nou deblocarea.
  bool _promptOnResume = false;

  /// „Șterge toate pozele” a eșuat.
  bool _deleteFailed = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    _obscured = _isObscured(WidgetsBinding.instance.lifecycleState);
    // La deschidere, dialogul apare singur (o dată); după „Renunță” rămâne butonul.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  static bool _isObscured(AppLifecycleState? state) => state != null && state != AppLifecycleState.resumed;

  void _onLifecycle(AppLifecycleState state) {
    if (!mounted) return;
    setState(() => _obscured = _isObscured(state));
    final access = ref.read(photoUnlockProvider);
    // Codul telefonului (Android) ascunde aplicația cât e deschis: nu e o ieșire din aplicație.
    if ((state == AppLifecycleState.hidden || state == AppLifecycleState.paused) && !access.busy) {
      _promptOnResume = true;
    }
    if (state == AppLifecycleState.resumed && _promptOnResume) {
      _promptOnResume = false;
      if (ModalRoute.of(context)?.isCurrent ?? false) unawaited(_unlock());
    }
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final access = ref.read(photoUnlockProvider);
    if (access.open || access.busy) return;
    await ref.read(photoUnlockProvider.notifier).unlock(unlockTexts(AppLocalizations.of(context)));
  }

  Future<void> _pickSession(List<DateTime> days, {required bool before}) async {
    final l10n = AppLocalizations.of(context);
    final current = before ? _resolvedBefore(days) : _resolvedAfter(days);
    final withYear = _spansYears(days);
    final picked = await showAppBottomSheet<DateTime>(
      context: context,
      builder: (context) => AppBottomSheet(
        title: before ? l10n.comparatorPickBefore : l10n.comparatorPickAfter,
        child: Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: AppSpacing.s16),
            child: ListCard(
              children: [
                for (final day in days.reversed)
                  ListRow(
                    title: comparatorSessionName(l10n, day, withYear: withYear),
                    height: 52,
                    selected: day == current,
                    trailing: day == current
                        ? AppIcon(AppIcons.check, size: 18, color: context.palette.text, strokeWidth: 2.2)
                        : null,
                    onTap: () => Navigator.of(context).pop(day),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => before ? _before = picked : _after = picked);
  }

  Future<void> _openReminderSettings({required bool hasPhotos}) async {
    final action = await showReminderSettings(context, hasPhotos: hasPhotos);
    if (action != ReminderSheetAction.deletePhotos || !mounted) return;
    if (!await confirmDeletePhotos(context) || !mounted) return;
    var failed = false;
    try {
      await ref.read(photoLibraryProvider.notifier).deleteAll();
    } on Object catch (error, stack) {
      failed = true;
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('ștergerea pozelor')),
      );
    }
    if (!mounted) return;
    setState(() {
      _deleteFailed = failed;
      _before = _after = null;
    });
  }

  DateTime _resolvedBefore(List<DateTime> days) => _before != null && days.contains(_before) ? _before! : days.first;

  DateTime _resolvedAfter(List<DateTime> days) => _after != null && days.contains(_after) ? _after! : days.last;

  static bool _spansYears(List<DateTime> days) => days.isNotEmpty && days.first.year != days.last.year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final access = ref.watch(photoUnlockProvider);
    final kind = ref.watch(photoLockKindProvider).value ?? PhotoLockKind.screenLock;

    // Pe Android: fără capturi de ecran și fără imagine în aplicațiile recente.
    return SecureContent(
      child: ScreenLayout(
        footer: access.open
            ? PrimaryButton.centered(
                icon: AppIcons.camera,
                label: l10n.comparatorTakePhotos,
                onPressed: () => context.push(AppRoutes.sessionCapture(PhotoAngle.front)),
              )
            : PrimaryButton.centered(
                icon: AppIcons.lock,
                label: l10n.comparatorUnlock,
                onPressed: access.busy ? null : () => unawaited(_unlock()),
              ),
        children: [
          ScreenHeader(
            title: l10n.comparatorTitle,
            trailing: AppPill(
              label: l10n.comparatorPrivate,
              icon: AppIcons.lock,
              variant: AppPillVariant.filled,
              size: AppPillSize.sm,
            ),
          ),
          if (access.open) _unlocked(l10n, access) else _locked(l10n, kind, access),
        ],
      ),
    );
  }

  Widget _locked(AppLocalizations l10n, PhotoLockKind kind, PhotoAccess access) {
    final p = context.palette;
    final message = switch (access.lastOutcome) {
      UnlockOutcome.lockedOut => l10n.comparatorLockedOut,
      UnlockOutcome.failed => l10n.comparatorUnlockFailed,
      _ => switch (kind) {
        PhotoLockKind.faceId => l10n.comparatorLockedFaceId,
        PhotoLockKind.touchId => l10n.comparatorLockedTouchId,
        PhotoLockKind.screenLock || PhotoLockKind.none => l10n.comparatorLockedScreenLock,
      },
    };
    return ComparatorScreen._layout(
      context,
      before: const [SizedBox(height: AppSpacing.s14)],
      frame: (height) => _PlaceholderFrame(
        height: height,
        child: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            boxShadow: [BoxShadow(color: AppColors.knobShadow, offset: Offset(0, 2), blurRadius: 6)],
          ),
          child: const AppIcon(AppIcons.lock, size: 24, color: AppColors.ink),
        ),
      ),
      after: [
        const SizedBox(height: AppSpacing.s16),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.comparatorLockedTitle, style: AppTypography.bodyStrong.withColor(p.text)),
              const SizedBox(height: AppSpacing.s4),
              Text(message, style: AppTypography.small.withColor(p.text2)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _unlocked(AppLocalizations l10n, PhotoAccess access) {
    final p = context.palette;
    final library = ref.watch(photoLibraryProvider);
    final photos = library.value ?? const <BodyPhoto>[];
    final days = BodyPhotos.sessionDays(photos);
    final kind = ref.watch(photoLockKindProvider).value ?? PhotoLockKind.screenLock;
    final note = Text(switch ((access.withoutLock, kind)) {
      (true, _) || (_, PhotoLockKind.none) => l10n.comparatorNoteNoLock,
      (_, PhotoLockKind.faceId) => l10n.comparatorNoteFaceId,
      (_, PhotoLockKind.touchId) => l10n.comparatorNoteTouchId,
      (_, PhotoLockKind.screenLock) => l10n.comparatorNoteScreenLock,
    }, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2));
    final setLock = access.withoutLock
        ? [const SizedBox(height: AppSpacing.s10), InlineNote(icon: AppIcons.alert, text: l10n.comparatorSetLock)]
        : const <Widget>[];
    // Cardul reminderului, apoi nota (Comparator.dc.html).
    final reminder = [
      if (_deleteFailed) ...[
        Semantics(
          liveRegion: true,
          child: InlineNote(icon: AppIcons.alert, text: l10n.comparatorDeleteFailed),
        ),
        const SizedBox(height: AppSpacing.s10),
      ],
      ReminderCard(onSettings: () => unawaited(_openReminderSettings(hasPhotos: photos.isNotEmpty))),
      const SizedBox(height: AppSpacing.s10),
    ];

    final angles = SegmentedControl<PhotoAngle>(
      semanticLabel: l10n.comparatorAngleLabel,
      value: _angle,
      onChanged: (angle) => setState(() => _angle = angle),
      options: [for (final a in PhotoAngle.values) SegmentedOption(value: a, label: a.label(l10n))],
    );

    if (days.isEmpty) {
      final text = library.hasError ? l10n.comparatorReadFailed : (library.isLoading ? '' : l10n.comparatorEmpty);
      return ComparatorScreen._layout(
        context,
        before: const [SizedBox(height: AppSpacing.s14)],
        frame: (height) => _PlaceholderFrame(height: height),
        after: [
          const SizedBox(height: AppSpacing.s14),
          Text(text, style: AppTypography.body.withColor(p.text)),
          const SizedBox(height: AppSpacing.s12),
          ...reminder,
          note,
          ...setLock,
        ],
      );
    }

    if (days.length == 1) {
      // O singură sesiune: poza unghiului ales, fără slider, ca utilizatorul să vadă că s-a salvat.
      final day = days.single;
      final photo = BodyPhotos.of(photos, _angle, day);
      final label = photo == null
          ? l10n.comparatorNoPhoto(comparatorSessionName(l10n, day))
          : dayAndMonth(l10n, photo.takenAt);
      return ComparatorScreen._layout(
        context,
        before: [const SizedBox(height: AppSpacing.s14), angles, const SizedBox(height: AppSpacing.s12)],
        frame: (height) => Semantics(
          image: true,
          label: l10n.comparatorPhotoLabel(_angle.label(l10n), label),
          child: ExcludeSemantics(
            child: ClipRRect(
              borderRadius: AppRadii.circular(AppRadii.hero),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _PhotoSide(photo: photo, before: true, height: height, obscured: _obscured),
                  Positioned(
                    left: AppSpacing.s12,
                    top: AppSpacing.s12,
                    child: PhotoDateLabel(text: label),
                  ),
                ],
              ),
            ),
          ),
        ),
        after: [
          const SizedBox(height: AppSpacing.s14),
          Text(l10n.comparatorOneSession, style: AppTypography.body.withColor(p.text)),
          const SizedBox(height: AppSpacing.s12),
          ...reminder,
          note,
          ...setLock,
        ],
      );
    }

    final beforeDay = _resolvedBefore(days);
    final afterDay = _resolvedAfter(days);
    final before = BodyPhotos.of(photos, _angle, beforeDay);
    final after = BodyPhotos.of(photos, _angle, afterDay);
    final withYear = _spansYears(days);
    String label(BodyPhoto? photo, DateTime day) => photo == null
        ? l10n.comparatorNoPhoto(comparatorSessionName(l10n, day, withYear: withYear))
        : dayAndMonth(l10n, photo.takenAt);
    final beforeLabel = label(before, beforeDay);
    final afterLabel = label(after, afterDay);
    final beforeName = comparatorSessionName(l10n, beforeDay, withYear: withYear);
    final afterName = comparatorSessionName(l10n, afterDay, withYear: withYear);

    return ComparatorScreen._layout(
      context,
      before: [const SizedBox(height: AppSpacing.s14), angles, const SizedBox(height: AppSpacing.s12)],
      frame: (height) => BeforeAfterSlider(
        height: height,
        semanticLabel: l10n.comparatorSlider(_angle.label(l10n), beforeLabel, afterLabel),
        beforeLabel: beforeLabel,
        afterLabel: afterLabel,
        before: _PhotoSide(photo: before, before: true, height: height, obscured: _obscured),
        after: _PhotoSide(photo: after, before: false, height: height, obscured: _obscured),
      ),
      after: [
        const SizedBox(height: AppSpacing.s10),
        Row(
          children: [
            Expanded(
              child: SelectButton(
                label: beforeName,
                semanticLabel: l10n.comparatorBeforeSession(beforeName),
                onPressed: () => unawaited(_pickSession(days, before: true)),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: SelectButton(
                label: afterName,
                semanticLabel: l10n.comparatorAfterSession(afterName),
                onPressed: () => unawaited(_pickSession(days, before: false)),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        ...reminder,
        note,
        ...setLock,
      ],
    );
  }
}

/// Ziua unei sesiuni: „1 octombrie” sau, când sesiunile sunt în ani diferiți, „28 sept. 2026” (luna
/// scurtă, ca data să încapă pe butonul de jumătate de lățime la 360 px).
String comparatorSessionName(AppLocalizations l, DateTime day, {bool withYear = false}) =>
    capitalize((withYear ? DateFormat.yMMMd(l.localeName) : DateFormat.MMMMd(l.localeName)).format(day));

/// O parte a sliderului: poza decriptată sau, dacă lipsește, silueta din design.
class _PhotoSide extends ConsumerWidget {
  const _PhotoSide({required this.photo, required this.before, required this.height, required this.obscured});

  final BodyPhoto? photo;
  final bool before;
  final double height;

  /// Aplicația nu e în prim-plan: în locul pozei, silueta.
  final bool obscured;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeholder = _Silhouette(before: before, height: height);
    final photo = this.photo;
    if (photo == null || obscured) return placeholder;
    final bytes = ref.watch(photoImageProvider(photo)).value;
    if (bytes == null) return placeholder;
    return ColoredBox(
      color: before ? AppColors.photoBeforeBg : AppColors.photoAfterBg,
      child: Image.memory(
        bytes,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stack) => placeholder,
      ),
    );
  }
}

/// Fundalul și silueta unei părți din Comparator.dc.html (200×340, cu 20 px sub picioare),
/// micșorate odată cu cadrul.
class _Silhouette extends ConsumerWidget {
  const _Silhouette({required this.before, required this.height});

  final bool before;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = height / ComparatorScreen.frameHeight;
    return ColoredBox(
      color: before ? AppColors.photoBeforeBg : AppColors.photoAfterBg,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: 20 * scale),
          child: BodySilhouette(
            color: before ? AppColors.photoBeforeFigure : AppColors.photoAfterFigure,
            width: 200 * scale,
            variant: before ? 0 : 1,
            figure: ref.watch(bodyFigureProvider),
          ),
        ),
      ),
    );
  }
}

/// Cadrul fără poze (gol sau blocat): cele două siluete despărțite de linia albă,
/// fără buton și fără etichete; [child] apare în mijloc.
class _PlaceholderFrame extends StatelessWidget {
  const _PlaceholderFrame({required this.height, this.child});

  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: ClipRRect(
          borderRadius: AppRadii.circular(AppRadii.hero),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final half = (constraints.maxWidth / 2).roundToDouble();
              return Stack(
                fit: StackFit.expand,
                children: [
                  _Silhouette(before: true, height: height),
                  ClipRect(
                    clipper: _RightOf(half),
                    child: _Silhouette(before: false, height: height),
                  ),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: half - 1,
                    child: Container(width: 2, color: AppColors.surface),
                  ),
                  if (child != null) Center(child: child),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RightOf extends CustomClipper<Rect> {
  _RightOf(this.x);

  final double x;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(x, 0, size.width, size.height);

  @override
  bool shouldReclip(_RightOf old) => old.x != x;
}
