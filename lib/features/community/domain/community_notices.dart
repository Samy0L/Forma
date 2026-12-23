import 'package:flutter/foundation.dart';

/// Suspendarea activă din Comunitate, dată de un admin. Restul aplicației merge.
@immutable
class CommunitySuspension {
  const CommunitySuspension({required this.reason, required this.startsAt, this.endsAt});

  final String reason;
  final DateTime startsAt;

  /// `null` = definitivă.
  final DateTime? endsAt;

  bool get permanent => endsAt == null;

  @override
  bool operator ==(Object other) =>
      other is CommunitySuspension && other.reason == reason && other.startsAt == startsAt && other.endsAt == endsAt;

  @override
  int get hashCode => Object.hash(reason, startsAt, endsAt);
}

/// Un anunț al echipei pentru zona utilizatorului (sau pentru toate zonele), din panou.
@immutable
class CommunityAnnouncement {
  const CommunityAnnouncement({required this.id, required this.title, required this.body, required this.startsAt});

  final String id;
  final String title;
  final String body;
  final DateTime startsAt;

  /// Primul anunț pe care utilizatorul nu l-a închis; [announcements] vin cele mai noi întâi.
  static CommunityAnnouncement? firstVisible(List<CommunityAnnouncement> announcements, List<String> dismissed) {
    for (final announcement in announcements) {
      if (!dismissed.contains(announcement.id)) return announcement;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is CommunityAnnouncement &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.startsAt == startsAt;

  @override
  int get hashCode => Object.hash(id, title, body, startsAt);
}
