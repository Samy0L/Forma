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
  String get actionDone => 'Gata';

  @override
  String listTwo(String first, String second) {
    return '$first și $second';
  }

  @override
  String get welcomeHeroLabel => 'Recunoaștere aparat';

  @override
  String get welcomeHeroDetail => '· 2–24 kg';

  @override
  String get welcomeStep1 => 'Fotografiezi aparatele pe care le ai';

  @override
  String get welcomeStep2 => 'Alegi zilele în care te antrenezi';

  @override
  String get welcomeStep3 => 'Primești planul, pas cu pas';

  @override
  String get goalLead =>
      'Alege obiectivul principal. Planul se adaptează după el și îl poți schimba oricând.';

  @override
  String get injuriesAdd => 'Accidentări sau dureri? Adaugă (opțional)';

  @override
  String injuriesSummary(String areas) {
    return 'Dureri: $areas · Modifică';
  }

  @override
  String get injuriesSheetTitle => 'Accidentări sau dureri';

  @override
  String get injuriesSheetSubtitle =>
      'Planul ocolește exercițiile care solicită zonele marcate.';

  @override
  String get injuriesGroupLabel => 'Zone cu dureri';

  @override
  String get bodyAreaShoulder => 'Umăr';

  @override
  String get bodyAreaElbow => 'Cot';

  @override
  String get bodyAreaWrist => 'Încheietură';

  @override
  String get bodyAreaLowerBack => 'Spate jos';

  @override
  String get bodyAreaHip => 'Șold';

  @override
  String get bodyAreaKnee => 'Genunchi';

  @override
  String get bodyAreaAnkle => 'Gleznă';

  @override
  String get photosTitle => 'Pozele de start';

  @override
  String get photosLead =>
      'Peste o lună le compari cu pozele noi. Progresul se vede mai bine decât pe cântar.';

  @override
  String get photoAngleFront => 'Față';

  @override
  String get photoAngleSide => 'Profil';

  @override
  String get photoAngleBack => 'Spate';

  @override
  String photoAdd(String angle) {
    return 'Adaugă poza din $angle';
  }

  @override
  String photoRetake(String angle) {
    return 'Refă poza din $angle';
  }

  @override
  String get photosPrivateTitle => 'Le vezi doar tu';

  @override
  String get photosPrivateEncrypted => 'Criptate pe telefon și în cloud';

  @override
  String get photosPrivateBiometric => 'Deschise doar cu Face ID sau amprentă';

  @override
  String get photosPrivateNowhere =>
      'Nu apar nicăieri altundeva, nici în comunitate';

  @override
  String captureTitle(String angle, int current, int total) {
    return '$angle · $current/$total';
  }

  @override
  String get captureHintFront =>
      'Cu fața spre cameră, brațele ușor depărtate de corp.';

  @override
  String get captureHintSide =>
      'Cu profilul spre cameră, brațele pe lângă corp.';

  @override
  String get captureHintBack =>
      'Cu spatele spre cameră, brațele ușor depărtate de corp.';

  @override
  String captureHintTimer(int seconds) {
    return 'Sprijină telefonul și intră în cadru: ai $seconds secunde.';
  }

  @override
  String captureTimerOn(int seconds) {
    return 'Temporizator $seconds s';
  }

  @override
  String get captureTimerOff => 'Fără temporizator';

  @override
  String get captureTimerToggle => 'Schimbă temporizatorul';

  @override
  String get captureSwitchCamera => 'Schimbă camera';

  @override
  String get captureShutter => 'Fă poza';

  @override
  String get captureCancelTimer => 'Oprește numărătoarea';

  @override
  String get captureRetake => 'Refă';

  @override
  String get captureUse => 'Folosește poza';

  @override
  String get captureNotSaved => 'Poza nu se salvează în galeria telefonului.';

  @override
  String get cameraPermissionTitle => 'Pornește camera';

  @override
  String get cameraPermissionScanBody =>
      'Forma folosește camera doar ca să recunoască aparatele. Pozele nu ajung în galeria telefonului.';

  @override
  String get cameraPermissionPhotosBody =>
      'Pozele de start rămân doar în aplicație, nu în galeria telefonului.';

  @override
  String get cameraPermissionAllow => 'Permite accesul la cameră';

  @override
  String get cameraBlockedTitle => 'Camera e blocată';

  @override
  String get cameraBlockedBody =>
      'Ai refuzat accesul la cameră. Îl poți porni din Setări.';

  @override
  String get cameraOpenSettings => 'Deschide Setările';

  @override
  String get cameraUnavailableTitle => 'Camera nu e disponibilă';

  @override
  String get cameraUnavailableBody => 'Nu am putut porni camera.';

  @override
  String get scanHint =>
      'Încadrează un aparat întreg.\nPoți fotografia oricâte, pe rând.';

  @override
  String scanProfile(String profile) {
    return 'Profil: $profile';
  }

  @override
  String get scanProfileSubtitle =>
      'Aparatele fotografiate se salvează în profilul ales.';

  @override
  String scanConfidence(int percent) {
    return '· sigur $percent%';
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
      other: '$count de aparate',
      few: '$count aparate',
      one: '1 aparat',
    );
    return '$_temp0';
  }

  @override
  String scanSavedSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'salvate',
      one: 'salvat',
    );
    return '$_temp0';
  }

  @override
  String scanDone(int count) {
    return 'Gata ($count)';
  }

  @override
  String get scanGallery => 'Alege din galerie';

  @override
  String get scanShutter => 'Fotografiază';

  @override
  String get scanFlashOn => 'Pornește blițul';

  @override
  String get scanFlashOff => 'Oprește blițul';

  @override
  String get scanNothingFound =>
      'N-am recunoscut niciun aparat nou. Încearcă din alt unghi sau adaugă-l manual.';

  @override
  String get scanAnalyzing => 'Recunosc aparatul…';

  @override
  String get scanAddManually => 'Adaugă aparatele manual';

  @override
  String get equipmentTitle => 'Echipamentul tău';

  @override
  String get equipmentBackToCamera => 'Înapoi la cameră';

  @override
  String equipmentFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Am găsit $count de aparate',
      few: 'Am găsit $count aparate',
      one: 'Am găsit un aparat',
      zero: 'Niciun aparat încă',
    );
    return '$_temp0';
  }

  @override
  String get equipmentLead =>
      'Verifică lista. Atinge un aparat ca să-l corectezi.';

  @override
  String get equipmentEmptyLead =>
      'Fotografiază aparatele sau adaugă-le manual. Poți continua și fără ele: planul folosește greutatea corpului.';

  @override
  String equipmentContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuă cu $count de aparate',
      few: 'Continuă cu $count aparate',
      one: 'Continuă cu un aparat',
      zero: 'Continuă fără aparate',
    );
    return '$_temp0';
  }

  @override
  String equipmentUnsure(String first, String second) {
    return 'Nu sunt sigur: $first sau $second?';
  }

  @override
  String get equipmentConfirmTitle => 'Ce aparat e?';

  @override
  String get equipmentConfirmSubtitle =>
      'Alege varianta corectă. Planul folosește doar aparatele confirmate.';

  @override
  String get equipmentRemove => 'Nu am acest aparat';

  @override
  String get equipmentRemoveDetail => 'Îl scot din listă';

  @override
  String get equipmentAddSubtitle => 'Atinge un aparat pe care îl ai.';

  @override
  String get equipmentAllAdded =>
      'Ai adăugat toate aparatele pe care le cunosc.';

  @override
  String get equipmentChestPressLong => 'Presă piept la aparat';

  @override
  String get equipmentShoulderPress => 'Presă umeri';

  @override
  String get equipmentShoulderPressDetail => 'Șezând, cu greutăți pe ghidaj';

  @override
  String get equipmentLatPulldown => 'Aparat tras la piept';

  @override
  String get equipmentLatPulldownDetail => 'Bară lată, de sus';

  @override
  String get equipmentSeatedRow => 'Aparat ramat';

  @override
  String get equipmentSeatedRowDetail => 'Șezând, cu sprijin la piept';

  @override
  String get equipmentCableDetail => 'Reglabil sus–jos, 2 mânere';

  @override
  String get equipmentLegPress => 'Presă picioare';

  @override
  String get equipmentLegPressDetail => 'Înclinată la 45°';

  @override
  String get equipmentLegExtension => 'Aparat extensii picioare';

  @override
  String get equipmentLegExtensionDetail => 'Pentru coapsa din față';

  @override
  String get equipmentLegCurl => 'Aparat flexii picioare';

  @override
  String get equipmentLegCurlDetail => 'Pentru coapsa din spate';

  @override
  String get equipmentBenchDetail => 'Plată, înclinată, declinată';

  @override
  String get equipmentFlatBench => 'Bancă plată';

  @override
  String get equipmentFlatBenchDetail => 'Fixă';

  @override
  String get equipmentAdjustableDumbbellsDetail => 'Cu discuri sau selector';

  @override
  String get equipmentStraightBar => 'Bară dreaptă';

  @override
  String get equipmentEzBar => 'Bară EZ';

  @override
  String get equipmentBike => 'Bicicletă';

  @override
  String get equipmentBikeDetail => 'Pentru încălzire';

  @override
  String get strengthTitle => 'Ce ridici acum?';

  @override
  String get strengthLead =>
      'Greutatea cu care lucrezi deja și câte repetări faci cu ea. Așa nu stagnezi.';

  @override
  String strengthStart(int sets, int reps, String load) {
    return 'Pornești cu $sets × $reps la $load';
  }

  @override
  String strengthMax(double kg) {
    final intl.NumberFormat kgNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kgString = kgNumberFormat.format(kg);

    return '· maxim ~$kgString kg';
  }

  @override
  String get strengthTestSet => 'Set de test';

  @override
  String get strengthTestSetRest => 'la primul antrenament';

  @override
  String get strengthNote =>
      'Pornim la ~75% din maximul estimat, ca să faci 10 repetări curate. Când devin ușoare, creștem greutatea.';

  @override
  String get strengthGearChestPress => 'Aparat presă piept';

  @override
  String get strengthGearLegPress => 'Aparat la 45°';

  @override
  String get daysTitle => 'Când te antrenezi?';

  @override
  String get daysLead =>
      'La început recomandăm 3 zile, cu o zi de pauză între ele.';

  @override
  String daysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zile pe săptămână',
      one: 'zi pe săptămână',
    );
    return '$_temp0';
  }

  @override
  String get daysNone => 'Alege cel puțin o zi.';

  @override
  String get daysTipTooMany =>
      'Ca începător, 5+ zile cresc riscul de oboseală. Poți începe cu 3 și adaugi mai târziu.';

  @override
  String get daysTipConsecutive =>
      'Ai zile la rând. Planul le alternează pe grupe musculare, ca să te poți reface.';

  @override
  String daysPlanLength(int weeks) {
    return 'Plan pe $weeks săptămâni, cu progresie automată';
  }

  @override
  String get daysBuild => 'Construiește planul';

  @override
  String get splitFullBody => 'Corp întreg';

  @override
  String get splitUpperLower => 'Sus / Jos';

  @override
  String get splitPushPullLegs => 'Împins / Tras / Picioare';

  @override
  String get sessionFullBody => 'Corp întreg';

  @override
  String get sessionFullBodyA => 'Corp întreg A';

  @override
  String get sessionFullBodyB => 'Corp întreg B';

  @override
  String get sessionUpper => 'Partea de sus';

  @override
  String get sessionLegs => 'Picioare';

  @override
  String get sessionPush => 'Împins';

  @override
  String get sessionPull => 'Tras';

  @override
  String get sessionMobility => 'Mobilitate';

  @override
  String get planTitle => 'Planul tău';

  @override
  String planHeroTitle(String split, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '1 zi',
    );
    return '$split · $_temp0';
  }

  @override
  String get planGoalLose => 'Slăbire';

  @override
  String get planGoalTone => 'Tonifiere';

  @override
  String get planGoalHealth => 'Sănătate';

  @override
  String get planMachinesFromHome => 'aparate de acasă';

  @override
  String get levelIntermediate => 'Intermediar';

  @override
  String get planDaysLabel => 'Zilele planului';

  @override
  String planSetsHold(int sets, int seconds) {
    return '$sets × $seconds s';
  }

  @override
  String get planBodyweight => 'greutatea corpului';

  @override
  String get planPerLeg => 'pe picior';

  @override
  String get planPerArm => 'pe braț';

  @override
  String get planPerSide => 'pe parte';

  @override
  String get planTestSet => 'set de test';

  @override
  String get planWarmupMobilityDetail => '· mobilitate articulară';

  @override
  String get planProgressionTitle => 'Cum progresezi.';

  @override
  String get planProgressionBody =>
      'Când faci toate repetările două antrenamente la rând, cresc greutatea cu 2,5 kg. Tu doar urmezi planul.';

  @override
  String planInjuryNote(String areas) {
    return 'Am evitat exercițiile pentru $areas. Dacă durerea persistă, consultă un medic.';
  }

  @override
  String get planSaveAndStart => 'Salvează și începe';

  @override
  String get tabPlaceholderBody => 'Ecranul vine într-o etapă următoare.';

  @override
  String get debugResetData => 'Resetează datele (versiunea de test)';

  @override
  String get dataLossNotice =>
      'Nu am putut citi datele salvate, așa că am pornit de la zero.';

  @override
  String get exerciseChestPressShort => 'Presă piept';

  @override
  String get exerciseSeatedCableRowShort => 'Ramat la scripete';

  @override
  String get exerciseInclineDumbbellPress => 'Împins înclinat cu gantere';

  @override
  String get exerciseCableChestPress => 'Împins la scripete, din picioare';

  @override
  String get exerciseDumbbellFloorPress => 'Împins cu gantere de pe podea';

  @override
  String get exercisePushUp => 'Flotări';

  @override
  String get exerciseMachineShoulderPress => 'Împins umeri la aparat';

  @override
  String get exerciseDumbbellLateralRaise => 'Ridicări laterale cu gantere';

  @override
  String get exerciseSeatedCableRow => 'Ramat la scripete, șezând';

  @override
  String get exerciseMachineRow => 'Ramat la aparat';

  @override
  String get exerciseOneArmDumbbellRow => 'Ramat cu gantera, un braț';

  @override
  String get exerciseBarbellRow => 'Ramat cu bara';

  @override
  String get exerciseProneYRaise => 'Ridicări în Y, pe burtă';

  @override
  String get exerciseCableFacePull => 'Tras la față la scripete';

  @override
  String get exerciseMachineLatPulldown => 'Tras la piept la aparat';

  @override
  String get exerciseCableLatPulldown => 'Tras la piept la scripete';

  @override
  String get exerciseGobletSquat => 'Genuflexiuni goblet';

  @override
  String get exerciseChairSquat => 'Genuflexiuni la scaun';

  @override
  String get exerciseDumbbellLunge => 'Fandări cu gantere';

  @override
  String get exerciseBodyweightLunge => 'Fandări fără greutăți';

  @override
  String get exerciseLegExtension => 'Extensii picioare la aparat';

  @override
  String get exerciseLegCurl => 'Flexii picioare la aparat';

  @override
  String get exerciseDumbbellRomanianDeadlift =>
      'Îndreptări românești cu gantere';

  @override
  String get exerciseBarbellRomanianDeadlift => 'Îndreptări românești cu bara';

  @override
  String get exerciseGluteBridge => 'Ridicări de bazin';

  @override
  String get exerciseCalfRaise => 'Ridicări pe vârfuri';

  @override
  String get exerciseCableTricepsPushdown => 'Extensii triceps la scripete';

  @override
  String get exerciseDumbbellKickback => 'Extensii triceps cu gantera';

  @override
  String get exerciseDumbbellCurl => 'Flexii biceps cu gantere';

  @override
  String get exerciseCableCurl => 'Flexii biceps la scripete';

  @override
  String get exerciseBarbellCurl => 'Flexii biceps cu bara';

  @override
  String get exercisePlank => 'Plank';

  @override
  String get exerciseDeadBug => 'Dead bug';

  @override
  String get exerciseSidePlank => 'Plank lateral';

  @override
  String get exerciseCatCow => 'Pisică–cămilă';

  @override
  String get exerciseHipFlexorStretch => 'Întindere flexori șold';

  @override
  String get exerciseThoracicRotation => 'Rotații toracice';

  @override
  String get exerciseHamstringStretch => 'Întindere coapsă spate';

  @override
  String captureTimerShort(int seconds) {
    return '$seconds s';
  }

  @override
  String get captureTimerOffShort => 'Oprit';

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

  @override
  String get todayGreeting => 'Salut!';

  @override
  String get todayWeekLabel => 'Săptămâna aceasta';

  @override
  String todayDayDone(String day) {
    return '$day, făcut';
  }

  @override
  String todayDayToday(String day) {
    return '$day, azi';
  }

  @override
  String todayDayTodayDone(String day) {
    return '$day, azi, făcut';
  }

  @override
  String get todayWhenToday => 'Azi';

  @override
  String get todayWhenTomorrow => 'Mâine';

  @override
  String get todayWhenYesterday => 'Ieri';

  @override
  String todayCardMeta(String when, String length, String profile) {
    return '$when · $length · $profile';
  }

  @override
  String todayExercisesWarmup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de exerciții + încălzire',
      few: '$count exerciții + încălzire',
      one: '1 exercițiu + încălzire',
    );
    return '$_temp0';
  }

  @override
  String todayExercisesDone(int done, int total) {
    return '$done din $total exerciții făcute';
  }

  @override
  String get todayContinue => 'Continuă antrenamentul';

  @override
  String get todayEndWorkout => 'Încheie antrenamentul';

  @override
  String sessionMusclesLabel(String muscles) {
    return 'Mușchii lucrați: $muscles';
  }

  @override
  String todayRecordsIn(String month) {
    return 'Recorduri în $month';
  }

  @override
  String todayLastRecord(String record) {
    return 'ultimul: $record';
  }

  @override
  String get todayNoRecords => 'încă niciunul';

  @override
  String todayPhotosIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Pozele lunare, peste $days de zile',
      few: 'Pozele lunare, peste $days zile',
      one: 'Pozele lunare, mâine',
    );
    return '$_temp0';
  }

  @override
  String get todayPhotosToday => 'Pozele lunare, azi';

  @override
  String todayPhotosDate(String date) {
    return '$date · doar tu le vezi';
  }

  @override
  String get historyLossNotice =>
      'Nu am putut citi istoricul antrenamentelor, așa că a pornit de la zero.';

  @override
  String secondsShort(int seconds) {
    return '$seconds s';
  }

  @override
  String get muscleGroupLegs => 'picioare';

  @override
  String get muscleGroupBack => 'spate';

  @override
  String get muscleGroupChest => 'piept';

  @override
  String get muscleGroupShoulders => 'umeri';

  @override
  String get muscleGroupArms => 'brațe';

  @override
  String get muscleGroupAbs => 'abdomen';
}
