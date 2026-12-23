import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../icons/app_icon.dart';
import '../pressable.dart';
import 'exercise_animation.dart';

export 'exercise_animation.dart';
export 'muscle_silhouette.dart';
export 'shoulder_press_mannequin.dart';
export 'video_clip_animation.dart';

/// Playerul de exercițiu (DESIGN.md §4, ModelExercitiu.dc.html): animație în buclă, peste care
/// se desenează indicații sincronizate cu timpul.
///
/// - Strat 1: [animation] (manechin acum, clip 3D mai târziu).
/// - Strat 3: [cues], [angleMarkers], inel de tempo SUS/JOS, săgețile fazelor, „3 × 10”.
/// - Pauză / play; cu „Reduce Motion” pornește oprit, în poziția de start.
///
/// Se scalează la lățimea disponibilă (scena din design e 350×380, rază 20).
class ExercisePlayer extends StatefulWidget {
  const ExercisePlayer({
    super.key,
    required this.animation,
    required this.index,
    required this.title,
    required this.dose,
    required this.semanticLabel,
    this.tempo = const PlayerTempo(up: Duration(seconds: 1), down: Duration(seconds: 2)),
    this.cues = const [],
    this.angleMarkers = const [],
    this.showTempo = true,
    this.doseCaption,
    this.clipLoop,
  });

  final ExerciseAnimation animation;

  /// „05” — tag `volt` stânga sus.
  final String index;

  /// „Împins umeri” — afișat cu MAJUSCULE lângă index.
  final String title;

  /// „3 × 10” — jos-dreapta.
  final String dose;

  /// Descrierea mișcării pentru cititoarele de ecran.
  final String semanticLabel;
  final PlayerTempo tempo;
  final List<PlayerCue> cues;
  final List<PlayerAngleMarker> angleMarkers;

  /// Inelul SUS/JOS și săgețile fazelor. `false` la menținerile statice (plank, întinderi).
  final bool showTempo;

  /// Sub „3 × 10”. Implicit „SERII × REPETĂRI”.
  final String? doseCaption;

  /// Cu un clip: bucla durează cât clipul, iar [tempo] e al fiecărei repetări din el.
  final PlayerClipLoop? clipLoop;

  @override
  State<ExercisePlayer> createState() => _ExercisePlayerState();
}

