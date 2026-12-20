import '../../onboarding/domain/onboarding_answers.dart' show PhotoAngle;

/// O poză a corpului salvată, fără imagine: unghiul și când a fost făcută.
class BodyPhoto {
  const BodyPhoto({required this.id, required this.angle, required this.takenAt});

  /// Numele fișierului (aleator: nu spune nimic despre unghi sau dată).
  final String id;
  final PhotoAngle angle;
  final DateTime takenAt;

  /// Ziua în care a fost făcută (sesiunea foto din care face parte).
  DateTime get day => DateTime(takenAt.year, takenAt.month, takenAt.day);

  @override
  bool operator ==(Object other) =>
      other is BodyPhoto && other.id == id && other.angle == angle && other.takenAt == takenAt;

  @override
  int get hashCode => Object.hash(id, angle, takenAt);

  @override
  String toString() => 'BodyPhoto($id, ${angle.name}, $takenAt)';
}

/// O sesiune foto: pozele făcute în aceeași zi (cel mult una pentru fiecare unghi).
class PhotoSession {
  const PhotoSession({required this.day, required this.photos});

  final DateTime day;

  /// Ordonate după unghi (față, profil, spate).
  final List<BodyPhoto> photos;

  BodyPhoto? of(PhotoAngle angle) {
    for (final p in photos) {
      if (p.angle == angle) return p;
    }
    return null;
  }

  @override
  String toString() => 'PhotoSession($day, $photos)';
}

/// Regulile colecției de poze: pozele se grupează în sesiuni, după zi.
///
/// - În aceeași zi, o poză nouă a unui unghi o înlocuiește pe cea veche.
/// - O sesiune nouă începută la mai puțin de [replaceWithinDays] zile de precedenta o înlocuiește
///   pe aceea cu totul (pozele refăcute la câteva zile sunt o reluare, nu un punct nou de comparație).
abstract final class BodyPhotos {
  static const int replaceWithinDays = 7;

  /// Sesiunile care rămân, de la cea mai veche.
  ///
  /// Pozele se iau în ordinea în care au fost făcute, cu regulile de mai sus; așa colecția e
  /// aceeași fie că se calculează la fiecare salvare, fie o dată la citire.
  static List<PhotoSession> sessions(Iterable<BodyPhoto> photos) {
    final ordered = [...photos]..sort((a, b) => a.takenAt.compareTo(b.takenAt));
    final days = <DateTime>[];
    final byDay = <DateTime, Map<PhotoAngle, BodyPhoto>>{};
    for (final photo in ordered) {
      final day = photo.day;
      final last = days.isEmpty ? null : days.last;
      if (last != day) {
        final gap = last == null ? null : _daysBetween(last, day);
        if (last != null && gap! > 0 && gap < replaceWithinDays) {
          days.removeLast();
          byDay.remove(last);
        }
        if (!byDay.containsKey(day)) days.add(day);
      }
      (byDay[day] ??= {})[photo.angle] = photo;
    }
    days.sort();
    return [
      for (final day in days)
        PhotoSession(
          day: day,
          photos: [
            for (final angle in PhotoAngle.values) ?byDay[day]![angle],
          ],
        ),
    ];
  }

  /// Data cu care se salvează o poză nouă: ora telefonului, dar nu mai devreme decât cea mai nouă
  /// poză păstrată. Dacă ceasul a fost dat înapoi, poza nouă intră tot în sesiunea cea mai nouă, în
  /// loc să ajungă înaintea ei și să fie înlocuită chiar de pozele existente.
  static DateTime saveTime(Iterable<BodyPhoto> existing, DateTime now) {
    var result = now;
    for (final p in existing) {
      if (p.takenAt.isAfter(result)) result = p.takenAt;
    }
    return result;
  }

  /// Zilele sesiunilor, de la cea mai veche.
  static List<DateTime> sessionDays(Iterable<BodyPhoto> photos) => [for (final s in sessions(photos)) s.day];

  /// Poza unui unghi din sesiunea din ziua [day], dacă există.
  static BodyPhoto? of(Iterable<BodyPhoto> photos, PhotoAngle angle, DateTime day) {
    final wanted = DateTime(day.year, day.month, day.day);
    for (final session in sessions(photos)) {
      if (session.day == wanted) return session.of(angle);
    }
    return null;
  }

  /// Ce rămâne în colecție, ordonat după sesiune, apoi după unghi.
  static List<BodyPhoto> latest(Iterable<BodyPhoto> photos) => [for (final s in sessions(photos)) ...s.photos];

  /// Pozele înlocuite (de șters): de o poză mai nouă a aceluiași unghi din aceeași zi sau de o
  /// sesiune nouă începută la mai puțin de [replaceWithinDays] zile.
  static List<BodyPhoto> replaced(Iterable<BodyPhoto> photos) {
    final kept = latest(photos).toSet();
    return [
      for (final p in photos)
        if (!kept.contains(p)) p,
    ];
  }

  /// Zile calendaristice între două date (fără efectul orei de vară).
  static int _daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
