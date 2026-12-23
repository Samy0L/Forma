/// Grupele musculare. Le folosesc catalogul de exerciții (mușchi principali/secundari)
/// și harta corpului (`BodyMap`).
enum Muscle {
  shoulders,
  chest,
  biceps,
  triceps,
  forearms,
  abs,
  upperBack,
  lowerBack,
  glutes,
  hips,
  quads,
  hamstrings,
  calves,
}

/// Grupele mari, din mai mulți mușchi: cardul de pe Azi („Picioare, spate”) și oboseala pe
/// grupe din „Antrenament în plus”.
enum MuscleGroup {
  legs,
  back,
  chest,
  shoulders,
  arms,
  abs;

  static MuscleGroup of(Muscle muscle) => switch (muscle) {
    Muscle.glutes || Muscle.hips || Muscle.quads || Muscle.hamstrings || Muscle.calves => legs,
    Muscle.upperBack || Muscle.lowerBack => back,
    Muscle.chest => chest,
    Muscle.shoulders => shoulders,
    Muscle.biceps || Muscle.triceps || Muscle.forearms => arms,
    Muscle.abs => abs,
  };
}
