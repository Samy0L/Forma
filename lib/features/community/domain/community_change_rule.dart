/// Regula comunităților (DESIGN-doua-comunitati.md), aceeași ca pe server
/// (`20261229100000_two_communities.sql`). Serverul o verifică oricum; aplicația o folosește ca să arate
/// datele înainte de o alegere.
///
/// - cel mult [maxCommunities] comunități;
/// - ieșirea e permisă oricând, dar, ca intrarea și schimbarea localității contului, pornește cele
///   [interval] zile;
/// - în primele [freePeriod] zile de la prima intrare în Comunitate, schimbările nu consumă nimic.
abstract final class CommunityChangeRule {
  static const int maxCommunities = 2;
  static const Duration freePeriod = Duration(days: 7);
  static const Duration interval = Duration(days: 30);

  /// Până când ține perioada liberă; `null` înainte de prima intrare.
  static DateTime? freeUntil(DateTime? startedAt) => startedAt?.add(freePeriod);

  static bool inFreePeriod({required DateTime? startedAt, required DateTime now}) {
    final until = freeUntil(startedAt);
    return until != null && now.isBefore(until);
  }

  /// De când se poate intra într-o comunitate nouă (sau schimba localitatea contului într-o altă zonă);
  /// `null` dacă se poate acum. Înainte de prima intrare, totul e liber.
  static DateTime? nextChangeAt({required DateTime? startedAt, required DateTime? changedAt, required DateTime now}) {
    if (startedAt == null || changedAt == null || inFreePeriod(startedAt: startedAt, now: now)) return null;
    final from = changedAt.add(interval);
    return now.isBefore(from) ? from : null;
  }

  /// Dacă omul face acum o schimbare (intră sau iese), de când ar putea intra într-o comunitate nouă;
  /// `null` în perioada liberă, unde schimbarea nu consumă nimic.
  static DateTime? nextAfterChangeNow({required DateTime? startedAt, required DateTime now}) =>
      startedAt == null || inFreePeriod(startedAt: startedAt, now: now) ? null : now.add(interval);

  /// Zilele rămase până la [until], rotunjite în sus („Mai sunt 30 de zile.”); 0 dacă a trecut.
  static int daysLeft(DateTime until, DateTime now) {
    final minutes = until.difference(now).inMinutes;
    if (minutes <= 0) return 0;
    return (minutes / Duration.minutesPerDay).ceil();
  }

  /// Cât din cele [interval] zile a trecut, între 0 și 1 (bara din cardul de așteptare).
  static double progress(DateTime until, DateTime now) {
    final total = interval.inMinutes;
    final left = until.difference(now).inMinutes.clamp(0, total);
    return 1 - left / total;
  }
}
