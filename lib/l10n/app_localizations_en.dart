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
  String get appUpdateTitle => 'Update the app';

  @override
  String appUpdateLead(String version) {
    return 'Version $version is no longer supported. Install the latest version from your app store to continue.';
  }

  @override
  String get appUpdateData =>
      'Your plan, workouts and photos stay on your phone.';

  @override
  String get appUpdateRetry => 'Check again';

  @override
  String get appUpdateOpenStore => 'Open the store';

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
  String get sexQuestion => 'Sex · optional';

  @override
  String get sexFemale => 'Female';

  @override
  String get sexMale => 'Male';

  @override
  String get sexUnspecified => 'Prefer not to say';

  @override
  String get sexNote => 'Only changes the starting weights and the figure.';

  @override
  String get focusQuestion => 'What to focus on';

  @override
  String get focusBalanced => 'Balanced';

  @override
  String get focusLowerBody => 'Legs and glutes';

  @override
  String get focusUpperBody => 'Upper body';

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
  String get photosReminderTitle => 'Photo reminder';

  @override
  String get photosReminderSubtitle => 'Every 4 weeks, in the morning';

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
  String get planWarmupTreadmillDetail => '· treadmill walk + mobility';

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
  String get exerciseDumbbellBenchPressShort => 'Dumbbell press';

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
  String get restNotificationTitle => 'Rest is over';

  @override
  String restNotificationBody(int set, int total, String exercise) {
    return 'Next: set $set of $total, $exercise.';
  }

  @override
  String get restNotificationChannel => 'Rest between sets';

  @override
  String get restNotificationChannelDescription =>
      'Tells you when your rest ends if you leave the app during a workout.';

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
  String get replaceScopePermanent => 'Permanently in the plan';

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
  String progressWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'workouts',
      one: 'workout',
    );
    return '$_temp0';
  }

  @override
  String get progressStreak => 'streak';

  @override
  String get progressWeeksSuffix => ' wk';

  @override
  String progressNewRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'new records',
      one: 'new record',
    );
    return '$_temp0';
  }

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
  String tabUnread(String tab) {
    return '$tab, new messages';
  }

  @override
  String tabModeration(String tab) {
    return '$tab, new reports to review';
  }

  @override
  String tabGroupAnswer(String tab) {
    return '$tab, reply to your group request';
  }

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
      'Looping figure: presses the dumbbells overhead in 1 second and lowers them in 2 seconds. The shoulders are highlighted.';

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
      'In 4 weeks, compare them with new ones. Progress shows up better in photos than on the scale.';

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
  String get photosPrivateEncrypted => 'Encrypted on your phone';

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
  String get captureGalleryCopy =>
      'The app keeps a private copy. The original stays in your gallery, untouched.';

  @override
  String get captureChooseAnother => 'Choose another';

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
  String get scanUnsure =>
      'I\'m not sure which machine this is. I added it to the list, marked “Confirm”.';

  @override
  String get recognitionManualNoAccount =>
      'Automatic recognition needs an account. Pick the machine from the list.';

  @override
  String get recognitionManualNoConsent =>
      'Without cloud recognition consent, you pick the machine from the list.';

  @override
  String get recognitionManualOffline =>
      'No internet. Pick the machine from the list.';

  @override
  String get recognitionManualDailyLimit =>
      'You\'ve used all of today\'s scans. Pick the machine from the list.';

  @override
  String get recognitionManualFailed =>
      'Recognition didn\'t work right now. Pick the machine from the list.';

  @override
  String get recognitionPickerUnsure =>
      'I\'m not sure which machine this is. Pick the right option or search the list.';

  @override
  String get recognitionPickerPhoto => 'Photo of the machine';

  @override
  String get recognitionPickerSearch => 'Search for the machine';

  @override
  String get recognitionPickerSearchPlaceholder =>
      'e.g. bench, cable, dumbbells';

  @override
  String get recognitionPickerVariants => 'Options';

  @override
  String get recognitionPickerAll => 'All machines';

  @override
  String get recognitionPickerEmpty => 'No machine matches. Try another word.';

  @override
  String get recognitionPickerEnable => 'Automatic recognition: turn on';

  @override
  String get recognitionPickerShort => 'Pick it from the list.';

  @override
  String recognitionPickerWithReason(String reason) {
    return '$reason Pick it from the list.';
  }

  @override
  String get recognitionReasonNoAccount => 'Recognition needs an account.';

  @override
  String get recognitionReasonNoConsent => 'No recognition consent.';

  @override
  String get recognitionReasonOffline => 'No internet.';

  @override
  String get recognitionReasonDailyLimit =>
      'You\'ve used all of today\'s scans.';

  @override
  String get recognitionReasonFailed => 'Recognition failed just now.';

  @override
  String get recognitionReasonUnsure => 'I couldn\'t recognize it for sure.';

  @override
  String get scanPeopleHint => 'Photograph only the machine, no people.';

  @override
  String get recognitionConsentTitle => 'Cloud machine recognition';

  @override
  String get recognitionConsentLead =>
      'To recognize the machine, Forma sends the photo to a cloud model. This consent is separate from the others.';

  @override
  String get recognitionConsentWhat =>
      'What is sent: only the photo, downsized, without location or your name.';

  @override
  String get recognitionConsentWhere =>
      'Where: Google Vertex AI, processed in the European Union.';

  @override
  String get recognitionConsentKept =>
      'We don\'t keep the photo: it isn\'t saved on the Forma server and doesn\'t appear in logs.';

  @override
  String get recognitionConsentWithdraw =>
      'Withdraw it any time in Profile › Your consents. Without it, you pick the machine from the list.';

  @override
  String get recognitionConsentDetails => 'Details in the Privacy Policy';

  @override
  String get recognitionConsentAccept => 'Accept';

  @override
  String get recognitionConsentManual => 'I\'ll pick manually';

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
  String get equipmentRemoveDetail => 'Remove it from the list';

  @override
  String get equipmentAddSubtitle => 'Tap a machine you have.';

  @override
  String get equipmentAllAdded => 'You\'ve added every machine on the list.';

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
  String get equipmentSeatedRow => 'Chest-supported row';

  @override
  String get equipmentSeatedRowDetail => 'With a chest pad';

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
  String get equipmentTreadmill => 'Treadmill';

  @override
  String get equipmentTreadmillDetail => 'For the warm-up';

  @override
  String get equipmentBenchPressStation => 'Bench press station';

  @override
  String get equipmentBenchPressStationDetail => 'With fixed bar supports';

  @override
  String get equipmentSitUpBench => 'Decline sit-up bench';

  @override
  String get equipmentSitUpBenchDetail => 'Sloped, with leg rollers';

  @override
  String get equipmentRecognizeTitle => 'How to recognize it';

  @override
  String get equipmentNotThis => 'Not this one';

  @override
  String get equipmentHaveThis => 'I have this';

  @override
  String get equipmentPlaceGym => 'At the gym';

  @override
  String get equipmentPlaceHome => 'At home';

  @override
  String get equipmentPlaceBoth => 'At the gym or at home';

  @override
  String equipmentPlaceDetail(String place, String detail) {
    return '$place · $detail';
  }

  @override
  String equipmentImageOpen(String name) {
    return 'What it looks like: $name';
  }

  @override
  String equipmentImageAlt(String name, String description) {
    return '$name: $description';
  }

  @override
  String get equipmentRecognizeChestPress =>
      'You sit with your back against the pad. The handles are in front of your chest and you push them forward. The weights are in a stack behind you, with a pin to choose from.';

  @override
  String get equipmentImageChestPress =>
      'machine with a seat and back pad, handles in front of the chest and a weight stack behind';

  @override
  String get equipmentRecognizeShoulderPress =>
      'You sit with your back against the pad. The handles are at shoulder height or above and you push them up, overhead. The weights are in a stack behind you, with a pin to choose from.';

  @override
  String get equipmentImageShoulderPress =>
      'machine with a seat and back pad, handles above the shoulders and a weight stack behind';

  @override
  String get equipmentRecognizeLatPulldown =>
      'It has a wide bar on a cable above your head, which you pull down. You sit with your thighs under two rollers that hold you in place. The weights are in a stack, with a pin to choose from.';

  @override
  String get equipmentImageLatPulldown =>
      'machine with a seat, two thigh rollers and a wide bar hanging from a cable above';

  @override
  String get equipmentRecognizeSeatedRow =>
      'It has a sloped pad that supports your chest and two handles that you pull toward you. On a chest press it is the other way around: your back is on the pad and you push.';

  @override
  String get equipmentImageSeatedRow =>
      'sloped frame with chest pads at the top, two handles and weight plates on a low arm';

  @override
  String get equipmentRecognizeCable =>
      'It has two columns, each with a cable and a handle. The pulley slides up and down the column, so you can pull from high, middle or low. Each side has its own weight stack.';

  @override
  String get equipmentImageCable =>
      'two columns joined at the top, each with an adjustable pulley, a handle and a weight stack';

  @override
  String get equipmentRecognizeLegPress =>
      'You sit in a reclined seat with your feet on a large plate. You push the plate up along two angled rails. Weight plates go on its sides.';

  @override
  String get equipmentImageLegPress =>
      'machine with a reclined seat and a foot plate on angled rails, with weight plates on the sides';

  @override
  String get equipmentRecognizeLegExtension =>
      'You sit with your back against the pad. A padded roller rests in front of your shins, above the ankles, and you lift it by straightening your knees.';

  @override
  String get equipmentImageLegExtension =>
      'machine with a seat and back pad, a low roller in front of the shins and a weight stack';

  @override
  String get equipmentRecognizeLegCurl =>
      'You lie face down on a bench. A padded roller rests behind your ankles and you pull it toward your glutes by bending your knees. There is also a seated version, with the roller behind the ankles too.';

  @override
  String get equipmentImageLegCurl =>
      'machine with a bench to lie on, leg rollers at one end and a weight stack';

  @override
  String get equipmentRecognizeBench =>
      'It is a bench with a backrest that moves up and down in several steps. Under the backrest you can see an adjuster with holes or notches. If the backrest does not move, it is a flat bench.';

  @override
  String get equipmentImageBench =>
      'bench with a seat and a raised backrest, with a perforated adjuster underneath';

  @override
  String get equipmentRecognizeFlatBench =>
      'It is a straight, one-piece bench. It has no backrest to raise and no adjuster.';

  @override
  String get equipmentImageFlatBench =>
      'straight one-piece bench on two metal legs';

  @override
  String get equipmentRecognizeDumbbells =>
      'They are weights for one hand each, with heads that do not change. The weight is usually written on them and they come in pairs, on a rack.';

  @override
  String get equipmentImageDumbbells =>
      'two dumbbells with fixed hexagonal heads';

  @override
  String get equipmentRecognizeAdjustableDumbbells =>
      'They are dumbbells whose weight you can change. Some have plates held by a nut at each end, others sit in a cradle and have a selector.';

  @override
  String get equipmentImageAdjustableDumbbells =>
      'two dumbbells with plates held by nuts at the ends';

  @override
  String get equipmentRecognizeStraightBar =>
      'It is a long bar with room for plates at both ends. The part you hold is straight all the way.';

  @override
  String get equipmentImageStraightBar =>
      'long straight bar with a plate at each end';

  @override
  String get equipmentRecognizeEzBar =>
      'It is a shorter bar and the part you hold is bent in a zigzag. Plates go on the ends, as on a straight bar.';

  @override
  String get equipmentImageEzBar =>
      'bar bent in a zigzag in the middle, with a plate at each end';

  @override
  String get equipmentRecognizePowerRack =>
      'It is a tall metal frame with holes in the uprights. It has hooks for the bar, two safety arms and a pull-up bar on top.';

  @override
  String get equipmentImagePowerRack =>
      'tall metal frame with a pull-up bar on top, bar hooks and two safety arms';

  @override
  String get equipmentRecognizeWallCable =>
      'It is a single column fixed to the wall, with one cable up high and one down low. You load the weight yourself: plates on a rod, not a stack with a pin.';

  @override
  String get equipmentImageWallCable =>
      'column fixed to a wall, with a high handle, a low handle and plates on a rod';

  @override
  String get equipmentRecognizeRomanChair =>
      'It is an angled bench with hip pads and rollers that hold your ankles. Your feet rest on a plate and your body is free from the hips up.';

  @override
  String get equipmentImageRomanChair =>
      'angled frame with two hip pads at the top and two ankle rollers at the bottom';

  @override
  String get equipmentRecognizeLegAttachment =>
      'It is a part fixed to the end of a bench, with padded leg rollers. Plates go on a short rod. If it has a weight stack, it is a gym machine, not an attachment.';

  @override
  String get equipmentImageLegAttachment =>
      'bench with an arm at one end that holds leg rollers and a plate on a rod';

  @override
  String get equipmentRecognizeAbWheel =>
      'It is a small wheel with a handle on each side. It has no frame or weights: you roll it on the floor, holding the handles.';

  @override
  String get equipmentImageAbWheel => 'small wheel with a handle on each side';

  @override
  String get equipmentRecognizeBands =>
      'They are rubber bands closed in a loop. They come in different widths: the wider the band, the harder it is to stretch.';

  @override
  String get equipmentImageBands =>
      'four loop-shaped resistance bands of different widths';

  @override
  String get equipmentRecognizeBike =>
      'It has a saddle, pedals and handlebars, like a bicycle, but it stays in place. Some have a heavy wheel at the front, others a seat with a backrest.';

  @override
  String get equipmentImageBike =>
      'stationary bike with a saddle, pedals, handlebars and a large wheel at the front';

  @override
  String get equipmentRecognizeTreadmill =>
      'It has a wide belt that moves under you, rails you can hold and a screen in front. It usually also has a stop button and a safety key on a cord.';

  @override
  String get equipmentImageTreadmill =>
      'wide belt on a low frame, with handrails and a screen in front';

  @override
  String get equipmentRecognizeBenchPressStation =>
      'It is a flat bench joined to two uprights with supports that hold the bar. Unlike a rack, it has no safety arms and no pull-up bar. Add the bar and plates separately, as “Straight bar”.';

  @override
  String get equipmentImageBenchPressStation =>
      'flat bench with two uprights at one end, holding a loaded barbell';

  @override
  String get equipmentRecognizeSitUpBench =>
      'It is a sloped bench with foam rollers at the high end that hold your legs in place. You lie on it with your head at the low end. On a roman chair, the pads are at your hips and your upper body is free.';

  @override
  String get equipmentImageSitUpBench =>
      'sloped bench with two pairs of foam rollers at the high end';

  @override
  String get equipmentPowerRack => 'Rack with pull-up bar';

  @override
  String get equipmentPowerRackDetail => 'With J-hooks and safety arms';

  @override
  String get equipmentWallCable => 'Wall cable pulley';

  @override
  String get equipmentWallCableDetail => 'High and low cable, plate-loaded';

  @override
  String get equipmentRomanChair => '45° roman chair';

  @override
  String get equipmentRomanChairDetail => 'For back extensions';

  @override
  String get equipmentLegAttachment => 'Bench leg attachment';

  @override
  String get equipmentLegAttachmentDetail =>
      'Extensions and curls, plate-loaded';

  @override
  String get equipmentAbWheel => 'Ab wheel';

  @override
  String get equipmentAbWheelDetail => 'For the core';

  @override
  String get equipmentBands => 'Resistance bands';

  @override
  String get equipmentBandsDetail => 'For assisted pull-ups';

  @override
  String get strengthTitle => 'What do you lift now?';

  @override
  String get strengthLead =>
      'The weight you already use and how many reps you do with it, so you keep making progress.';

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
      'For a beginner, 5 or more days raise the risk of fatigue. You can start with 3 and add more later.';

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
  String get sessionExtra => 'Extra workout';

  @override
  String get calendarEventTitle => 'Forma · Workout';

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
      'When you complete every rep two workouts in a row, the weight goes up by 2.5 kg. You just follow the plan.';

  @override
  String planInjuryNote(String areas) {
    return 'We\'ve left out exercises that load your $areas. If the pain persists, see a doctor.';
  }

  @override
  String get planSaveAndStart => 'Save and start';

  @override
  String get photosSavingSecurely => 'Saving securely…';

  @override
  String get photosSaveFailedNotice =>
      'Your starting photos couldn\'t be saved on your phone.';

  @override
  String get debugResetData => 'Reset data (test build)';

  @override
  String get debugSendPhotoNotification => 'Send the photo notification now';

  @override
  String get dataLossNotice =>
      'We couldn\'t read your saved data, so we started from scratch.';

  @override
  String get exerciseChestPressShort => 'Chest press';

  @override
  String get exerciseSeatedCableRowShort => 'Cable row';

  @override
  String get exerciseInclineDumbbellPressShort => 'Incline press';

  @override
  String get exerciseCableChestPressShort => 'Cable chest press';

  @override
  String get exerciseDumbbellFloorPressShort => 'Floor press';

  @override
  String get exerciseMachineShoulderPressShort => 'Shoulder machine';

  @override
  String get exerciseDumbbellLateralRaiseShort => 'Lateral raise';

  @override
  String get exerciseOneArmDumbbellRowShort => 'One-arm row';

  @override
  String get exerciseProneYRaiseShort => 'Prone Y raise';

  @override
  String get exerciseCableFacePullShort => 'Face pull';

  @override
  String get exerciseMachineLatPulldownShort => 'Lat pulldown';

  @override
  String get exerciseCableLatPulldownShort => 'Cable pulldown';

  @override
  String get exerciseLegExtensionShort => 'Leg extension';

  @override
  String get exerciseLegCurlShort => 'Leg curl';

  @override
  String get exerciseDumbbellRomanianDeadliftShort => 'Dumbbell RDL';

  @override
  String get exerciseBarbellRomanianDeadliftShort => 'Barbell RDL';

  @override
  String get exerciseCableTricepsPushdownShort => 'Triceps pushdown';

  @override
  String get exerciseDumbbellKickbackShort => 'Dumbbell kickback';

  @override
  String get exerciseDumbbellCurlShort => 'Dumbbell curl';

  @override
  String get exerciseCableCurlShort => 'Cable curl';

  @override
  String get exerciseHipFlexorStretchShort => 'Hip flexor stretch';

  @override
  String get exerciseHamstringStretchShort => 'Hamstring stretch';

  @override
  String get exerciseBarbellBenchPressShort => 'Bench press';

  @override
  String get exerciseBarbellOverheadPressShort => 'Overhead press';

  @override
  String get exerciseCableKneelingPulldownShort => 'Kneeling pulldown';

  @override
  String get exerciseBandAssistedPullUpShort => 'Assisted pull-up';

  @override
  String get exerciseBarbellHipThrustShort => 'Barbell hip thrust';

  @override
  String get exerciseLegExtensionBenchShort => 'Bench leg extension';

  @override
  String get exerciseLegCurlBenchLyingShort => 'Lying leg curl';

  @override
  String get exerciseCableGluteKickbackShort => 'Glute kickback';

  @override
  String get exerciseEzBarSkullCrusherShort => 'Skull crusher';

  @override
  String get exerciseCableKneelingCrunchShort => 'Cable crunch';

  @override
  String get exerciseAbWheelRolloutKneelingShort => 'Ab wheel rollout';

  @override
  String get exerciseDeclineBenchCrunchShort => 'Decline crunch';

  @override
  String get exerciseDeclineBenchKneeRaiseShort => 'Knee raise';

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
  String get exerciseChairSquat => 'Chair squat';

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
  String get exerciseBarbellBenchPress => 'Barbell bench press';

  @override
  String get exerciseBarbellOverheadPress => 'Barbell overhead press';

  @override
  String get exerciseCableKneelingPulldown => 'Kneeling cable pulldown';

  @override
  String get exerciseBandAssistedPullUp => 'Band-assisted pull-up';

  @override
  String get exerciseBarbellBackSquat => 'Barbell back squat';

  @override
  String get exerciseBarbellHipThrust => 'Barbell hip thrust';

  @override
  String get exerciseBackExtension45 => '45° back extension';

  @override
  String get exerciseLegExtensionBench => 'Bench leg extension';

  @override
  String get exerciseLegCurlBenchLying => 'Lying bench leg curl';

  @override
  String get exerciseCableGluteKickback => 'Cable glute kickback';

  @override
  String get exerciseEzBarSkullCrusher => 'EZ-bar skull crusher';

  @override
  String get exerciseCableKneelingCrunch => 'Kneeling cable crunch';

  @override
  String get exerciseAbWheelRolloutKneeling => 'Kneeling ab wheel rollout';

  @override
  String get exerciseDeclineBenchCrunch => 'Decline bench crunch';

  @override
  String get exerciseDeclineBenchKneeRaise => 'Decline bench knee raise';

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
      'On the leg press, don\'t lock your knees at the top. Better to go lighter and use the full range of motion.';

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
  String todayPhotosWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days · only you can see them',
      one: 'Tomorrow · only you can see them',
      zero: 'Today · only you can see them',
    );
    return '$_temp0';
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

  @override
  String exerciseIndex(String index, String total) {
    return '$index / $total';
  }

  @override
  String exerciseEyebrow(String muscle, String gear, String position) {
    return '$muscle · $gear · $position';
  }

  @override
  String get exercisePrimary => 'Main';

  @override
  String get exerciseSecondary => 'Secondary';

  @override
  String exerciseRest(int seconds) {
    return 'rest $seconds s';
  }

  @override
  String get exerciseMistakeLabel => 'Common mistake:';

  @override
  String get exerciseStartSet => 'Start the set';

  @override
  String get exerciseStepsLabel => 'Steps';

  @override
  String get playerDoseCaptionHold => 'Sets × seconds';

  @override
  String playerSilhouetteDescription(String muscles) {
    return 'Silhouette with the muscles worked highlighted: $muscles.';
  }

  @override
  String playerClipDescription(String muscles) {
    return 'Looping clip showing the movement. Muscles worked: $muscles.';
  }

  @override
  String get positionStanding => 'standing';

  @override
  String get positionSeated => 'seated';

  @override
  String get positionLying => 'lying down';

  @override
  String get positionFaceDown => 'face down';

  @override
  String get positionPlank => 'in a plank';

  @override
  String get positionSide => 'on your side';

  @override
  String get positionAllFours => 'on all fours';

  @override
  String get positionKneeling => 'kneeling';

  @override
  String get positionBenchSupported => 'supported on a bench';

  @override
  String get positionHandSupported => 'one hand supported';

  @override
  String get positionBentOver => 'bent over';

  @override
  String get positionOnKnees => 'on your knees';

  @override
  String get positionHanging => 'hanging';

  @override
  String get muscleShoulders => 'shoulders (deltoids)';

  @override
  String get muscleChest => 'chest';

  @override
  String get muscleBiceps => 'biceps';

  @override
  String get muscleTriceps => 'triceps';

  @override
  String get muscleForearms => 'forearms';

  @override
  String get muscleAbs => 'abs';

  @override
  String get muscleUpperBack => 'upper back';

  @override
  String get muscleLowerBack => 'lower back';

  @override
  String get muscleGlutes => 'glutes';

  @override
  String get muscleHips => 'hips';

  @override
  String get muscleQuads => 'quads';

  @override
  String get muscleHamstrings => 'hamstrings';

  @override
  String get muscleCalves => 'calves';

  @override
  String get cueExhaleOnPush => 'Breathe out\nas you push';

  @override
  String get cueControlDown => 'Lower with\ncontrol';

  @override
  String get cueShoulderBladesBack => 'Squeeze your\nshoulder blades';

  @override
  String get cueChestUp => 'Chest\nup';

  @override
  String get cueBackStraight => 'Back\nstraight';

  @override
  String get cueCoreTight => 'Brace your\ncore';

  @override
  String get cueKneesOverToes => 'Knees in line\nwith toes';

  @override
  String get cueHipsBack => 'Hips\nback';

  @override
  String get cueSqueezeGlutes => 'Squeeze your\nglutes';

  @override
  String get cueElbowsStill => 'Elbows\nstill';

  @override
  String get cuePullElbows => 'Pull with\nyour elbows';

  @override
  String get cueShouldersDown => 'Shoulders\ndown';

  @override
  String get cueBreatheSteady => 'Keep\nbreathing';

  @override
  String get cueHipsLevel => 'Hips\nin line';

  @override
  String get cueSlowAndSmooth => 'Slow and\nsmooth';

  @override
  String get cueHeelsDown => 'Heels\ndown';

  @override
  String get cuePauseAtTop => 'Short pause\nat the top';

  @override
  String get cueLowerBackDown => 'Lower back\non the floor';

  @override
  String get cueStretchNoPain => 'Stretch\nwithout pain';

  @override
  String get guideMachineChestPressStep1 =>
      'Adjust the seat so the handles line up with your chest.';

  @override
  String get guideMachineChestPressStep2 =>
      'Press the handles forward in one second without locking your elbows.';

  @override
  String get guideMachineChestPressStep3 =>
      'Return with control over 2 seconds until you feel a light stretch in your chest.';

  @override
  String get guideMachineChestPressMistake =>
      'you shrug your shoulders up. Keep them down, against the backrest.';

  @override
  String get guideDumbbellBenchPressStep1 =>
      'Lie on the bench with your feet flat and the dumbbells above your chest.';

  @override
  String get guideDumbbellBenchPressStep2 =>
      'Lower with control until your elbows are slightly below the bench.';

  @override
  String get guideDumbbellBenchPressStep3 =>
      'Press back up, bringing the dumbbells slightly toward each other.';

  @override
  String get guideDumbbellBenchPressMistake =>
      'you flare your elbows out to 90°. Keep them at about 45°.';

  @override
  String get guideInclineDumbbellPressStep1 =>
      'Set the bench to 30–45° and keep your back and head supported.';

  @override
  String get guideInclineDumbbellPressStep2 =>
      'Press the dumbbells up over your shoulders without knocking them together.';

  @override
  String get guideInclineDumbbellPressStep3 =>
      'Lower with control to your upper chest.';

  @override
  String get guideInclineDumbbellPressMistake =>
      'you lift your hips off the bench. Keep them down and your feet planted.';

  @override
  String get guideCableChestPressStep1 =>
      'Stand with your back to the machine, one foot forward, handles at your chest.';

  @override
  String get guideCableChestPressStep2 =>
      'Press forward until your arms are almost straight, without locking your elbows.';

  @override
  String get guideCableChestPressStep3 =>
      'Return with control, hands at chest level.';

  @override
  String get guideCableChestPressMistake =>
      'you lean far forward. Stand tall with your core braced.';

  @override
  String get guideDumbbellFloorPressStep1 =>
      'Lie on your back with your knees bent and the dumbbells above your chest.';

  @override
  String get guideDumbbellFloorPressStep2 =>
      'Lower until your upper arms lightly touch the floor.';

  @override
  String get guideDumbbellFloorPressStep3 =>
      'Press back up without locking your elbows.';

  @override
  String get guideDumbbellFloorPressMistake =>
      'you let your arms drop onto the floor. Lower slowly and touch it lightly.';

  @override
  String get guidePushUpStep1 =>
      'Place your hands slightly wider than your shoulders; your knees can stay on the floor.';

  @override
  String get guidePushUpStep2 =>
      'Lower your chest toward the floor with your body in a straight line.';

  @override
  String get guidePushUpStep3 => 'Push back up as you breathe out.';

  @override
  String get guidePushUpMistake =>
      'you let your hips sag. Brace your core and glutes.';

  @override
  String get guideCableFlyStep1 =>
      'Hold the handles with slightly bent elbows and step forward.';

  @override
  String get guideCableFlyStep2 =>
      'Bring your hands together in front of your chest, as if hugging a tree.';

  @override
  String get guideCableFlyStep3 =>
      'Return with control until you feel a light stretch in your chest.';

  @override
  String get guideCableFlyMistake =>
      'you bend and straighten your elbows. Keep the same angle throughout.';

  @override
  String get guideMachineShoulderPressStep1 =>
      'Adjust the seat so the handles are at shoulder height.';

  @override
  String get guideMachineShoulderPressStep2 =>
      'Press up until your arms are almost straight.';

  @override
  String get guideMachineShoulderPressStep3 =>
      'Lower with control to ear level.';

  @override
  String get guideMachineShoulderPressMistake =>
      'you come off the backrest and arch your back. Keep your back against it.';

  @override
  String get guideDumbbellShoulderPressStep1 =>
      'Hold the dumbbells at ear level, elbows under your wrists.';

  @override
  String get guideDumbbellShoulderPressStep2 =>
      'Press overhead in one second until your arms are almost vertical.';

  @override
  String get guideDumbbellShoulderPressStep3 =>
      'Lower with control over 2 seconds, down to 90° at the elbow.';

  @override
  String get guideDumbbellShoulderPressMistake =>
      'you arch your back. Brace your core.';

  @override
  String get guideDumbbellLateralRaiseStep1 =>
      'Stand tall with the dumbbells at your sides and your elbows slightly bent.';

  @override
  String get guideDumbbellLateralRaiseStep2 =>
      'Raise your arms out to the sides up to shoulder height.';

  @override
  String get guideDumbbellLateralRaiseStep3 =>
      'Lower slowly without letting the dumbbells drop.';

  @override
  String get guideDumbbellLateralRaiseMistake =>
      'you swing your body to lift the weight. Choose lighter dumbbells.';

  @override
  String get guideSeatedCableRowStep1 =>
      'Sit tall with your knees slightly bent and your arms extended in front.';

  @override
  String get guideSeatedCableRowStep2 =>
      'Pull the handle to your stomach, squeezing your shoulder blades together.';

  @override
  String get guideSeatedCableRowStep3 =>
      'Return with control to straight arms without leaning forward.';

  @override
  String get guideSeatedCableRowMistake =>
      'you lean back to pull. Move only your arms and shoulder blades.';

  @override
  String get guideMachineRowStep1 =>
      'Adjust the chest pad so you can reach the handles with straight arms.';

  @override
  String get guideMachineRowStep2 =>
      'Pull the handles toward you, driving your elbows past your sides.';

  @override
  String get guideMachineRowStep3 =>
      'Return with control, letting your shoulder blades spread apart.';

  @override
  String get guideMachineRowMistake =>
      'you shrug your shoulders up. Keep them down as you pull.';

  @override
  String get guideOneArmDumbbellRowStep1 =>
      'Support one hand on the bench, a sturdy chair or your knee, with a flat back.';

  @override
  String get guideOneArmDumbbellRowStep2 =>
      'Pull the dumbbell toward your hip, elbow close to your body.';

  @override
  String get guideOneArmDumbbellRowStep3 =>
      'Lower with control to a straight arm. Switch arms.';

  @override
  String get guideOneArmDumbbellRowMistake =>
      'you twist your torso to lift the dumbbell. Keep your shoulders parallel to the floor.';

  @override
  String get guideBarbellRowStep1 =>
      'Hinge at the hips with a flat back and slightly bent knees.';

  @override
  String get guideBarbellRowStep2 => 'Pull the bar to your lower stomach.';

  @override
  String get guideBarbellRowStep3 => 'Lower with control to straight arms.';

  @override
  String get guideBarbellRowMistake =>
      'you round your back. Keep your chest up and use less weight.';

  @override
  String get guideProneYRaiseStep1 =>
      'Lie face down with your arms extended overhead in a Y shape.';

  @override
  String get guideProneYRaiseStep2 =>
      'Lift your arms off the floor, squeezing your shoulder blades.';

  @override
  String get guideProneYRaiseStep3 => 'Lower slowly back down.';

  @override
  String get guideProneYRaiseMistake =>
      'you lift your head and crane your neck. Look down at the floor.';

  @override
  String get guideCableFacePullStep1 =>
      'Hold the rope with the pulley set at face height.';

  @override
  String get guideCableFacePullStep2 =>
      'Pull the rope toward your face, spreading your hands and keeping your elbows high.';

  @override
  String get guideCableFacePullStep3 => 'Return with control to straight arms.';

  @override
  String get guideCableFacePullMistake =>
      'you lean back to pull. Stand tall and move only your arms.';

  @override
  String get guideMachineLatPulldownStep1 =>
      'Lock your knees under the pad and grip the bar slightly wider than your shoulders.';

  @override
  String get guideMachineLatPulldownStep2 =>
      'Pull the bar to your upper chest, driving your elbows down.';

  @override
  String get guideMachineLatPulldownStep3 =>
      'Return with control to straight arms.';

  @override
  String get guideMachineLatPulldownMistake =>
      'you pull the bar behind your neck. Always pull it in front of your head.';

  @override
  String get guideCableLatPulldownStep1 =>
      'Sit under the high pulley and grip the bar slightly wider than your shoulders.';

  @override
  String get guideCableLatPulldownStep2 =>
      'Pull the bar to your upper chest, keeping your chest up.';

  @override
  String get guideCableLatPulldownStep3 =>
      'Return with control, letting your arms straighten.';

  @override
  String get guideCableLatPulldownMistake =>
      'you lean far back. Lean back only slightly.';

  @override
  String get guideLegPressStep1 =>
      'Place your feet shoulder-width apart on the platform, back against the pad.';

  @override
  String get guideLegPressStep2 =>
      'Push the platform until your legs are almost straight, without locking your knees.';

  @override
  String get guideLegPressStep3 =>
      'Lower with control as far as you can without lifting your hips off the seat.';

  @override
  String get guideLegPressMistake =>
      'you let your knees cave in. Keep them in line with your toes.';

  @override
  String get guideGobletSquatStep1 =>
      'Hold a dumbbell upright at your chest, feet slightly wider than your shoulders.';

  @override
  String get guideGobletSquatStep2 =>
      'Lower as if sitting down, keeping your chest up.';

  @override
  String get guideGobletSquatStep3 =>
      'Stand back up, pushing through your whole foot.';

  @override
  String get guideGobletSquatMistake =>
      'you lift your heels off the floor. Keep your weight across your whole foot.';

  @override
  String get guideChairSquatStep1 =>
      'Stand in front of a sturdy chair, feet shoulder-width apart.';

  @override
  String get guideChairSquatStep2 =>
      'Lower with control until you lightly touch the chair.';

  @override
  String get guideChairSquatStep3 =>
      'Stand up without pushing off with your hands.';

  @override
  String get guideChairSquatMistake =>
      'you drop onto the chair. Lower slowly until you just touch it.';

  @override
  String get guideDumbbellLungeStep1 =>
      'Hold a dumbbell in each hand and take a long step forward.';

  @override
  String get guideDumbbellLungeStep2 =>
      'Lower until both knees are bent to about 90°.';

  @override
  String get guideDumbbellLungeStep3 =>
      'Push through your front foot to come back. Switch legs.';

  @override
  String get guideDumbbellLungeMistake =>
      'your front knee travels far past your toes. Take a longer step.';

  @override
  String get guideBodyweightLungeStep1 =>
      'Stand tall, hands on your hips, and take a long step forward.';

  @override
  String get guideBodyweightLungeStep2 =>
      'Lower until your back knee comes close to the floor.';

  @override
  String get guideBodyweightLungeStep3 =>
      'Push through your front foot to come back. Switch legs.';

  @override
  String get guideBodyweightLungeMistake =>
      'you lean forward. Keep your torso upright.';

  @override
  String get guideLegExtensionStep1 =>
      'Adjust the machine so the pad rests on your ankles.';

  @override
  String get guideLegExtensionStep2 =>
      'Straighten your legs in one second until they are almost straight.';

  @override
  String get guideLegExtensionStep3 => 'Lower with control over 2 seconds.';

  @override
  String get guideLegExtensionMistake =>
      'you swing the weight up. Move slowly, with a short pause at the top.';

  @override
  String get guideLegCurlStep1 =>
      'Adjust the machine so the pad sits just above your heels.';

  @override
  String get guideLegCurlStep2 =>
      'Bend your knees, pulling the pad toward your glutes.';

  @override
  String get guideLegCurlStep3 =>
      'Return with control until your legs are almost straight.';

  @override
  String get guideLegCurlMistake =>
      'you lift your hips off the machine. Keep them pressed into the pad.';

  @override
  String get guideDumbbellRomanianDeadliftStep1 =>
      'Hold the dumbbells in front of your thighs, knees slightly bent.';

  @override
  String get guideDumbbellRomanianDeadliftStep2 =>
      'Push your hips back and lower the dumbbells along your legs with a flat back.';

  @override
  String get guideDumbbellRomanianDeadliftStep3 =>
      'Stand up by squeezing your glutes until you are upright.';

  @override
  String get guideDumbbellRomanianDeadliftMistake =>
      'you round your back to go lower. Only go as low as your back stays flat.';

  @override
  String get guideBarbellRomanianDeadliftStep1 =>
      'Hold the bar in front of your thighs, hands shoulder-width apart.';

  @override
  String get guideBarbellRomanianDeadliftStep2 =>
      'Push your hips back and slide the bar down your legs with a flat back.';

  @override
  String get guideBarbellRomanianDeadliftStep3 =>
      'Stand up by squeezing your glutes until you are upright.';

  @override
  String get guideBarbellRomanianDeadliftMistake =>
      'you let the bar drift away from your legs. Keep it close the whole time.';

  @override
  String get guideGluteBridgeStep1 =>
      'Lie on your back with your knees bent and your feet flat on the floor.';

  @override
  String get guideGluteBridgeStep2 =>
      'Lift your hips by squeezing your glutes until your body forms a line from shoulders to knees.';

  @override
  String get guideGluteBridgeStep3 => 'Lower slowly back down.';

  @override
  String get guideGluteBridgeMistake =>
      'you arch your lower back at the top. Stop when your body is in a straight line.';

  @override
  String get guideCalfRaiseStep1 =>
      'Stand tall with your feet hip-width apart; you can hold a wall for balance.';

  @override
  String get guideCalfRaiseStep2 => 'Rise onto your toes as high as you can.';

  @override
  String get guideCalfRaiseStep3 => 'Lower your heels slowly back down.';

  @override
  String get guideCalfRaiseMistake =>
      'you bounce instead of lifting. Move slowly, with a short pause at the top.';

  @override
  String get guideCableTricepsPushdownStep1 =>
      'Hold the handle with your elbows at your sides.';

  @override
  String get guideCableTricepsPushdownStep2 =>
      'Push down until your arms are straight.';

  @override
  String get guideCableTricepsPushdownStep3 =>
      'Return with control without moving your elbows.';

  @override
  String get guideCableTricepsPushdownMistake =>
      'you let your elbows drift forward. Keep them pinned to your sides.';

  @override
  String get guideDumbbellKickbackStep1 =>
      'Support one hand on the bench, a sturdy chair or your knee, and hold the working arm close to your body, elbow bent.';

  @override
  String get guideDumbbellKickbackStep2 =>
      'Extend your arm back until it is straight.';

  @override
  String get guideDumbbellKickbackStep3 =>
      'Return slowly, moving only your forearm. Switch arms.';

  @override
  String get guideDumbbellKickbackMistake =>
      'you swing your arm. Keep your upper arm still.';

  @override
  String get guideDumbbellCurlStep1 =>
      'Stand tall with the dumbbells at your sides, palms facing forward.';

  @override
  String get guideDumbbellCurlStep2 =>
      'Bend your elbows and curl the dumbbells toward your shoulders.';

  @override
  String get guideDumbbellCurlStep3 => 'Lower slowly to straight arms.';

  @override
  String get guideDumbbellCurlMistake =>
      'you swing your body to lift. Keep your elbows at your sides.';

  @override
  String get guideCableCurlStep1 => 'Grip the bar on the low pulley, palms up.';

  @override
  String get guideCableCurlStep2 =>
      'Bend your elbows and bring the bar toward your chest.';

  @override
  String get guideCableCurlStep3 => 'Lower slowly without moving your elbows.';

  @override
  String get guideCableCurlMistake =>
      'you let your elbows move forward. Keep them at your sides.';

  @override
  String get guideBarbellCurlStep1 =>
      'Grip the bar shoulder-width apart, palms up; on an EZ bar, use the angled sections.';

  @override
  String get guideBarbellCurlStep2 =>
      'Bend your elbows and curl the bar toward your chest.';

  @override
  String get guideBarbellCurlStep3 => 'Lower slowly to straight arms.';

  @override
  String get guideBarbellCurlMistake =>
      'you lean back to lift. Stand tall and use less weight.';

  @override
  String get guidePlankStep1 =>
      'Rest on your forearms with your elbows under your shoulders.';

  @override
  String get guidePlankStep2 =>
      'Extend your legs and hold your body in a straight line from head to heels.';

  @override
  String get guidePlankStep3 =>
      'Breathe steadily; stop when you can no longer hold the position.';

  @override
  String get guidePlankMistake =>
      'you let your hips sag. Brace your core and glutes.';

  @override
  String get guideDeadBugStep1 =>
      'Lie on your back with your arms up and your knees bent at 90°.';

  @override
  String get guideDeadBugStep2 =>
      'Slowly extend one arm and the opposite leg toward the floor.';

  @override
  String get guideDeadBugStep3 => 'Come back and switch sides.';

  @override
  String get guideDeadBugMistake =>
      'your lower back lifts off the floor. Keep it pressed down throughout.';

  @override
  String get guideSidePlankStep1 =>
      'Lie on your side, propped on your forearm, elbow under your shoulder.';

  @override
  String get guideSidePlankStep2 =>
      'Lift your hips until your body is in a straight line.';

  @override
  String get guideSidePlankStep3 => 'Hold the position, then switch sides.';

  @override
  String get guideSidePlankMistake =>
      'you let your hip drop. Push it gently upward.';

  @override
  String get guideCatCowStep1 =>
      'Get on all fours with your hands under your shoulders and your knees under your hips.';

  @override
  String get guideCatCowStep2 =>
      'Round your back toward the ceiling as you breathe out.';

  @override
  String get guideCatCowStep3 =>
      'Let your belly drop and look up as you breathe in.';

  @override
  String get guideCatCowMistake =>
      'you rush. Move slowly, in time with your breath.';

  @override
  String get guideHipFlexorStretchStep1 =>
      'Kneel on one knee with the other foot in front.';

  @override
  String get guideHipFlexorStretchStep2 =>
      'Gently push your hips forward until you feel a stretch at the front of your back thigh.';

  @override
  String get guideHipFlexorStretchStep3 =>
      'Hold and breathe, then switch legs.';

  @override
  String get guideHipFlexorStretchMistake =>
      'you arch your lower back. Squeeze the glute of your back leg.';

  @override
  String get guideThoracicRotationStep1 =>
      'Get on all fours and place one hand behind your head.';

  @override
  String get guideThoracicRotationStep2 =>
      'Rotate your elbow toward the ceiling, following it with your eyes.';

  @override
  String get guideThoracicRotationStep3 =>
      'Come back slowly, then switch sides.';

  @override
  String get guideThoracicRotationMistake =>
      'you move your hips with your shoulders. Keep your hips still.';

  @override
  String get guideHamstringStretchStep1 =>
      'Sit on the floor with one leg straight and the other bent.';

  @override
  String get guideHamstringStretchStep2 =>
      'Hinge at the hips toward your straight leg, keeping your back flat.';

  @override
  String get guideHamstringStretchStep3 =>
      'Hold without forcing it, then switch legs.';

  @override
  String get guideHamstringStretchMistake =>
      'you round your back to reach your toes. Lean only as far as your back stays flat.';

  @override
  String get guideBarbellBenchPressStep1 =>
      'Lie on the bench with your eyes under the bar and your feet on the floor; grip the bar slightly wider than your shoulders.';

  @override
  String get guideBarbellBenchPressStep2 =>
      'Lower the bar with control until it lightly touches your chest, elbows slightly tucked.';

  @override
  String get guideBarbellBenchPressStep3 =>
      'Press the bar up as you breathe out, to straight arms. With heavy weights, train with someone next to you.';

  @override
  String get guideBarbellBenchPressMistake =>
      'you flare your elbows out in line with your shoulders. Keep them slightly tucked.';

  @override
  String get guideBarbellOverheadPressStep1 =>
      'Hold the bar on your shoulders, hands slightly wider than your shoulders, feet hip-width apart.';

  @override
  String get guideBarbellOverheadPressStep2 =>
      'Brace your core and glutes, then press the bar straight up, moving your head slightly back.';

  @override
  String get guideBarbellOverheadPressStep3 =>
      'Lower the bar with control back to your shoulders.';

  @override
  String get guideBarbellOverheadPressMistake =>
      'you arch your back to press. Brace your core and glutes.';

  @override
  String get guideCableKneelingPulldownStep1 =>
      'Kneel facing the high pulley and hold the handles with straight arms.';

  @override
  String get guideCableKneelingPulldownStep2 =>
      'Pull your elbows down toward your ribs, chest up.';

  @override
  String get guideCableKneelingPulldownStep3 =>
      'Let the handles rise with control to straight arms.';

  @override
  String get guideCableKneelingPulldownMistake =>
      'you pull with your whole body, leaning back. Keep your torso still.';

  @override
  String get guideBandAssistedPullUpStep1 =>
      'Loop the band over the bar and place one knee or foot in it; grip the bar slightly wider than your shoulders.';

  @override
  String get guideBandAssistedPullUpStep2 =>
      'Pull your elbows down until your chin is above the bar.';

  @override
  String get guideBandAssistedPullUpStep3 => 'Lower slowly to straight arms.';

  @override
  String get guideBandAssistedPullUpMistake =>
      'you swing to get up. Start each rep from straight arms, without momentum.';

  @override
  String get guideBarbellBackSquatStep1 =>
      'Rest the bar on your upper back, step out of the hooks and set your feet shoulder-width apart.';

  @override
  String get guideBarbellBackSquatStep2 =>
      'Sit down and back with your chest up and your knees tracking over your toes.';

  @override
  String get guideBarbellBackSquatStep3 =>
      'Stand up by pushing through your feet until you are upright.';

  @override
  String get guideBarbellBackSquatMistake =>
      'your lower back rounds. Go only as deep as your back stays flat.';

  @override
  String get guideBarbellHipThrustStep1 =>
      'Rest your upper back on the edge of the bench, with the bar across your hips and your feet on the floor.';

  @override
  String get guideBarbellHipThrustStep2 =>
      'Lift your hips by squeezing your glutes until your body is straight from shoulders to knees.';

  @override
  String get guideBarbellHipThrustStep3 => 'Lower with control.';

  @override
  String get guideBarbellHipThrustMistake =>
      'you arch your lower back at the top. Look forward and lift with your glutes.';

  @override
  String get guideBackExtension45Step1 =>
      'Lock your ankles under the pads, with the edge of the cushion just below your hips.';

  @override
  String get guideBackExtension45Step2 =>
      'Lower your torso from the hips with a flat back.';

  @override
  String get guideBackExtension45Step3 =>
      'Rise by squeezing your glutes until your body is in a straight line.';

  @override
  String get guideBackExtension45Mistake =>
      'you go past straight, arching your back. Stop when your body is in line.';

  @override
  String get guideLegExtensionBenchStep1 =>
      'Sit on the bench with your ankles under the lower roller of the attachment.';

  @override
  String get guideLegExtensionBenchStep2 =>
      'Straighten your legs, with a short pause at the top.';

  @override
  String get guideLegExtensionBenchStep3 => 'Lower with control.';

  @override
  String get guideLegExtensionBenchMistake =>
      'you let the weight drop. Lower slowly, over 2 seconds.';

  @override
  String get guideLegCurlBenchLyingStep1 =>
      'Lie face down on the bench with the roller just above your heels.';

  @override
  String get guideLegCurlBenchLyingStep2 =>
      'Bend your knees and bring the roller toward your glutes, hips pressed into the bench.';

  @override
  String get guideLegCurlBenchLyingStep3 =>
      'Straighten your legs with control.';

  @override
  String get guideLegCurlBenchLyingMistake =>
      'you lift your hips off the bench. Keep them down and use less weight.';

  @override
  String get guideCableGluteKickbackStep1 =>
      'Attach the ankle strap to the low cable and hold the frame with your hands.';

  @override
  String get guideCableGluteKickbackStep2 =>
      'Push your leg back by squeezing your glute, with a flat back.';

  @override
  String get guideCableGluteKickbackStep3 =>
      'Return with control, then switch legs.';

  @override
  String get guideCableGluteKickbackMistake =>
      'you arch your back to lift the leg higher. Move only at the hip.';

  @override
  String get guideEzBarSkullCrusherStep1 =>
      'Lying on the bench, hold the EZ bar over your chest with straight arms.';

  @override
  String get guideEzBarSkullCrusherStep2 =>
      'Bend only your elbows and lower the bar toward your forehead.';

  @override
  String get guideEzBarSkullCrusherStep3 =>
      'Straighten your arms again, elbows still.';

  @override
  String get guideEzBarSkullCrusherMistake =>
      'you let your elbows flare out. Keep them pointing up, shoulder-width apart.';

  @override
  String get guideCableKneelingCrunchStep1 =>
      'Kneel facing the high pulley and hold the rope beside your head.';

  @override
  String get guideCableKneelingCrunchStep2 =>
      'Curl your torso down, bringing your ribs toward your pelvis.';

  @override
  String get guideCableKneelingCrunchStep3 =>
      'Return slowly without letting the weight pull you up.';

  @override
  String get guideCableKneelingCrunchMistake =>
      'you pull with your arms and sit back on your heels. Keep your hands by your head and curl only your spine.';

  @override
  String get guideAbWheelRolloutKneelingStep1 =>
      'Kneel and hold the wheel under your shoulders.';

  @override
  String get guideAbWheelRolloutKneelingStep2 =>
      'Roll the wheel forward only as far as you can keep your back flat and your core tight.';

  @override
  String get guideAbWheelRolloutKneelingStep3 =>
      'Pull the wheel back toward your knees using your core.';

  @override
  String get guideAbWheelRolloutKneelingMistake =>
      'your lower back sags toward the floor. Roll out less far.';

  @override
  String get guideDeclineBenchCrunchStep1 =>
      'Set the bench to a small angle, hook your legs under the rollers and lie back with your hands on your chest.';

  @override
  String get guideDeclineBenchCrunchStep2 =>
      'Lift your shoulders and upper back as you breathe out, as if bringing your ribs toward your pelvis.';

  @override
  String get guideDeclineBenchCrunchStep3 =>
      'Lower slowly until your shoulder blades touch the bench; after the last rep, get up slowly.';

  @override
  String get guideDeclineBenchCrunchMistake =>
      'you pull on your neck or swing yourself up. Keep your hands on your chest and move slowly.';

  @override
  String get guideDeclineBenchKneeRaiseStep1 =>
      'Set the bench to a small angle, lie on your back with your head at the high end and hold on to the rollers.';

  @override
  String get guideDeclineBenchKneeRaiseStep2 =>
      'Bring your knees toward your chest as you breathe out, until your hips lift slightly off the bench.';

  @override
  String get guideDeclineBenchKneeRaiseStep3 =>
      'Lower your legs slowly, only as far as you can keep your lower back on the bench.';

  @override
  String get guideDeclineBenchKneeRaiseMistake =>
      'you let your legs drop and arch your back. Lower them less and more slowly.';

  @override
  String get workoutClose => 'Close the workout';

  @override
  String workoutProgress(String session, int index, int total) {
    return '$session · exercise $index of $total';
  }

  @override
  String workoutWarmupProgress(String session) {
    return '$session · warm-up';
  }

  @override
  String workoutElapsedLabel(String time) {
    return 'Workout time: $time';
  }

  @override
  String workoutSetOf(int set, int total) {
    return 'Set $set of $total';
  }

  @override
  String get workoutTestSet => 'Test set';

  @override
  String get workoutExerciseDone => 'Exercise done';

  @override
  String get workoutWeightPerHand => 'Weight per hand';

  @override
  String get workoutSecondsLabel => 'Seconds';

  @override
  String get secondsDecrease => 'Fewer seconds';

  @override
  String get secondsIncrease => 'More seconds';

  @override
  String workoutSetRow(int set) {
    return 'Set $set';
  }

  @override
  String workoutSetRepsWeight(int reps, double kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '$reps × $kgString kg';
  }

  @override
  String workoutSetStateDone(String set, String value) {
    return '$set, done: $value';
  }

  @override
  String workoutSetStateCurrent(String set, String value) {
    return '$set, now: $value';
  }

  @override
  String workoutSetStateNext(String set, String value) {
    return '$set, next: $value';
  }

  @override
  String workoutHintIncrease(String last, String target) {
    return 'Last time: $last. Today we go up to $target.';
  }

  @override
  String workoutHintKeep(String last, String target) {
    return 'Last time: $last. Today we stay at $target.';
  }

  @override
  String get workoutHintFirst => 'First time: learn the movement, no rush.';

  @override
  String get workoutWarmupSet => 'Warm-up set';

  @override
  String workoutHintWarmupSet(String work) {
    return 'A light set before $work. It doesn\'t count toward sets or records.';
  }

  @override
  String get workoutHintTest =>
      'Do as many reps as you can with good form and stop 1–2 reps before you can\'t do another.';

  @override
  String workoutHintFromTest(String target) {
    return 'From your test set: today you work with $target.';
  }

  @override
  String get workoutRest => 'Rest';

  @override
  String workoutRestLabel(String time) {
    return 'Rest, $time left';
  }

  @override
  String get workoutNextExercise => 'Next exercise';

  @override
  String get workoutWarmupTitle => 'Warm-up';

  @override
  String get workoutWarmupTimeLeft => 'Time left';

  @override
  String get workoutWarmupDone => 'I\'m warmed up';

  @override
  String get workoutWarmupSkip => 'Skip';

  @override
  String get warmupBike => '3 minutes on the bike, at an easy pace.';

  @override
  String get warmupTreadmill =>
      '3 minutes of brisk walking on the treadmill, no running.';

  @override
  String get warmupHighKnees =>
      '3 minutes of marching in place with high knees, at an easy pace.';

  @override
  String get warmupSideSteps =>
      '3 minutes of side steps with your arms up, at an easy pace.';

  @override
  String get warmupEasyMarch =>
      '3 minutes of marching in place, at an easy pace.';

  @override
  String warmupSheetSubtitle(String profile) {
    return 'Warm-up cardio, with equipment from your $profile profile or without any.';
  }

  @override
  String get warmupChoose => 'Use this option';

  @override
  String get warmupBikeName => 'Exercise bike';

  @override
  String get warmupBikeStep1 =>
      'Set the saddle so your knee stays slightly bent when the pedal is down.';

  @override
  String get warmupBikeStep2 => 'Pedal smoothly, with low resistance.';

  @override
  String get warmupBikeStep3 => 'Keep a pace at which you can talk.';

  @override
  String get warmupBikeMistake =>
      'you start with high resistance. Begin easy, so you warm up gradually.';

  @override
  String get warmupTreadmillName => 'Brisk treadmill walk';

  @override
  String get warmupTreadmillStep1 =>
      'Clip the safety key to your clothes and start the belt at its lowest speed, with no incline.';

  @override
  String get warmupTreadmillStep2 =>
      'Raise the speed gradually to a brisk walk at which you can still talk.';

  @override
  String get warmupTreadmillStep3 =>
      'At the end, lower the speed gradually and step off only once the belt has stopped.';

  @override
  String get warmupTreadmillMistake =>
      'you hold on to the handrails the whole time. If you need them, slow down.';

  @override
  String get warmupHighKneesName => 'March in place, high knees';

  @override
  String get warmupHighKneesStep1 => 'Stand tall, feet hip-width apart.';

  @override
  String get warmupHighKneesStep2 =>
      'Lift one knee at a time, no higher than your hip.';

  @override
  String get warmupHighKneesStep3 =>
      'Put your foot down softly and swing your arms as when walking.';

  @override
  String get warmupHighKneesMistake =>
      'you lean back to lift the knee higher. Stand tall and lift it only as far as you can.';

  @override
  String get warmupSideStepsName => 'Side steps, arms up';

  @override
  String get warmupSideStepsStep1 => 'Stand tall, knees slightly bent.';

  @override
  String get warmupSideStepsStep2 =>
      'Step to the side and bring the other foot in, then go back the other way.';

  @override
  String get warmupSideStepsStep3 =>
      'With each step raise your arms out to the sides and up, then lower them.';

  @override
  String get warmupSideStepsMistake =>
      'you shrug your shoulders toward your ears. Keep them down and raise your arms only as far as is comfortable.';

  @override
  String get warmupEasyMarchName => 'March in place';

  @override
  String get warmupEasyMarchStep1 => 'Stand tall, arms by your sides.';

  @override
  String get warmupEasyMarchStep2 =>
      'March in place with small steps, lifting your feet just a little.';

  @override
  String get warmupEasyMarchStep3 => 'Keep a pace at which you can talk.';

  @override
  String get warmupEasyMarchMistake => 'you stomp. Put your foot down softly.';

  @override
  String get warmupShoulders =>
      'Shoulder and arm circles, 10 in each direction.';

  @override
  String get warmupSquats => '10 easy squats, no weight.';

  @override
  String get warmupHips => '10 hip circles, slow and controlled.';

  @override
  String get replaceScopeNextTime => 'Next time only';

  @override
  String get replaceNone =>
      'No other option for these muscles with your equipment.';

  @override
  String get replaceOptionsLabel => 'Options';

  @override
  String replaceOptionDetail(String gear, String load) {
    return '$gear · $load';
  }

  @override
  String replaceMuscles(String primary, String secondary) {
    return '$primary · $secondary';
  }

  @override
  String get summaryTitle => 'Workout complete';

  @override
  String summaryEyebrow(String session, String date) {
    return '$session · $date';
  }

  @override
  String get summaryMinutesSuffix => ' min';

  @override
  String get summaryDuration => 'duration';

  @override
  String get summarySets => 'sets';

  @override
  String get summaryKgSuffix => ' kg';

  @override
  String get summaryVolume => 'total volume';

  @override
  String get summaryRecords => 'New records';

  @override
  String summaryRecordBefore(String value) {
    return 'before: $value';
  }

  @override
  String recordDeltaReps(int reps) {
    return '+$reps reps';
  }

  @override
  String recordDeltaSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get summaryNext => 'Next workout';

  @override
  String get progressCalendar => 'Calendar';

  @override
  String get progressLegendDone => 'Done';

  @override
  String get progressLegendPlanned => 'Planned';

  @override
  String get progressLegendToday => 'Today';

  @override
  String progressDayDone(String date) {
    return '$date, workout done';
  }

  @override
  String progressDayToday(String date) {
    return '$date, today';
  }

  @override
  String progressDayTodayDone(String date) {
    return '$date, today, workout done';
  }

  @override
  String progressDayPlanned(String date) {
    return '$date, planned';
  }

  @override
  String get progressRecordsTitle => 'Personal records';

  @override
  String get progressRecordsAll => 'See all';

  @override
  String get progressNoRecords =>
      'No records yet. Your first one shows up when you beat a previous best.';

  @override
  String get progressComparePhotos => 'Compare photos';

  @override
  String progressPhotosRange(String from, String to) {
    return '$from → $to · private';
  }

  @override
  String progressPhotosOneSession(String date) {
    return '$date · private';
  }

  @override
  String get progressPhotosNone => 'No photos yet · private';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get photosUnlockReason => 'Open your private photos';

  @override
  String get photosUnlockTitle => 'Private photos';

  @override
  String get photosUnlockHint => 'Confirm it\'s you';

  @override
  String get comparatorPrivate => 'Private';

  @override
  String get comparatorAngleLabel => 'Angle';

  @override
  String comparatorBeforeSession(String date) {
    return 'Before: $date. Change date';
  }

  @override
  String comparatorAfterSession(String date) {
    return 'After: $date. Change date';
  }

  @override
  String get comparatorPickBefore => 'Before';

  @override
  String get comparatorPickAfter => 'After';

  @override
  String comparatorSlider(String angle, String before, String after) {
    return '$angle, before $before, after $after';
  }

  @override
  String comparatorNoPhoto(String date) {
    return '$date · no photo';
  }

  @override
  String get comparatorEmpty =>
      'No photos yet. Take your first ones, then compare them with the next ones.';

  @override
  String get comparatorOneSession =>
      'The comparison starts after your next photos.';

  @override
  String comparatorPhotoLabel(String angle, String date) {
    return '$angle, $date';
  }

  @override
  String get comparatorReadFailed =>
      'Your photos can\'t be opened right now. Try again later.';

  @override
  String get comparatorTakePhotos => 'Take photos now';

  @override
  String get comparatorNoteFaceId =>
      'Only you can see these photos. Encrypted and opened with Face ID.';

  @override
  String get comparatorNoteTouchId =>
      'Only you can see these photos. Encrypted and opened with Touch ID.';

  @override
  String get comparatorNoteScreenLock =>
      'Only you can see these photos. Encrypted and opened with your phone\'s screen lock.';

  @override
  String get comparatorNoteNoLock =>
      'Only you can see these photos. Encrypted on your phone.';

  @override
  String get comparatorSetLock =>
      'Set a screen lock on your phone to protect your photos.';

  @override
  String get comparatorLockedTitle => 'Your photos are locked';

  @override
  String get comparatorLockedFaceId => 'Open them with Face ID.';

  @override
  String get comparatorLockedTouchId => 'Open them with Touch ID.';

  @override
  String get comparatorLockedScreenLock =>
      'Open them with your phone\'s screen lock.';

  @override
  String get comparatorLockedOut =>
      'Too many attempts. Unlock your phone, then try again.';

  @override
  String get comparatorUnlockFailed =>
      'We couldn\'t verify your screen lock. Try again.';

  @override
  String get comparatorUnlock => 'Unlock';

  @override
  String get captureSaveFailed => 'The photo couldn\'t be saved. Try again.';

  @override
  String comparatorNextPhotos(String date) {
    return 'Next photos: $date';
  }

  @override
  String comparatorReminderOn(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'We\'ll remind you in the morning, every $weeks weeks',
      one: 'We\'ll remind you in the morning, every week',
    );
    return '$_temp0';
  }

  @override
  String get comparatorReminderOff => 'The reminder is off';

  @override
  String get comparatorNotificationsOff => 'Notifications are off';

  @override
  String get comparatorNotificationsAllow => 'Turn on notifications';

  @override
  String get comparatorNotificationsSettings => 'Open Settings';

  @override
  String reminderSchedule(String day, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$day, every $weeks weeks',
      one: '$day, every week',
    );
    return '$_temp0';
  }

  @override
  String get reminderEveryTwoWeeks => 'Every 2 weeks';

  @override
  String get reminderEveryTwoWeeksDetail => 'Otherwise, every 4 weeks';

  @override
  String get reminderDayTitle => 'Photo day';

  @override
  String reminderDayChange(String day) {
    return 'Photo day: $day. Change day';
  }

  @override
  String get reminderDayHint =>
      'Take your photos on the same day and in similar conditions (in the morning, same light), so you can compare them.';

  @override
  String get comparatorDeleteFailed =>
      'The photos couldn\'t be deleted. Try again.';

  @override
  String get reminderDeletePhotos => 'Delete all photos';

  @override
  String get reminderDeletePhotosDetail => 'Your start photos and all sessions';

  @override
  String get deletePhotosTitle => 'Delete all photos?';

  @override
  String get deletePhotosBody =>
      'Your start photos and all photo sessions will be deleted from this phone and can\'t be recovered.';

  @override
  String get deletePhotosConfirm => 'Delete photos';

  @override
  String get notificationsExplainTitle => 'Photo reminder';

  @override
  String notificationsExplainBody(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Every $weeks weeks',
      one: 'Every week',
    );
    return '$_temp0, in the morning, we\'ll remind you to take your photos in the same light. For that, your phone will now ask if we can send you notifications.';
  }

  @override
  String get notificationsExplainAllow => 'Allow notifications';

  @override
  String get notificationsExplainLater => 'Not now';

  @override
  String get reminderNotificationTitle => 'Photo day';

  @override
  String get reminderNotificationBody =>
      'Take your progress photos: front, side and back, in the same light.';

  @override
  String get reminderChannelName => 'Photo reminder';

  @override
  String get reminderChannelDescription => 'In the morning, on your photo day';

  @override
  String get comparatorTitle => 'Before / after';

  @override
  String get communityInfo => 'Group details';

  @override
  String communityZoneName(String city, String district) {
    return '$city · $district';
  }

  @override
  String communityMembers(String members) {
    return '· $members';
  }

  @override
  String get communityApproximateNote =>
      'The group of the town in your profile.';

  @override
  String get communityModeratedStrong => 'Moderated group.';

  @override
  String get communityModeratedText => 'Press and hold a message to report it.';

  @override
  String get communityMessagePlaceholder => 'Write a message to the group…';

  @override
  String get communityMessageLabel => 'Message';

  @override
  String get communityEmptyGroup => 'No messages yet. Be the first to write.';

  @override
  String communityYouFinished(String workout) {
    return 'You finished $workout';
  }

  @override
  String communityExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String communityRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new records',
      one: '1 new record',
    );
    return '$_temp0';
  }

  @override
  String communityBravoGive(String name, int count) {
    return 'Give $name kudos. $count so far.';
  }

  @override
  String communityBravoTake(String name, int count) {
    return 'Take back your kudos for $name. $count so far.';
  }

  @override
  String communityTooLong(int max) {
    return 'The message is too long: $max characters at most.';
  }

  @override
  String communitySendRateLimited(String time) {
    return 'You\'ve sent a lot of messages in the last hour. You can write again from $time.';
  }

  @override
  String get communitySendLinks =>
      'For the first 7 days after creating your account, messages can\'t contain links.';

  @override
  String get communitySendDuplicate =>
      'You already sent the same message in the last 24 hours.';

  @override
  String get communitySendNetwork =>
      'The message wasn\'t sent. Check your internet connection and try again.';

  @override
  String get communitySendRejected =>
      'The message couldn\'t be sent. Try again.';

  @override
  String get communityHiddenPending => 'Hidden until reviewed';

  @override
  String get communityHiddenWhat => 'What does this mean?';

  @override
  String get communityHiddenTitle => 'Hidden message';

  @override
  String get communityHiddenBody =>
      'A moderator is reviewing the message. If it follows the rules, it becomes visible to everyone.';

  @override
  String groupRequestNoGroup(String area) {
    return 'There\'s no group in $area yet';
  }

  @override
  String get groupRequestLead =>
      'You can ask for one. Once approved, the group automatically gets three subgroups:';

  @override
  String get groupRequestGeneral => 'General';

  @override
  String get groupRequestModerator => 'I want to be a local moderator';

  @override
  String get groupRequestModeratorBody =>
      'You see the group\'s reports and can hide messages that break the rules. You can stop at any time.';

  @override
  String get groupRequestReview =>
      'An admin reviews the request, usually within 1–2 days. We\'ll let you know in the app.';

  @override
  String get groupRequestOnePending =>
      'A town can have only one pending request.';

  @override
  String groupRequestSend(String area) {
    return 'Request the $area group';
  }

  @override
  String groupRequestLocality(String locality, String county) {
    return '$locality, $county County';
  }

  @override
  String groupRequestOtherTitle(String area) {
    return 'The $area group is awaiting approval';
  }

  @override
  String get groupRequestOtherLead =>
      'Someone in your town has already asked for it. Once approved, it appears here with three subgroups:';

  @override
  String groupRequestSentTitle(String area) {
    return '$area group';
  }

  @override
  String get groupRequestInReview => 'In review';

  @override
  String get groupRequestStepSent => 'Request sent';

  @override
  String groupRequestStepSentModerator(String date) {
    return '$date · with you as local moderator';
  }

  @override
  String get groupRequestStepReview => 'Review by an admin';

  @override
  String get groupRequestStepReviewTime => 'Usually 1–2 days';

  @override
  String get groupRequestStepGroup => 'The group appears in the app';

  @override
  String get groupRequestWithdraw => 'Withdraw request';

  @override
  String get groupRequestAnswerLabel => 'What the answer looks like';

  @override
  String groupRequestApproved(String area) {
    return 'The $area group was approved';
  }

  @override
  String get groupRequestApprovedModerator =>
      'You\'re the local moderator. You can write the first message.';

  @override
  String get groupRequestApprovedBody => 'You can write the first message.';

  @override
  String get groupRequestRejected => 'The request wasn\'t approved';

  @override
  String groupRequestRejectedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get groupRequestRejectedExample =>
      'The admin who reviewed the request writes the reason.';

  @override
  String get groupRequestWithdrawTitle => 'Withdraw your request?';

  @override
  String groupRequestWithdrawBody(String area) {
    return 'The $area group is no longer requested. Anyone in your town can request it again, including you.';
  }

  @override
  String get groupRequestFailurePending =>
      'Someone else requested the group in the meantime.';

  @override
  String get groupRequestFailureExists => 'The group already exists.';

  @override
  String groupRequestFailureTooSoon(String date) {
    return 'You can request the group again from $date.';
  }

  @override
  String get groupRequestFailureLimit =>
      'You\'ve sent several requests today. Try again tomorrow.';

  @override
  String get groupRequestFailureNetwork =>
      'The request didn\'t go through. Check your internet connection and try again.';

  @override
  String get groupRequestFailureRejected =>
      'The request couldn\'t be sent. Try again later.';

  @override
  String get groupRequestWithdrawFailed =>
      'The request couldn\'t be withdrawn. Check your internet connection and try again.';

  @override
  String get moderationRow => 'Moderation';

  @override
  String moderationRowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages to review',
      one: '1 message to review',
      zero: 'Nothing to review',
    );
    return '$_temp0';
  }

  @override
  String get moderationTitle => 'Moderation';

  @override
  String moderationLead(String area) {
    return 'Reported messages from the $area groups. Your decision applies to every member.';
  }

  @override
  String get moderationOpen => 'To review';

  @override
  String get moderationHidden => 'Hidden by moderators';

  @override
  String get moderationEmpty => 'Nothing to review right now.';

  @override
  String get moderationHiddenEmpty => 'No messages hidden by moderators.';

  @override
  String get moderationNote =>
      'You don\'t see who reported. Every decision is written to the log.';

  @override
  String get moderationStatusInReview => 'In review';

  @override
  String get moderationStatusAutoHidden => 'Hidden automatically';

  @override
  String get moderationStatusHidden => 'Hidden';

  @override
  String moderationReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String get moderationFiltered => 'word from the list';

  @override
  String get moderationBlocked => 'author blocked';

  @override
  String get moderationAuthorDeleted => 'Deleted account';

  @override
  String moderationMeta(String author, String time, String group) {
    return '$author · $time · $group';
  }

  @override
  String get moderationCaseTitle => 'Reported message';

  @override
  String get moderationCaseHiddenTitle => 'Hidden message';

  @override
  String get moderationCaseExplain =>
      '“Hide” removes it from the group for everyone. “Restore” makes it visible again and closes the reports.';

  @override
  String get moderationCaseAuthorDeleted =>
      'The author deleted their account. When the case is closed, the message is deleted.';

  @override
  String get moderationHide => 'Hide message';

  @override
  String get moderationKeepHidden => 'Keep hidden';

  @override
  String get moderationRestore => 'Restore';

  @override
  String get moderationDismiss => 'Dismiss the report';

  @override
  String get moderationHiddenDone => 'The message was hidden.';

  @override
  String get moderationRestoredDone => 'The message was restored.';

  @override
  String get moderationFailureStale =>
      'The case changed in the meantime. The list was reloaded.';

  @override
  String get moderationFailureNotAllowed =>
      'You\'re no longer a moderator for this area.';

  @override
  String get moderationFailureNetwork =>
      'The decision wasn\'t sent. Check your internet connection and try again.';

  @override
  String get communityReportedAnnounce =>
      'The message was reported and is hidden for you.';

  @override
  String communityBlockedAnnounce(String name) {
    return 'You blocked $name.';
  }

  @override
  String get communityAgeLead =>
      'Before you join, tell us the year you were born. We use it once, here on your phone, and don\'t keep it.';

  @override
  String get communityBirthYear => 'Year of birth';

  @override
  String get communityBirthYearPick => 'Choose the year';

  @override
  String communityBirthYearChange(String year) {
    return 'Year of birth: $year. Change';
  }

  @override
  String get communityClosedLead =>
      'Community isn\'t for you yet. The rest of the app works just as before: your plan, workouts and progress.';

  @override
  String get communityClosedCorrect =>
      'If you picked the wrong year, you can correct it once from Profile.';

  @override
  String get communityCorrectAge => 'I picked the wrong birth year';

  @override
  String get communityCorrectAgeTitle => 'Correct the year?';

  @override
  String get communityCorrectAgeBody =>
      'You can only do this once. Community will ask for your year of birth again.';

  @override
  String get communityCorrectAgeConfirm => 'Correct the year';

  @override
  String get communityResetTitle => 'Community settings';

  @override
  String get communityResetBody =>
      'Your community settings were reset. People you blocked before need to be blocked again.';

  @override
  String get communityResetOk => 'Got it';

  @override
  String get communityIntroLead =>
      'Train alongside people from your town: questions, tips and finished workouts.';

  @override
  String get communityPrivacyArea =>
      'The group belongs to the town in your profile: the commune, town or sector. We don\'t use your phone\'s location.';

  @override
  String get communityPrivacyCode =>
      'Others see only your short name and avatar, never your email or phone number.';

  @override
  String get communityPrivacyPhotos =>
      'Your progress photos never appear in the community.';

  @override
  String get communityIntroGroup => 'Your town\'s group';

  @override
  String communityMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String communityMembersUnder(int count) {
    return 'under $count members';
  }

  @override
  String get communityJoin => 'Join the group';

  @override
  String get communityChangeLocality => 'Change town';

  @override
  String get communityLoadFailed =>
      'We couldn\'t load the group. Check your internet connection and try again.';

  @override
  String communitySuspendedLead(String date) {
    return 'Your account is suspended from Community until $date.';
  }

  @override
  String get communitySuspendedPermanentLead =>
      'Your account is permanently suspended from Community.';

  @override
  String get communitySuspendedReason => 'Reason';

  @override
  String get communitySuspendedRest =>
      'Your plan, workouts and progress work as usual.';

  @override
  String get communityAnnouncementLabel => 'Announcement from the Forma team';

  @override
  String get communityAnnouncementClose => 'Hide announcement';

  @override
  String get communityAnnouncementOk => 'Got it';

  @override
  String communityLocalityRow(String name) {
    return 'Town: $name';
  }

  @override
  String get communityChange => 'Change';

  @override
  String get communityGroupBeginners => 'Beginners';

  @override
  String get communityGroupHome => 'Home workouts';

  @override
  String get communityRulesTitle => 'Group rules';

  @override
  String get communityRuleRespect =>
      'Be respectful: no insults, harassment or discrimination. Details in the Terms, under “Prohibited content and consequences”.';

  @override
  String get communityRulesTerms => 'Open the Terms';

  @override
  String get communityRuleNoSpam => 'No ads, spam or selling.';

  @override
  String get communityRulePrivacy =>
      'Don\'t post personal details, yours or anyone else\'s.';

  @override
  String get communityRuleHealth =>
      'Tips in the group don\'t replace a doctor or a coach.';

  @override
  String get communityRuleReport =>
      'Messages that break the rules can be reported and their authors blocked.';

  @override
  String get communityRulesAcceptLead =>
      'Before your first message, read the rules and accept them.';

  @override
  String get communityRulesAccept => 'I accept the rules';

  @override
  String get communityInfoTitle => 'Your group';

  @override
  String get communityInfoZone => 'Area';

  @override
  String get communityBlockedPeople => 'Blocked people';

  @override
  String get communityBlockedNone => 'No one';

  @override
  String get communityUnblock => 'Unblock';

  @override
  String communityUnblockName(String name) {
    return 'Unblock $name';
  }

  @override
  String get communityBlockedEmpty => 'You haven\'t blocked anyone.';

  @override
  String get communityReportTitle => 'Report message';

  @override
  String get communityReportLead =>
      'The message disappears from your conversation.';

  @override
  String get communityReportSpam => 'Spam or advertising';

  @override
  String get communityReportHarassment => 'Harassment or insults';

  @override
  String get communityReportInappropriate => 'Inappropriate content';

  @override
  String get communityReportDangerous => 'Dangerous advice';

  @override
  String get communityReportOther => 'Something else';

  @override
  String get communityReportConfirm => 'Report';

  @override
  String communityBlockName(String name) {
    return 'Block $name';
  }

  @override
  String communityBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get communityBlockBody =>
      'You won\'t see their messages or workouts anymore. You can unblock them anytime from the group details. The message also goes to the moderators.';

  @override
  String get communityBlockConfirm => 'Block';

  @override
  String get communityShareTitle => 'Share your last workout';

  @override
  String get communityShareLead =>
      'The group only sees the workout name, how many exercises you did and new records. No photos, no location.';

  @override
  String communityShareConfirm(String group) {
    return 'Share in $group';
  }

  @override
  String get communityShareNone => 'Finish a workout to share it.';

  @override
  String get communityYouInitials => 'You';

  @override
  String get accountOptional => '· optional';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountEmailPlaceholder => 'name@example.com';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountShowPassword => 'Show password';

  @override
  String get accountHidePassword => 'Hide password';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpLead =>
      'Keep your plan on any phone and join the community in your area.';

  @override
  String get signUpFirstName => 'First name';

  @override
  String get signUpFirstNamePlaceholder => 'Andrei';

  @override
  String get signUpLastName => 'Last name';

  @override
  String get signUpLastNamePlaceholder => 'Popescu';

  @override
  String signUpCommunityName(String name) {
    return 'In the community you appear as “$name”';
  }

  @override
  String get signUpPasswordPlaceholder => 'At least 8 characters';

  @override
  String get signUpPhone => 'Phone';

  @override
  String get signUpPhoneNote => '· optional, for account recovery';

  @override
  String get signUpPhonePrefix => '+40';

  @override
  String get signUpPhonePlaceholder => '7xx xxx xxx';

  @override
  String get signUpLocality => 'Town';

  @override
  String get signUpLocalityPlaceholder => 'Search, e.g. Cluj-Napoca';

  @override
  String get signUpLocalityHint =>
      'From the official list of towns. It sets your community group.';

  @override
  String get signUpContinue => 'Continue';

  @override
  String get signUpHaveAccount => 'Already have an account?';

  @override
  String get signUpHaveAccountAction => 'Sign in';

  @override
  String get accountErrorFirstNameMissing => 'Enter your first name.';

  @override
  String get accountErrorNameInvalid =>
      'Only letters, spaces, apostrophes, dots and hyphens.';

  @override
  String get accountErrorNameTooLong => 'At most 40 characters.';

  @override
  String get accountErrorEmailMissing => 'Enter your email address.';

  @override
  String get accountErrorEmailInvalid =>
      'This email address doesn\'t look right.';

  @override
  String get accountErrorPasswordMissing => 'Enter your password.';

  @override
  String get accountErrorPasswordShort =>
      'The password needs at least 8 characters.';

  @override
  String get accountErrorPhoneInvalid =>
      'Enter a Romanian number, e.g. 722 123 456.';

  @override
  String get accountErrorLocalityMissing => 'Choose your town from the list.';

  @override
  String get localityTitle => 'Your town';

  @override
  String get localitySubtitle =>
      'From the official list of towns. It sets your community group.';

  @override
  String get localitySubtitleChange =>
      'It sets your Community group. It can be changed once every 30 days.';

  @override
  String localityLockedUntil(String date) {
    return 'You can change your town again from $date.';
  }

  @override
  String get localityChangeRule =>
      'Your town can be changed once every 30 days, so Community groups stay with the people who live there.';

  @override
  String get localitySearchLabel => 'Search for your town';

  @override
  String get localityTypeMore => 'Type at least 2 letters.';

  @override
  String get localityNone =>
      'No town found. Check the name or search for the commune.';

  @override
  String get localityError =>
      'The list didn\'t load. Check your connection and try again.';

  @override
  String get localityUseLocation => 'Use approximate location';

  @override
  String get localityUseLocationDetail => 'We find nearby towns on your phone';

  @override
  String get localityLocating => 'Finding nearby towns…';

  @override
  String get localityLocationWhy =>
      'To suggest nearby towns, we use your phone\'s approximate location once.';

  @override
  String get localityLocationPrivacy =>
      'The calculation happens on your phone. Your coordinates never leave it: only the town you choose is saved to your account.';

  @override
  String get localityLocationNotNow => 'Not now';

  @override
  String get localityNearby => 'Near you';

  @override
  String get localityLocationDenied =>
      'No location access. Search for your town by name.';

  @override
  String get localityLocationBlocked =>
      'Location is off for Forma. Turn it on in Settings or search by name.';

  @override
  String get localityLocationServiceOff =>
      'Your phone\'s location is off. Turn it on in the phone\'s settings or search by name.';

  @override
  String get localityLocationFailed =>
      'We couldn\'t get your location. Try again or search by name.';

  @override
  String get profileDataSources => 'Data sources';

  @override
  String get profileDataSourcesValue => 'SIRUTA, Wikidata, USDA';

  @override
  String get profileGroupHelp => 'Help and contact';

  @override
  String get profileSupportEmail => 'Email us';

  @override
  String get profileSupportPage => 'Support page';

  @override
  String get profileSupportSubject => 'Forma: help';

  @override
  String profileSupportCopied(String email) {
    return 'We couldn\'t find an email app. We copied the address: $email';
  }

  @override
  String get dataSourcesTitle => 'Data sources';

  @override
  String get dataSourcesLead =>
      'Forma uses these public datasets. Thank you to the people who maintain them.';

  @override
  String get dataSourcesLocalitiesLabel => 'List of towns';

  @override
  String get dataSourcesSiruta => 'INS, SIRUTA register 2025';

  @override
  String get dataSourcesCcBy => 'License CC BY 4.0';

  @override
  String get dataSourcesLocalitiesUse =>
      'Names of towns, communes and counties, used when you choose your town.';

  @override
  String get dataSourcesCoordinatesLabel => 'Town coordinates';

  @override
  String get dataSourcesWikidata => 'Wikidata';

  @override
  String get dataSourcesCc0 => 'License CC0 1.0 (public domain)';

  @override
  String get dataSourcesCoordinatesUse =>
      'Used only on your phone, for “Use approximate location”.';

  @override
  String get dataSourcesFoodLabel => 'Foods';

  @override
  String get dataSourcesUsda => 'USDA FoodData Central';

  @override
  String get dataSourcesFoodUse =>
      'Calories and macronutrients in the food journal. The Romanian names are ours.';

  @override
  String get localityKindMunicipality => 'Municipality';

  @override
  String get localityKindTown => 'Town';

  @override
  String get localityKindCommune => 'Commune';

  @override
  String localityOfMunicipality(String name) {
    return '$name municipality';
  }

  @override
  String localityOfTown(String name) {
    return '$name town';
  }

  @override
  String localityOfCommune(String name) {
    return '$name commune';
  }

  @override
  String localityDetail(String area, String county) {
    return '$area · $county';
  }

  @override
  String get consentsTitle => 'Your agreements';

  @override
  String get consentsLead =>
      'You choose what data we keep in your account. You can change this anytime in Profile.';

  @override
  String get consentsTermsTitle => 'Terms and privacy';

  @override
  String get consentsRequired => 'REQUIRED';

  @override
  String consentsTermsText(String terms, String privacy) {
    return 'I accept the $terms and the $privacy.';
  }

  @override
  String get consentsTermsLink => 'Terms of use';

  @override
  String get consentsPrivacyLink => 'Privacy policy';

  @override
  String get consentsTermsSemantic =>
      'I accept the Terms and the Privacy policy';

  @override
  String get consentsHealthTitle => 'Health data in your account';

  @override
  String get consentsHealthBody =>
      'Injuries, weights, workout history and nutrition data, so we can sync your plan. Without consent, they stay only on this phone and the app works the same.';

  @override
  String get consentsHealthPhotos => 'Progress photos never reach the server.';

  @override
  String get consentsHealthSemantic =>
      'I agree to keep my health data in my account';

  @override
  String get consentsOptional => 'Optional';

  @override
  String get consentsAnalyticsTitle => 'Anonymous statistics';

  @override
  String get consentsAnalyticsBody =>
      'Usage statistics and crash reports, with no personal data. Helps us see what works and what breaks.';

  @override
  String get consentsMarketingTitle => 'News by notification';

  @override
  String get consentsMarketingBody => 'New features and community challenges.';

  @override
  String get consentsRecognitionTitle => 'Cloud machine recognition';

  @override
  String get consentsRecognitionBody =>
      'The photo of the machine, downsized and without location, is analyzed by Google Vertex AI in the EU. We don\'t keep it.';

  @override
  String get consentsRecognitionWithdrawNote =>
      'Without consent, you pick the machine from the list when scanning, and photos no longer leave your phone.';

  @override
  String get recognitionConsentRenewLead =>
      'We\'ve changed the text of this consent. Until you answer again, the photo doesn\'t leave your phone.';

  @override
  String get consentsChangedGroup => 'New text · choose again';

  @override
  String get consentsOthersGroup => 'The others';

  @override
  String get consentsNewTextTag => 'NEW TEXT';

  @override
  String consentsRenewalCardSemantics(String title) {
    return '$title, new text';
  }

  @override
  String get consentsRenewalPendingHealth =>
      'Until you choose, this data stays on your phone only.';

  @override
  String get consentsRenewalPendingAnalytics =>
      'Until you choose, statistics are off.';

  @override
  String get consentsRenewalPendingMarketing =>
      'Until you choose, you won\'t get news.';

  @override
  String get consentsRenewalPendingRecognition =>
      'Until you choose, equipment photos don\'t leave your phone.';

  @override
  String get consentsRenewalWillAccept => 'You\'ll accept the new text.';

  @override
  String get consentsRenewalStaysOff => 'Stays off.';

  @override
  String get consentsRenewalRead => 'Read the new text';

  @override
  String get consentsTermsRowText =>
      'Required. Accepted when you created the account; you withdraw it only by deleting the account.';

  @override
  String get consentsTermsAcceptedIcon => 'Accepted';

  @override
  String get consentsHealthShort =>
      'Injuries, weights, workout history and nutrition data, so we can sync your plan. Progress photos never reach the server.';

  @override
  String get analyticsRenewalLead =>
      'We\'ve changed the text of this consent. Until you choose again, statistics stay off.';

  @override
  String get consentRenewalDetails => 'Details in the Privacy Policy';

  @override
  String consentRenewalBannerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We changed the text of $count agreements',
      one: 'We changed the text of one agreement',
    );
    return '$_temp0';
  }

  @override
  String get consentRenewalStopsHealth => 'health data doesn\'t sync';

  @override
  String get consentRenewalStopsAnalytics => 'statistics are off';

  @override
  String get consentRenewalStopsMarketing => 'you don\'t get news';

  @override
  String consentRenewalUntil1(String first) {
    return 'Until you choose, $first.';
  }

  @override
  String consentRenewalUntil2(String first, String second) {
    return 'Until you choose, $first and $second.';
  }

  @override
  String consentRenewalUntil3(String first, String second, String third) {
    return 'Until you choose, $first, $second and $third.';
  }

  @override
  String get consentRenewalSee => 'View';

  @override
  String get consentRenewalAccept => 'Accept';

  @override
  String get consentRenewalDecline => 'I don\'t agree';

  @override
  String get healthRenewalLead =>
      'We\'ve changed the text of this consent. Until you choose again, health data isn\'t synced. What\'s on your phone stays.';

  @override
  String get healthRenewalDeclineNote =>
      'If you choose “I don\'t agree”, the account copy of your health data is deleted. Everything stays on your phone.';

  @override
  String get marketingRenewalLead =>
      'We\'ve changed the text of this consent. Until you choose again, you won\'t get news.';

  @override
  String get profileHealthRenewal => 'Paused: the consent text changed';

  @override
  String get consentsCreate => 'Create account';

  @override
  String get consentsHintRequired => 'Check Terms and privacy to continue.';

  @override
  String get consentsHintSaved =>
      'We save the date and version of each agreement.';

  @override
  String get consentsDocumentsError =>
      'The agreements didn\'t load. Check your connection and try again.';

  @override
  String get accountRetry => 'Try again';

  @override
  String get confirmTitle => 'Check your email';

  @override
  String confirmBody(String email) {
    return 'We sent a confirmation link to $email. Open it to activate your account.';
  }

  @override
  String get confirmStep1 => 'Open the email from Forma.';

  @override
  String get confirmStep2 => 'Tap “Confirm account”. The app opens by itself.';

  @override
  String get confirmStep3 => 'Can\'t find it? Check Spam or Promotions too.';

  @override
  String get confirmOffline =>
      'Until you confirm, the app works normally on this phone.';

  @override
  String get confirmOpenEmail => 'Open email app';

  @override
  String get confirmOpenEmailFailed =>
      'We couldn\'t find an email app on this phone. Open the email on another device.';

  @override
  String get confirmResend => 'Resend email';

  @override
  String confirmResendIn(String time) {
    return 'Resend email · $time';
  }

  @override
  String get confirmResent => 'We sent the email again.';

  @override
  String get confirmWrongAddress => 'Wrong address';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInLead =>
      'Sign in to bring back your plan, history and community group.';

  @override
  String get signInPasswordPlaceholder => 'Your password';

  @override
  String get signInForgot => 'Forgot password?';

  @override
  String get signInResetTitle => 'Reset password';

  @override
  String get signInResetBody =>
      'We\'ll email you a link. For your safety, the link is valid for one hour.';

  @override
  String get signInResetSend => 'Send link';

  @override
  String signInResetSent(String email) {
    return 'If there\'s an account for $email, the link is on its way. Check Spam or Promotions too.';
  }

  @override
  String get signInSubmit => 'Sign in';

  @override
  String get signInNoAccount => 'No account?';

  @override
  String get signInNoAccountAction => 'Create one';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get newPasswordLead => 'Choose a new password for your account.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordSave => 'Save password';

  @override
  String get accountFailureInvalidCredentials =>
      'The email or password doesn\'t match.';

  @override
  String get accountFailureEmailNotConfirmed =>
      'Confirm your email first, using the link we sent when you created your account.';

  @override
  String get accountFailureWeakPassword =>
      'This password is too easy to guess. Choose another.';

  @override
  String get accountFailureRateLimited =>
      'Too many attempts. Try again in a minute.';

  @override
  String get accountFailureNetwork =>
      'We can\'t connect. Check your connection and try again.';

  @override
  String get accountFailureRejected =>
      'The server didn\'t accept the details. Check the form and try again.';

  @override
  String get accountFailureLinkExpired =>
      'The link has expired or was already used. Ask for a new one.';

  @override
  String get accountFailureAgeLocked =>
      'Your age group can no longer be changed to an older one.';

  @override
  String get accountFailureLocalityTooSoon =>
      'Your town changed recently. You can change it again in a few days.';

  @override
  String get accountFailureUnknown => 'Something went wrong. Try again.';

  @override
  String get profileAccountCreate => 'Create your account';

  @override
  String get profileAccountSignIn => 'Sign in';

  @override
  String profileAccountEmail(String email) {
    return 'Account: $email';
  }

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileChangeAvatar => 'Change avatar';

  @override
  String profileSubtitle(String locality, String month) {
    return '$locality · member since $month';
  }

  @override
  String get profileCommunityNote =>
      'In the community, only your avatar, first name and initial are shown.';

  @override
  String get profileGuestTitle => 'Profile';

  @override
  String get profileGuestSubtitle =>
      'No account · everything stays on this phone';

  @override
  String get profileGroupAccount => 'Account';

  @override
  String get profileGroupTraining => 'Training';

  @override
  String get profileGroupPrivacy => 'Privacy';

  @override
  String get profilePersonalData => 'Personal details';

  @override
  String get profileLocality => 'Town';

  @override
  String get profileAvatar => 'Avatar';

  @override
  String get profileHealthTwoPlans => 'Two plans';

  @override
  String get todayTwoPlansBanner => 'You have two plans';

  @override
  String get todayTwoPlansBannerDetail => 'From your account and on this phone';

  @override
  String get todayTwoPlansChoose => 'Choose';

  @override
  String get twoPlansTitle => 'You have two plans';

  @override
  String get twoPlansLead =>
      'Your account has a plan saved from another phone. Choose which one to use from now on.';

  @override
  String get twoPlansGroupLabel => 'The plan used on this phone';

  @override
  String get twoPlansFromAccount => 'From your account';

  @override
  String get twoPlansOnPhone => 'On this phone';

  @override
  String twoPlansSavedAccount(String when) {
    return 'saved $when, other phone';
  }

  @override
  String twoPlansCreatedPhone(String when) {
    return 'created $when';
  }

  @override
  String get twoPlansToday => 'today';

  @override
  String get twoPlansYesterday => 'yesterday';

  @override
  String twoPlansMeta(int count, String profile) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 a week · $profile';
  }

  @override
  String get twoPlansWorkouts => 'workouts';

  @override
  String get twoPlansRecords => 'records';

  @override
  String get twoPlansLast => 'last';

  @override
  String get twoPlansNone => '—';

  @override
  String twoPlansNoteAccount(String when) {
    return 'History and records from both are kept. Only the active plan changes: the plan created $when on this phone is replaced.';
  }

  @override
  String get twoPlansNotePhone =>
      'History and records from both are kept. Only the active plan changes: the plan saved in your account is replaced with this one, on the other phone too.';

  @override
  String get twoPlansUseAccount => 'Use the account plan';

  @override
  String get twoPlansKeepPhone => 'Keep this phone\'s plan';

  @override
  String get twoPlansFailed =>
      'Your choice wasn\'t saved. Check your connection and try again.';

  @override
  String twoPlansSince(String date) {
    return 'since $date';
  }

  @override
  String twoPlansCardSemantics(
    String where,
    String saved,
    String plan,
    String meta,
    String workouts,
    String workoutsLabel,
    String records,
    String recordsLabel,
    String since,
    String lastLabel,
    String last,
  ) {
    return '$where, $saved. $plan, $meta. $workouts $workoutsLabel, $records $recordsLabel, $since, $lastLabel: $last';
  }

  @override
  String get profileRedoPlan => 'Redo my plan';

  @override
  String profileRedoPlanValue(String profile, String date) {
    return '$profile · since $date';
  }

  @override
  String redoPlanEyebrow(String date) {
    return 'Current plan · since $date';
  }

  @override
  String get redoPlanTitle => 'Redo your plan?';

  @override
  String get redoPlanBody =>
      'You\'ll go through the equipment steps again: photograph the machines, check the weights and pick your days. It takes about 3 minutes.';

  @override
  String get redoPlanKeeps => 'Stays';

  @override
  String get redoPlanKeepHistory => 'Your workout history and records';

  @override
  String get redoPlanKeepWeights =>
      'The weights you\'ve reached, as a starting point';

  @override
  String get redoPlanKeepSettings =>
      'Your streak, progress photos and calendar settings';

  @override
  String get redoPlanChanges => 'Changes';

  @override
  String get redoPlanChangeDetail =>
      'Your current plan ends today. Upcoming workouts in your calendar are replaced with the new ones.';

  @override
  String get redoPlanConfirm => 'Redo my plan';

  @override
  String get redoPlanCancel => 'Cancel';

  @override
  String get profileCalendar => 'Calendar';

  @override
  String profileCalendarOn(String time) {
    return 'On · $time';
  }

  @override
  String get profileCalendarOff => 'Off';

  @override
  String get profilePhotos => 'Progress photos';

  @override
  String profilePhotosValue(String day, String weeks) {
    return '$day, every $weeks wk';
  }

  @override
  String get profilePhotosOff => 'Reminder off';

  @override
  String get profileConsents => 'Agreements';

  @override
  String profileConsentsValue(String active, String total) {
    return '$active of $total on';
  }

  @override
  String get profileCorrectAgeValue => 'once only';

  @override
  String get profileLoadFailed =>
      'Your profile didn\'t load. Check your connection and try again.';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get deleteAccountCalendarNote =>
      'Before you uninstall the app, turn off sync in Profile › Calendar so we can delete the Forma events.';

  @override
  String get deleteAccountCancel => 'Cancel';

  @override
  String get avatarTitle => 'Your avatar';

  @override
  String get avatarPreviewLabel => 'Chosen avatar';

  @override
  String get avatarLead =>
      'This is how you appear in the community, next to your messages.';

  @override
  String get avatarPick => 'Pick one';

  @override
  String get avatarGroupLabel => 'Avatars';

  @override
  String get avatarNote =>
      'A real profile photo will come in a future version. Progress photos can\'t be used as an avatar.';

  @override
  String get avatarSave => 'Save avatar';

  @override
  String avatarSilhouette(String hair, String background) {
    return 'Silhouette, $hair, $background background';
  }

  @override
  String avatarInitials(String background) {
    return 'Initials on a $background background';
  }

  @override
  String get avatarHairShort => 'short hair';

  @override
  String get avatarHairLong => 'long hair';

  @override
  String get avatarHairBun => 'bun';

  @override
  String get avatarHairCurly => 'curly hair';

  @override
  String get avatarHairSidePart => 'side part';

  @override
  String get avatarHairNone => 'no hair';

  @override
  String get avatarBgLime => 'lime';

  @override
  String get avatarBgInk => 'black';

  @override
  String get avatarBgViolet => 'purple';

  @override
  String get avatarBgBlue => 'blue';

  @override
  String get avatarBgCoral => 'coral';

  @override
  String get avatarBgGrey => 'gray';

  @override
  String get avatarBgPink => 'pink';

  @override
  String get personalTitle => 'Personal details';

  @override
  String get personalLead =>
      'Names appear in the community as first name and initial. Your phone is only for account recovery.';

  @override
  String get personalEmailNote =>
      'The account email can\'t be changed in the app yet.';

  @override
  String get personalSave => 'Save';

  @override
  String get consentsManageSave => 'Save agreements';

  @override
  String get consentsTermsAccepted =>
      'Accepted when you created your account. You can only withdraw them by deleting your account.';

  @override
  String get consentsHealthOffNote =>
      'Without consent, health data stays only on this phone.';

  @override
  String sessionOptionsMeta(String day, String length) {
    return '$day · $length';
  }

  @override
  String get sessionMoveTitle => 'Move to another day';

  @override
  String get sessionMoveSubtitle => 'Pick a free day this week.';

  @override
  String get sessionSkipTitle => 'Skip';

  @override
  String sessionSkipMovesTo(String session, String day) {
    return '$session moves to $day. Your streak and progress are kept.';
  }

  @override
  String sessionSkipDropped(String session) {
    return 'There\'s no room left for $session this week. Your streak and progress are kept.';
  }

  @override
  String sessionStreakNote(String streak) {
    return 'Your streak: $streak. Once every 4 weeks, a week without training can be a “pause” without losing your streak.';
  }

  @override
  String get sessionPauseNote =>
      'Once every 4 weeks, a week without training can be a “pause” without losing your streak.';

  @override
  String sessionPauseUsedNote(String streak, String date) {
    return 'Your streak: $streak. Your pause is used; the next one is available from $date.';
  }

  @override
  String get sessionExtraPrompt => 'Up for one more session on a free day?';

  @override
  String get todayOptionsLink => 'Move or skip';

  @override
  String get todaySkippedTitle => 'You skipped today';

  @override
  String get todaySkippedDetail => 'You can undo this until midnight.';

  @override
  String get todaySkippedUndo => 'Undo';

  @override
  String get todaySkippedUndone => 'Today\'s workout is back in your plan.';

  @override
  String get todayRestEyebrow => 'Today · rest day';

  @override
  String todayRestTitle(String day) {
    return 'Rest up,\nback on $day';
  }

  @override
  String todayRestSession(String session, String length) {
    return '$session · $length';
  }

  @override
  String get todayRestNote => 'Your streak and progression stay the same.';

  @override
  String todayPauseUsed(String date) {
    return 'Pause used · next one available from $date';
  }

  @override
  String todayDaySkipped(String day) {
    return '$day, skipped';
  }

  @override
  String planWeekMoved(String day) {
    return 'This week: moved to $day';
  }

  @override
  String get planWeekSkipped => 'This week: skipped';

  @override
  String get moveHeader => 'Move workout';

  @override
  String get moveTitle => 'When will you do it?';

  @override
  String moveSubtitleToday(String session, String length) {
    return '$session, $length. Pick today or a free day through Sunday.';
  }

  @override
  String moveSubtitle(String session, String length) {
    return '$session, $length. Pick a free day from today through Sunday.';
  }

  @override
  String get moveDaysLabel => 'Available days';

  @override
  String get moveRecommended => 'Recommended';

  @override
  String moveDayToday(String date) {
    return 'Today, $date';
  }

  @override
  String get movePlannedDay => 'Planned day';

  @override
  String get moveNoWorkoutDay => 'No workout that day';

  @override
  String moveFreeAt(String time) {
    return 'free at $time';
  }

  @override
  String get moveFreeAllDay => 'free all day';

  @override
  String get moveFreeWholeMorning => 'free all morning';

  @override
  String get moveFreeWholeAfternoon => 'free all afternoon';

  @override
  String get moveFreeWholeEvening => 'free all evening';

  @override
  String get moveFreeMorning => 'free in the morning';

  @override
  String get moveFreeAfternoon => 'free in the afternoon';

  @override
  String get moveFreeEvening => 'free in the evening';

  @override
  String moveBusy(String range) {
    return 'busy $range';
  }

  @override
  String moveStatusPair(String first, String second) {
    return '$first · $second';
  }

  @override
  String get moveCalendarNote =>
      'We only read busy times from your calendar, without titles. Nothing leaves your phone.';

  @override
  String get moveStaysToday => 'Keep it today';

  @override
  String moveStaysOn(String day) {
    return 'Keep it on $day';
  }

  @override
  String moveTo(String day) {
    return 'Move to $day';
  }

  @override
  String get moveUnchanged => 'Your schedule stays the same.';

  @override
  String movePreview(String session, String day, String next, String nextDay) {
    return 'After the move: $session on $day, then $next on $nextDay.';
  }

  @override
  String movePreviewLast(String session, String day) {
    return 'After the move: $session on $day.';
  }

  @override
  String get moveCalendarUpdates => 'The calendar event is updated too.';

  @override
  String extraMeta(String date, String length, String profile) {
    return '$date · $length · $profile';
  }

  @override
  String get extraTitleFullBody => 'Full body';

  @override
  String get extraTitleRecovery => 'Mobility and easy cardio';

  @override
  String listAnd(String first, String second) {
    return '$first and $second';
  }

  @override
  String get extraWhyTitle => 'Why this workout';

  @override
  String get extraWhyFullBody =>
      'You haven\'t trained in the last 3 days, so today you\'ll work your whole body.';

  @override
  String get extraWhyRecovery =>
      'All your major muscle groups have worked hard in the last few days. Mobility and some easy cardio will help you more today.';

  @override
  String extraWhyRecent(String worked, String focus) {
    return 'You trained $worked. Today: $focus.';
  }

  @override
  String extraWhyRested(String focus) {
    return 'Today you\'ll work your most rested muscle groups: $focus.';
  }

  @override
  String extraWorkedOn(String groups, String when) {
    return '$groups $when';
  }

  @override
  String get extraWhenToday => 'today';

  @override
  String get extraWhenYesterday => 'yesterday';

  @override
  String get extraWhenTwoDaysAgo => 'the day before yesterday';

  @override
  String get muscleGroupTheLegs => 'legs';

  @override
  String get muscleGroupTheBack => 'back';

  @override
  String get muscleGroupTheChest => 'chest';

  @override
  String get muscleGroupTheShoulders => 'shoulders';

  @override
  String get muscleGroupTheArms => 'arms';

  @override
  String get muscleGroupTheAbs => 'abs';

  @override
  String get extraMusclesTitle => 'Your muscles, last 3 days';

  @override
  String get extraRested => 'rested';

  @override
  String get extraPartial => 'partly worked';

  @override
  String get extraTired => 'tired';

  @override
  String extraTiredWhen(String when) {
    return 'tired · $when';
  }

  @override
  String extraMuscleLabel(String group, String state) {
    return '$group: $state';
  }

  @override
  String extraCardio(String minutes) {
    return 'Easy cardio · $minutes';
  }

  @override
  String get extraCardioBike => 'On the bike, at a conversational pace';

  @override
  String get extraCardioWalk =>
      'Brisk walk, outside or in place, at a conversational pace';

  @override
  String get extraSecondDay =>
      'It\'s your second training day in a row. If you want another one tomorrow, we recommend a rest day first.';

  @override
  String get extraThirdDay =>
      'It\'s your third training day in a row. We recommend a rest day; if you still want to train, take it easy.';

  @override
  String extraOverWeekly(String count) {
    return 'You\'ve already done $count workouts this week. Your body recovers and grows on rest days.';
  }

  @override
  String get extraScheduleUnchanged => 'Your planned schedule doesn\'t change.';

  @override
  String get extraOtherVariant => 'Another option';

  @override
  String get extraStart => 'Start';

  @override
  String get calendarSettingsTitle => 'Calendar';

  @override
  String get calendarSyncTitle => 'Workouts in your calendar';

  @override
  String get calendarSyncSubtitle => 'The next 4 weeks, updated automatically';

  @override
  String get calendarWhich => 'Which calendar';

  @override
  String get calendarOnThisPhone => 'On this phone';

  @override
  String get calendarTime => 'Workout time';

  @override
  String get calendarEarlier => 'Earlier';

  @override
  String get calendarLater => 'Later';

  @override
  String get calendarDuration => 'Duration';

  @override
  String get calendarFromPlan => 'from your plan';

  @override
  String get calendarSuggestTitle => 'Suggest free days';

  @override
  String get calendarSuggestSubtitle =>
      'We only read busy times, not titles, to suggest days when you move a workout.';

  @override
  String get calendarPreviewTitle => 'How it looks in your calendar';

  @override
  String calendarPreviewWhen(String date, String start, String end) {
    return '$date · $start–$end';
  }

  @override
  String get calendarPreviewNote =>
      'No exercises, weights or other health details in the title. Nothing from your calendar leaves your phone.';

  @override
  String get calendarStop => 'Stop and delete Forma events';

  @override
  String get calendarNoAccess =>
      'Forma doesn\'t have access to your calendar. Events already added stay as they were.';

  @override
  String get calendarWriteOnly =>
      'Forma can only add events. To move and delete them too, give it full calendar access in Settings.';

  @override
  String get calendarOpenSettings => 'Open Settings';

  @override
  String get calendarMissing =>
      'The chosen calendar is no longer on this phone. Pick another one.';

  @override
  String get calendarReadOnly =>
      'The chosen calendar can\'t be edited. Pick another one.';

  @override
  String get calendarFailed =>
      'The calendar couldn\'t be updated. We\'ll try again at the next change.';

  @override
  String get calendarNoCalendars =>
      'There\'s no calendar on this phone we can add events to.';

  @override
  String calendarPermissionWeek(String week) {
    return 'Week $week';
  }

  @override
  String get calendarPermissionTitle => 'Your workouts, in your calendar';

  @override
  String calendarPermissionAdd(String title) {
    return 'We only add your planned workouts, titled $title.';
  }

  @override
  String get calendarPermissionUpdate =>
      'We move them when you move a day and delete them if you stop syncing. We don\'t touch other events.';

  @override
  String get calendarPermissionRead =>
      'We don\'t read the titles of other events. Only if you want, we use busy times to suggest free days.';

  @override
  String get calendarPermissionNote =>
      'Your phone will ask for calendar access. You can withdraw it anytime in Settings.';

  @override
  String get calendarPermissionLater => 'Not now';

  @override
  String get profileHealthData => 'Training data';

  @override
  String get profileHealthSynced => 'Backed up to your account';

  @override
  String get profileHealthLocal => 'Only on this phone';

  @override
  String get profileHealthSyncing => 'Syncing…';

  @override
  String get profileHealthFailed => 'Not synced yet';

  @override
  String get consentsHealthWithdrawNote =>
      'When you save, the copy of your health data in your account is deleted. Everything stays on this phone.';

  @override
  String get profileHealthOtherAccount => 'Linked to another account';

  @override
  String get localDataSignOutTitle =>
      'Delete your training data from this phone?';

  @override
  String get localDataSignOutBody =>
      'Your plan, schedule, workouts, nutrition data and progress photos. If you keep them, they\'ll be here when you sign in again.';

  @override
  String get localDataSwitchTitle => 'Delete the data on this phone?';

  @override
  String get localDataSwitchBody =>
      'The old account\'s plan, schedule, workouts, nutrition data and progress photos are deleted from this phone. Then we bring in the new account\'s data.';

  @override
  String get localDataWorkouts => 'Workouts';

  @override
  String get localDataPhotos => 'Progress photos';

  @override
  String get localDataUnknownCount => '—';

  @override
  String get localDataPhotosNote =>
      'Progress photos aren\'t in your account: once deleted, they can\'t be recovered.';

  @override
  String get localDataAccountCopyNote =>
      'Whatever is synced stays in your account and comes back when you sign in again.';

  @override
  String get localDataNoCopyNote =>
      'Without consent for health data, nothing is in your account: deleting is permanent.';

  @override
  String get localDataOldAccountNote =>
      'Whatever was synced stays in the old account.';

  @override
  String get localDataKeep => 'Keep';

  @override
  String get localDataDelete => 'Delete from this phone';

  @override
  String get localDataSwitchConfirm => 'Delete and use the new account';

  @override
  String get localDataBack => 'Back';

  @override
  String get accountSwitchEyebrow => 'ANOTHER ACCOUNT ON THIS PHONE';

  @override
  String get accountSwitchTitle => 'The data here belongs to another account';

  @override
  String accountSwitchLead(String email) {
    return 'You signed in as $email. The plan, workouts and photos on this phone belong to another Forma account, and two accounts\' data never mix.';
  }

  @override
  String get accountSwitchOnPhone => 'On this phone';

  @override
  String get accountSwitchUseNew => 'Use the new account';

  @override
  String get accountSwitchUseNewNote =>
      'The data on this phone is deleted, then the new account\'s data comes in.';

  @override
  String get accountSwitchCancel => 'Cancel';

  @override
  String get accountSwitchCancelNote =>
      'Signs you out of the new account. The data on this phone stays as it is.';

  @override
  String get accountSwitchFailed =>
      'We couldn\'t delete all the data. Try again.';

  @override
  String get welcomeCreateAccount => 'Create an account';

  @override
  String get welcomeWithoutAccount => 'Continue without an account';

  @override
  String get confirmContinuePlan => 'Continue with your plan';

  @override
  String get confirmEmailBanner => 'Confirm your email';

  @override
  String get confirmEmailBannerDetail => 'Syncing starts once you confirm.';

  @override
  String get communityAccountLead =>
      'Groups are for members with an account, so we know who\'s writing. Your plan and workouts work the same without one.';

  @override
  String communityAccountPendingLead(String email) {
    return 'Confirm your email to join the community. The link is in the email we sent to $email.';
  }

  @override
  String get confirmExpiredBanner => 'Your confirmation link has expired';

  @override
  String get confirmExpiredBannerDetail =>
      'Create your account again. Your plan stays on this phone.';

  @override
  String get confirmExpiredTitle => 'The link has expired';

  @override
  String confirmExpiredBody(String email) {
    return 'The account for $email wasn\'t confirmed within 7 days, so we deleted it. Your plan and workouts on this phone stay.';
  }

  @override
  String get confirmExpiredNote =>
      'Create your account again, with the same address or a different one.';

  @override
  String get confirmExpiredRecreate => 'Create your account again';

  @override
  String get confirmExpiredLater => 'Not now';

  @override
  String get confirmLinkFailed =>
      'The link has expired or was already used. Ask for a new one with “Resend email”.';

  @override
  String communityAccountExpiredLead(String email) {
    return 'The confirmation link sent to $email has expired and the account was deleted. Create it again to join the community.';
  }

  @override
  String get deleteAccountScreenTitle => 'Delete account';

  @override
  String get deleteAccountLead =>
      'Deletion is permanent: the account can\'t be recovered.';

  @override
  String get deleteAccountDeletedLabel => 'What gets deleted';

  @override
  String get deleteAccountDeletedAccount =>
      'Your account: email, password and the consents you gave';

  @override
  String get deleteAccountDeletedProfile =>
      'Your profile: name, phone, locality and avatar';

  @override
  String get deleteAccountDeletedHealth =>
      'The plan, schedule, workout history and nutrition data in your account';

  @override
  String get deleteAccountDeletedMessages => 'Your Community messages';

  @override
  String get deleteAccountKeptLabel => 'What stays';

  @override
  String get deleteAccountKeptReported =>
      'Reported messages under moderation: we keep them for at most 90 days, only for moderation, then they\'re deleted automatically.';

  @override
  String get deleteAccountKeptLog =>
      'The admin log keeps only the fact that an account was deleted and when, with no data about you.';

  @override
  String get deleteAccountPhoneLabel => 'On this phone';

  @override
  String get deleteAccountWipe => 'Also delete the data on this phone';

  @override
  String get deleteAccountWipeBody =>
      'The plan, schedule, workouts, nutrition data and progress photos.';

  @override
  String get deleteAccountKeepNote =>
      'If you leave this unchecked, the data stays on this phone: you can use it without an account or with a new one.';

  @override
  String get deleteAccountCalendarOn =>
      'Calendar sync is on: we\'ll also delete the Forma events from your calendar.';

  @override
  String get deleteAccountConfirmLabel => 'Confirmation';

  @override
  String get deleteAccountWordField => 'Type DELETE to confirm';

  @override
  String get deleteAccountWord => 'DELETE';

  @override
  String get deleteAccountUsePassword => 'Confirm with my password';

  @override
  String get deleteAccountUseWord => 'Confirm with DELETE';

  @override
  String get deleteAccountPasswordField => 'Account password';

  @override
  String get deleteAccountWrongPassword =>
      'That password isn\'t right. Your account wasn\'t deleted.';

  @override
  String get deleteAccountNotDeleted =>
      'Your account wasn\'t deleted and the data on this phone is still there.';

  @override
  String get deleteAccountButton => 'Delete account permanently';

  @override
  String get deleteAccountBusy => 'Deleting your account…';

  @override
  String get deleteAccountDoneTitle => 'Your account was deleted';

  @override
  String get deleteAccountCalendarFailed =>
      'The Forma events couldn\'t be removed from your calendar. Delete them in your Calendar app.';

  @override
  String get deleteAccountLocalFailed =>
      'Some data on this phone couldn\'t be deleted. To remove it, uninstall the app.';

  @override
  String get deleteAccountDoneOk => 'Got it';

  @override
  String get profileExportData => 'Export my data';

  @override
  String get profileExportDataValue => 'JSON file';

  @override
  String get exportTitle => 'Export my data';

  @override
  String get exportLead =>
      'A JSON file with your data from your account and from this phone. Any text editor can open it.';

  @override
  String get exportAccountLabel => 'From your account';

  @override
  String get exportAccountProfile =>
      'Your profile: name, email, phone, locality, avatar and the date you joined';

  @override
  String get exportAccountConsents =>
      'Your consent log: what you accepted or withdrew, with the document version and date';

  @override
  String get exportAccountHealth =>
      'The synced plan, schedule, workouts and nutrition data, if you allowed health data';

  @override
  String get exportPhoneLabel => 'From this phone';

  @override
  String get exportPhoneData =>
      'The plan, schedule, workout history and nutrition data';

  @override
  String get exportPhotosNote =>
      'Progress photos aren\'t in your account, so they\'re not in the file.';

  @override
  String get exportPersonalNote =>
      'The file contains personal data: keep it somewhere safe and only share it with people you trust.';

  @override
  String get exportDownload => 'Download the file';

  @override
  String get exportBusy => 'Preparing the file…';

  @override
  String exportSaved(String fileName) {
    return 'Saved $fileName.';
  }

  @override
  String get exportNotCreated => 'The file wasn\'t created.';

  @override
  String get exportSaveFailed => 'The file couldn\'t be saved. Try again.';

  @override
  String get deleteAccountExportFirst => 'Export your data first';

  @override
  String get adminWindowTitle => 'Forma · Admin';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminNotConfigured =>
      'The panel has no server configuration. Start it with --dart-define-from-file=env/dev.json (see README, “Admin panel, local”).';

  @override
  String get adminLoading => 'Loading…';

  @override
  String get adminSignInTitle => 'Sign in to the panel';

  @override
  String get adminSignInLead =>
      'Administrators only. After the password, the panel asks for the code from your authenticator app.';

  @override
  String get adminEmail => 'Email';

  @override
  String get adminPassword => 'Password';

  @override
  String get adminSignIn => 'Sign in';

  @override
  String get adminSignInMissing => 'Enter your email and password.';

  @override
  String get adminSignInFailed => 'The email or password is incorrect.';

  @override
  String get adminSignInNote =>
      'The session isn\'t kept in the browser: after reloading the page you sign in again, with the code. After 30 minutes without activity, the panel signs you out.';

  @override
  String adminIdleWarning(int seconds) {
    return 'No activity for almost 30 minutes. Signing you out in $seconds s.';
  }

  @override
  String get adminIdleAnnounce =>
      'No activity for almost 30 minutes. Signing you out in a minute.';

  @override
  String get adminIdleStay => 'Stay signed in';

  @override
  String get adminIdleSignedOut =>
      'We signed you out after 30 minutes without activity. Sign in again, with the code.';

  @override
  String get adminRateLimited => 'Too many attempts. Wait a few minutes.';

  @override
  String get adminVerifyTitle => 'Verification code';

  @override
  String get adminVerifyLead =>
      'Enter the 6-digit code from your authenticator app.';

  @override
  String get adminCodeLabel => '6-digit code';

  @override
  String get adminCodeInvalid => 'The code must be 6 digits.';

  @override
  String get adminCodeFailed =>
      'The code is wrong or has expired. Enter the new code from the app.';

  @override
  String get adminConfirm => 'Confirm';

  @override
  String get adminSignOut => 'Sign out';

  @override
  String get adminEnrollTitle => 'Two-step sign-in';

  @override
  String get adminEnrollLead =>
      'The panel requires a code from an authenticator app (for example Google Authenticator, Aegis or 1Password). Without it, the panel shows nothing.';

  @override
  String get adminEnrollStepScan =>
      '1. Scan the code with your authenticator app:';

  @override
  String get adminEnrollQrLabel =>
      'QR code with the key, for your authenticator app';

  @override
  String get adminEnrollStepKey => 'Or add the account manually with this key:';

  @override
  String adminEnrollKeyLabel(String key) {
    return 'Key: $key';
  }

  @override
  String get adminEnrollCopy => 'Copy key';

  @override
  String get adminEnrollCopied => 'Copied';

  @override
  String get adminEnrollCopyLink => 'Copy link';

  @override
  String get adminEnrollType => 'Type: time-based (TOTP), 6 digits.';

  @override
  String get adminEnrollLink => 'Or, if the app accepts links:';

  @override
  String get adminEnrollStepCode => '2. Enter the first code shown by the app:';

  @override
  String get adminNoAccessTitle => 'This account has no access';

  @override
  String get adminNoAccessLead =>
      'The panel is for administrators only. The role is granted only from the server console, not from the app.';

  @override
  String get adminSearchLabel => 'Search users';

  @override
  String get adminSearchPlaceholder =>
      'Search users (first name or exact email)';

  @override
  String adminUserChip(String name) {
    return '$name · Admin';
  }

  @override
  String get adminMfaActive => '2FA ON';

  @override
  String get adminNavLabel => 'Sections';

  @override
  String adminNavCount(String label, int count) {
    return '$label, $count';
  }

  @override
  String get adminNavRequests => 'Group requests';

  @override
  String get adminNavReports => 'Reports';

  @override
  String get adminNavUsers => 'Users and suspensions';

  @override
  String get adminNavAnnouncements => 'Area announcements';

  @override
  String get adminNavModerators => 'Local moderators';

  @override
  String get adminNavAudit => 'Action log';

  @override
  String get adminNavVersion => 'App · minimum version';

  @override
  String get adminAuditNote =>
      'Every action is written to the log, with the admin, the date and the reason. The log can\'t be deleted, not even by admins; entries older than 2 years are deleted automatically.';

  @override
  String get adminRequestsLead =>
      'One request per locality. Approving creates General, Beginners and Home workouts automatically.';

  @override
  String get adminStatPending => 'pending';

  @override
  String adminStatApproved(String month) {
    return 'approved in $month';
  }

  @override
  String get adminStatRejected => 'rejected';

  @override
  String get adminRequestsEmpty => 'No pending requests.';

  @override
  String get adminColLocality => 'Locality';

  @override
  String get adminColCounty => 'County';

  @override
  String get adminColRequestedBy => 'Requested by';

  @override
  String get adminColDate => 'Date';

  @override
  String get adminColModerator => 'Local moderator';

  @override
  String get adminColActions => 'Actions';

  @override
  String get adminColMessage => 'Message';

  @override
  String get adminColGroup => 'Group';

  @override
  String get adminColReason => 'Reason';

  @override
  String get adminColReports => 'Reports';

  @override
  String get adminColStatus => 'Status';

  @override
  String adminAccountSince(String month) {
    return 'account since $month';
  }

  @override
  String get adminYes => 'Yes';

  @override
  String get adminNo => 'No';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminReject => 'Reject';

  @override
  String get adminRejectEllipsis => 'Reject…';

  @override
  String adminActionFor(String action, String target) {
    return '$action: $target';
  }

  @override
  String adminRejectTitle(String area) {
    return 'Reject the request for $area';
  }

  @override
  String get adminRejectLead =>
      'The person who asked for the group sees the reason in the app.';

  @override
  String get adminRejectReason => 'Reason';

  @override
  String get adminRecentReports => 'Recent reports';

  @override
  String get adminReportsNote =>
      'Messages with 3 reports are hidden automatically until reviewed. Kept for at most 90 days.';

  @override
  String adminAllReports(int count) {
    return 'See all reports ($count)';
  }

  @override
  String get adminReportsOpen => 'To review';

  @override
  String get adminReportsHidden => 'Hidden by moderation';

  @override
  String get adminReportsEmpty => 'No reports.';

  @override
  String adminReportWorkout(String title) {
    return 'Workout: $title';
  }

  @override
  String adminReportGroup(String area, String group) {
    return '$area · $group';
  }

  @override
  String get adminGroupGeneral => 'General';

  @override
  String adminToday(String time) {
    return 'today, $time';
  }

  @override
  String adminYesterday(String time) {
    return 'yesterday, $time';
  }

  @override
  String get adminStatusAutoHidden => 'Auto-hidden';

  @override
  String get adminStatusInReview => 'In review';

  @override
  String get adminStatusHidden => 'Hidden';

  @override
  String get adminHide => 'Hide';

  @override
  String get adminDismissReport => 'Dismiss report';

  @override
  String get adminSuspendAuthor => 'Suspend author…';

  @override
  String adminSuspendTitle(String name) {
    return 'Suspend $name';
  }

  @override
  String get adminSuspendLead =>
      'The account loses access to Community (can\'t read, post or report). The plan and workouts keep working.';

  @override
  String get adminSuspendLength => 'Length';

  @override
  String get adminSuspendDay => '1 day';

  @override
  String get adminSuspendWeek => '7 days';

  @override
  String get adminSuspendMonth => '30 days';

  @override
  String get adminSuspendPermanent => 'Permanent';

  @override
  String get adminSuspendReason => 'Reason';

  @override
  String get adminSuspendReasonHint =>
      'The suspended person sees it in the app. At most 300 characters.';

  @override
  String get adminSuspend => 'Suspend';

  @override
  String get adminFailureNotAdmin =>
      'This account no longer has the admin role.';

  @override
  String get adminFailureMfa =>
      'The session needs the verification code again.';

  @override
  String get adminFailureStale =>
      'Something changed in the meantime (maybe another admin decided). The list has been updated.';

  @override
  String get adminFailureReasonRequired => 'Enter the reason.';

  @override
  String get adminFailureReasonTooLong =>
      'The reason has at most 300 characters.';

  @override
  String get adminFailureInvalidUntil => 'The end date must be in the future.';

  @override
  String get adminFailureSuspendSelf => 'You can\'t suspend yourself.';

  @override
  String get adminFailureSuspendAdmin =>
      'An admin can\'t be suspended from the panel.';

  @override
  String get adminFailureAlreadySuspended =>
      'The account already has an active suspension.';

  @override
  String get adminFailureNoSuspension =>
      'The account has no active suspension.';

  @override
  String get adminFailureUserNotFound => 'The account no longer exists.';

  @override
  String get adminFailureQueryTooShort => 'Enter at least 2 letters.';

  @override
  String get adminFailureTitleRequired => 'Enter the title.';

  @override
  String get adminFailureTitleTooLong => 'The title has at most 80 characters.';

  @override
  String get adminFailureBodyRequired => 'Enter the announcement text.';

  @override
  String get adminFailureBodyTooLong => 'The text has at most 500 characters.';

  @override
  String get adminFailureAreaNotFound => 'The area doesn\'t exist.';

  @override
  String get adminFailureAnnouncementEnded =>
      'The announcement has already ended.';

  @override
  String get adminFailureInvalidVersion =>
      'The version looks like 1.3.0 (three numbers).';

  @override
  String get adminFailureModeratorAdult => 'Local moderators are at least 18.';

  @override
  String get adminFailureModeratorArea =>
      'A local moderator must live in their area.';

  @override
  String get adminFailureGroupMissing => 'The area has no groups yet.';

  @override
  String get adminFailureAlreadyModerator =>
      'Already a local moderator in this area.';

  @override
  String get adminFailureNetwork =>
      'The server isn\'t responding. Check your internet connection and try again.';

  @override
  String get adminNone => '—';

  @override
  String get adminSearchAction => 'Search';

  @override
  String get adminSearchEmpty => 'No results.';

  @override
  String get adminChange => 'Change';

  @override
  String get adminClose => 'Close';

  @override
  String get adminColName => 'Name';

  @override
  String get adminColArea => 'Area';

  @override
  String get adminColAge => 'Age';

  @override
  String get adminColStart => 'Start';

  @override
  String get adminColEnd => 'End';

  @override
  String get adminColBy => 'By';

  @override
  String get adminColAnnouncement => 'Announcement';

  @override
  String get adminColPeriod => 'Period';

  @override
  String get adminColSince => 'Since';

  @override
  String get adminColWhen => 'When';

  @override
  String get adminColWho => 'Who';

  @override
  String get adminColAction => 'Action';

  @override
  String get adminColTarget => 'Target';

  @override
  String get adminColDetails => 'Details';

  @override
  String adminPlace(String locality, String county) {
    return '$locality, $county';
  }

  @override
  String get adminUsersLead =>
      'Search by first name (“Andrei”, “Andrei P”) or by the exact email. Results never show the email or phone.';

  @override
  String get adminUsersPrompt =>
      'Enter a first name or an email and press “Search”.';

  @override
  String get adminUsersEmpty => 'No accounts found.';

  @override
  String get adminAgeUnder16 => 'under 16';

  @override
  String get adminAgeTeen => '16–17';

  @override
  String get adminAgeAdult => '18+';

  @override
  String get adminTagAdmin => 'Admin';

  @override
  String get adminTagModerator => 'Local moderator';

  @override
  String get adminTagSuspended => 'Suspended';

  @override
  String get adminTagActive => 'Active';

  @override
  String adminSuspendedUntil(String date) {
    return 'until $date';
  }

  @override
  String get adminSuspendedPermanent => 'permanent suspension';

  @override
  String adminModeratorIn(String areas) {
    return 'moderator in $areas';
  }

  @override
  String get adminHistory => 'History';

  @override
  String get adminSuspendEllipsis => 'Suspend…';

  @override
  String get adminLiftEllipsis => 'Lift suspension…';

  @override
  String get adminLift => 'Lift suspension';

  @override
  String adminLiftTitle(String name) {
    return 'Lift the suspension for $name';
  }

  @override
  String get adminLiftLead =>
      'The account gets Community access back. The reason stays in the log.';

  @override
  String get adminGrantEllipsis => 'Local moderator…';

  @override
  String adminHistoryTitle(String name) {
    return 'Suspensions · $name';
  }

  @override
  String get adminHistoryEmpty => 'No suspensions.';

  @override
  String get adminSuspensionPermanent => 'permanent';

  @override
  String get adminSuspensionActive => 'Active';

  @override
  String get adminSuspensionLifted => 'Lifted';

  @override
  String get adminSuspensionEnded => 'Ended';

  @override
  String adminSuspensionLiftedDetail(String date, String reason) {
    return 'on $date: $reason';
  }

  @override
  String get adminAnnouncementsLead =>
      'They appear at the top of the Community chat for the area’s members, until they end or you stop them. Each person can close the announcement for themselves.';

  @override
  String get adminNewAnnouncement => 'New announcement…';

  @override
  String get adminAnnouncementsEmpty => 'No announcements.';

  @override
  String get adminAllAreas => 'All areas';

  @override
  String adminPeriodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String adminPeriodOpen(String start) {
    return 'from $start, until stopped';
  }

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusEnded => 'Stopped';

  @override
  String get adminEnd => 'Stop';

  @override
  String adminEndTitle(String title) {
    return 'Stop the announcement “$title”?';
  }

  @override
  String get adminEndLead =>
      'It disappears from the chat for all members of the area. It stays in the list and in the log.';

  @override
  String get adminAnnouncementDialogTitle => 'New announcement';

  @override
  String get adminAnnouncementArea => 'Area';

  @override
  String get adminAnnouncementOneArea => 'One area';

  @override
  String get adminAnnouncementTitleLabel => 'Title';

  @override
  String get adminAnnouncementBodyLabel => 'Text';

  @override
  String get adminAnnouncementBodyHint =>
      'At most 500 characters. Shown in full when the person taps the announcement.';

  @override
  String get adminAnnouncementLength => 'How long';

  @override
  String get adminAnnouncementOpen => 'Until stopped';

  @override
  String get adminPublish => 'Publish';

  @override
  String get adminAreaSearchLabel => 'Search the locality or sector';

  @override
  String get adminAreaRequired => 'Choose the area.';

  @override
  String get adminAreaNoGroups => 'no groups yet';

  @override
  String adminAreaOption(String name, String county) {
    return '$name, $county';
  }

  @override
  String get adminModeratorsLead =>
      'They moderate only their area’s groups: they hide and restore reported messages. They are adults and live in the area; if that stops being true, the role no longer applies.';

  @override
  String get adminAddModerator => 'Add moderator…';

  @override
  String get adminModeratorsEmpty => 'No local moderators.';

  @override
  String get adminModeratorInactive => 'Inactive';

  @override
  String get adminModeratorInactiveNote => 'no longer meets the conditions';

  @override
  String get adminRevoke => 'Remove role';

  @override
  String adminRevokeTitle(String name, String area) {
    return 'Remove $name’s role in $area?';
  }

  @override
  String get adminRevokeLead =>
      'They can no longer hide or restore messages in this area. They remain a member of the groups.';

  @override
  String get adminGrantTitle => 'New local moderator';

  @override
  String adminGrantTitleFor(String name) {
    return '$name: local moderator';
  }

  @override
  String get adminGrantLead =>
      'They must be at least 18 and live in the area; the area must already have groups.';

  @override
  String get adminUserSearchLabel =>
      'Search the account (first name or exact email)';

  @override
  String get adminUserRequired => 'Choose the account.';

  @override
  String get adminGrant => 'Grant role';

  @override
  String get adminAuditLead =>
      'Read-only: who, what, to whom and when. The log can’t be deleted, not even by admins; entries older than 2 years are deleted automatically.';

  @override
  String get adminAuditEmpty => 'The log is empty.';

  @override
  String get adminAuditSystem => 'System';

  @override
  String get adminAuditOlder => 'Older';

  @override
  String get adminAuditReload => 'Reload';

  @override
  String get adminAuditStart => 'Start of the log.';

  @override
  String get adminAuditRoleSet => 'Role changed';

  @override
  String get adminAuditAccountDeleted => 'Account deleted';

  @override
  String get adminAuditGroupsCreated => 'Groups created';

  @override
  String get adminAuditTermAdded => 'Filter word added';

  @override
  String get adminAuditTermRemoved => 'Filter word removed';

  @override
  String get adminAuditRequestApproved => 'Group request approved';

  @override
  String get adminAuditRequestRejected => 'Group request rejected';

  @override
  String get adminAuditModeratorGranted => 'Local moderator granted';

  @override
  String get adminAuditModeratorRevoked => 'Local moderator removed';

  @override
  String get adminAuditMessageHidden => 'Message hidden';

  @override
  String get adminAuditMessageRestored => 'Message restored';

  @override
  String get adminAuditUserSuspended => 'Account suspended';

  @override
  String get adminAuditUserUnsuspended => 'Suspension lifted';

  @override
  String get adminAuditAnnouncementCreated => 'Announcement published';

  @override
  String get adminAuditAnnouncementEnded => 'Announcement stopped';

  @override
  String get adminAuditMinVersion => 'Minimum version changed';

  @override
  String get adminAuditRetentionPurged => 'Automatic clean-up';

  @override
  String adminDetailReason(String reason) {
    return 'reason: $reason';
  }

  @override
  String adminDetailUntil(String date) {
    return 'until $date';
  }

  @override
  String adminDetailQuoted(String text) {
    return '“$text”';
  }

  @override
  String adminDetailRole(String role) {
    return 'role: $role';
  }

  @override
  String adminDetailVersion(String platform, String version) {
    return '$platform: $version';
  }

  @override
  String adminDetailRetention(int log, int suspensions, int accounts) {
    return 'Log: $log · suspensions: $suspensions · unconfirmed accounts: $accounts';
  }

  @override
  String get adminVersionLead =>
      'Phones with an older version see “Update the app” and can’t use the app until they update. With no minimum, nothing is required.';

  @override
  String get adminVersionAndroid => 'Android';

  @override
  String get adminVersionIos => 'iOS';

  @override
  String adminVersionCurrent(String version) {
    return 'Now: $version';
  }

  @override
  String get adminVersionNone => 'no minimum';

  @override
  String adminVersionLabel(String platform) {
    return 'Minimum $platform version';
  }

  @override
  String get adminVersionSave => 'Save…';

  @override
  String get adminVersionClear => 'No minimum…';

  @override
  String adminVersionConfirmTitle(String platform, String version) {
    return '$platform: minimum $version';
  }

  @override
  String adminVersionConfirmLead(String platform, String version) {
    return 'Anyone with an older version on $platform can’t use the app until they update. First check that version $version is published in the store.';
  }

  @override
  String get adminVersionSet => 'Set';

  @override
  String adminVersionClearTitle(String platform) {
    return '$platform: no minimum?';
  }

  @override
  String adminVersionClearLead(String platform) {
    return 'No version is blocked on $platform anymore.';
  }

  @override
  String get adminVersionRemove => 'Remove minimum';

  @override
  String get adminVersionSaved => 'Saved.';

  @override
  String get communityHomeRole => 'Home';

  @override
  String get communitySecondRole => 'Study or work';

  @override
  String get communitySwitcherLabel => 'Your communities';

  @override
  String communityZoneMeta(String county, String members) {
    return '$county · $members · approximate area';
  }

  @override
  String communityZoneMetaNoCounty(String members) {
    return '$members · approximate area';
  }

  @override
  String communityGroupsOf(String name) {
    return 'Groups in $name';
  }

  @override
  String get communityInfoTwo => 'Your communities and group details';

  @override
  String communityCountOfTwo(int count) {
    return '$count of 2';
  }

  @override
  String get communitiesTitle => 'Your communities';

  @override
  String get communitiesLead =>
      'You can be in up to two towns. Other members can\'t see which other community you\'re in.';

  @override
  String get communitiesBack => 'Back to Community';

  @override
  String get communitiesHomeLabel => 'Home · your account\'s town';

  @override
  String get communitiesSecondLabel => 'Where you study or work';

  @override
  String communitiesGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
      zero: 'no group yet',
    );
    return '$_temp0';
  }

  @override
  String communitiesSince(String date) {
    return 'since $date';
  }

  @override
  String get communitiesLeave => 'Leave';

  @override
  String communitiesLeaveName(String name) {
    return 'Leave $name';
  }

  @override
  String get communitiesAdd => 'Add a second community';

  @override
  String get communitiesAddLead => 'For the town where you study or work.';

  @override
  String communitiesRejoin(String name) {
    return 'Rejoin $name';
  }

  @override
  String get communitiesRejoinLead => 'The community of your account\'s town.';

  @override
  String communitiesWaitingTitle(String date) {
    return 'Second community from $date';
  }

  @override
  String communitiesWaitingLeft(String name, String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to go.',
      one: '1 day to go.',
    );
    return 'You left $name on $date. $_temp0';
  }

  @override
  String communitiesWaitingChanged(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to go.',
      one: '1 day to go.',
    );
    return 'Last change: $date. $_temp0';
  }

  @override
  String communitiesWaitingProgress(int percent) {
    return '$percent percent of the 30 days have passed';
  }

  @override
  String get communitiesHow => 'How it works';

  @override
  String get communitiesRule1 => 'Leave a community anytime, with no waiting.';

  @override
  String get communitiesRule2 =>
      'In your first 7 days you can change freely. After that, you can join a new community at most once every 30 days.';

  @override
  String get communitiesRule3 =>
      'The 30-day rule also applies when you change your account\'s town.';

  @override
  String get communitiesRule4 => 'A suspension applies in both communities.';

  @override
  String communitiesLeaveTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String communitiesLeaveNext(String date) {
    return 'You\'ll be able to join a new community from $date.';
  }

  @override
  String get communitiesLeaveFree =>
      'You\'re in your first 7 days: you can join another one anytime.';

  @override
  String get communitiesNoneLead =>
      'You\'re not in any community right now. You can join again from Your communities.';

  @override
  String communityChangeTooSoon(String date) {
    return 'You can join a new community from $date.';
  }

  @override
  String get communityChangeLimit =>
      'You\'re already in two communities. Leave one to join another.';

  @override
  String get communityChangeAlready => 'You\'re already in this community.';

  @override
  String get communityChangeNoGroups =>
      'This community has no groups yet. Request the group first.';

  @override
  String get communityChangeSuspended =>
      'Your account is suspended in Community.';

  @override
  String get communityChangeNetwork => 'No internet. Try again.';

  @override
  String get communityChangeRejected => 'That didn\'t work. Try again.';

  @override
  String get secondTitle => 'Second community';

  @override
  String get secondLead =>
      'For the town where you study or work. Pick it from the list; we don\'t use your phone\'s location.';

  @override
  String get secondBack => 'Back to Your communities';

  @override
  String get secondField => 'Town';

  @override
  String get secondPlaceholder => 'e.g. Cluj-Napoca, Iași, Timișoara';

  @override
  String get secondResults => 'Results';

  @override
  String secondResultMeta(String county, String groups, String members) {
    return '$county County · $groups · $members';
  }

  @override
  String secondResultNoGroup(String county) {
    return '$county County · no group yet, you can request one';
  }

  @override
  String get secondNoResults => 'No town found.';

  @override
  String secondNoticeFree(String date) {
    return 'You\'re in your first 7 days: until $date you can change freely. After that, one change every 30 days.';
  }

  @override
  String secondNoticeNormal(String date) {
    return 'Once you join, you can pick your next new community from $date. You can leave anytime.';
  }

  @override
  String secondNoticeLocked(String date) {
    return 'You can join a new community from $date. You can leave anytime.';
  }

  @override
  String secondJoin(String name) {
    return 'Join the $name community';
  }

  @override
  String secondRequest(String name) {
    return 'Request a group for $name';
  }

  @override
  String get secondRequestBack => 'Back to Second community';

  @override
  String get nutritionDataTitle => 'Your details';

  @override
  String get nutritionDataLead =>
      'We use them to work out how many calories you need a day. You can change them anytime.';

  @override
  String get nutritionWeight => 'Weight';

  @override
  String get nutritionHeight => 'Height';

  @override
  String get nutritionAge => 'Age';

  @override
  String get nutritionUnitKg => 'kg';

  @override
  String get nutritionUnitCm => 'cm';

  @override
  String get nutritionUnitYears => 'yrs';

  @override
  String get nutritionWeightError => 'Between 30 and 300 kg.';

  @override
  String get nutritionHeightError => 'Between 120 and 230 cm.';

  @override
  String get nutritionAgeError => 'Between 16 and 100.';

  @override
  String get nutritionSexLabel => 'Sex, for the formula';

  @override
  String get nutritionSexUnspecified => 'Not specified';

  @override
  String get nutritionSexUnspecifiedNote =>
      'We use the average of the two formulas: the result is less exact.';

  @override
  String get nutritionActivityLabel => 'How much you move outside the gym';

  @override
  String get nutritionActivitySitting => 'Mostly sitting';

  @override
  String get nutritionActivitySittingHint => 'Office, classes, at home';

  @override
  String get nutritionActivityStanding => 'On my feet part of the day';

  @override
  String get nutritionActivityStandingHint =>
      'Sales, teaching, lots of walking';

  @override
  String get nutritionActivityPhysical => 'Physical work';

  @override
  String get nutritionActivityPhysicalHint =>
      'Construction, deliveries, warehouse';

  @override
  String get nutritionActivityError => 'Choose the one that fits you.';

  @override
  String nutritionWorkoutsFromPlan(int count) {
    return 'We take your workouts from your plan: $count a week.';
  }

  @override
  String get nutritionLocalNote =>
      'They stay on your phone. They reach your account only with your consent for health data.';

  @override
  String get nutritionGoalTitle => 'What do you want to achieve?';

  @override
  String get nutritionGoalGroup => 'Goal';

  @override
  String get nutritionGoalMaintain => 'Maintain';

  @override
  String get nutritionGoalLose => 'Lose weight';

  @override
  String get nutritionGoalGain => 'Build muscle';

  @override
  String get nutritionRestrictionUnder18 =>
      'Under 18 we only calculate maintenance: your body is still growing and needs all its energy.';

  @override
  String get nutritionRestrictionAgeCategory =>
      'In Community you said you are under 18, so here we only calculate maintenance.';

  @override
  String get nutritionRestrictionLowBmi =>
      'For your weight we don\'t suggest losing weight. If you want to, talk to a doctor first.';

  @override
  String get nutritionMovedToMaintenance =>
      'The goal you chose is no longer available for your details, so your target is now set to Maintain.';

  @override
  String get nutritionTargetLabel => 'Your daily target';

  @override
  String get nutritionKcal => 'kcal';

  @override
  String get nutritionMaintainLine => 'You keep your current weight.';

  @override
  String nutritionPaceLine(String maintenance, String pace) {
    return 'Maintenance: $maintenance kcal · estimated pace: $pace kg a week';
  }

  @override
  String nutritionMaintenanceLine(String maintenance) {
    return 'Maintenance: $maintenance kcal';
  }

  @override
  String get nutritionProtein => 'Protein';

  @override
  String get nutritionFat => 'Fat';

  @override
  String get nutritionCarbs => 'Carbs';

  @override
  String nutritionGrams(String grams) {
    return '$grams g';
  }

  @override
  String get nutritionHow => 'How we calculated it';

  @override
  String get nutritionEstimateNote =>
      'These are estimates, not medical advice. If you are pregnant, have diabetes or another condition, talk to a doctor or a nutritionist first.';

  @override
  String get nutritionSaveTarget => 'Save target';

  @override
  String get nutritionHowResting => 'Resting metabolism';

  @override
  String nutritionHowRestingMale(String kg, int cm, int years) {
    return 'Mifflin-St Jeor formula: 10 × $kg kg + 6.25 × $cm cm − 5 × $years years + 5.';
  }

  @override
  String nutritionHowRestingFemale(String kg, int cm, int years) {
    return 'Mifflin-St Jeor formula: 10 × $kg kg + 6.25 × $cm cm − 5 × $years years − 161.';
  }

  @override
  String nutritionHowRestingAverage(String kg, int cm, int years) {
    return 'Mifflin-St Jeor formula: 10 × $kg kg + 6.25 × $cm cm − 5 × $years years − 78, the average for women and men. The result is less exact.';
  }

  @override
  String get nutritionHowMaintenance => 'Maintenance';

  @override
  String nutritionHowMaintenanceDetail(
    String factor,
    String activity,
    int count,
  ) {
    return 'Resting metabolism × $factor, the factor for “$activity” and $count workouts a week.';
  }

  @override
  String nutritionHowGoal(String goal) {
    return 'Target: $goal';
  }

  @override
  String get nutritionHowMaintainDetail => 'Same as maintenance.';

  @override
  String get nutritionHowLoseDetail =>
      'Maintenance − 15%, at most − 500 kcal and never below your resting metabolism.';

  @override
  String get nutritionHowGainDetail => 'Maintenance + 250 kcal.';

  @override
  String get nutritionHowMacros => 'Macronutrients';

  @override
  String get nutritionHowMacrosDetail =>
      'Protein: 1.6 g per kg. Fat: 27% of calories, at least 0.6 g per kg. Carbs: the rest of the calories.';

  @override
  String get nutritionHowPace => 'Estimated pace';

  @override
  String get nutritionHowPaceDetail =>
      'The daily difference from maintenance × 7 days, divided by 7 700 kcal per kg.';

  @override
  String get nutritionHowRounding =>
      'Calories are rounded to 10 kcal and macronutrients to 1 g.';

  @override
  String nutritionKcalValue(String kcal) {
    return '$kcal kcal';
  }

  @override
  String nutritionPaceValue(String pace) {
    return '$pace kg/wk';
  }

  @override
  String get nutritionToday => 'Nutrition today';

  @override
  String get nutritionAddMeal => 'Add meal';

  @override
  String get nutritionJournalLink => 'Journal';

  @override
  String nutritionOfTarget(String kcal) {
    return 'of $kcal kcal';
  }

  @override
  String get nutritionCaloriesToday => 'Calories today';

  @override
  String get nutritionCaloriesDay => 'Calories for the day';

  @override
  String nutritionMacroOf(String eaten, String target) {
    return '$eaten / $target g';
  }

  @override
  String nutritionMacroSemantics(String name, String eaten, String target) {
    return '$name: $eaten of $target g';
  }

  @override
  String get nutritionJournalTitle => 'Daily journal';

  @override
  String nutritionDayToday(String date) {
    return 'Today, $date';
  }

  @override
  String nutritionDayYesterday(String date) {
    return 'Yesterday, $date';
  }

  @override
  String get nutritionPreviousDay => 'Previous day';

  @override
  String get nutritionNextDay => 'Next day';

  @override
  String nutritionLeft(String kcal) {
    return '$kcal left';
  }

  @override
  String nutritionOver(String kcal) {
    return '$kcal kcal over your target';
  }

  @override
  String nutritionSummaryProtein(String target) {
    return '/ $target g protein';
  }

  @override
  String nutritionSummaryFat(String target) {
    return '/ $target g fat';
  }

  @override
  String nutritionSummaryCarbs(String target) {
    return '/ $target g carbs';
  }

  @override
  String get nutritionMealBreakfast => 'Breakfast';

  @override
  String get nutritionMealLunch => 'Lunch';

  @override
  String get nutritionMealDinner => 'Dinner';

  @override
  String get nutritionMealSnacks => 'Snacks';

  @override
  String nutritionAddTo(String meal) {
    return 'Add to $meal';
  }

  @override
  String get nutritionMealEmpty => 'Nothing yet. Add what you ate.';

  @override
  String get nutritionSearchFood => 'Search food';

  @override
  String get nutritionSearchLabel => 'Search for a food';

  @override
  String get nutritionSearchPlaceholder => 'e.g. boiled egg, rice, banana';

  @override
  String nutritionNoResults(String query) {
    return 'We couldn\'t find “$query”. Try a shorter name or a similar food.';
  }

  @override
  String get nutritionFoodsFailed => 'The food list couldn\'t be loaded.';

  @override
  String get nutritionRetry => 'Try again';

  @override
  String get nutritionUnknownFood => 'Unknown food';

  @override
  String get nutritionUnknownFoodNote =>
      'This food isn\'t in the list of this app version. You can move it to another meal or delete it.';

  @override
  String nutritionPer100g(String kcal) {
    return '$kcal kcal per 100 g';
  }

  @override
  String nutritionPerPiece(String kcal) {
    return '$kcal kcal each';
  }

  @override
  String nutritionPerSlice(String kcal) {
    return '$kcal kcal per slice';
  }

  @override
  String nutritionPerTablespoon(String kcal) {
    return '$kcal kcal per tablespoon';
  }

  @override
  String nutritionPerTeaspoon(String kcal) {
    return '$kcal kcal per teaspoon';
  }

  @override
  String nutritionPerCup(String kcal) {
    return '$kcal kcal per cup';
  }

  @override
  String nutritionFoodLine(String detail, String energy) {
    return '$detail · $energy';
  }

  @override
  String get nutritionSource => 'Source: USDA FoodData Central';

  @override
  String get nutritionUnitGroup => 'Unit';

  @override
  String get nutritionUnitPiece => 'piece';

  @override
  String nutritionAmountPiece(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount pieces',
      one: '$amount piece',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitSlice => 'slice';

  @override
  String nutritionAmountSlice(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount slices',
      one: '$amount slice',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitTablespoon => 'tablespoon';

  @override
  String nutritionAmountTablespoon(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount tablespoons',
      one: '$amount tablespoon',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitTeaspoon => 'teaspoon';

  @override
  String nutritionAmountTeaspoon(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount teaspoons',
      one: '$amount teaspoon',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitCup => 'cup';

  @override
  String nutritionAmountCup(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount cups',
      one: '$amount cup',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitGram => 'grams';

  @override
  String get nutritionLess => 'Less';

  @override
  String get nutritionMore => 'More';

  @override
  String nutritionApprox(String grams) {
    return '≈ $grams g';
  }

  @override
  String nutritionApproxNote(String grams, String note) {
    return '≈ $grams g, $note';
  }

  @override
  String get nutritionWeighed => 'weighed';

  @override
  String get nutritionAmountField => 'Amount';

  @override
  String get nutritionUnitG => 'g';

  @override
  String get nutritionGramsError => 'Between 1 and 2000 g.';

  @override
  String get nutritionProteinLower => 'protein';

  @override
  String get nutritionFatLower => 'fat';

  @override
  String get nutritionCarbsLower => 'carbs';

  @override
  String get nutritionMealGroup => 'Meal';

  @override
  String get nutritionSaveEntry => 'Save';

  @override
  String get nutritionDeleteEntry => 'Delete from journal';

  @override
  String get profileNutrition => 'Nutrition';

  @override
  String get profileNutritionOff => 'Off';

  @override
  String profileNutritionTarget(String kcal) {
    return 'Target: $kcal kcal';
  }

  @override
  String get nutritionSwitchTitle => 'Nutrition on';

  @override
  String get nutritionSwitchSubtitle =>
      'When off, the Today card and the journal disappear. Your data stays for when you turn it back on.';

  @override
  String get nutritionSettingsData => 'Details and target';

  @override
  String get nutritionDelete => 'Delete nutrition data';

  @override
  String get nutritionDeleteTitle => 'Delete nutrition data?';

  @override
  String get nutritionDeleteBody =>
      'This deletes your food journal, your target and the details it is calculated from: weight, height, age, sex and how active you are. They can\'t be recovered.';

  @override
  String get nutritionDeleteAccountNote =>
      'They are deleted from your phone and your account. They also disappear from your other phones with the same account, at the next sync.';

  @override
  String get nutritionDeletePhoneOnlyNote =>
      'For now they are deleted only from this phone. The copy in the account they were synced with stays: sign in to that account to delete it too.';

  @override
  String get nutritionDeleteKeptNote => 'Your plan, workouts and photos stay.';

  @override
  String get nutritionDeleteConfirm => 'Delete';

  @override
  String get nutritionDeleteBusy => 'Deleting…';

  @override
  String get nutritionDeleteCancel => 'Keep my data';

  @override
  String get nutritionDeleteAccountFailed =>
      'We couldn\'t delete the data from your account, so nothing was deleted. Check your internet connection and try again.';

  @override
  String get nutritionDeletePhoneFailed =>
      'Not all the data was deleted from your phone. Try again.';
}
