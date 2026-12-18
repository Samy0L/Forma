// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Forma';

  @override
  String get actionBack => 'Înapoi';

  @override
  String get actionClose => 'Închide';

  @override
  String get actionContinue => 'Continuă';

  @override
  String get actionConfirm => 'Confirmă';

  @override
  String get statusConfirmed => 'Confirmat';

  @override
  String get languageToggle => 'RO · EN';

  @override
  String get languageToggleLabel => 'Schimbă limba';

  @override
  String get actionRegeneratePlan => 'Generează alt plan';

  @override
  String get actionFavorite => 'Salvează la favorite';

  @override
  String get actionSend => 'Trimite';

  @override
  String get actionAttach => 'Atașează';

  @override
  String get actionPreviousMonth => 'Luna anterioară';

  @override
  String get actionNextMonth => 'Luna următoare';

  @override
  String get actionReminderSettings => 'Setări reminder';

  @override
  String get actionFlash => 'Bliț';

  @override
  String get actionVoiceCues => 'Indicații vocale pornite';

  @override
  String onboardingStepCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Pasul $current din $total';
  }

  @override
  String get welcomeTitle => 'Știi exact ce să faci în sală.';

  @override
  String get welcomeLead =>
      'Fotografiezi aparatele pe care le ai. Forma îți face planul. Fără să ghicești.';

  @override
  String get welcomeStart => 'Începe · durează 2 minute';

  @override
  String get welcomeHaveAccount => 'Am deja cont';

  @override
  String get goalTitle => 'Ce vrei să obții?';

  @override
  String get goalGroupLabel => 'Obiectiv';

  @override
  String get goalLoseTitle => 'Slăbesc';

  @override
  String get goalLoseSubtitle => 'Ard grăsime, păstrez mușchii';

  @override
  String get goalStrengthTitle => 'Prind forță';

  @override
  String get goalStrengthSubtitle => 'Ridic mai mult, lună de lună';

  @override
  String get goalToneTitle => 'Mă tonifiez';

  @override
  String get goalToneSubtitle => 'Corp definit, fără volum mare';

  @override
  String get goalHealthTitle => 'Mă mișc pentru sănătate';

  @override
  String get goalHealthSubtitle => 'Energie și postură mai bună';

  @override
  String get levelQuestion => 'Cât de des te-ai antrenat până acum';

  @override
  String get levelNone => 'Deloc';

  @override
  String get levelSome => 'Puțin';

  @override
  String get levelRegular => 'Regulat';

  @override
  String get levelBeginner => 'Începător';

  @override
  String get sessionLengthLabel => 'Timp pe antrenament';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get unknownYet => 'Nu știu încă';

  @override
  String get photosOptional => 'Opțional';

  @override
  String get photosTake => 'Fă pozele';

  @override
  String get photosTakeNow => 'Fă pozele acum';

  @override
  String get photosSkip => 'Sari peste, poate mai târziu';

  @override
  String get photosLocalOnlyTitle => 'Păstrează doar pe acest telefon';

  @override
  String get photosLocalOnlySubtitle => 'Fără copie în cloud';

  @override
  String get photosReminderTitle => 'Reminder lunar';

  @override
  String get photosReminderSubtitle => 'Pe 1 ale lunii, la 09:00';

  @override
  String get photosPrivate => 'Privat';

  @override
  String get photosCompareLabel => 'Comparator înainte și după';

  @override
  String get equipmentProfileLabel => 'Profil echipament';

  @override
  String get equipmentProfileGym => 'Sală';

  @override
  String get equipmentProfileHome => 'Acasă';

  @override
  String get equipmentProfileNew => '+ Profil nou';

  @override
  String get equipmentAddPhoto => 'Încă o poză';

  @override
  String get equipmentAddManual => 'Adaugă manual';

  @override
  String get equipmentChestPress => 'Presă piept';

  @override
  String get equipmentChestPressDetail => 'Aparat cu greutăți pe ghidaj';

  @override
  String get equipmentDumbbells => 'Gantere';

  @override
  String get equipmentDumbbellsDetail => 'Set fix, 2–24 kg';

  @override
  String get equipmentAdjustableDumbbells => 'Gantere reglabile';

  @override
  String get equipmentBarbell => 'Bară cu discuri';

  @override
  String get equipmentBarbellUnsure => 'Nu sunt sigur: bară dreaptă sau EZ?';

  @override
  String get equipmentNone => 'Fără aparat';

  @override
  String get equipmentBench => 'Bancă reglabilă';

  @override
  String get equipmentCable => 'Scripete cu cablu';

  @override
  String get weightLabel => 'Greutate';

  @override
  String get repsLabel => 'Repetări';

  @override
  String get unitKg => 'kg';

  @override
  String weightKg(double kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString kg';
  }

  @override
  String weightKgPerHand(double kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '2 × $kgString kg';
  }

  @override
  String repsShort(int reps) {
    return '$reps rep.';
  }

  @override
  String get weightDecrease => 'Scade greutatea';

  @override
  String get weightIncrease => 'Crește greutatea';

  @override
  String get repsDecrease => 'Mai puține repetări';

  @override
  String get repsIncrease => 'Mai multe repetări';

  @override
  String weightDecreaseFor(String exercise) {
    return 'Scade greutatea la $exercise';
  }

  @override
  String weightIncreaseFor(String exercise) {
    return 'Crește greutatea la $exercise';
  }

  @override
  String repsDecreaseFor(String exercise) {
    return 'Mai puține repetări la $exercise';
  }

  @override
  String repsIncreaseFor(String exercise) {
    return 'Mai multe repetări la $exercise';
  }

  @override
  String get daysGroupLabel => 'Zile de antrenament';

  @override
  String get dayShortMon => 'Lu';

  @override
  String get dayShortTue => 'Ma';

  @override
  String get dayShortWed => 'Mi';

  @override
  String get dayShortThu => 'Jo';

  @override
  String get dayShortFri => 'Vi';

  @override
  String get dayShortSat => 'Sâ';

  @override
  String get dayShortSun => 'Du';

  @override
  String get dayMon => 'Luni';

  @override
  String get dayTue => 'Marți';

  @override
  String get dayWed => 'Miercuri';

  @override
  String get dayThu => 'Joi';

  @override
  String get dayFri => 'Vineri';

  @override
  String get daySat => 'Sâmbătă';

  @override
  String get daySun => 'Duminică';

  @override
  String planSetsReps(int sets, int reps) {
    return '$sets × $reps';
  }

  @override
  String planWarmup(int minutes) {
    return 'Încălzire · $minutes min';
  }

  @override
  String get planWarmupDetail => '· bicicletă + mobilitate';

  @override
  String planCooldown(int minutes) {
    return 'Revenire · $minutes min';
  }

  @override
  String get planCooldownDetail => '· întinderi ușoare';

  @override
  String get planAuto => 'AUTO';

  @override
  String planWeekOf(int week, int total) {
    return 'Săptămâna $week din $total';
  }

  @override
  String get planGoalStrength => 'Forță';

  @override
  String get planPerWorkout => 'pe antrenament';

  @override
  String get planMachinesFromGym => 'aparate din sala ta';

  @override
  String get planLevel => 'nivel';

  @override
  String get exerciseChestPress => 'Presă piept la aparat';

  @override
  String get exerciseShoulderPress => 'Împins umeri cu gantere';

  @override
  String get exerciseShoulderPressShort => 'Împins umeri';

  @override
  String get exerciseLegPress => 'Presă picioare';

  @override
  String get exerciseDumbbellBenchPress => 'Împins cu gantere pe bancă';

  @override
  String get exerciseDumbbellBenchPressShort => 'împins cu gantere';

  @override
  String get exerciseCableFly => 'Fluturări la scripete';

  @override
  String get workoutStart => 'Începe antrenamentul';

  @override
  String get workoutSeeExercises => 'Vezi exercițiile';

  @override
  String get workoutSetDone => 'Am terminat seria';

  @override
  String get workoutSkipRest => 'Sari peste';

  @override
  String get workoutHowTo => 'Cum se face';

  @override
  String get workoutMachineBusy => 'Aparat ocupat?';

  @override
  String get replaceAction => 'Înlocuiește';

  @override
  String get replaceTitle => 'Înlocuiește exercițiul';

  @override
  String replaceSubtitle(String profile) {
    return 'Aceiași mușchi, doar cu echipamentul din profilul $profile.';
  }

  @override
  String get replaceReasonLabel => 'De ce?';

  @override
  String get replaceReasonBusy => 'Aparat ocupat';

  @override
  String get replaceReasonDislike => 'Nu-mi place';

  @override
  String get replaceReasonDiscomfort => 'Simt disconfort';

  @override
  String get replaceClosest => 'Cea mai apropiată';

  @override
  String get replaceScopeLabel => 'Pentru cât timp';

  @override
  String get replaceScopeToday => 'Doar azi';

  @override
  String get replaceScopePermanent => 'Permanent în plan';

  @override
  String replaceWith(String exercise) {
    return 'Înlocuiește cu $exercise';
  }

  @override
  String get musclesChestFrontDeltTriceps => 'Piept · umăr anterior, triceps';

  @override
  String get musclesChestFrontDelt => 'Piept · umăr anterior';

  @override
  String streakWeeks(int count) {
    return '$count săpt. la rând';
  }

  @override
  String todayMusclesLabel(String muscles) {
    return 'Mușchii lucrați azi: $muscles';
  }

  @override
  String get statWorkouts => 'Antrenamente';

  @override
  String get statLastFourWeeks => 'în ultimele 4 săptămâni';

  @override
  String statOutOf(int total) {
    return ' / $total';
  }

  @override
  String get progressWorkouts => 'antrenamente';

  @override
  String get progressStreak => 'serie la rând';

  @override
  String get progressWeeksSuffix => ' săpt.';

  @override
  String get progressNewRecords => 'recorduri noi';

  @override
  String recordDelta(double kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '+$kgString kg';
  }

  @override
  String get bodyFront => 'Față';

  @override
  String get bodyBack => 'Spate';

  @override
  String get tabBarLabel => 'Navigare principală';

  @override
  String get tabToday => 'Azi';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabProgress => 'Progres';

  @override
  String get tabCommunity => 'Comunitate';

  @override
  String get tabProfile => 'Profil';

  @override
  String get playerLoop => 'În buclă';

  @override
  String get playerTempo => 'Tempo';

  @override
  String get playerPhaseUp => 'Sus';

  @override
  String get playerPhaseDown => 'Jos';

  @override
  String playerSeconds(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get playerDoseCaption => 'Serii × repetări';

  @override
  String get playerPause => 'Oprește animația';

  @override
  String get playerPlay => 'Pornește animația';

  @override
  String playerAngle(int degrees) {
    return '$degrees°';
  }

  @override
  String get playerShoulderPressDescription =>
      'Manechin în buclă: împinge ganterele deasupra capului în 1 secundă și le coboară în 2 secunde. Umerii sunt evidențiați.';

  @override
  String get cueElbowsUnderWrists => 'Coatele sub\nîncheieturi';

  @override
  String get cueArmsNearlyVertical => 'Brațe aproape\nverticale';

  @override
  String get communityMentor => 'Mentor';

  @override
  String communityCheer(int count) {
    return 'Bravo · $count';
  }

  @override
  String communitySentSeen(String time) {
    return '$time · Văzut';
  }

  @override
  String communityFinished(String name, String workout) {
    return '$name a terminat $workout';
  }

  @override
  String communityActivityDetail(int exercises, int records) {
    return '$exercises exerciții · $records recorduri noi';
  }

  @override
  String get communityGroupsLabel => 'Grupuri';

  @override
  String get galleryTitle => 'Galerie componente';

  @override
  String get galleryBackgroundLabel => 'Fundal';

  @override
  String get galleryLightBackground => 'Fundal deschis';

  @override
  String get galleryDarkBackground => 'Fundal închis';

  @override
  String get galleryStateNormal => 'Normal';

  @override
  String get galleryStateSelected => 'Selectat';

  @override
  String get galleryStateDisabled => 'Dezactivat';

  @override
  String get galleryStatePressed => 'Apăsat';

  @override
  String get galleryHapticNote => 'Cu vibrație ușoară la atingere';

  @override
  String get galleryDerivedNote =>
      'Pe fundal închis, unele variante nu există în design și sunt derivate din tokenuri.';

  @override
  String get galleryOpenSheet => 'Deschide bottom sheet';

  @override
  String get gallerySectionTypography => 'Tipografie';

  @override
  String get gallerySectionPrimaryButton => 'PrimaryButton';

  @override
  String get gallerySectionSecondaryButton => 'SecondaryButton · GhostLink';

  @override
  String get gallerySectionIconButton => 'BackButton · AppIconButton';

  @override
  String get gallerySectionOnboardingProgress => 'OnboardingProgress';

  @override
  String get gallerySectionSegmentedControl => 'SegmentedControl';

  @override
  String get gallerySectionChoiceCard => 'ChoiceCard';

  @override
  String get gallerySectionChip => 'Chip · Pill · Tag';

  @override
  String get gallerySectionDayToggle => 'DayToggle';

  @override
  String get gallerySectionStepper => 'Stepper';

  @override
  String get gallerySectionToggleSwitch => 'ToggleSwitch';

  @override
  String get gallerySectionListCard => 'ListCard · ListRow';

  @override
  String get gallerySectionStatBlock => 'StatBlock';

  @override
  String get gallerySectionBodyMap => 'BodyMap';

  @override
  String get gallerySectionExercisePlayer => 'ExercisePlayer';

  @override
  String get gallerySectionTabBar => 'AppTabBar';

  @override
  String get gallerySectionBottomSheet => 'BottomSheet';

  @override
  String get gallerySectionChat => 'ChatBubble · ActivityCard';

  @override
  String get gallerySectionBeforeAfter => 'BeforeAfterSlider';

  @override
  String get galleryPlanHeroTitle => 'Corp întreg · 3 zile';

  @override
  String get galleryTodayWorkout => 'Corp întreg B';

  @override
  String get galleryWorkoutA => 'Corp întreg A';

  @override
  String get galleryMusclesToday => 'picioare, umeri, abdomen';

  @override
  String get galleryDetectedDetail => '· 2–24 kg';

  @override
  String get galleryRecordDate => 'Miercuri, 16 dec.';

  @override
  String get galleryBeforeDate => '1 octombrie';

  @override
  String get galleryAfterDate => '1 decembrie';

  @override
  String get galleryGroupLocal => 'Mărăști';

  @override
  String get galleryGroupBeginners => 'Începători Cluj';

  @override
  String get galleryGroupHome => 'Antrenament acasă';

  @override
  String get galleryChatMentorName => 'Ioana M.';

  @override
  String get galleryChatMentorText =>
      'La presa de picioare nu bloca genunchii la final. Mai bine o greutate mai mică și mișcarea completă.';

  @override
  String get galleryChatMemberName => 'Radu T.';

  @override
  String get galleryChatMemberText =>
      'Merge cineva sâmbătă dimineață la sala de pe Fabricii? Caut partener de antrenament.';

  @override
  String get galleryChatOwnText =>
      'Eu merg, pe la 10. Sunt în săptămâna 3 din plan.';

  @override
  String get galleryActivityName => 'Mara P.';

  @override
  String get galleryRecordsInDecember => 'Recorduri în decembrie';

  @override
  String get galleryLastRecord => 'ultimul: presă piept 20 kg';
}
