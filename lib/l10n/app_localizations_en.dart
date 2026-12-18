// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Forma';

  @override
  String get actionBack => 'Back';

  @override
  String get actionClose => 'Close';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get languageToggle => 'RO · EN';

  @override
  String get languageToggleLabel => 'Change language';

  @override
  String get actionRegeneratePlan => 'Generate another plan';

  @override
  String get actionFavorite => 'Save to favorites';

  @override
  String get actionSend => 'Send';

  @override
  String get actionAttach => 'Attach';

  @override
  String get actionPreviousMonth => 'Previous month';

  @override
  String get actionNextMonth => 'Next month';

  @override
  String get actionReminderSettings => 'Reminder settings';

  @override
  String get actionFlash => 'Flash';

  @override
  String get actionVoiceCues => 'Voice cues on';

  @override
  String onboardingStepCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get welcomeTitle => 'Know exactly what to do at the gym.';

  @override
  String get welcomeLead =>
      'Snap the machines you have. Forma builds your plan. No guessing.';

  @override
  String get welcomeStart => 'Start · takes 2 minutes';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get goalTitle => 'What do you want to achieve?';

  @override
  String get goalGroupLabel => 'Goal';

  @override
  String get goalLoseTitle => 'Lose weight';

  @override
  String get goalLoseSubtitle => 'Burn fat, keep muscle';

  @override
  String get goalStrengthTitle => 'Get stronger';

  @override
  String get goalStrengthSubtitle => 'Lift more, month after month';

  @override
  String get goalToneTitle => 'Tone up';

  @override
  String get goalToneSubtitle => 'Defined body, no bulk';

  @override
  String get goalHealthTitle => 'Move for my health';

  @override
  String get goalHealthSubtitle => 'More energy, better posture';

  @override
  String get levelQuestion => 'How often have you trained so far';

  @override
  String get levelNone => 'Never';

  @override
  String get levelSome => 'A little';

  @override
  String get levelRegular => 'Regularly';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get sessionLengthLabel => 'Time per workout';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get unknownYet => 'Not sure yet';

  @override
  String get photosOptional => 'Optional';

  @override
  String get photosTake => 'Take the photos';

  @override
  String get photosTakeNow => 'Take the photos now';

  @override
  String get photosSkip => 'Skip, maybe later';

  @override
  String get photosLocalOnlyTitle => 'Keep on this phone only';

  @override
  String get photosLocalOnlySubtitle => 'No cloud copy';

  @override
  String get photosReminderTitle => 'Monthly reminder';

  @override
  String get photosReminderSubtitle => 'On the 1st of each month, at 09:00';

  @override
  String get photosPrivate => 'Private';

  @override
  String get photosCompareLabel => 'Before and after comparison';

  @override
  String get equipmentProfileLabel => 'Equipment profile';

  @override
  String get equipmentProfileGym => 'Gym';

  @override
  String get equipmentProfileHome => 'Home';

  @override
  String get equipmentProfileNew => '+ New profile';

  @override
  String get equipmentAddPhoto => 'One more photo';

  @override
  String get equipmentAddManual => 'Add manually';

  @override
  String get equipmentChestPress => 'Chest press';

  @override
  String get equipmentChestPressDetail => 'Selectorized weight machine';

  @override
  String get equipmentDumbbells => 'Dumbbells';

  @override
  String get equipmentDumbbellsDetail => 'Fixed set, 2–24 kg';

  @override
  String get equipmentAdjustableDumbbells => 'Adjustable dumbbells';

  @override
  String get equipmentBarbell => 'Barbell with plates';

  @override
  String get equipmentBarbellUnsure => 'Not sure: straight bar or EZ bar?';

  @override
  String get equipmentNone => 'No equipment';

  @override
  String get equipmentBench => 'Adjustable bench';

  @override
  String get equipmentCable => 'Cable machine';

  @override
  String get weightLabel => 'Weight';

  @override
  String get repsLabel => 'Reps';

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
    return '$reps reps';
  }

  @override
  String get weightDecrease => 'Decrease weight';

  @override
  String get weightIncrease => 'Increase weight';

  @override
  String get repsDecrease => 'Fewer reps';

  @override
  String get repsIncrease => 'More reps';

  @override
  String weightDecreaseFor(String exercise) {
    return 'Decrease weight for $exercise';
  }

  @override
  String weightIncreaseFor(String exercise) {
    return 'Increase weight for $exercise';
  }

  @override
  String repsDecreaseFor(String exercise) {
    return 'Fewer reps for $exercise';
  }

  @override
  String repsIncreaseFor(String exercise) {
    return 'More reps for $exercise';
  }

  @override
  String get daysGroupLabel => 'Training days';

  @override
  String get dayShortMon => 'Mo';

  @override
  String get dayShortTue => 'Tu';

  @override
  String get dayShortWed => 'We';

  @override
  String get dayShortThu => 'Th';

  @override
  String get dayShortFri => 'Fr';

  @override
  String get dayShortSat => 'Sa';

  @override
  String get dayShortSun => 'Su';

  @override
  String get dayMon => 'Monday';

  @override
  String get dayTue => 'Tuesday';

  @override
  String get dayWed => 'Wednesday';

  @override
  String get dayThu => 'Thursday';

  @override
  String get dayFri => 'Friday';

  @override
  String get daySat => 'Saturday';

  @override
  String get daySun => 'Sunday';

  @override
  String planSetsReps(int sets, int reps) {
    return '$sets × $reps';
  }

  @override
  String planWarmup(int minutes) {
    return 'Warm-up · $minutes min';
  }

  @override
  String get planWarmupDetail => '· bike + mobility';

  @override
  String planCooldown(int minutes) {
    return 'Cool-down · $minutes min';
  }

  @override
  String get planCooldownDetail => '· light stretching';

  @override
  String get planAuto => 'AUTO';

  @override
  String planWeekOf(int week, int total) {
    return 'Week $week of $total';
  }

  @override
  String get planGoalStrength => 'Strength';

  @override
  String get planPerWorkout => 'per workout';

  @override
  String get planMachinesFromGym => 'machines from your gym';

  @override
  String get planLevel => 'level';

  @override
  String get exerciseChestPress => 'Machine chest press';

  @override
  String get exerciseShoulderPress => 'Dumbbell shoulder press';

  @override
  String get exerciseShoulderPressShort => 'Shoulder press';

  @override
  String get exerciseLegPress => 'Leg press';

  @override
  String get exerciseDumbbellBenchPress => 'Dumbbell bench press';

  @override
  String get exerciseDumbbellBenchPressShort => 'dumbbell press';

  @override
  String get exerciseCableFly => 'Cable flyes';

  @override
  String get workoutStart => 'Start workout';

  @override
  String get workoutSeeExercises => 'See the exercises';

  @override
  String get workoutSetDone => 'Set done';

  @override
  String get workoutSkipRest => 'Skip';

  @override
  String get workoutHowTo => 'How to do it';

  @override
  String get workoutMachineBusy => 'Machine taken?';

  @override
  String get replaceAction => 'Replace';

  @override
  String get replaceTitle => 'Replace exercise';

  @override
  String replaceSubtitle(String profile) {
    return 'Same muscles, only with equipment from your $profile profile.';
  }

  @override
  String get replaceReasonLabel => 'Why?';

  @override
  String get replaceReasonBusy => 'Machine taken';

  @override
  String get replaceReasonDislike => 'Don\'t like it';

  @override
  String get replaceReasonDiscomfort => 'Feels uncomfortable';

  @override
  String get replaceClosest => 'Closest match';

  @override
  String get replaceScopeLabel => 'For how long';

  @override
  String get replaceScopeToday => 'Today only';

  @override
  String get replaceScopePermanent => 'Permanently in plan';

  @override
  String replaceWith(String exercise) {
    return 'Replace with $exercise';
  }

  @override
  String get musclesChestFrontDeltTriceps => 'Chest · front delts, triceps';

  @override
  String get musclesChestFrontDelt => 'Chest · front delts';

  @override
  String streakWeeks(int count) {
    return '$count-week streak';
  }

  @override
  String todayMusclesLabel(String muscles) {
    return 'Muscles worked today: $muscles';
  }

  @override
  String get statWorkouts => 'Workouts';

  @override
  String get statLastFourWeeks => 'in the last 4 weeks';

  @override
  String statOutOf(int total) {
    return ' / $total';
  }

  @override
  String get progressWorkouts => 'workouts';

  @override
  String get progressStreak => 'streak';

  @override
  String get progressWeeksSuffix => ' wk';

  @override
  String get progressNewRecords => 'new records';

  @override
  String recordDelta(double kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '+$kgString kg';
  }

  @override
  String get bodyFront => 'Front';

  @override
  String get bodyBack => 'Back';

  @override
  String get tabBarLabel => 'Main navigation';

  @override
  String get tabToday => 'Today';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabProgress => 'Progress';

  @override
  String get tabCommunity => 'Community';

  @override
  String get tabProfile => 'Profile';

  @override
  String get playerLoop => 'Looping';

  @override
  String get playerTempo => 'Tempo';

  @override
  String get playerPhaseUp => 'Up';

  @override
  String get playerPhaseDown => 'Down';

  @override
  String playerSeconds(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get playerDoseCaption => 'Sets × reps';

  @override
  String get playerPause => 'Pause animation';

  @override
  String get playerPlay => 'Play animation';

  @override
  String playerAngle(int degrees) {
    return '$degrees°';
  }

  @override
  String get playerShoulderPressDescription =>
      'Looping mannequin: presses the dumbbells overhead in 1 second and lowers them in 2 seconds. The shoulders are highlighted.';

  @override
  String get cueElbowsUnderWrists => 'Elbows under\nwrists';

  @override
  String get cueArmsNearlyVertical => 'Arms nearly\nvertical';

  @override
  String get communityMentor => 'Mentor';

  @override
  String communityCheer(int count) {
    return 'Kudos · $count';
  }

  @override
  String communitySentSeen(String time) {
    return '$time · Seen';
  }

  @override
  String communityFinished(String name, String workout) {
    return '$name finished $workout';
  }

  @override
  String communityActivityDetail(int exercises, int records) {
    return '$exercises exercises · $records new records';
  }

  @override
  String get communityGroupsLabel => 'Groups';

  @override
  String get galleryTitle => 'Component gallery';

  @override
  String get galleryBackgroundLabel => 'Background';

  @override
  String get galleryLightBackground => 'Light background';

  @override
  String get galleryDarkBackground => 'Dark background';

  @override
  String get galleryStateNormal => 'Normal';

  @override
  String get galleryStateSelected => 'Selected';

  @override
  String get galleryStateDisabled => 'Disabled';

  @override
  String get galleryStatePressed => 'Pressed';

  @override
  String get galleryHapticNote => 'With a light haptic on tap';

  @override
  String get galleryDerivedNote =>
      'On the dark background, some variants are not in the design and are derived from tokens.';

  @override
  String get galleryOpenSheet => 'Open bottom sheet';

  @override
  String get gallerySectionTypography => 'Typography';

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
  String get galleryPlanHeroTitle => 'Full body · 3 days';

  @override
  String get galleryTodayWorkout => 'Full body B';

  @override
  String get galleryWorkoutA => 'Full body A';

  @override
  String get galleryMusclesToday => 'legs, shoulders, abs';

  @override
  String get galleryDetectedDetail => '· 2–24 kg';

  @override
  String get galleryRecordDate => 'Wednesday, Dec 16';

  @override
  String get galleryBeforeDate => 'October 1';

  @override
  String get galleryAfterDate => 'December 1';

  @override
  String get galleryGroupLocal => 'Mărăști';

  @override
  String get galleryGroupBeginners => 'Cluj beginners';

  @override
  String get galleryGroupHome => 'Home workouts';

  @override
  String get galleryChatMentorName => 'Ioana M.';

  @override
  String get galleryChatMentorText =>
      'On the leg press, don\'t lock your knees at the top. Better a lighter weight and the full range of motion.';

  @override
  String get galleryChatMemberName => 'Radu T.';

  @override
  String get galleryChatMemberText =>
      'Anyone going to the gym on Fabricii on Saturday morning? Looking for a training partner.';

  @override
  String get galleryChatOwnText =>
      'I\'m going, around 10. I\'m in week 3 of the plan.';

  @override
  String get galleryActivityName => 'Mara P.';

  @override
  String get galleryRecordsInDecember => 'Records in December';

  @override
  String get galleryLastRecord => 'latest: chest press 20 kg';
}