class _ExercisePlayerState extends State<ExercisePlayer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: _loopDuration);

  /// Cât de departe poate rămâne desenul de clip până îl aducem la poziția lui (din buclă).
  static const double _maxDrift = 0.02;

  Duration get _loopDuration => widget.clipLoop?.duration ?? widget.tempo.total;
  bool _playing = true;
  bool? _reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce != _reduceMotion) {
      _reduceMotion = reduce;
      if (reduce) {
        _playing = false;
        _controller.value = 0;
      }
      _sync();
    }
  }

  @override
  void didUpdateWidget(ExercisePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tempo != widget.tempo || oldWidget.clipLoop != widget.clipLoop) {
      _controller.duration = _loopDuration;
      _sync();
    }
  }

  /// Poziția clipului: dacă desenul a rămas în urmă sau a luat-o înainte, îl aducem acolo.
  void _onClipPosition(Duration position) {
    final loop = widget.clipLoop;
    if (loop == null || !_playing) return;
    final target = (position.inMicroseconds / loop.duration.inMicroseconds) % 1;
    final drift = (_controller.value - target).abs();
    if (drift > _maxDrift && 1 - drift > _maxDrift) {
      _controller.value = target;
      _controller.repeat();
    }
  }

  void _sync() {
    if (_playing) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loop = ExerciseLoop(
      progress: _controller,
      tempo: widget.tempo,
      clip: widget.clipLoop,
      playing: _playing,
      onClipPosition: _onClipPosition,
    );
    final labels = _OverlayLabels(
      tempo: l10n.playerTempo.toUpperCase(),
      up: l10n.playerPhaseUp.toUpperCase(),
      down: l10n.playerPhaseDown.toUpperCase(),
      upSeconds: l10n.playerSeconds(widget.tempo.up.inMilliseconds / 1000),
      downSeconds: l10n.playerSeconds(widget.tempo.down.inMilliseconds / 1000),
      doseCaption: (widget.doseCaption ?? l10n.playerDoseCaption).toUpperCase(),
    );

    final stage = FittedBox(
      child: SizedBox.fromSize(
        size: kPlayerCanvasSize,
        child: ClipRRect(
          borderRadius: AppRadii.circular(AppRadii.hero),
          child: ColoredBox(
            color: AppColors.stage,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Semantics(
                    image: true,
                    label: widget.semanticLabel,
                    child: Stack(
                      children: [
                        const Positioned.fill(child: CustomPaint(painter: _StagePainter())),
                        Positioned.fill(child: widget.animation.build(context, loop)),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _OverlayPainter(
                              loop: loop,
                              cues: widget.cues,
                              markers: widget.angleMarkers,
                              labels: labels,
                              dose: widget.dose,
                              showTempo: widget.showTempo,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.s12,
                  top: AppSpacing.s12,
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        _IndexTag(widget.index),
                        const SizedBox(width: AppSpacing.s6),
                        _StageTag(label: widget.title.toUpperCase()),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: AppSpacing.s12,
                  top: AppSpacing.s12,
                  child: ExcludeSemantics(
                    child: _StageTag(label: l10n.playerLoop, icon: AppIcons.loop),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Scena se scalează cu lățimea; butonul play/pauză stă deasupra ei, ca zona lui de
    // atingere să rămână de 44×44 reali chiar când scena e mai mică de 350.
    return AspectRatio(
      aspectRatio: kPlayerCanvasSize.width / kPlayerCanvasSize.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / kPlayerCanvasSize.width;
          final visual = _playButtonSize * scale;
          // Butonul vizual e centrat în zona de 44: compensăm ca să rămână la 12 de margini.
          final inset = AppSpacing.s12 * scale - math.max(0, (AppSizes.minTouchTarget - visual) / 2);
          return Stack(
            children: [
              Positioned.fill(child: stage),
              Positioned(
                left: inset,
                bottom: inset,
                child: Pressable.builder(
                  onTap: _toggle,
                  semanticLabel: _playing ? l10n.playerPause : l10n.playerPlay,
                  excludeChildSemantics: true,
                  builder: (context, pressed) => Container(
                    width: visual,
                    height: visual,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pressed ? AppColors.darkPressed : AppColors.darkSurface,
                      border: Border.all(color: AppColors.darkLineStrong),
                    ),
                    child: AppIcon(
                      _playing ? AppIcons.pause : AppIcons.play,
                      size: 14 * scale,
                      color: AppColors.onDark,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Butonul play/pauză: cerc de 44 pe scena de 350×380.
  static const double _playButtonSize = 44;
}

/// Tag-ul de index: `volt`, 24, rază 6, Archivo 13/800.
class _IndexTag extends StatelessWidget {
  const _IndexTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(AppRadii.tag)),
      child: Text(text, style: AppTypography.indexTag.withColor(AppColors.ink)),
    );
  }
}

/// Tag pe scenă: #1C1D21, contur #2E3035, 24, rază 6.
class _StageTag extends StatelessWidget {
  const _StageTag({required this.label, this.icon});

  final String label;
  final AppIconData? icon;

  @override
  Widget build(BuildContext context) {
    final withIcon = icon != null;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.circular(AppRadii.tag),
        border: Border.all(color: AppColors.darkLineMid),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (withIcon) ...[AppIcon(icon!, size: 12, color: AppColors.onDark2), const SizedBox(width: 5)],
          Text(
            label,
            style: withIcon
                ? AppTypography.inter(size: 11, weight: 600).withColor(AppColors.onDark2)
                : AppTypography.inter(size: 11, weight: 700, letterSpacingEm: 0.06).withColor(AppColors.onDark),
          ),
        ],
      ),
    );
  }
}

/// Lumina de scenă (gradient radial eliptic) și reflexia de pe podea. Statice.
class _StagePainter extends CustomPainter {
  const _StagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / kPlayerCanvasSize.width, size.height / kPlayerCanvasSize.height);

    // radial-gradient(ellipse 50% 60% at 50% 30%, …0.16, …0 70%) pe un div 240×420 la (55, −40).
    canvas.save();
    canvas.translate(175, 86);
    canvas.scale(1, 252 / 120);
    canvas.drawCircle(
      Offset.zero,
      120,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          120,
          [AppColors.stageLight.withValues(alpha: AppOpacity.stageLight), AppColors.stageLight.withValues(alpha: 0)],
          const [0, 0.7],
        ),
    );
    canvas.restore();

    // Podeaua: elipsă 90×14 la (175, 368).
    canvas.save();
    canvas.translate(175, 368);
    canvas.scale(1, 14 / 90);
    canvas.drawCircle(
      Offset.zero,
      90,
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, 90, [
          AppColors.stageLight.withValues(alpha: AppOpacity.floorLight),
          AppColors.stageLight.withValues(alpha: 0),
        ]),
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(_StagePainter oldDelegate) => false;
}

@immutable
class _OverlayLabels {
  const _OverlayLabels({
    required this.tempo,
    required this.up,
    required this.down,
    required this.upSeconds,
    required this.downSeconds,
    required this.doseCaption,
  });

  final String tempo, up, down, upSeconds, downSeconds, doseCaption;

  @override
  bool operator ==(Object other) =>
      other is _OverlayLabels &&
      other.tempo == tempo &&
      other.up == up &&
      other.down == down &&
      other.upSeconds == upSeconds &&
      other.downSeconds == downSeconds &&
      other.doseCaption == doseCaption;

  @override
  int get hashCode => Object.hash(tempo, up, down, upSeconds, downSeconds, doseCaption);
}

/// Stratul 3: indicațiile desenate peste figură, în funcție de timpul din buclă.
class _OverlayPainter extends CustomPainter {
  _OverlayPainter({
    required this.loop,
    required this.cues,
    required this.markers,
    required this.labels,
    required this.dose,
    required this.showTempo,
  }) : super(repaint: loop.progress);

  final ExerciseLoop loop;
  final List<PlayerCue> cues;
  final List<PlayerAngleMarker> markers;
  final _OverlayLabels labels;
  final String dose;
  final bool showTempo;

  static const Offset _tempoCenter = Offset(44, 262);
  static const double _tempoRadius = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final t = loop.progress.value;
    final clip = loop.clip;
    final now = (clip?.duration ?? loop.tempo.total) * t;
    final rep = clip?.repAt(now, loop.tempo) ?? (progress: t, up: t < loop.tempo.upFraction);
    final upPhase = rep.up;

    canvas.save();
    canvas.scale(size.width / kPlayerCanvasSize.width, size.height / kPlayerCanvasSize.height);

    // Cue-uri.
    for (final cue in cues) {
      if (!cue.window.contains(now)) continue;
      final (start, anchor) = (cue.leaderStart, cue.anchor);
      if (start != null && anchor != null) {
        canvas.drawLine(
          start,
          anchor,
          Paint()
            ..color = AppColors.onDark
            ..strokeWidth = 1.2,
        );
        canvas.drawCircle(anchor, 2.5, Paint()..color = AppColors.onDark);
      }
      final lines = cue.text.toUpperCase().split('\n');
      for (var i = 0; i < lines.length; i++) {
        _text(
          canvas,
          lines[i],
          AppTypography.playerCue.withColor(AppColors.onDark),
          cue.textOrigin + Offset(0, i * 14.0),
        );
      }
    }

    // Arce de unghi.
    for (final m in markers) {
      if (!m.window.contains(now)) continue;
      canvas.drawArc(
        Rect.fromCircle(center: m.center, radius: m.radius),
        m.startAngle,
        m.sweepAngle,
        false,
        Paint()
          ..color = AppColors.volt
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _text(canvas, m.label, AppTypography.playerMark.withColor(AppColors.volt), m.labelOrigin);
    }

    if (showTempo) _paintTempo(canvas, rep.progress, upPhase);

    // Dozaj.
    _text(
      canvas,
      dose,
      AppTypography.playerDose.withColor(AppColors.onDark),
      const Offset(336, 348),
      align: TextAlign.end,
    );
    _text(
      canvas,
      labels.doseCaption,
      AppTypography.playerDoseCaption.withColor(AppColors.onDark3),
      const Offset(336, 364),
      align: TextAlign.end,
    );

    canvas.restore();
  }

  /// Inelul de tempo (SUS / JOS) și săgețile fazelor.
  void _paintTempo(Canvas canvas, double t, bool upPhase) {
    // Inel de tempo: se umple pe durata buclei, pornind de sus.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(_tempoCenter, _tempoRadius, ring..color = AppColors.darkLine);
    if (t > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: _tempoCenter, radius: _tempoRadius),
        -math.pi / 2,
        2 * math.pi * t,
        false,
        ring
          ..color = AppColors.volt
          ..strokeCap = StrokeCap.round,
      );
    }
    _text(
      canvas,
      upPhase ? labels.up : labels.down,
      AppTypography.playerPhase.withColor(AppColors.onDark),
      _tempoCenter + const Offset(0, 4),
      align: TextAlign.center,
    );
    _text(
      canvas,
      labels.tempo,
      AppTypography.playerCaption.withColor(AppColors.onDark3),
      _tempoCenter + const Offset(0, 40),
      align: TextAlign.center,
    );

    // Săgețile fazelor: cea curentă opacă, cealaltă 22%.
    _arrow(canvas, up: true, opacity: upPhase ? 1 : AppOpacity.inactiveArrow);
    _arrow(canvas, up: false, opacity: upPhase ? AppOpacity.inactiveArrow : 1);
  }

  void _arrow(Canvas canvas, {required bool up, required double opacity}) {
    final x = up ? 286.0 : 314.0;
    final base = up ? AppColors.onDark : AppColors.volt;
    final color = base.withValues(alpha: opacity);
    final path = Path();
    if (up) {
      path
        ..moveTo(x, 262)
        ..lineTo(x, 188)
        ..moveTo(x - 8, 198)
        ..lineTo(x, 188)
        ..lineTo(x + 8, 198);
    } else {
      path
        ..moveTo(x, 188)
        ..lineTo(x, 262)
        ..moveTo(x - 8, 252)
        ..lineTo(x, 262)
        ..lineTo(x + 8, 252);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    _text(
      canvas,
      up ? labels.upSeconds : labels.downSeconds,
      AppTypography.playerMark.withColor(color),
      Offset(x, 280),
      align: TextAlign.center,
    );
  }

  /// Scrie [text] cu linia de bază la [origin] (ca `<text x y>` din SVG).
  static void _text(Canvas canvas, String text, TextStyle style, Offset origin, {TextAlign align = TextAlign.start}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final dx = switch (align) {
      TextAlign.center => origin.dx - tp.width / 2,
      TextAlign.end || TextAlign.right => origin.dx - tp.width,
      _ => origin.dx,
    };
    tp.paint(canvas, Offset(dx, origin.dy - baseline));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_OverlayPainter old) =>
      old.loop != loop ||
      old.cues != cues ||
      old.markers != markers ||
      old.labels != labels ||
      old.dose != dose ||
      old.showTempo != showTempo;
}
