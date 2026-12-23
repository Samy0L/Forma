import 'exercise_media.dart';

/// O indicație peste clip: cheia textului (din ARB) și intervalul din buclă. Dacă [start] > [end],
/// intervalul trece peste capătul buclei.
class ClipCue {
  const ClipCue(this.text, this.start, this.end);

  final CueText text;
  final Duration start;
  final Duration end;

  @override
  bool operator ==(Object other) => other is ClipCue && other.text == text && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(text, start, end);
}

/// Datele unui clip de pe server: revizia fișierului, bucla, repetările, tempo-ul și indicațiile.
///
/// Repetările sunt egal distanțate în buclă (8 s, 2 repetări = câte 4 s) și fiecare începe cu
/// [firstPhase]; după mișcare (sus + jos) poate rămâne o pauză până la repetarea următoare.
class ClipTiming {
  const ClipTiming({
    required this.revision,
    required this.loop,
    required this.reps,
    required this.up,
    required this.down,
    required this.firstPhase,
    this.cues = const [],
  });

  static const Duration minLoop = Duration(seconds: 2);
  static const Duration maxLoop = Duration(seconds: 20);
  static const int maxReps = 10;
  static const Duration minPhase = Duration(milliseconds: 200);
  static const Duration maxPhase = Duration(seconds: 10);
  static const int maxCues = 8;

  final int revision;
  final Duration loop;
  final int reps;
  final Duration up;
  final Duration down;
  final LoopPhase firstPhase;
  final List<ClipCue> cues;

  /// Partea din buclă a unei repetări (mișcarea și pauza de după ea).
  Duration get slot => loop ~/ reps;

  /// Datele din `exercise_catalog()` (`clip`), validate. `null` dacă ceva nu e valid: revizia,
  /// limitele, repetările care nu încap în buclă, o indicație în afara buclei, cu o cheie pe care
  /// aplicația n-o are sau suprapusă peste alta (toate apar în același loc, stânga sus). Atunci
  /// exercițiul rămâne cu media din cod.
  static ClipTiming? parse(Object? json) {
    if (json is! Map) return null;
    final revision = _int(json['revision']);
    final loopMs = _int(json['loop_ms']);
    final reps = _int(json['reps']);
    final upMs = _int(json['up_ms']);
    final downMs = _int(json['down_ms']);
    final firstPhase = switch (json['first_phase']) {
      'up' => LoopPhase.up,
      'down' => LoopPhase.down,
      _ => null,
    };
    final rawCues = json['cues'];
    if (revision == null || loopMs == null || reps == null || upMs == null || downMs == null) return null;
    if (firstPhase == null || rawCues is! List || rawCues.length > maxCues) return null;
    final loop = Duration(milliseconds: loopMs);
    final up = Duration(milliseconds: upMs);
    final down = Duration(milliseconds: downMs);
    if (revision < 1 || loop < minLoop || loop > maxLoop || reps < 1 || reps > maxReps) return null;
    if (!_phaseOk(up) || !_phaseOk(down) || (up + down) * reps > loop) return null;

    final cues = <ClipCue>[];
    for (final raw in rawCues) {
      if (raw is! Map || raw.length != 3) return null;
      final text = _cueTexts[raw['text']];
      final start = _int(raw['start_ms']);
      final end = _int(raw['end_ms']);
      if (text == null || start == null || end == null) return null;
      if (start < 0 || end < 0 || start > loopMs || end > loopMs || start == end) return null;
      cues.add(ClipCue(text, Duration(milliseconds: start), Duration(milliseconds: end)));
    }
    if (_overlap(cues, loop)) return null;
    return ClipTiming(
      revision: revision,
      loop: loop,
      reps: reps,
      up: up,
      down: down,
      firstPhase: firstPhase,
      cues: List.unmodifiable(cues),
    );
  }

  static bool _phaseOk(Duration d) => d >= minPhase && d <= maxPhase;

  /// Două indicații vizibile în același timp. Un interval peste capătul buclei e împărțit în două.
  static bool _overlap(List<ClipCue> cues, Duration loop) {
    final segments = [
      for (final (i, c) in cues.indexed)
        if (c.start < c.end) (i, c.start, c.end) else ...[(i, c.start, loop), (i, Duration.zero, c.end)],
    ];
    for (final (i, aStart, aEnd) in segments) {
      for (final (j, bStart, bEnd) in segments) {
        if (i < j && aStart < bEnd && bStart < aEnd) return true;
      }
    }
    return false;
  }

  static final Map<String, CueText> _cueTexts = {for (final t in CueText.values) t.name: t};

  /// Un număr întreg din JSON (`4` sau `4.0`); altfel `null`.
  static int? _int(Object? value) => switch (value) {
    final int v => v,
    final double v when v == v.roundToDouble() && v.isFinite => v.toInt(),
    _ => null,
  };
}
