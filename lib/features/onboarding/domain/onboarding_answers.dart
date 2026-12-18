/// Răspunsurile din chestionar (Chestionar.dc.html) și opțiunile din Poze.
library;

/// Obiectivul principal.
enum Goal { loseFat, strength, tone, health }

/// „Cât de des te-ai antrenat până acum”.
enum ExperienceLevel {
  none,
  some,
  regular;

  /// „Deloc” și „Puțin” → Începător; „Regulat” → Intermediar.
  bool get isBeginner => this != ExperienceLevel.regular;
}

/// Timpul pe antrenament și câte exerciții încap în el (fără încălzire și revenire).
enum SessionLength {
  min30(30, 4),
  min45(45, 6),
  min60(60, 7);

  const SessionLength(this.minutes, this.exerciseCount);

  final int minutes;
  final int exerciseCount;
}

/// Zone cu accidentări sau dureri. Fiecare exercițiu din catalog spune ce zone solicită.
enum BodyArea { shoulder, elbow, wrist, lowerBack, hip, knee, ankle }

/// Unghiurile pozelor de start.
enum PhotoAngle { front, side, back }
