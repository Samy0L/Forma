/// Ieșirea automată din panou: după [timeout] fără activitate (clic, tastă, derulare), cu
/// avertizare cu [warning] înainte.
abstract final class AdminIdle {
  static const Duration timeout = Duration(minutes: 30);
  static const Duration warning = Duration(minutes: 1);

  /// Ce arată panoul după [idle] fără activitate.
  static AdminIdleState stateAfter(Duration idle) {
    if (idle >= timeout) return const AdminIdleExpired();
    final left = timeout - idle;
    if (left > warning) return const AdminIdleActive();
    // Rotunjit în sus: „1 s” până în ultima clipă, niciodată „0 s” cât panoul e încă deschis.
    final seconds = (left.inMilliseconds + 999) ~/ 1000;
    return AdminIdleWarning(seconds);
  }
}

sealed class AdminIdleState {
  const AdminIdleState();
}

/// Activitate recentă: nimic de arătat.
final class AdminIdleActive extends AdminIdleState {
  const AdminIdleActive();
}

/// Ultimul minut: banda cu numărătoarea inversă și „Rămân conectat”.
final class AdminIdleWarning extends AdminIdleState {
  const AdminIdleWarning(this.secondsLeft);

  final int secondsLeft;

  @override
  bool operator ==(Object other) => other is AdminIdleWarning && other.secondsLeft == secondsLeft;

  @override
  int get hashCode => secondsLeft.hashCode;
}

/// Timpul a trecut: panoul închide sesiunea.
final class AdminIdleExpired extends AdminIdleState {
  const AdminIdleExpired();
}
