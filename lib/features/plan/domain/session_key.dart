import 'split_planner.dart';

/// Ce sesiune din plan e un antrenament („Corp întreg B”), indiferent de zi:
/// „Corp întreg A” de luni și cel de vineri au aceeași cheie.
class SessionKey {
  const SessionKey(this.kind, [this.variant]);

  SessionKey.of(ScheduledSession session) : this(session.kind, session.variant);

  final SessionKind kind;
  final SessionVariant? variant;

  @override
  bool operator ==(Object other) => other is SessionKey && other.kind == kind && other.variant == variant;

  @override
  int get hashCode => Object.hash(kind, variant);

  @override
  String toString() => variant == null ? kind.name : '${kind.name}.${variant!.name}';
}
