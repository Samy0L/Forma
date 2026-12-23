import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/presentation/body_figure_provider.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../domain/clip_timing.dart';
import '../domain/exercise_media.dart';
import '../domain/exercise_media_catalog.dart';
import 'clip_providers.dart';
import 'exercise_l10n.dart';

/// Ce arată acum [ExercisePlayerView] pentru [id] (pentru statistici): clipul, dacă e pe telefon
/// și are date valide, altfel media din cod.
GuideMedia shownGuideMedia(WidgetRef ref, ExerciseId id) {
  final timing = ref.read(catalogCorrectionsProvider).clips[id];
  if (timing != null && ref.read(exerciseClipProvider(id)).value != null) return GuideMedia.clip;
  return switch (ExerciseMediaCatalog.of(id).animation) {
    MannequinSource() => GuideMedia.mannequin,
    SilhouetteSource() => GuideMedia.silhouette,
  };
}

/// Playerul pentru un exercițiu, construit din [ExerciseMedia]: animația, indicațiile și
/// tempo-ul vin din date, nu sunt scrise în ecran.
///
/// Dacă serverul are un clip cu date valide ([ClipTiming]) și clipul e pe telefon, playerul îl
/// arată cu bucla, tempo-ul și indicațiile lui (doar text). Până atunci, media din cod.
class ExercisePlayerView extends ConsumerWidget {
  const ExercisePlayerView({super.key, required this.exercise, required this.prescription, required this.index});

  final Exercise exercise;
  final Prescription prescription;

  /// Poziția în sesiune, de la 1 („05”).
  final int index;

  /// Locul indicațiilor fără poziție: stânga sus, sub etichete.
  static const Offset _defaultCueOrigin = Offset(16, 62);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final media = ExerciseMediaCatalog.of(exercise.id);
    final hold = prescription.dose is HoldDose;
    final drawn = animationFor(media.animation, exercise, ref.watch(bodyFigureProvider));
    final timing = ref.watch(catalogCorrectionsProvider).clips[exercise.id];
    final file = timing == null ? null : ref.watch(exerciseClipProvider(exercise.id)).value;
    if (timing != null && file != null) {
      return ExercisePlayer(
        animation: ref.watch(clipAnimationFactoryProvider)(file, drawn),
        index: index.toString().padLeft(2, '0'),
        title: exercise.id.shortName(l10n),
        dose: doseLabel(l10n, prescription),
        semanticLabel: l10n.playerClipDescription(_muscles(l10n)),
        tempo: PlayerTempo(up: timing.up, down: timing.down),
        clipLoop: PlayerClipLoop(duration: timing.loop, reps: timing.reps, startsUp: timing.firstPhase == LoopPhase.up),
        cues: [
          for (final cue in timing.cues)
            PlayerCue(
              text: cue.text.label(l10n),
              window: PlayerWindow(cue.start, cue.end),
              textOrigin: _defaultCueOrigin,
            ),
        ],
        showTempo: !hold,
        doseCaption: hold ? l10n.playerDoseCaptionHold : null,
      );
    }
    final tempo = PlayerTempo(up: exercise.tempo.up, down: exercise.tempo.down);
    return ExercisePlayer(
      animation: drawn,
      index: index.toString().padLeft(2, '0'),
      title: exercise.id.shortName(l10n),
      dose: doseLabel(l10n, prescription),
      semanticLabel: switch (media.animation) {
        MannequinSource(kind: MannequinKind.shoulderPress) => l10n.playerShoulderPressDescription,
        SilhouetteSource() => l10n.playerSilhouetteDescription(_muscles(l10n)),
      },
      tempo: tempo,
      cues: [
        for (final cue in media.cues)
          PlayerCue(
            text: cue.text.label(l10n),
            window: windowOf(cue.timing, tempo),
            textOrigin: _offset(cue.textOrigin) ?? _defaultCueOrigin,
            leaderStart: _offset(cue.leaderStart),
            anchor: _offset(cue.anchor),
          ),
      ],
      angleMarkers: [
        for (final a in media.angles)
          PlayerAngleMarker(
            label: l10n.playerAngle(a.degrees),
            window: windowOf(a.timing, tempo),
            center: _offset(a.center)!,
            radius: a.radius,
            startAngle: a.startAngle,
            sweepAngle: a.sweepAngle,
            labelOrigin: _offset(a.labelOrigin)!,
          ),
      ],
      // Menținerile (plank, întinderi) n-au faze sus / jos.
      showTempo: !hold,
      doseCaption: hold ? l10n.playerDoseCaptionHold : null,
    );
  }

  String _muscles(AppLocalizations l10n) =>
      [...exercise.primaryMuscles, ...exercise.secondaryMuscles].map((m) => m.label(l10n)).join(', ');

  static Offset? _offset(StagePoint? p) => p == null ? null : Offset(p.x, p.y);
}

/// Figura animată pentru [source]. Un clip real (video, Rive) se adaugă aici, cu o nouă
/// [ExerciseAnimation]; restul playerului nu se schimbă.
ExerciseAnimation animationFor(AnimationSource source, Exercise exercise, [BodyFigure figure = BodyFigure.neutral]) =>
    switch (source) {
      MannequinSource(kind: MannequinKind.shoulderPress) => ShoulderPressMannequin(figure: figure),
      SilhouetteSource() => MuscleSilhouette(
        primary: exercise.primaryMuscles,
        secondary: exercise.secondaryMuscles,
        figure: figure,
      ),
    };

/// Intervalul din buclă în care e vizibilă o indicație.
PlayerWindow windowOf(CueTiming timing, PlayerTempo tempo) => switch (timing) {
  PhaseTiming(phase: LoopPhase.up) => PlayerWindow(Duration.zero, tempo.up),
  PhaseTiming(phase: LoopPhase.down) => PlayerWindow(tempo.up, tempo.total),
  WindowTiming(:final start, :final end) => PlayerWindow(start, end),
};
