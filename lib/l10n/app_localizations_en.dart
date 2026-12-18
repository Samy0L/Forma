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
  String get actionDone => 'Done';

  @override
  String listTwo(String first, String second) {
    return '$first and $second';
  }

  @override
  String get welcomeHeroLabel => 'Machine recognition';

  @override
  String get welcomeHeroDetail => '· 2–24 kg';

  @override
  String get welcomeStep1 => 'Snap the machines you have';

  @override
  String get welcomeStep2 => 'Pick the days you train';

  @override
  String get welcomeStep3 => 'Get your plan, step by step';

  @override
  String get goalLead =>
      'Pick your main goal. The plan adapts to it, and you can change it anytime.';

  @override
  String get injuriesAdd => 'Injuries or pain? Add (optional)';

  @override
  String injuriesSummary(String areas) {
    return 'Pain: $areas · Edit';
  }

  @override
  String get injuriesSheetTitle => 'Injuries or pain';

  @override
  String get injuriesSheetSubtitle =>
      'The plan avoids exercises that load the marked areas.';

  @override
  String get injuriesGroupLabel => 'Painful areas';

  @override
  String get bodyAreaShoulder => 'Shoulder';

  @override
  String get bodyAreaElbow => 'Elbow';

  @override
  String get bodyAreaWrist => 'Wrist';

  @override
  String get bodyAreaLowerBack => 'Lower back';

  @override
  String get bodyAreaHip => 'Hip';

  @override
  String get bodyAreaKnee => 'Knee';

  @override
  String get bodyAreaAnkle => 'Ankle';

  @override
  String get photosTitle => 'Starting photos';

  @override
  String get photosLead =>
      'In a month you compare them with new ones. Progress shows better than on the scale.';

  @override
  String get photoAngleFront => 'Front';

  @override
  String get photoAngleSide => 'Side';

  @override
  String get photoAngleBack => 'Back';

  @override
  String photoAdd(String angle) {
    return 'Add the $angle photo';
  }

  @override
  String photoRetake(String angle) {
    return 'Retake the $angle photo';
  }

  @override
  String get photosPrivateTitle => 'Only you can see them';

  @override
  String get photosPrivateEncrypted =>
      'Encrypted on your phone and in the cloud';

  @override
  String get photosPrivateBiometric =>
      'Opened only with Face ID or fingerprint';

  @override
  String get photosPrivateNowhere =>
      'They never show up anywhere else, not even in the community';

  @override
  String captureTitle(String angle, int current, int total) {
    return '$angle · $current/$total';
  }

  @override
  String get captureHintFront =>
      'Face the camera, arms slightly away from your body.';

  @override
  String get captureHintSide => 'Side on to the camera, arms by your sides.';

  @override
  String get captureHintBack =>
      'Back to the camera, arms slightly away from your body.';

  @override
  String captureHintTimer(int seconds) {
    return 'Prop up the phone and step into the frame: you have $seconds seconds.';
  }

  @override
  String captureTimerOn(int seconds) {
    return 'Timer $seconds s';
  }

  @override
  String get captureTimerOff => 'No timer';

  @override
  String get captureTimerToggle => 'Change the timer';

  @override
  String get captureSwitchCamera => 'Switch camera';

  @override
  String get captureShutter => 'Take the photo';

  @override
  String get captureCancelTimer => 'Stop the countdown';

  @override
  String get captureRetake => 'Retake';

  @override
  String get captureUse => 'Use this photo';

  @override
  String get captureNotSaved =>
      'The photo isn\'t saved to your phone\'s gallery.';

  @override
  String get cameraPermissionTitle => 'Turn on the camera';

  @override
  String get cameraPermissionScanBody =>
      'Forma uses the camera only to recognize machines. Photos don\'t go to your phone\'s gallery.';

  @override
  String get cameraPermissionPhotosBody =>
      'Your starting photos stay in the app only, not in your phone\'s gallery.';

  @override
  String get cameraPermissionAllow => 'Allow camera access';

  @override
  String get cameraBlockedTitle => 'The camera is blocked';

  @override
  String get cameraBlockedBody =>
      'You declined camera access. You can turn it on in Settings.';

  @override
  String get cameraOpenSettings => 'Open Settings';

  @override
  String get cameraUnavailableTitle => 'The camera is unavailable';

  @override
  String get cameraUnavailableBody => 'We couldn\'t start the camera.';

  @override
  String get scanHint =>
      'Frame a whole machine.\nYou can snap as many as you like, one by one.';

  @override
  String scanProfile(String profile) {
    return 'Profile: $profile';
  }

  @override
  String get scanProfileSubtitle =>
      'The machines you snap are saved to the chosen profile.';

  @override
  String scanConfidence(int percent) {
    return '· $percent% sure';
  }

  @override
  String scanSuggestion(String name) {
    return '$name?';
  }

  @override
  String scanSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count machines',
      one: '1 machine',
    );
    return '$_temp0';
  }

  @override
  String scanSavedSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saved',
    );
    return '$_temp0';
  }

  @override
  String scanDone(int count) {
    return 'Done ($count)';
  }

  @override
  String get scanGallery => 'Choose from gallery';

  @override
  String get scanShutter => 'Take photo';

  @override
  String get scanFlashOn => 'Turn on the flash';

  @override
  String get scanFlashOff => 'Turn off the flash';

  @override
  String get scanNothingFound =>
      'No new machine recognized. Try another angle or add it manually.';

  @override
  String get scanAnalyzing => 'Recognizing the machine…';

  @override
  String get scanAddManually => 'Add machines manually';

  @override
  String get equipmentTitle => 'Your equipment';

  @override
  String get equipmentBackToCamera => 'Back to the camera';

  @override
  String equipmentFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count machines',
      one: 'Found 1 machine',
      zero: 'No machines yet',
    );
    return '$_temp0';
  }

  @override
  String get equipmentLead => 'Check the list. Tap a machine to correct it.';

  @override
  String get equipmentEmptyLead =>
      'Snap your machines or add them manually. You can also continue without them: the plan uses your bodyweight.';

  @override
  String equipmentContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continue with $count machines',
      one: 'Continue with 1 machine',
      zero: 'Continue without machines',
    );
    return '$_temp0';
  }

  @override
  String equipmentUnsure(String first, String second) {
    return 'Not sure: $first or $second?';
  }

  @override
  String get equipmentConfirmTitle => 'Which machine is it?';

  @override
  String get equipmentConfirmSubtitle =>
      'Pick the right one. The plan only uses confirmed machines.';

  @override
  String get equipmentRemove => 'I don\'t have this machine';

  @override
  String get equipmentRemoveDetail => 'I\'ll remove it from the list';

  @override
  String get equipmentAddSubtitle => 'Tap a machine you have.';

  @override
  String get equipmentAllAdded => 'You\'ve added every machine I know.';

  @override
  String get equipmentChestPressLong => 'Chest press machine';

  @override
  String get equipmentShoulderPress => 'Shoulder press machine';

  @override
  String get equipmentShoulderPressDetail => 'Seated, selectorized';

  @override
  String get equipmentLatPulldown => 'Lat pulldown machine';

  @override
  String get equipmentLatPulldownDetail => 'Wide bar, from above';

  @override
  String get equipmentSeatedRow => 'Seated row machine';

  @override
  String get equipmentSeatedRowDetail => 'Seated, chest supported';

  @override
  String get equipmentCableDetail => 'Adjustable high–low, 2 handles';

  @override
  String get equipmentLegPress => 'Leg press';

  @override
  String get equipmentLegPressDetail => '45° incline';

  @override
  String get equipmentLegExtension => 'Leg extension machine';

  @override
  String get equipmentLegExtensionDetail => 'For the front of the thigh';

  @override
  String get equipmentLegCurl => 'Leg curl machine';

  @override
  String get equipmentLegCurlDetail => 'For the back of the thigh';

  @override
  String get equipmentBenchDetail => 'Flat, incline, decline';

  @override
  String get equipmentFlatBench => 'Flat bench';

  @override
  String get equipmentFlatBenchDetail => 'Fixed';

  @override
  String get equipmentAdjustableDumbbellsDetail => 'Plate or dial adjustable';

  @override
  String get equipmentStraightBar => 'Straight bar';

  @override
  String get equipmentEzBar => 'EZ bar';

  @override
  String get equipmentBike => 'Exercise bike';

  @override
  String get equipmentBikeDetail => 'For the warm-up';

  @override
  String get strengthTitle => 'What do you lift now?';

  @override
  String get strengthLead =>
      'The weight you already use and how many reps you do with it. That way you won\'t stall.';

  @override
  String strengthStart(int sets, int reps, String load) {
    return 'You start with $sets × $reps at $load';
  }

  @override
  String strengthMax(double kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '· max ~$kgString kg';
  }

  @override
  String get strengthTestSet => 'Test set';

  @override
  String get strengthTestSetRest => 'in your first workout';

  @override
  String get strengthNote =>
      'We start at ~75% of your estimated max, so you can do 10 clean reps. When they get easy, we add weight.';

  @override
  String get strengthGearChestPress => 'Chest press machine';

  @override
  String get strengthGearLegPress => '45° machine';

  @override
  String get daysTitle => 'When do you train?';

  @override
  String get daysLead =>
      'To start, we recommend 3 days with a rest day in between.';

  @override
  String daysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days a week',
      one: 'day a week',
    );
    return '$_temp0';
  }

  @override
  String get daysNone => 'Pick at least one day.';

  @override
  String get daysTipTooMany =>
      'As a beginner, 5+ days raise the risk of fatigue. You can start with 3 and add more later.';

  @override
  String get daysTipConsecutive =>
      'You have back-to-back days. The plan alternates muscle groups so you can recover.';

  @override
  String daysPlanLength(int weeks) {
    return '$weeks-week plan with automatic progression';
  }

  @override
  String get daysBuild => 'Build the plan';

  @override
  String get splitFullBody => 'Full body';

  @override
  String get splitUpperLower => 'Upper / Lower';

  @override
  String get splitPushPullLegs => 'Push / Pull / Legs';

  @override
  String get sessionFullBody => 'Full body';

  @override
  String get sessionFullBodyA => 'Full body A';

  @override
  String get sessionFullBodyB => 'Full body B';

  @override
  String get sessionUpper => 'Upper body';

  @override
  String get sessionLegs => 'Legs';

  @override
  String get sessionPush => 'Push';

  @override
  String get sessionPull => 'Pull';

  @override
  String get sessionMobility => 'Mobility';

  @override
  String get planTitle => 'Your plan';

  @override
  String planHeroTitle(String split, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$split · $_temp0';
  }

  @override
  String get planGoalLose => 'Fat loss';

  @override
  String get planGoalTone => 'Toning';

  @override
  String get planGoalHealth => 'Health';

  @override
  String get planMachinesFromHome => 'machines at home';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get planDaysLabel => 'Plan days';

  @override
  String planSetsHold(int sets, int seconds) {
    return '$sets × $seconds s';
  }

  @override
  String get planBodyweight => 'bodyweight';

  @override
  String get planPerLeg => 'per leg';

  @override
  String get planPerArm => 'per arm';

  @override
  String get planPerSide => 'per side';

  @override
  String get planTestSet => 'test set';

  @override
  String get planWarmupMobilityDetail => '· joint mobility';

  @override
  String get planProgressionTitle => 'How you progress.';

  @override
  String get planProgressionBody =>
      'When you complete every rep two workouts in a row, I add 2.5 kg. You just follow the plan.';

  @override
  String planInjuryNote(String areas) {
    return 'We left out exercises for your $areas. If the pain persists, see a doctor.';
  }

  @override
  String get planSaveAndStart => 'Save and start';

  @override
  String get tabPlaceholderBody => 'This screen comes in a later stage.';

  @override
  String get debugResetData => 'Reset data (test build)';

  @override
  String get dataLossNotice =>
      'We couldn\'t read your saved data, so we started from scratch.';

  @override
  String get exerciseChestPressShort => 'Chest press';

  @override
  String get exerciseSeatedCableRowShort => 'Cable row';

  @override
  String get exerciseInclineDumbbellPress => 'Incline dumbbell press';

  @override
  String get exerciseCableChestPress => 'Standing cable chest press';

  @override
  String get exerciseDumbbellFloorPress => 'Dumbbell floor press';

  @override
  String get exercisePushUp => 'Push-ups';

  @override
  String get exerciseMachineShoulderPress => 'Machine shoulder press';

  @override
  String get exerciseDumbbellLateralRaise => 'Dumbbell lateral raise';

  @override
  String get exerciseSeatedCableRow => 'Seated cable row';

  @override
  String get exerciseMachineRow => 'Machine row';

  @override
  String get exerciseOneArmDumbbellRow => 'One-arm dumbbell row';

  @override
  String get exerciseBarbellRow => 'Barbell row';

  @override
  String get exerciseProneYRaise => 'Prone Y raise';

  @override
  String get exerciseCableFacePull => 'Cable face pull';

  @override
  String get exerciseMachineLatPulldown => 'Machine lat pulldown';

  @override
  String get exerciseCableLatPulldown => 'Cable lat pulldown';

  @override
  String get exerciseGobletSquat => 'Goblet squat';

  @override
  String get exerciseChairSquat => 'Squat to a chair';

  @override
  String get exerciseDumbbellLunge => 'Dumbbell lunges';

  @override
  String get exerciseBodyweightLunge => 'Bodyweight lunges';

  @override
  String get exerciseLegExtension => 'Leg extension';

  @override
  String get exerciseLegCurl => 'Leg curl';

  @override
  String get exerciseDumbbellRomanianDeadlift => 'Dumbbell Romanian deadlift';

  @override
  String get exerciseBarbellRomanianDeadlift => 'Barbell Romanian deadlift';

  @override
  String get exerciseGluteBridge => 'Glute bridge';

  @override
  String get exerciseCalfRaise => 'Calf raises';

  @override
  String get exerciseCableTricepsPushdown => 'Cable triceps pushdown';

  @override
  String get exerciseDumbbellKickback => 'Dumbbell kickback';

  @override
  String get exerciseDumbbellCurl => 'Dumbbell curl';

  @override
  String get exerciseCableCurl => 'Cable curl';

  @override
  String get exerciseBarbellCurl => 'Barbell curl';

  @override
  String get exercisePlank => 'Plank';

  @override
  String get exerciseDeadBug => 'Dead bug';

  @override
  String get exerciseSidePlank => 'Side plank';

  @override
  String get exerciseCatCow => 'Cat–cow';

  @override
  String get exerciseHipFlexorStretch => 'Hip flexor stretch';

  @override
  String get exerciseThoracicRotation => 'Thoracic rotations';

  @override
  String get exerciseHamstringStretch => 'Hamstring stretch';

  @override
  String captureTimerShort(int seconds) {
    return '$seconds s';
  }

  @override
  String get captureTimerOffShort => 'Off';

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

  @override
  String get todayGreeting => 'Hi!';

  @override
  String get todayWeekLabel => 'This week';

  @override
  String todayDayDone(String day) {
    return '$day, done';
  }

  @override
  String todayDayToday(String day) {
    return '$day, today';
  }

  @override
  String todayDayTodayDone(String day) {
    return '$day, today, done';
  }

  @override
  String get todayWhenToday => 'Today';

  @override
  String get todayWhenTomorrow => 'Tomorrow';

  @override
  String get todayWhenYesterday => 'Yesterday';

  @override
  String todayCardMeta(String when, String length, String profile) {
    return '$when · $length · $profile';
  }

  @override
  String todayExercisesWarmup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises + warm-up',
      one: '1 exercise + warm-up',
    );
    return '$_temp0';
  }

  @override
  String todayExercisesDone(int done, int total) {
    return '$done of $total exercises done';
  }

  @override
  String get todayContinue => 'Continue workout';

  @override
  String get todayEndWorkout => 'End workout';

  @override
  String sessionMusclesLabel(String muscles) {
    return 'Muscles worked: $muscles';
  }

  @override
  String todayRecordsIn(String month) {
    return 'Records in $month';
  }

  @override
  String todayLastRecord(String record) {
    return 'latest: $record';
  }

  @override
  String get todayNoRecords => 'none yet';

  @override
  String todayPhotosIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Monthly photos in $days days',
      one: 'Monthly photos, tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get todayPhotosToday => 'Monthly photos, today';

  @override
  String todayPhotosDate(String date) {
    return '$date · only you can see them';
  }

  @override
  String get historyLossNotice =>
      'We couldn\'t read your workout history, so it started from scratch.';

  @override
  String secondsShort(int seconds) {
    return '$seconds s';
  }

  @override
  String get muscleGroupLegs => 'legs';

  @override
  String get muscleGroupBack => 'back';

  @override
  String get muscleGroupChest => 'chest';

  @override
  String get muscleGroupShoulders => 'shoulders';

  @override
  String get muscleGroupArms => 'arms';

  @override
  String get muscleGroupAbs => 'abs';
}
