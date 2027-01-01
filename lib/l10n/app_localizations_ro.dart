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
  String get appUpdateTitle => 'Actualizează aplicația';

  @override
  String appUpdateLead(String version) {
    return 'Versiunea $version nu mai e acceptată. Instalează cea mai nouă versiune din magazinul de aplicații ca să continui.';
  }

  @override
  String get appUpdateData =>
      'Planul, antrenamentele și pozele rămân pe telefon.';

  @override
  String get appUpdateRetry => 'Verifică din nou';

  @override
  String get appUpdateOpenStore => 'Deschide magazinul';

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
  String get sexQuestion => 'Sex · opțional';

  @override
  String get sexFemale => 'Femeie';

  @override
  String get sexMale => 'Bărbat';

  @override
  String get sexUnspecified => 'Prefer să nu spun';

  @override
  String get sexNote => 'Schimbă doar greutățile de pornire și silueta.';

  @override
  String get focusQuestion => 'Pe ce vrei să insiști';

  @override
  String get focusBalanced => 'Echilibrat';

  @override
  String get focusLowerBody => 'Picioare și fesieri';

  @override
  String get focusUpperBody => 'Partea de sus';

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
  String get photosReminderTitle => 'Reminder pentru poze';

  @override
  String get photosReminderSubtitle => 'La 4 săptămâni, dimineața';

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
  String get planWarmupTreadmillDetail => '· mers pe bandă + mobilitate';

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
  String get exerciseDumbbellBenchPressShort => 'Împins cu gantere';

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
  String get restNotificationTitle => 'Pauza s-a terminat';

  @override
  String restNotificationBody(int set, int total, String exercise) {
    return 'Urmează seria $set din $total: $exercise.';
  }

  @override
  String get restNotificationChannel => 'Pauza dintre serii';

  @override
  String get restNotificationChannelDescription =>
      'Te anunță când se termină pauza, dacă ieși din aplicație în timpul antrenamentului.';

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
  String progressWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'antrenamente',
      one: 'antrenament',
    );
    return '$_temp0';
  }

  @override
  String get progressStreak => 'serie la rând';

  @override
  String get progressWeeksSuffix => ' săpt.';

  @override
  String progressNewRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recorduri noi',
      one: 'record nou',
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
  String get bodyFront => 'Față';

  @override
  String get bodyBack => 'Spate';

  @override
  String get tabBarLabel => 'Navigare principală';

  @override
  String tabUnread(String tab) {
    return '$tab, mesaje noi';
  }

  @override
  String tabModeration(String tab) {
    return '$tab, raportări noi de verificat';
  }

  @override
  String tabGroupAnswer(String tab) {
    return '$tab, răspuns la cererea de grup';
  }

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
      'Peste 4 săptămâni le compari cu pozele noi. Progresul se vede mai bine decât pe cântar.';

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
  String get photosPrivateEncrypted => 'Criptate pe telefon';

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
  String get captureGalleryCopy =>
      'Aplicația păstrează o copie privată. Originalul rămâne în galerie, neatins.';

  @override
  String get captureChooseAnother => 'Alege alta';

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
  String get scanUnsure =>
      'Nu sunt sigur ce aparat e. L-am pus în listă, cu „Confirmă”.';

  @override
  String get recognitionManualNoAccount =>
      'Recunoașterea automată merge doar cu un cont. Alege aparatul din listă.';

  @override
  String get recognitionManualNoConsent =>
      'Fără acordul pentru recunoașterea în cloud, alegi tu aparatul din listă.';

  @override
  String get recognitionManualOffline =>
      'Fără internet. Alege aparatul din listă.';

  @override
  String get recognitionManualDailyLimit =>
      'Ai folosit toate scanările de azi. Alege aparatul din listă.';

  @override
  String get recognitionManualFailed =>
      'Recunoașterea n-a mers acum. Alege aparatul din listă.';

  @override
  String get recognitionPickerUnsure =>
      'Nu sunt sigur ce aparat e. Alege varianta potrivită sau caută-l în listă.';

  @override
  String get recognitionPickerPhoto => 'Poza aparatului';

  @override
  String get recognitionPickerSearch => 'Caută aparatul';

  @override
  String get recognitionPickerSearchPlaceholder =>
      'ex. bancă, scripete, gantere';

  @override
  String get recognitionPickerVariants => 'Variante';

  @override
  String get recognitionPickerAll => 'Toate aparatele';

  @override
  String get recognitionPickerEmpty =>
      'Niciun aparat nu se potrivește. Încearcă alt cuvânt.';

  @override
  String get recognitionPickerEnable => 'Recunoaștere automată: activează';

  @override
  String get recognitionPickerShort => 'Alege-l din listă.';

  @override
  String recognitionPickerWithReason(String reason) {
    return '$reason Alege-l din listă.';
  }

  @override
  String get recognitionReasonNoAccount => 'Recunoașterea cere un cont.';

  @override
  String get recognitionReasonNoConsent => 'Fără acordul pentru cloud.';

  @override
  String get recognitionReasonOffline => 'Fără internet.';

  @override
  String get recognitionReasonDailyLimit =>
      'Ai folosit toate scanările de azi.';

  @override
  String get recognitionReasonFailed => 'Recunoașterea n-a mers acum.';

  @override
  String get recognitionReasonUnsure => 'Nu l-am recunoscut sigur.';

  @override
  String get scanPeopleHint => 'Fotografiază doar aparatul, fără oameni.';

  @override
  String get recognitionConsentTitle => 'Recunoaștere aparate în cloud';

  @override
  String get recognitionConsentLead =>
      'Ca să recunoască aparatul, Forma trimite poza la un model din cloud. Acordul e separat de celelalte.';

  @override
  String get recognitionConsentWhat =>
      'Ce pleacă: doar poza, micșorată, fără locație și fără numele tău.';

  @override
  String get recognitionConsentWhere =>
      'Unde: Google Vertex AI, cu procesarea în Uniunea Europeană.';

  @override
  String get recognitionConsentKept =>
      'Poza nu se păstrează la noi: nu se salvează pe serverul Forma și nu apare în jurnale.';

  @override
  String get recognitionConsentWithdraw =>
      'Îl retragi oricând din Profil › Acordurile tale. Fără el, alegi aparatul din listă.';

  @override
  String get recognitionConsentDetails =>
      'Detalii în Politica de confidențialitate';

  @override
  String get recognitionConsentAccept => 'Accept';

  @override
  String get recognitionConsentManual => 'Aleg manual';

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
  String get equipmentSeatedRowDetail => 'Cu sprijin la piept';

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
  String get equipmentTreadmill => 'Bandă de alergat';

  @override
  String get equipmentTreadmillDetail => 'Pentru încălzire';

  @override
  String get equipmentBenchPressStation => 'Bancă cu suport pentru împins';

  @override
  String get equipmentBenchPressStationDetail =>
      'Cu suporturi fixe pentru bară';

  @override
  String get equipmentSitUpBench => 'Bancă pentru abdomene';

  @override
  String get equipmentSitUpBenchDetail => 'Înclinată, cu role pentru picioare';

  @override
  String get equipmentRecognizeTitle => 'Cum îl recunoști';

  @override
  String get equipmentNotThis => 'Nu e acesta';

  @override
  String get equipmentHaveThis => 'Am acest aparat';

  @override
  String get equipmentPlaceGym => 'La sală';

  @override
  String get equipmentPlaceHome => 'Acasă';

  @override
  String get equipmentPlaceBoth => 'La sală sau acasă';

  @override
  String equipmentPlaceDetail(String place, String detail) {
    return '$place · $detail';
  }

  @override
  String equipmentImageOpen(String name) {
    return 'Cum arată: $name';
  }

  @override
  String equipmentImageAlt(String name, String description) {
    return '$name: $description';
  }

  @override
  String get equipmentRecognizeChestPress =>
      'Stai pe scaun, cu spatele pe spătar. Mânerele sunt în fața pieptului și le împingi înainte. Greutățile sunt într-o coloană, în spate, cu un știft pentru alegere.';

  @override
  String get equipmentImageChestPress =>
      'aparat cu scaun și spătar, cu mânere în fața pieptului și o coloană de greutăți în spate';

  @override
  String get equipmentRecognizeShoulderPress =>
      'Stai pe scaun, cu spatele pe spătar. Mânerele sunt la înălțimea umerilor sau mai sus și le împingi în sus, deasupra capului. Greutățile sunt într-o coloană, în spate, cu un știft pentru alegere.';

  @override
  String get equipmentImageShoulderPress =>
      'aparat cu scaun și spătar, cu mânere deasupra umerilor și o coloană de greutăți în spate';

  @override
  String get equipmentRecognizeLatPulldown =>
      'Are o bară lată, prinsă de un cablu deasupra capului, pe care o tragi în jos. Stai pe scaun, cu coapsele sub două role care te țin pe loc. Greutățile sunt într-o coloană, cu un știft pentru alegere.';

  @override
  String get equipmentImageLatPulldown =>
      'aparat cu scaun, două role pentru coapse și o bară lată prinsă sus de un cablu';

  @override
  String get equipmentRecognizeSeatedRow =>
      'Are o pernă înclinată, pe care îți sprijini pieptul, și două mânere pe care le tragi spre tine. La presa de piept e invers: ai spatele pe spătar și împingi.';

  @override
  String get equipmentImageSeatedRow =>
      'cadru înclinat, cu perne pentru piept sus, două mânere și discuri pe un braț jos';

  @override
  String get equipmentRecognizeCable =>
      'Are doi stâlpi, fiecare cu un cablu și un mâner. Scripetele urcă și coboară pe stâlp, deci poți trage de sus, din mijloc sau de jos. Fiecare parte are coloana ei de greutăți.';

  @override
  String get equipmentImageCable =>
      'doi stâlpi uniți sus, fiecare cu un scripete reglabil, un mâner și o coloană de greutăți';

  @override
  String get equipmentRecognizeLegPress =>
      'Stai pe un scaun lăsat pe spate, cu tălpile pe o placă mare. Împingi placa în sus, pe două șine înclinate. Discurile de greutate se pun pe părțile ei laterale.';

  @override
  String get equipmentImageLegPress =>
      'aparat cu scaun lăsat pe spate și o placă pentru tălpi pe șine înclinate, cu discuri pe laterale';

  @override
  String get equipmentRecognizeLegExtension =>
      'Stai pe scaun, cu spatele pe spătar. O rolă moale stă în fața gambelor, deasupra gleznelor, și o ridici îndreptând genunchii.';

  @override
  String get equipmentImageLegExtension =>
      'aparat cu scaun și spătar, cu o rolă jos, în fața gambelor, și o coloană de greutăți';

  @override
  String get equipmentRecognizeLegCurl =>
      'Te întinzi cu fața în jos pe o banchetă. O rolă moale stă în spatele gleznelor și o tragi spre fesieri, îndoind genunchii. Există și varianta în care stai pe scaun, tot cu rola în spatele gleznelor.';

  @override
  String get equipmentImageLegCurl =>
      'aparat cu o banchetă pe care te întinzi, role pentru picioare la un capăt și o coloană de greutăți';

  @override
  String get equipmentRecognizeBench =>
      'E o banchetă cu spătar care se ridică și se coboară în mai multe trepte. Sub spătar vezi un reglaj cu găuri sau cu trepte. Dacă spătarul nu se mișcă, e o bancă plată.';

  @override
  String get equipmentImageBench =>
      'bancă cu șezut și spătar ridicat, cu un reglaj cu găuri sub spătar';

  @override
  String get equipmentRecognizeFlatBench =>
      'E o banchetă dreaptă, dintr-o singură bucată. Nu are spătar care se ridică și nicio piesă de reglaj.';

  @override
  String get equipmentImageFlatBench =>
      'bancă dreaptă, dintr-o singură bucată, pe două picioare metalice';

  @override
  String get equipmentRecognizeDumbbells =>
      'Sunt greutăți pentru câte o mână, cu capete care nu se schimbă. Au de obicei numărul de kilograme scris pe ele și stau perechi, pe un suport.';

  @override
  String get equipmentImageDumbbells =>
      'două gantere cu capete hexagonale fixe';

  @override
  String get equipmentRecognizeAdjustableDumbbells =>
      'Sunt gantere la care schimbi greutatea. Unele au discuri prinse cu câte o piuliță la capete, altele stau într-un suport și au un selector.';

  @override
  String get equipmentImageAdjustableDumbbells =>
      'două gantere cu discuri prinse cu piulițe la capete';

  @override
  String get equipmentRecognizeStraightBar =>
      'E o bară lungă, cu loc pentru discuri la ambele capete. Partea de care o ții e dreaptă pe toată lungimea.';

  @override
  String get equipmentImageStraightBar =>
      'bară lungă și dreaptă, cu câte un disc la fiecare capăt';

  @override
  String get equipmentRecognizeEzBar =>
      'E o bară mai scurtă, cu partea de care o ții îndoită în zigzag. Discurile se pun la capete, ca la bara dreaptă.';

  @override
  String get equipmentImageEzBar =>
      'bară îndoită în zigzag la mijloc, cu câte un disc la fiecare capăt';

  @override
  String get equipmentRecognizePowerRack =>
      'E un cadru metalic înalt, cu găuri în stâlpi. Are suporturi pentru bară, două brațe de siguranță și o bară de tracțiuni sus.';

  @override
  String get equipmentImagePowerRack =>
      'cadru metalic înalt, cu bară de tracțiuni sus, suporturi pentru bară și două brațe de siguranță';

  @override
  String get equipmentRecognizeWallCable =>
      'E un singur stâlp, prins de perete, cu un cablu sus și unul jos. Greutatea o pui tu: discuri așezate pe o tijă, nu o coloană cu știft.';

  @override
  String get equipmentImageWallCable =>
      'stâlp prins de perete, cu un mâner sus, unul jos și discuri pe o tijă';

  @override
  String get equipmentRecognizeRomanChair =>
      'E o bancă înclinată, cu perne pentru șolduri și role care îți țin gleznele. Stai cu tălpile pe o placă, iar corpul rămâne liber de la șolduri în sus.';

  @override
  String get equipmentImageRomanChair =>
      'cadru înclinat, cu două perne pentru șolduri sus și două role pentru glezne jos';

  @override
  String get equipmentRecognizeLegAttachment =>
      'E o piesă prinsă la capătul unei bănci, cu role moi pentru picioare. Discurile se pun pe o tijă scurtă. Dacă are o coloană de greutăți, e un aparat de sală, nu un atașament.';

  @override
  String get equipmentImageLegAttachment =>
      'bancă având la un capăt un braț cu role pentru picioare și un disc pe o tijă';

  @override
  String get equipmentRecognizeAbWheel =>
      'E o roată mică, cu câte un mâner în fiecare parte. Nu are cadru sau greutăți: o rulezi pe podea, ținând de mânere.';

  @override
  String get equipmentImageAbWheel =>
      'roată mică, cu câte un mâner în fiecare parte';

  @override
  String get equipmentRecognizeBands =>
      'Sunt benzi din cauciuc, închise ca o buclă. Au lățimi diferite: cu cât banda e mai lată, cu atât se întinde mai greu.';

  @override
  String get equipmentImageBands =>
      'patru benzi elastice în formă de buclă, de lățimi diferite';

  @override
  String get equipmentRecognizeBike =>
      'Are șa, pedale și ghidon, ca o bicicletă, dar stă pe loc. Unele au o roată grea în față, altele un scaun cu spătar.';

  @override
  String get equipmentImageBike =>
      'bicicletă staționară cu șa, pedale, ghidon și o roată mare în față';

  @override
  String get equipmentRecognizeTreadmill =>
      'Are o bandă lată care se mișcă sub tine, bare de care te poți ține și un ecran în față. De obicei are și un buton de oprire și o cheie de siguranță cu șnur.';

  @override
  String get equipmentImageTreadmill =>
      'bandă lată pe un cadru jos, cu bare de sprijin și un ecran în față';

  @override
  String get equipmentRecognizeBenchPressStation =>
      'E o bancă plată lipită de doi stâlpi, cu suporturi pe care stă bara. Spre deosebire de un rack, nu are brațe de siguranță și nici bară de tracțiuni. Bara și discurile se adaugă separat, ca „Bară dreaptă”.';

  @override
  String get equipmentImageBenchPressStation =>
      'bancă plată cu doi stâlpi la un capăt, pe care stă o bară cu discuri';

  @override
  String get equipmentRecognizeSitUpBench =>
      'E o bancă înclinată, cu role din burete la capătul înalt, sub care îți fixezi picioarele. Te întinzi pe ea cu capul în jos. La banca romană, pernele sunt la șolduri, iar trunchiul rămâne liber.';

  @override
  String get equipmentImageSitUpBench =>
      'bancă înclinată, cu două perechi de role din burete la capătul înalt';

  @override
  String get equipmentPowerRack => 'Rack cu bară de tracțiuni';

  @override
  String get equipmentPowerRackDetail => 'Cu suporturi și brațe de siguranță';

  @override
  String get equipmentWallCable => 'Scripete de perete';

  @override
  String get equipmentWallCableDetail => 'Cablu sus și jos, discuri pe tijă';

  @override
  String get equipmentRomanChair => 'Bancă romană 45°';

  @override
  String get equipmentRomanChairDetail => 'Pentru hiperextensii';

  @override
  String get equipmentLegAttachment => 'Atașament picioare la bancă';

  @override
  String get equipmentLegAttachmentDetail =>
      'Extensii și flexii, discuri pe tijă';

  @override
  String get equipmentAbWheel => 'Roată pentru abdomen';

  @override
  String get equipmentAbWheelDetail => 'Pentru abdomen';

  @override
  String get equipmentBands => 'Benzi elastice';

  @override
  String get equipmentBandsDetail => 'Pentru tracțiuni asistate';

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
  String get sessionExtra => 'Antrenament în plus';

  @override
  String get calendarEventTitle => 'Forma · Antrenament';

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
  String get photosSavingSecurely => 'Se salvează în siguranță…';

  @override
  String get photosSaveFailedNotice =>
      'Pozele de start nu au putut fi salvate pe telefon.';

  @override
  String get debugResetData => 'Resetează datele (versiunea de test)';

  @override
  String get debugSendPhotoNotification => 'Trimite notificarea pozelor acum';

  @override
  String get dataLossNotice =>
      'Nu am putut citi datele salvate, așa că am pornit de la zero.';

  @override
  String get exerciseChestPressShort => 'Presă piept';

  @override
  String get exerciseSeatedCableRowShort => 'Ramat la scripete';

  @override
  String get exerciseInclineDumbbellPressShort => 'Împins înclinat';

  @override
  String get exerciseCableChestPressShort => 'Împins la scripete';

  @override
  String get exerciseDumbbellFloorPressShort => 'Împins de pe podea';

  @override
  String get exerciseMachineShoulderPressShort => 'Umeri la aparat';

  @override
  String get exerciseDumbbellLateralRaiseShort => 'Ridicări laterale';

  @override
  String get exerciseOneArmDumbbellRowShort => 'Ramat cu un braț';

  @override
  String get exerciseProneYRaiseShort => 'Ridicări în Y';

  @override
  String get exerciseCableFacePullShort => 'Tras la față';

  @override
  String get exerciseMachineLatPulldownShort => 'Tras la aparat';

  @override
  String get exerciseCableLatPulldownShort => 'Tras la scripete';

  @override
  String get exerciseLegExtensionShort => 'Extensii picioare';

  @override
  String get exerciseLegCurlShort => 'Flexii picioare';

  @override
  String get exerciseDumbbellRomanianDeadliftShort => 'Îndreptări cu gantere';

  @override
  String get exerciseBarbellRomanianDeadliftShort => 'Îndreptări cu bara';

  @override
  String get exerciseCableTricepsPushdownShort => 'Triceps la scripete';

  @override
  String get exerciseDumbbellKickbackShort => 'Triceps cu gantera';

  @override
  String get exerciseDumbbellCurlShort => 'Biceps cu gantere';

  @override
  String get exerciseCableCurlShort => 'Biceps la scripete';

  @override
  String get exerciseHipFlexorStretchShort => 'Întindere șold';

  @override
  String get exerciseHamstringStretchShort => 'Întindere coapsă';

  @override
  String get exerciseBarbellBenchPressShort => 'Împins cu bara';

  @override
  String get exerciseBarbellOverheadPressShort => 'Împins umeri cu bara';

  @override
  String get exerciseCableKneelingPulldownShort => 'Tras din genunchi';

  @override
  String get exerciseBandAssistedPullUpShort => 'Tracțiuni cu bandă';

  @override
  String get exerciseBarbellHipThrustShort => 'Hip thrust cu bara';

  @override
  String get exerciseLegExtensionBenchShort => 'Extensii la bancă';

  @override
  String get exerciseLegCurlBenchLyingShort => 'Flexii la bancă';

  @override
  String get exerciseCableGluteKickbackShort => 'Fesieri la scripete';

  @override
  String get exerciseEzBarSkullCrusherShort => 'Triceps cu bara EZ';

  @override
  String get exerciseCableKneelingCrunchShort => 'Abdomene la scripete';

  @override
  String get exerciseAbWheelRolloutKneelingShort => 'Roata pentru abdomen';

  @override
  String get exerciseDeclineBenchCrunchShort => 'Abdomene pe bancă';

  @override
  String get exerciseDeclineBenchKneeRaiseShort => 'Ridicări de genunchi';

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
  String get exerciseBarbellBenchPress => 'Împins la piept cu bara';

  @override
  String get exerciseBarbellOverheadPress => 'Împins deasupra capului cu bara';

  @override
  String get exerciseCableKneelingPulldown => 'Tras la scripete din genunchi';

  @override
  String get exerciseBandAssistedPullUp => 'Tracțiuni asistate cu bandă';

  @override
  String get exerciseBarbellBackSquat => 'Genuflexiuni cu bara';

  @override
  String get exerciseBarbellHipThrust => 'Ridicări de bazin cu bara';

  @override
  String get exerciseBackExtension45 => 'Hiperextensii la 45°';

  @override
  String get exerciseLegExtensionBench => 'Extensii picioare la bancă';

  @override
  String get exerciseLegCurlBenchLying => 'Flexii picioare culcat, la bancă';

  @override
  String get exerciseCableGluteKickback => 'Extensii fesieri la scripete';

  @override
  String get exerciseEzBarSkullCrusher => 'Extensii triceps culcat cu bara EZ';

  @override
  String get exerciseCableKneelingCrunch =>
      'Abdomene la scripete, din genunchi';

  @override
  String get exerciseAbWheelRolloutKneeling =>
      'Roata pentru abdomen, din genunchi';

  @override
  String get exerciseDeclineBenchCrunch => 'Abdomene pe banca declinată';

  @override
  String get exerciseDeclineBenchKneeRaise =>
      'Ridicări de genunchi pe banca declinată';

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
  String todayPhotosWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Peste $days de zile · doar tu le vezi',
      few: 'Peste $days zile · doar tu le vezi',
      one: 'Mâine · doar tu le vezi',
      zero: 'Azi · doar tu le vezi',
    );
    return '$_temp0';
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

  @override
  String exerciseIndex(String index, String total) {
    return '$index / $total';
  }

  @override
  String exerciseEyebrow(String muscle, String gear, String position) {
    return '$muscle · $gear · $position';
  }

  @override
  String get exercisePrimary => 'Principal';

  @override
  String get exerciseSecondary => 'Secundar';

  @override
  String exerciseRest(int seconds) {
    return 'pauză $seconds s';
  }

  @override
  String get exerciseMistakeLabel => 'Greșeală frecventă:';

  @override
  String get exerciseStartSet => 'Începe seria';

  @override
  String get exerciseStepsLabel => 'Pașii';

  @override
  String get playerDoseCaptionHold => 'Serii × secunde';

  @override
  String playerSilhouetteDescription(String muscles) {
    return 'Silueta cu mușchii lucrați evidențiați: $muscles.';
  }

  @override
  String playerClipDescription(String muscles) {
    return 'Clip în buclă care arată mișcarea. Mușchii lucrați: $muscles.';
  }

  @override
  String get positionStanding => 'în picioare';

  @override
  String get positionSeated => 'așezat';

  @override
  String get positionLying => 'culcat';

  @override
  String get positionFaceDown => 'pe burtă';

  @override
  String get positionPlank => 'în sprijin';

  @override
  String get positionSide => 'pe o parte';

  @override
  String get positionAllFours => 'în patru labe';

  @override
  String get positionKneeling => 'pe un genunchi';

  @override
  String get positionBenchSupported => 'sprijinit pe bancă';

  @override
  String get positionHandSupported => 'sprijinit pe o mână';

  @override
  String get positionBentOver => 'aplecat';

  @override
  String get positionOnKnees => 'pe genunchi';

  @override
  String get positionHanging => 'atârnat';

  @override
  String get muscleShoulders => 'umeri (deltoid)';

  @override
  String get muscleChest => 'piept';

  @override
  String get muscleBiceps => 'biceps';

  @override
  String get muscleTriceps => 'triceps';

  @override
  String get muscleForearms => 'antebrațe';

  @override
  String get muscleAbs => 'abdomen';

  @override
  String get muscleUpperBack => 'spatele de sus';

  @override
  String get muscleLowerBack => 'zona lombară';

  @override
  String get muscleGlutes => 'fesieri';

  @override
  String get muscleHips => 'șolduri';

  @override
  String get muscleQuads => 'cvadriceps';

  @override
  String get muscleHamstrings => 'ischiogambieri';

  @override
  String get muscleCalves => 'gambe';

  @override
  String get cueExhaleOnPush => 'Expiră când\nîmpingi';

  @override
  String get cueControlDown => 'Coboară\ncontrolat';

  @override
  String get cueShoulderBladesBack => 'Strânge\nomoplații';

  @override
  String get cueChestUp => 'Pieptul\nsus';

  @override
  String get cueBackStraight => 'Spatele\ndrept';

  @override
  String get cueCoreTight => 'Abdomenul\nstrâns';

  @override
  String get cueKneesOverToes => 'Genunchii spre\nvârfuri';

  @override
  String get cueHipsBack => 'Șoldurile\nspre spate';

  @override
  String get cueSqueezeGlutes => 'Strânge\nfesierii';

  @override
  String get cueElbowsStill => 'Coatele\nnemișcate';

  @override
  String get cuePullElbows => 'Trage cu\ncoatele';

  @override
  String get cueShouldersDown => 'Umerii\njos';

  @override
  String get cueBreatheSteady => 'Respiră\nconstant';

  @override
  String get cueHipsLevel => 'Șoldurile\nîn linie';

  @override
  String get cueSlowAndSmooth => 'Lent și\nfluid';

  @override
  String get cueHeelsDown => 'Călcâiele\npe sol';

  @override
  String get cuePauseAtTop => 'Pauză\nscurtă sus';

  @override
  String get cueLowerBackDown => 'Zona lombară\nlipită de sol';

  @override
  String get cueStretchNoPain => 'Întinde fără\ndurere';

  @override
  String get guideMachineChestPressStep1 =>
      'Reglează scaunul astfel încât mânerele să fie la nivelul pieptului.';

  @override
  String get guideMachineChestPressStep2 =>
      'Împinge mânerele înainte într-o secundă, fără să blochezi coatele.';

  @override
  String get guideMachineChestPressStep3 =>
      'Revino controlat în 2 secunde, până simți o întindere ușoară în piept.';

  @override
  String get guideMachineChestPressMistake =>
      'ridici umerii spre urechi. Ține-i jos, lipiți de spătar.';

  @override
  String get guideDumbbellBenchPressStep1 =>
      'Culcă-te pe bancă, cu tălpile pe sol și ganterele deasupra pieptului.';

  @override
  String get guideDumbbellBenchPressStep2 =>
      'Coboară controlat până când coatele ajung puțin sub nivelul băncii.';

  @override
  String get guideDumbbellBenchPressStep3 =>
      'Împinge înapoi în sus, aducând ganterele ușor una spre alta.';

  @override
  String get guideDumbbellBenchPressMistake =>
      'depărtezi coatele la 90° de corp. Ține-le la aproximativ 45°.';

  @override
  String get guideInclineDumbbellPressStep1 =>
      'Reglează banca la 30–45° și sprijină bine spatele și capul.';

  @override
  String get guideInclineDumbbellPressStep2 =>
      'Împinge ganterele în sus, deasupra umerilor, fără să le lovești.';

  @override
  String get guideInclineDumbbellPressStep3 =>
      'Coboară controlat până la nivelul pieptului de sus.';

  @override
  String get guideInclineDumbbellPressMistake =>
      'ridici fesele de pe bancă. Ține-le lipite și tălpile pe sol.';

  @override
  String get guideCableChestPressStep1 =>
      'Stai cu spatele la aparat, cu un picior în față, și ține mânerele la piept.';

  @override
  String get guideCableChestPressStep2 =>
      'Împinge înainte până aproape de brațe întinse, fără să blochezi coatele.';

  @override
  String get guideCableChestPressStep3 =>
      'Revino controlat, cu mâinile la nivelul pieptului.';

  @override
  String get guideCableChestPressMistake =>
      'te apleci mult în față. Stai drept, cu abdomenul strâns.';

  @override
  String get guideDumbbellFloorPressStep1 =>
      'Culcă-te pe spate, cu genunchii îndoiți și ganterele deasupra pieptului.';

  @override
  String get guideDumbbellFloorPressStep2 =>
      'Coboară până când brațele ating ușor solul.';

  @override
  String get guideDumbbellFloorPressStep3 =>
      'Împinge înapoi în sus, fără să blochezi coatele.';

  @override
  String get guideDumbbellFloorPressMistake =>
      'lași brațele să cadă pe sol. Coboară lent și atinge-l ușor.';

  @override
  String get guidePushUpStep1 =>
      'Sprijină mâinile puțin mai larg decât umerii; genunchii pot sta pe sol.';

  @override
  String get guidePushUpStep2 =>
      'Coboară pieptul spre sol, cu corpul în linie dreaptă.';

  @override
  String get guidePushUpStep3 => 'Împinge înapoi în sus, expirând.';

  @override
  String get guidePushUpMistake =>
      'lași șoldurile să cadă. Strânge abdomenul și fesierii.';

  @override
  String get guideCableFlyStep1 =>
      'Prinde mânerele cu coatele ușor îndoite și fă un pas în față.';

  @override
  String get guideCableFlyStep2 =>
      'Adu mâinile în fața pieptului, ca și cum ai îmbrățișa un copac.';

  @override
  String get guideCableFlyStep3 =>
      'Revino controlat, până simți o întindere ușoară în piept.';

  @override
  String get guideCableFlyMistake =>
      'îndoi și întinzi coatele. Păstrează-le la același unghi tot timpul.';

  @override
  String get guideMachineShoulderPressStep1 =>
      'Reglează scaunul astfel încât mânerele să fie la nivelul umerilor.';

  @override
  String get guideMachineShoulderPressStep2 =>
      'Împinge în sus până aproape de brațe întinse.';

  @override
  String get guideMachineShoulderPressStep3 =>
      'Coboară controlat până la nivelul urechilor.';

  @override
  String get guideMachineShoulderPressMistake =>
      'te desprinzi de spătar și arcuiești spatele. Ține spatele lipit.';

  @override
  String get guideDumbbellShoulderPressStep1 =>
      'Ține ganterele la nivelul urechilor, cu coatele sub încheieturi.';

  @override
  String get guideDumbbellShoulderPressStep2 =>
      'Împinge deasupra capului într-o secundă, până aproape de vertical.';

  @override
  String get guideDumbbellShoulderPressStep3 =>
      'Coboară controlat în 2 secunde, până la 90° la cot.';

  @override
  String get guideDumbbellShoulderPressMistake =>
      'arcuiești spatele. Strânge abdomenul.';

  @override
  String get guideDumbbellLateralRaiseStep1 =>
      'Stai drept, cu ganterele lângă corp și coatele ușor îndoite.';

  @override
  String get guideDumbbellLateralRaiseStep2 =>
      'Ridică brațele lateral până la nivelul umerilor.';

  @override
  String get guideDumbbellLateralRaiseStep3 =>
      'Coboară lent, fără să lași ganterele să cadă.';

  @override
  String get guideDumbbellLateralRaiseMistake =>
      'balansezi corpul ca să ridici greutatea. Alege gantere mai ușoare.';

  @override
  String get guideSeatedCableRowStep1 =>
      'Stai cu spatele drept, cu genunchii ușor îndoiți și brațele întinse în față.';

  @override
  String get guideSeatedCableRowStep2 =>
      'Trage mânerul spre abdomen, strângând omoplații.';

  @override
  String get guideSeatedCableRowStep3 =>
      'Revino controlat până la brațe întinse, fără să te apleci în față.';

  @override
  String get guideSeatedCableRowMistake =>
      'te lași pe spate ca să tragi. Mișcă doar brațele și omoplații.';

  @override
  String get guideMachineRowStep1 =>
      'Reglează pieptarul astfel încât să ajungi la mânere cu brațele întinse.';

  @override
  String get guideMachineRowStep2 =>
      'Trage mânerele spre tine, ducând coatele pe lângă corp.';

  @override
  String get guideMachineRowStep3 =>
      'Revino controlat, lăsând omoplații să se depărteze.';

  @override
  String get guideMachineRowMistake =>
      'ridici umerii spre urechi. Ține-i jos în timp ce tragi.';

  @override
  String get guideOneArmDumbbellRowStep1 =>
      'Sprijină o mână pe bancă, pe un scaun stabil sau pe genunchi, cu spatele drept.';

  @override
  String get guideOneArmDumbbellRowStep2 =>
      'Trage gantera spre șold, cu cotul aproape de corp.';

  @override
  String get guideOneArmDumbbellRowStep3 =>
      'Coboară controlat până la braț întins. Schimbă brațul.';

  @override
  String get guideOneArmDumbbellRowMistake =>
      'rotești trunchiul ca să ridici gantera. Ține umerii paraleli cu solul.';

  @override
  String get guideBarbellRowStep1 =>
      'Apleacă-te din șolduri, cu spatele drept și genunchii ușor îndoiți.';

  @override
  String get guideBarbellRowStep2 =>
      'Trage bara spre partea de jos a abdomenului.';

  @override
  String get guideBarbellRowStep3 => 'Coboară controlat până la brațe întinse.';

  @override
  String get guideBarbellRowMistake =>
      'rotunjești spatele. Ține pieptul sus și alege o greutate mai mică.';

  @override
  String get guideProneYRaiseStep1 =>
      'Culcă-te pe burtă, cu brațele întinse în față, în formă de Y.';

  @override
  String get guideProneYRaiseStep2 =>
      'Ridică brațele de pe sol, strângând omoplații.';

  @override
  String get guideProneYRaiseStep3 => 'Coboară lent înapoi.';

  @override
  String get guideProneYRaiseMistake =>
      'ridici capul și arcuiești gâtul. Privește în jos, spre sol.';

  @override
  String get guideCableFacePullStep1 =>
      'Prinde funia, cu scripetele reglat la nivelul feței.';

  @override
  String get guideCableFacePullStep2 =>
      'Trage funia spre față, depărtând mâinile și ținând coatele sus.';

  @override
  String get guideCableFacePullStep3 =>
      'Revino controlat până la brațe întinse.';

  @override
  String get guideCableFacePullMistake =>
      'te lași pe spate ca să tragi. Stai drept și mișcă doar brațele.';

  @override
  String get guideMachineLatPulldownStep1 =>
      'Fixează genunchii sub pernă și prinde bara puțin mai larg decât umerii.';

  @override
  String get guideMachineLatPulldownStep2 =>
      'Trage bara spre partea de sus a pieptului, ducând coatele în jos.';

  @override
  String get guideMachineLatPulldownStep3 =>
      'Revino controlat până la brațe întinse.';

  @override
  String get guideMachineLatPulldownMistake =>
      'tragi bara la ceafă. Trage-o mereu prin fața capului.';

  @override
  String get guideCableLatPulldownStep1 =>
      'Așază-te sub scripetele de sus și prinde bara puțin mai larg decât umerii.';

  @override
  String get guideCableLatPulldownStep2 =>
      'Trage bara spre partea de sus a pieptului, cu pieptul sus.';

  @override
  String get guideCableLatPulldownStep3 =>
      'Revino controlat, lăsând brațele să se întindă.';

  @override
  String get guideCableLatPulldownMistake =>
      'te lași mult pe spate. Înclină-te doar puțin.';

  @override
  String get guideLegPressStep1 =>
      'Pune tălpile pe platformă la lățimea umerilor, cu spatele lipit de spătar.';

  @override
  String get guideLegPressStep2 =>
      'Împinge platforma până aproape de picioare întinse, fără să blochezi genunchii.';

  @override
  String get guideLegPressStep3 =>
      'Coboară controlat cât poți fără să ridici fesele de pe scaun.';

  @override
  String get guideLegPressMistake =>
      'lași genunchii să cadă spre interior. Ține-i în direcția vârfurilor.';

  @override
  String get guideGobletSquatStep1 =>
      'Ține o ganteră vertical la piept, cu tălpile puțin mai larg decât umerii.';

  @override
  String get guideGobletSquatStep2 =>
      'Coboară ca și cum te-ai așeza, cu pieptul sus.';

  @override
  String get guideGobletSquatStep3 => 'Ridică-te împingând prin toată talpa.';

  @override
  String get guideGobletSquatMistake =>
      'ridici călcâiele de pe sol. Ține greutatea pe toată talpa.';

  @override
  String get guideChairSquatStep1 =>
      'Stai în fața unui scaun stabil, cu tălpile la lățimea umerilor.';

  @override
  String get guideChairSquatStep2 =>
      'Coboară controlat până atingi ușor scaunul cu fesele.';

  @override
  String get guideChairSquatStep3 => 'Ridică-te fără să te împingi cu mâinile.';

  @override
  String get guideChairSquatMistake =>
      'te lași să cazi pe scaun. Coboară lent, până doar atingi scaunul.';

  @override
  String get guideDumbbellLungeStep1 =>
      'Ține câte o ganteră în fiecare mână și fă un pas mare în față.';

  @override
  String get guideDumbbellLungeStep2 =>
      'Coboară până când ambii genunchi sunt îndoiți la aproximativ 90°.';

  @override
  String get guideDumbbellLungeStep3 =>
      'Împinge prin piciorul din față și revino. Schimbă piciorul.';

  @override
  String get guideDumbbellLungeMistake =>
      'genunchiul din față trece mult peste vârf. Fă un pas mai lung.';

  @override
  String get guideBodyweightLungeStep1 =>
      'Stai drept, cu mâinile pe șolduri, și fă un pas mare în față.';

  @override
  String get guideBodyweightLungeStep2 =>
      'Coboară până când genunchiul din spate se apropie de sol.';

  @override
  String get guideBodyweightLungeStep3 =>
      'Împinge prin piciorul din față și revino. Schimbă piciorul.';

  @override
  String get guideBodyweightLungeMistake =>
      'te apleci în față. Ține trunchiul drept.';

  @override
  String get guideLegExtensionStep1 =>
      'Reglează aparatul astfel încât perna să stea pe glezne.';

  @override
  String get guideLegExtensionStep2 =>
      'Întinde picioarele într-o secundă, până aproape de drept.';

  @override
  String get guideLegExtensionStep3 => 'Coboară controlat în 2 secunde.';

  @override
  String get guideLegExtensionMistake =>
      'ridici greutatea cu elan. Mișcă-te lent, cu o pauză scurtă sus.';

  @override
  String get guideLegCurlStep1 =>
      'Reglează aparatul astfel încât perna să stea puțin deasupra călcâielor.';

  @override
  String get guideLegCurlStep2 => 'Îndoaie genunchii, trăgând perna spre fese.';

  @override
  String get guideLegCurlStep3 =>
      'Revino controlat până aproape de picioare întinse.';

  @override
  String get guideLegCurlMistake =>
      'ridici șoldurile de pe aparat. Ține-le lipite de pernă.';

  @override
  String get guideDumbbellRomanianDeadliftStep1 =>
      'Ține ganterele în fața coapselor, cu genunchii ușor îndoiți.';

  @override
  String get guideDumbbellRomanianDeadliftStep2 =>
      'Împinge șoldurile spre spate și coboară ganterele pe lângă picioare, cu spatele drept.';

  @override
  String get guideDumbbellRomanianDeadliftStep3 =>
      'Ridică-te strângând fesierii, până ești drept.';

  @override
  String get guideDumbbellRomanianDeadliftMistake =>
      'rotunjești spatele ca să cobori mai jos. Coboară doar cât îți rămâne spatele drept.';

  @override
  String get guideBarbellRomanianDeadliftStep1 =>
      'Ține bara în fața coapselor, cu mâinile la lățimea umerilor.';

  @override
  String get guideBarbellRomanianDeadliftStep2 =>
      'Împinge șoldurile spre spate și coboară bara pe lângă picioare, cu spatele drept.';

  @override
  String get guideBarbellRomanianDeadliftStep3 =>
      'Ridică-te strângând fesierii, până ești drept.';

  @override
  String get guideBarbellRomanianDeadliftMistake =>
      'îndepărtezi bara de picioare. Ține-o aproape de corp tot timpul.';

  @override
  String get guideGluteBridgeStep1 =>
      'Culcă-te pe spate, cu genunchii îndoiți și tălpile pe sol.';

  @override
  String get guideGluteBridgeStep2 =>
      'Ridică șoldurile strângând fesierii, până corpul e în linie de la umeri la genunchi.';

  @override
  String get guideGluteBridgeStep3 => 'Coboară lent înapoi.';

  @override
  String get guideGluteBridgeMistake =>
      'arcuiești zona lombară sus. Oprește-te când corpul e în linie.';

  @override
  String get guideCalfRaiseStep1 =>
      'Stai drept, cu tălpile la lățimea șoldurilor; te poți sprijini de un perete.';

  @override
  String get guideCalfRaiseStep2 => 'Ridică-te pe vârfuri cât de sus poți.';

  @override
  String get guideCalfRaiseStep3 => 'Coboară lent călcâiele înapoi.';

  @override
  String get guideCalfRaiseMistake =>
      'sari în loc să te ridici. Mișcă-te lent, cu o pauză scurtă sus.';

  @override
  String get guideCableTricepsPushdownStep1 =>
      'Prinde mânerul cu coatele lângă corp.';

  @override
  String get guideCableTricepsPushdownStep2 =>
      'Împinge în jos până la brațe întinse.';

  @override
  String get guideCableTricepsPushdownStep3 =>
      'Revino controlat, fără să miști coatele.';

  @override
  String get guideCableTricepsPushdownMistake =>
      'îți duci coatele în față. Ține-le lipite de corp.';

  @override
  String get guideDumbbellKickbackStep1 =>
      'Sprijină o mână pe bancă, pe un scaun stabil sau pe genunchi și ține brațul cu gantera lipit de corp, cu cotul îndoit.';

  @override
  String get guideDumbbellKickbackStep2 =>
      'Întinde brațul spre spate, până e drept.';

  @override
  String get guideDumbbellKickbackStep3 =>
      'Revino lent, mișcând doar antebrațul. Schimbă brațul.';

  @override
  String get guideDumbbellKickbackMistake =>
      'balansezi brațul. Ține partea de sus a brațului nemișcată.';

  @override
  String get guideDumbbellCurlStep1 =>
      'Stai drept, cu ganterele lângă corp și palmele spre înainte.';

  @override
  String get guideDumbbellCurlStep2 =>
      'Îndoaie coatele și ridică ganterele spre umeri.';

  @override
  String get guideDumbbellCurlStep3 => 'Coboară lent până la brațe întinse.';

  @override
  String get guideDumbbellCurlMistake =>
      'balansezi corpul ca să ridici. Ține coatele lângă corp.';

  @override
  String get guideCableCurlStep1 =>
      'Prinde bara de la scripetele de jos, cu palmele în sus.';

  @override
  String get guideCableCurlStep2 => 'Îndoaie coatele și adu bara spre piept.';

  @override
  String get guideCableCurlStep3 => 'Coboară lent, fără să miști coatele.';

  @override
  String get guideCableCurlMistake =>
      'îți duci coatele în față. Ține-le lângă corp.';

  @override
  String get guideBarbellCurlStep1 =>
      'Prinde bara la lățimea umerilor, cu palmele în sus; la bara EZ, pe porțiunile înclinate.';

  @override
  String get guideBarbellCurlStep2 =>
      'Îndoaie coatele și ridică bara spre piept.';

  @override
  String get guideBarbellCurlStep3 => 'Coboară lent până la brațe întinse.';

  @override
  String get guideBarbellCurlMistake =>
      'te lași pe spate ca să ridici. Stai drept și alege o greutate mai mică.';

  @override
  String get guidePlankStep1 =>
      'Sprijină antebrațele pe sol, cu coatele sub umeri.';

  @override
  String get guidePlankStep2 =>
      'Întinde picioarele și ține corpul în linie dreaptă de la cap la călcâie.';

  @override
  String get guidePlankStep3 =>
      'Respiră constant; oprește-te când nu mai poți păstra poziția.';

  @override
  String get guidePlankMistake =>
      'lași șoldurile să cadă. Strânge abdomenul și fesierii.';

  @override
  String get guideDeadBugStep1 =>
      'Culcă-te pe spate, cu brațele în sus și genunchii îndoiți la 90°.';

  @override
  String get guideDeadBugStep2 =>
      'Întinde încet un braț și piciorul opus spre sol.';

  @override
  String get guideDeadBugStep3 => 'Revino și schimbă partea.';

  @override
  String get guideDeadBugMistake =>
      'ridici zona lombară de pe sol. Ține-o lipită tot timpul.';

  @override
  String get guideSidePlankStep1 =>
      'Culcă-te pe o parte, sprijinit pe antebraț, cu cotul sub umăr.';

  @override
  String get guideSidePlankStep2 =>
      'Ridică șoldurile până corpul e în linie dreaptă.';

  @override
  String get guideSidePlankStep3 => 'Menține poziția, apoi schimbă partea.';

  @override
  String get guideSidePlankMistake =>
      'lași șoldul să coboare. Împinge-l ușor în sus.';

  @override
  String get guideCatCowStep1 =>
      'Stai în patru labe, cu mâinile sub umeri și genunchii sub șolduri.';

  @override
  String get guideCatCowStep2 => 'Rotunjește spatele spre tavan, expirând.';

  @override
  String get guideCatCowStep3 =>
      'Coboară abdomenul și ridică privirea, inspirând.';

  @override
  String get guideCatCowMistake =>
      'te grăbești. Mișcă-te lent, în ritmul respirației.';

  @override
  String get guideHipFlexorStretchStep1 =>
      'Așază-te pe un genunchi, cu celălalt picior în față.';

  @override
  String get guideHipFlexorStretchStep2 =>
      'Împinge ușor șoldurile înainte, până simți o întindere în fața coapsei din spate.';

  @override
  String get guideHipFlexorStretchStep3 =>
      'Menține poziția și respiră, apoi schimbă piciorul.';

  @override
  String get guideHipFlexorStretchMistake =>
      'arcuiești zona lombară. Strânge fesierul piciorului din spate.';

  @override
  String get guideThoracicRotationStep1 =>
      'Stai în patru labe și pune o mână la ceafă.';

  @override
  String get guideThoracicRotationStep2 =>
      'Rotește cotul spre tavan, urmărindu-l cu privirea.';

  @override
  String get guideThoracicRotationStep3 => 'Revino lent, apoi schimbă partea.';

  @override
  String get guideThoracicRotationMistake =>
      'miști șoldurile odată cu umerii. Ține șoldurile nemișcate.';

  @override
  String get guideHamstringStretchStep1 =>
      'Stai pe sol, cu un picior întins și celălalt îndoit.';

  @override
  String get guideHamstringStretchStep2 =>
      'Apleacă-te din șolduri spre piciorul întins, cu spatele drept.';

  @override
  String get guideHamstringStretchStep3 =>
      'Menține poziția fără să forțezi, apoi schimbă piciorul.';

  @override
  String get guideHamstringStretchMistake =>
      'rotunjești spatele ca să ajungi la vârf. Apleacă-te doar cât rămâne spatele drept.';

  @override
  String get guideBarbellBenchPressStep1 =>
      'Întins pe bancă, cu ochii sub bară și tălpile pe sol, prinde bara puțin mai larg decât umerii.';

  @override
  String get guideBarbellBenchPressStep2 =>
      'Coboară bara controlat până atinge ușor pieptul, cu coatele puțin spre corp.';

  @override
  String get guideBarbellBenchPressStep3 =>
      'Împinge bara în sus, expirând, până la brațe întinse. La greutăți mari, lucrează cu cineva lângă tine.';

  @override
  String get guideBarbellBenchPressMistake =>
      'lași coatele să plece lateral, în linie cu umerii. Ține-le puțin spre corp.';

  @override
  String get guideBarbellOverheadPressStep1 =>
      'Ține bara pe umeri, cu mâinile puțin mai larg decât umerii și picioarele la lățimea șoldurilor.';

  @override
  String get guideBarbellOverheadPressStep2 =>
      'Strânge abdomenul și fesierii, apoi împinge bara drept în sus, ducând capul puțin înapoi.';

  @override
  String get guideBarbellOverheadPressStep3 =>
      'Coboară bara controlat înapoi pe umeri.';

  @override
  String get guideBarbellOverheadPressMistake =>
      'te arcuiești pe spate ca să împingi. Strânge abdomenul și fesierii.';

  @override
  String get guideCableKneelingPulldownStep1 =>
      'Îngenunchează în fața scripetelui de sus și prinde mânerele cu brațele întinse.';

  @override
  String get guideCableKneelingPulldownStep2 =>
      'Trage coatele în jos, spre coaste, cu pieptul sus.';

  @override
  String get guideCableKneelingPulldownStep3 =>
      'Lasă mânerele să urce controlat până la brațe întinse.';

  @override
  String get guideCableKneelingPulldownMistake =>
      'tragi cu tot corpul, lăsându-te pe spate. Ține trunchiul nemișcat.';

  @override
  String get guideBandAssistedPullUpStep1 =>
      'Prinde banda de bară și pune un genunchi sau o talpă în ea; apucă bara puțin mai larg decât umerii.';

  @override
  String get guideBandAssistedPullUpStep2 =>
      'Trage coatele în jos până ajunge bărbia deasupra barei.';

  @override
  String get guideBandAssistedPullUpStep3 =>
      'Coboară lent până la brațe întinse.';

  @override
  String get guideBandAssistedPullUpMistake =>
      'te balansezi ca să urci. Pornește fiecare repetare din brațe întinse, fără elan.';

  @override
  String get guideBarbellBackSquatStep1 =>
      'Așază bara pe spatele umerilor, ieși din suport și pune picioarele la lățimea umerilor.';

  @override
  String get guideBarbellBackSquatStep2 =>
      'Coboară ca și cum te-ai așeza, cu pieptul sus și genunchii în direcția vârfurilor.';

  @override
  String get guideBarbellBackSquatStep3 =>
      'Ridică-te împingând în tălpi, până ești drept.';

  @override
  String get guideBarbellBackSquatMistake =>
      'ți se rotunjește spatele jos. Coboară doar cât rămâne spatele drept.';

  @override
  String get guideBarbellHipThrustStep1 =>
      'Sprijină partea de sus a spatelui de marginea băncii, cu bara peste șolduri și tălpile pe sol.';

  @override
  String get guideBarbellHipThrustStep2 =>
      'Ridică șoldurile strângând fesierii, până corpul e drept de la umeri la genunchi.';

  @override
  String get guideBarbellHipThrustStep3 => 'Coboară controlat.';

  @override
  String get guideBarbellHipThrustMistake =>
      'te arcuiești din spate sus. Privește în față și ridică din fesieri.';

  @override
  String get guideBackExtension45Step1 =>
      'Fixează gleznele sub suport, cu marginea pernei puțin sub șolduri.';

  @override
  String get guideBackExtension45Step2 =>
      'Coboară trunchiul din șolduri, cu spatele drept.';

  @override
  String get guideBackExtension45Step3 =>
      'Ridică-te strângând fesierii, până corpul e în linie dreaptă.';

  @override
  String get guideBackExtension45Mistake =>
      'urci peste linia corpului, arcuind spatele. Oprește-te când ești drept.';

  @override
  String get guideLegExtensionBenchStep1 =>
      'Stai pe bancă, cu gleznele sub rola de jos a atașamentului.';

  @override
  String get guideLegExtensionBenchStep2 =>
      'Întinde picioarele până sunt drepte, cu o scurtă pauză sus.';

  @override
  String get guideLegExtensionBenchStep3 => 'Coboară controlat.';

  @override
  String get guideLegExtensionBenchMistake =>
      'lași greutatea să cadă. Coboară lent, în 2 secunde.';

  @override
  String get guideLegCurlBenchLyingStep1 =>
      'Culcă-te cu fața în jos pe bancă, cu rola deasupra călcâielor.';

  @override
  String get guideLegCurlBenchLyingStep2 =>
      'Îndoaie genunchii și adu rola spre fesieri, cu șoldurile lipite de bancă.';

  @override
  String get guideLegCurlBenchLyingStep3 => 'Întinde picioarele controlat.';

  @override
  String get guideLegCurlBenchLyingMistake =>
      'îți ridici șoldurile de pe bancă. Ține-le lipite și folosește o greutate mai mică.';

  @override
  String get guideCableGluteKickbackStep1 =>
      'Prinde manșeta de gleznă la cablul de jos și ține-te de cadru cu mâinile.';

  @override
  String get guideCableGluteKickbackStep2 =>
      'Du piciorul în spate strângând fesierul, cu spatele drept.';

  @override
  String get guideCableGluteKickbackStep3 =>
      'Revino controlat, apoi schimbă piciorul.';

  @override
  String get guideCableGluteKickbackMistake =>
      'arcuiești spatele ca să duci piciorul mai sus. Mișcă doar din șold.';

  @override
  String get guideEzBarSkullCrusherStep1 =>
      'Întins pe bancă, ține bara EZ deasupra pieptului, cu brațele întinse.';

  @override
  String get guideEzBarSkullCrusherStep2 =>
      'Îndoaie doar coatele și coboară bara spre frunte.';

  @override
  String get guideEzBarSkullCrusherStep3 =>
      'Întinde brațele la loc, cu coatele nemișcate.';

  @override
  String get guideEzBarSkullCrusherMistake =>
      'lași coatele să se depărteze. Ține-le îndreptate în sus, la lățimea umerilor.';

  @override
  String get guideCableKneelingCrunchStep1 =>
      'Îngenunchează în fața scripetelui de sus și ține funia lângă cap.';

  @override
  String get guideCableKneelingCrunchStep2 =>
      'Rulează trunchiul în jos, adunând coastele spre bazin.';

  @override
  String get guideCableKneelingCrunchStep3 =>
      'Revino lent, fără să lași greutatea să te tragă.';

  @override
  String get guideCableKneelingCrunchMistake =>
      'tragi cu brațele și te lași pe călcâie. Ține mâinile lângă cap și îndoaie doar spatele.';

  @override
  String get guideAbWheelRolloutKneelingStep1 =>
      'Îngenunchează și prinde roata sub umeri.';

  @override
  String get guideAbWheelRolloutKneelingStep2 =>
      'Rulează roata în față doar cât poți ține spatele drept și abdomenul strâns.';

  @override
  String get guideAbWheelRolloutKneelingStep3 =>
      'Trage roata înapoi spre genunchi, din abdomen.';

  @override
  String get guideAbWheelRolloutKneelingMistake =>
      'ți se lasă spatele jos spre sol. Mergi mai puțin în față.';

  @override
  String get guideDeclineBenchCrunchStep1 =>
      'Alege un unghi mic al băncii, fixează-ți picioarele sub role și întinde-te pe spate, cu mâinile pe piept.';

  @override
  String get guideDeclineBenchCrunchStep2 =>
      'Ridică umerii și partea de sus a spatelui, expirând, ca și cum ai aduna coastele spre bazin.';

  @override
  String get guideDeclineBenchCrunchStep3 =>
      'Coboară lent, până când omoplații ating banca; după ultima repetare, ridică-te încet.';

  @override
  String get guideDeclineBenchCrunchMistake =>
      'te tragi cu mâinile de ceafă sau te ridici cu avânt. Ține mâinile pe piept și mișcă-te lent.';

  @override
  String get guideDeclineBenchKneeRaiseStep1 =>
      'Alege un unghi mic al băncii, întinde-te pe spate cu capul spre capătul înalt și ține-te de role.';

  @override
  String get guideDeclineBenchKneeRaiseStep2 =>
      'Adu genunchii spre piept, expirând, până când bazinul se desprinde puțin de bancă.';

  @override
  String get guideDeclineBenchKneeRaiseStep3 =>
      'Coboară picioarele lent, doar cât poți ține zona lombară lipită de bancă.';

  @override
  String get guideDeclineBenchKneeRaiseMistake =>
      'lași picioarele să cadă și arcuiești spatele. Coboară-le mai puțin și mai lent.';

  @override
  String get workoutClose => 'Închide antrenamentul';

  @override
  String workoutProgress(String session, int index, int total) {
    return '$session · exercițiul $index din $total';
  }

  @override
  String workoutWarmupProgress(String session) {
    return '$session · încălzire';
  }

  @override
  String workoutElapsedLabel(String time) {
    return 'Durata antrenamentului: $time';
  }

  @override
  String workoutSetOf(int set, int total) {
    return 'Seria $set din $total';
  }

  @override
  String get workoutTestSet => 'Set de test';

  @override
  String get workoutExerciseDone => 'Exercițiu terminat';

  @override
  String get workoutWeightPerHand => 'Greutate pe mână';

  @override
  String get workoutSecondsLabel => 'Secunde';

  @override
  String get secondsDecrease => 'Mai puține secunde';

  @override
  String get secondsIncrease => 'Mai multe secunde';

  @override
  String workoutSetRow(int set) {
    return 'Seria $set';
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
    return '$set, făcută: $value';
  }

  @override
  String workoutSetStateCurrent(String set, String value) {
    return '$set, acum: $value';
  }

  @override
  String workoutSetStateNext(String set, String value) {
    return '$set, urmează: $value';
  }

  @override
  String workoutHintIncrease(String last, String target) {
    return 'Data trecută: $last. Azi urcăm la $target.';
  }

  @override
  String workoutHintKeep(String last, String target) {
    return 'Data trecută: $last. Azi rămânem la $target.';
  }

  @override
  String get workoutHintFirst => 'Prima dată: învață mișcarea, fără grabă.';

  @override
  String get workoutWarmupSet => 'Serie de încălzire';

  @override
  String workoutHintWarmupSet(String work) {
    return 'Serie ușoară, înainte de $work. Nu se numără la serii și recorduri.';
  }

  @override
  String get workoutHintTest =>
      'Fă câte repetări poți cu formă corectă și oprește-te cu 1–2 repetări înainte să nu mai poți.';

  @override
  String workoutHintFromTest(String target) {
    return 'Din setul de test: azi lucrezi cu $target.';
  }

  @override
  String get workoutRest => 'Pauză';

  @override
  String workoutRestLabel(String time) {
    return 'Pauză, mai sunt $time';
  }

  @override
  String get workoutNextExercise => 'Următorul exercițiu';

  @override
  String get workoutWarmupTitle => 'Încălzire';

  @override
  String get workoutWarmupTimeLeft => 'Timp rămas';

  @override
  String get workoutWarmupDone => 'Am terminat încălzirea';

  @override
  String get workoutWarmupSkip => 'Sari peste';

  @override
  String get warmupBike => '3 minute pe bicicletă, într-un ritm ușor.';

  @override
  String get warmupTreadmill =>
      '3 minute de mers alert pe bandă, fără să alergi.';

  @override
  String get warmupHighKnees =>
      '3 minute de mers pe loc cu genunchii sus, într-un ritm ușor.';

  @override
  String get warmupSideSteps =>
      '3 minute de pași laterali cu brațele sus, într-un ritm ușor.';

  @override
  String get warmupEasyMarch => '3 minute de mers pe loc, într-un ritm ușor.';

  @override
  String warmupSheetSubtitle(String profile) {
    return 'Cardio-ul din încălzire, cu echipamentul din profilul $profile sau fără aparat.';
  }

  @override
  String get warmupChoose => 'Alege varianta';

  @override
  String get warmupBikeName => 'Bicicletă';

  @override
  String get warmupBikeStep1 =>
      'Reglează șaua cât genunchiul să rămână ușor îndoit când pedala e jos.';

  @override
  String get warmupBikeStep2 => 'Pedalează lin, cu rezistență mică.';

  @override
  String get warmupBikeStep3 => 'Păstrează un ritm la care poți vorbi.';

  @override
  String get warmupBikeMistake =>
      'pornești cu rezistență mare. Începe ușor, ca să te încălzești treptat.';

  @override
  String get warmupTreadmillName => 'Mers alert pe bandă';

  @override
  String get warmupTreadmillStep1 =>
      'Prinde cheia de siguranță de haine și pornește banda la viteza cea mai mică, cu panta la 0.';

  @override
  String get warmupTreadmillStep2 =>
      'Crește viteza treptat, până la un mers alert la care poți vorbi.';

  @override
  String get warmupTreadmillStep3 =>
      'La final, redu viteza treptat și coboară doar când banda s-a oprit.';

  @override
  String get warmupTreadmillMistake =>
      'te ții tot timpul de bare. Dacă ai nevoie de ele, redu viteza.';

  @override
  String get warmupHighKneesName => 'Mers pe loc cu genunchii sus';

  @override
  String get warmupHighKneesStep1 =>
      'Stai drept, cu tălpile la lățimea șoldurilor.';

  @override
  String get warmupHighKneesStep2 =>
      'Ridică pe rând câte un genunchi, cel mult până la nivelul șoldului.';

  @override
  String get warmupHighKneesStep3 =>
      'Pune talpa jos ușor și mișcă brațele ca la mers.';

  @override
  String get warmupHighKneesMistake =>
      'te lași pe spate ca să ridici genunchiul mai sus. Stai drept și ridică-l doar cât poți.';

  @override
  String get warmupSideStepsName => 'Pași laterali cu brațele sus';

  @override
  String get warmupSideStepsStep1 => 'Stai drept, cu genunchii ușor îndoiți.';

  @override
  String get warmupSideStepsStep2 =>
      'Fă un pas lateral și apropie celălalt picior, apoi întoarce-te în partea cealaltă.';

  @override
  String get warmupSideStepsStep3 =>
      'La fiecare pas ridică brațele lateral, apoi în sus, și coboară-le.';

  @override
  String get warmupSideStepsMistake =>
      'ridici umerii spre urechi. Ține-i jos și ridică brațele doar cât e comod.';

  @override
  String get warmupEasyMarchName => 'Mers pe loc';

  @override
  String get warmupEasyMarchStep1 => 'Stai drept, cu brațele pe lângă corp.';

  @override
  String get warmupEasyMarchStep2 =>
      'Mergi pe loc cu pași mici, ridicând puțin tălpile.';

  @override
  String get warmupEasyMarchStep3 => 'Păstrează un ritm la care poți vorbi.';

  @override
  String get warmupEasyMarchMistake => 'calci apăsat. Pune talpa jos ușor.';

  @override
  String get warmupShoulders =>
      'Rotiri de umeri și brațe, câte 10 în fiecare sens.';

  @override
  String get warmupSquats => '10 genuflexiuni ușoare, fără greutate.';

  @override
  String get warmupHips => '10 rotiri ale șoldurilor, lent și controlat.';

  @override
  String get replaceScopeNextTime => 'Doar data viitoare';

  @override
  String get replaceNone =>
      'Nu am găsit altă variantă pentru acești mușchi cu echipamentul tău.';

  @override
  String get replaceOptionsLabel => 'Variante';

  @override
  String replaceOptionDetail(String gear, String load) {
    return '$gear · $load';
  }

  @override
  String replaceMuscles(String primary, String secondary) {
    return '$primary · $secondary';
  }

  @override
  String get summaryTitle => 'Antrenament terminat';

  @override
  String summaryEyebrow(String session, String date) {
    return '$session · $date';
  }

  @override
  String get summaryMinutesSuffix => ' min';

  @override
  String get summaryDuration => 'durată';

  @override
  String get summarySets => 'serii';

  @override
  String get summaryKgSuffix => ' kg';

  @override
  String get summaryVolume => 'volum total';

  @override
  String get summaryRecords => 'Recorduri noi';

  @override
  String summaryRecordBefore(String value) {
    return 'înainte: $value';
  }

  @override
  String recordDeltaReps(int reps) {
    return '+$reps rep.';
  }

  @override
  String recordDeltaSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get summaryNext => 'Următorul antrenament';

  @override
  String get progressCalendar => 'Calendar';

  @override
  String get progressLegendDone => 'Făcut';

  @override
  String get progressLegendPlanned => 'Planificat';

  @override
  String get progressLegendToday => 'Azi';

  @override
  String progressDayDone(String date) {
    return '$date, antrenament făcut';
  }

  @override
  String progressDayToday(String date) {
    return '$date, azi';
  }

  @override
  String progressDayTodayDone(String date) {
    return '$date, azi, antrenament făcut';
  }

  @override
  String progressDayPlanned(String date) {
    return '$date, planificat';
  }

  @override
  String get progressRecordsTitle => 'Recorduri personale';

  @override
  String get progressRecordsAll => 'Toate';

  @override
  String get progressNoRecords =>
      'Încă niciun record. Primul apare când faci mai mult decât data trecută.';

  @override
  String get progressComparePhotos => 'Compară pozele';

  @override
  String progressPhotosRange(String from, String to) {
    return '$from → $to · privat';
  }

  @override
  String progressPhotosOneSession(String date) {
    return '$date · privat';
  }

  @override
  String get progressPhotosNone => 'Încă nicio poză · privat';

  @override
  String get actionCancel => 'Renunță';

  @override
  String get photosUnlockReason => 'Deschide pozele private';

  @override
  String get photosUnlockTitle => 'Pozele private';

  @override
  String get photosUnlockHint => 'Confirmă că ești tu';

  @override
  String get comparatorPrivate => 'Privat';

  @override
  String get comparatorAngleLabel => 'Unghi';

  @override
  String comparatorBeforeSession(String date) {
    return 'Înainte: $date. Schimbă data';
  }

  @override
  String comparatorAfterSession(String date) {
    return 'După: $date. Schimbă data';
  }

  @override
  String get comparatorPickBefore => 'Înainte';

  @override
  String get comparatorPickAfter => 'După';

  @override
  String comparatorSlider(String angle, String before, String after) {
    return '$angle, înainte $before, după $after';
  }

  @override
  String comparatorNoPhoto(String date) {
    return '$date · fără poză';
  }

  @override
  String get comparatorEmpty =>
      'Încă nicio poză. Fă primele poze, apoi le compari cu următoarele.';

  @override
  String get comparatorOneSession => 'Comparația apare după următoarele poze.';

  @override
  String comparatorPhotoLabel(String angle, String date) {
    return '$angle, $date';
  }

  @override
  String get comparatorReadFailed =>
      'Pozele nu pot fi deschise acum. Încearcă din nou mai târziu.';

  @override
  String get comparatorTakePhotos => 'Fă pozele acum';

  @override
  String get comparatorNoteFaceId =>
      'Doar tu vezi aceste poze. Criptate și deschise cu Face ID.';

  @override
  String get comparatorNoteTouchId =>
      'Doar tu vezi aceste poze. Criptate și deschise cu Touch ID.';

  @override
  String get comparatorNoteScreenLock =>
      'Doar tu vezi aceste poze. Criptate și deschise cu deblocarea telefonului.';

  @override
  String get comparatorNoteNoLock =>
      'Doar tu vezi aceste poze. Criptate pe telefon.';

  @override
  String get comparatorSetLock =>
      'Pune o blocare pe telefon ca să-ți protejezi pozele.';

  @override
  String get comparatorLockedTitle => 'Pozele sunt blocate';

  @override
  String get comparatorLockedFaceId => 'Deschide-le cu Face ID.';

  @override
  String get comparatorLockedTouchId => 'Deschide-le cu Touch ID.';

  @override
  String get comparatorLockedScreenLock =>
      'Deschide-le cu deblocarea telefonului.';

  @override
  String get comparatorLockedOut =>
      'Prea multe încercări. Deblochează telefonul, apoi încearcă din nou.';

  @override
  String get comparatorUnlockFailed =>
      'Nu am putut verifica deblocarea. Încearcă din nou.';

  @override
  String get comparatorUnlock => 'Deblochează';

  @override
  String get captureSaveFailed =>
      'Poza nu a putut fi salvată. Încearcă din nou.';

  @override
  String comparatorNextPhotos(String date) {
    return 'Următoarele poze: $date';
  }

  @override
  String comparatorReminderOn(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Îți amintim dimineața, la $weeks de săptămâni',
      few: 'Îți amintim dimineața, la $weeks săptămâni',
      one: 'Îți amintim dimineața, în fiecare săptămână',
    );
    return '$_temp0';
  }

  @override
  String get comparatorReminderOff => 'Reminderul e oprit';

  @override
  String get comparatorNotificationsOff => 'Notificări oprite';

  @override
  String get comparatorNotificationsAllow => 'Pornește notificările';

  @override
  String get comparatorNotificationsSettings => 'Deschide Setările';

  @override
  String reminderSchedule(String day, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$day, la $weeks de săptămâni',
      few: '$day, la $weeks săptămâni',
      one: '$day, în fiecare săptămână',
    );
    return '$_temp0';
  }

  @override
  String get reminderEveryTwoWeeks => 'La fiecare 2 săptămâni';

  @override
  String get reminderEveryTwoWeeksDetail => 'Altfel, la 4 săptămâni';

  @override
  String get reminderDayTitle => 'Ziua pozelor';

  @override
  String reminderDayChange(String day) {
    return 'Ziua pozelor: $day. Schimbă ziua';
  }

  @override
  String get reminderDayHint =>
      'Fă pozele în aceeași zi și în condiții asemănătoare (dimineața, aceeași lumină), ca să le poți compara.';

  @override
  String get comparatorDeleteFailed =>
      'Pozele nu au putut fi șterse. Încearcă din nou.';

  @override
  String get reminderDeletePhotos => 'Șterge toate pozele';

  @override
  String get reminderDeletePhotosDetail => 'Pozele de start și toate sesiunile';

  @override
  String get deletePhotosTitle => 'Ștergi toate pozele?';

  @override
  String get deletePhotosBody =>
      'Pozele de start și toate sesiunile foto se șterg de pe acest telefon și nu mai pot fi recuperate.';

  @override
  String get deletePhotosConfirm => 'Șterge pozele';

  @override
  String get notificationsExplainTitle => 'Reminderul pentru poze';

  @override
  String notificationsExplainBody(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'La fiecare $weeks de săptămâni',
      few: 'La fiecare $weeks săptămâni',
      one: 'O dată pe săptămână',
    );
    return '$_temp0, dimineața, îți amintim să faci pozele, în aceeași lumină. Pentru asta, telefonul îți cere acum voie să-ți trimitem notificări.';
  }

  @override
  String get notificationsExplainAllow => 'Permite notificările';

  @override
  String get notificationsExplainLater => 'Nu acum';

  @override
  String get reminderNotificationTitle => 'Ziua pozelor';

  @override
  String get reminderNotificationBody =>
      'Fă pozele de progres: față, profil și spate, în aceeași lumină.';

  @override
  String get reminderChannelName => 'Reminderul pentru poze';

  @override
  String get reminderChannelDescription =>
      'Dimineața, în ziua aleasă pentru poze';

  @override
  String get comparatorTitle => 'Înainte / după';

  @override
  String get communityInfo => 'Detalii grup';

  @override
  String communityZoneName(String city, String district) {
    return '$city · $district';
  }

  @override
  String communityMembers(String members) {
    return '· $members';
  }

  @override
  String get communityApproximateNote => 'Grupul localității din profilul tău.';

  @override
  String get communityModeratedStrong => 'Grup moderat.';

  @override
  String get communityModeratedText =>
      'Ține apăsat un mesaj ca să-l raportezi.';

  @override
  String get communityMessagePlaceholder => 'Scrie un mesaj grupului…';

  @override
  String get communityMessageLabel => 'Mesaj';

  @override
  String get communityEmptyGroup => 'Niciun mesaj încă. Scrie primul.';

  @override
  String communityYouFinished(String workout) {
    return 'Ai terminat $workout';
  }

  @override
  String communityExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de exerciții',
      few: '$count exerciții',
      one: '1 exercițiu',
    );
    return '$_temp0';
  }

  @override
  String communityRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de recorduri noi',
      few: '$count recorduri noi',
      one: '1 record nou',
    );
    return '$_temp0';
  }

  @override
  String communityBravoGive(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bravo',
      one: '1 bravo',
    );
    return 'Spune bravo lui $name. $_temp0 până acum.';
  }

  @override
  String communityBravoTake(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bravo',
      one: '1 bravo',
    );
    return 'Retrage bravo-ul pentru $name. $_temp0 până acum.';
  }

  @override
  String communityTooLong(int max) {
    return 'Mesajul e prea lung: cel mult $max de caractere.';
  }

  @override
  String communitySendRateLimited(String time) {
    return 'Ai trimis multe mesaje în ultima oră. Poți scrie din nou de la $time.';
  }

  @override
  String get communitySendLinks =>
      'În primele 7 zile de la crearea contului, mesajele nu pot avea linkuri.';

  @override
  String get communitySendDuplicate =>
      'Ai trimis deja același mesaj în ultimele 24 de ore.';

  @override
  String get communitySendNetwork =>
      'Mesajul n-a plecat. Verifică internetul și încearcă din nou.';

  @override
  String get communitySendRejected =>
      'Mesajul n-a putut fi trimis. Încearcă din nou.';

  @override
  String get communityHiddenPending => 'Ascuns până la verificare';

  @override
  String get communityHiddenWhat => 'Ce înseamnă?';

  @override
  String get communityHiddenTitle => 'Mesaj ascuns';

  @override
  String get communityHiddenBody =>
      'Un moderator verifică mesajul. Dacă respectă regulile, devine vizibil pentru toți.';

  @override
  String groupRequestNoGroup(String area) {
    return 'Încă nu există un grup în $area';
  }

  @override
  String get groupRequestLead =>
      'Poți cere crearea lui. După aprobare, grupul primește automat trei subgrupuri:';

  @override
  String get groupRequestGeneral => 'General';

  @override
  String get groupRequestModerator => 'Vreau să fiu moderator local';

  @override
  String get groupRequestModeratorBody =>
      'Vezi raportările din grup și poți ascunde mesaje care încalcă regulile. Poți renunța oricând.';

  @override
  String get groupRequestReview =>
      'Un admin verifică cererea, de obicei în 1–2 zile. Te anunțăm în aplicație.';

  @override
  String get groupRequestOnePending =>
      'Pentru o localitate poate exista o singură cerere în așteptare.';

  @override
  String groupRequestSend(String area) {
    return 'Cere grupul $area';
  }

  @override
  String groupRequestLocality(String locality, String county) {
    return '$locality, jud. $county';
  }

  @override
  String groupRequestOtherTitle(String area) {
    return 'Grupul $area e în curs de aprobare';
  }

  @override
  String get groupRequestOtherLead =>
      'Cineva din localitate l-a cerut deja. După aprobare, apare aici, cu trei subgrupuri:';

  @override
  String groupRequestSentTitle(String area) {
    return 'Grupul $area';
  }

  @override
  String get groupRequestInReview => 'În verificare';

  @override
  String get groupRequestStepSent => 'Cerere trimisă';

  @override
  String groupRequestStepSentModerator(String date) {
    return '$date · cu tine ca moderator local';
  }

  @override
  String get groupRequestStepReview => 'Verificare de către un admin';

  @override
  String get groupRequestStepReviewTime => 'De obicei 1–2 zile';

  @override
  String get groupRequestStepGroup => 'Grupul apare în aplicație';

  @override
  String get groupRequestWithdraw => 'Retrage cererea';

  @override
  String get groupRequestAnswerLabel => 'Cum arată răspunsul';

  @override
  String groupRequestApproved(String area) {
    return 'Grupul $area a fost aprobat';
  }

  @override
  String get groupRequestApprovedModerator =>
      'Ești moderatorul local. Primul mesaj îl poți scrie tu.';

  @override
  String get groupRequestApprovedBody => 'Primul mesaj îl poți scrie tu.';

  @override
  String get groupRequestRejected => 'Cererea nu a fost aprobată';

  @override
  String groupRequestRejectedReason(String reason) {
    return 'Motiv: $reason';
  }

  @override
  String get groupRequestRejectedExample =>
      'Motivul îl scrie adminul care a verificat cererea.';

  @override
  String get groupRequestWithdrawTitle => 'Retragi cererea?';

  @override
  String groupRequestWithdrawBody(String area) {
    return 'Grupul $area nu mai e cerut. Oricine din localitate îl poate cere din nou, inclusiv tu.';
  }

  @override
  String get groupRequestFailurePending =>
      'Între timp, altcineva a cerut grupul.';

  @override
  String get groupRequestFailureExists => 'Grupul există deja.';

  @override
  String groupRequestFailureTooSoon(String date) {
    return 'Poți cere din nou grupul de pe $date.';
  }

  @override
  String get groupRequestFailureLimit =>
      'Ai trimis mai multe cereri azi. Încearcă din nou mâine.';

  @override
  String get groupRequestFailureNetwork =>
      'Cererea n-a plecat. Verifică internetul și încearcă din nou.';

  @override
  String get groupRequestFailureRejected =>
      'Cererea n-a putut fi trimisă. Încearcă din nou mai târziu.';

  @override
  String get groupRequestWithdrawFailed =>
      'Cererea n-a putut fi retrasă. Verifică internetul și încearcă din nou.';

  @override
  String get moderationRow => 'Moderare';

  @override
  String moderationRowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de mesaje de verificat',
      few: '$count mesaje de verificat',
      one: 'Un mesaj de verificat',
      zero: 'Nimic de verificat',
    );
    return '$_temp0';
  }

  @override
  String get moderationTitle => 'Moderare';

  @override
  String moderationLead(String area) {
    return 'Mesajele raportate din grupurile $area. Decizia ta se vede la toți membrii.';
  }

  @override
  String get moderationOpen => 'De verificat';

  @override
  String get moderationHidden => 'Ascunse de moderare';

  @override
  String get moderationEmpty => 'Nimic de verificat acum.';

  @override
  String get moderationHiddenEmpty => 'Niciun mesaj ascuns de moderare.';

  @override
  String get moderationNote =>
      'Nu vezi cine a raportat. Fiecare decizie se scrie în jurnal.';

  @override
  String get moderationStatusInReview => 'În verificare';

  @override
  String get moderationStatusAutoHidden => 'Ascuns automat';

  @override
  String get moderationStatusHidden => 'Ascuns';

  @override
  String moderationReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de raportări',
      few: '$count raportări',
      one: 'o raportare',
    );
    return '$_temp0';
  }

  @override
  String get moderationFiltered => 'cuvânt din listă';

  @override
  String get moderationBlocked => 'autor blocat';

  @override
  String get moderationAuthorDeleted => 'Cont șters';

  @override
  String moderationMeta(String author, String time, String group) {
    return '$author · $time · $group';
  }

  @override
  String get moderationCaseTitle => 'Mesaj raportat';

  @override
  String get moderationCaseHiddenTitle => 'Mesaj ascuns';

  @override
  String get moderationCaseExplain =>
      '„Ascunde” îl scoate din grup pentru toți. „Restabilește” îl face din nou vizibil și închide raportările.';

  @override
  String get moderationCaseAuthorDeleted =>
      'Autorul și-a șters contul. La închiderea cazului, mesajul se șterge.';

  @override
  String get moderationHide => 'Ascunde mesajul';

  @override
  String get moderationKeepHidden => 'Păstrează ascuns';

  @override
  String get moderationRestore => 'Restabilește';

  @override
  String get moderationDismiss => 'Respinge raportarea';

  @override
  String get moderationHiddenDone => 'Mesajul a fost ascuns.';

  @override
  String get moderationRestoredDone => 'Mesajul a fost restabilit.';

  @override
  String get moderationFailureStale =>
      'Între timp, cazul s-a schimbat. Lista s-a reîncărcat.';

  @override
  String get moderationFailureNotAllowed =>
      'Nu mai ești moderator pentru această zonă.';

  @override
  String get moderationFailureNetwork =>
      'Decizia n-a plecat. Verifică internetul și încearcă din nou.';

  @override
  String get communityReportedAnnounce =>
      'Mesajul a fost raportat și nu-ți mai apare.';

  @override
  String communityBlockedAnnounce(String name) {
    return 'L-ai blocat pe $name.';
  }

  @override
  String get communityAgeLead =>
      'Înainte să intri, spune-ne anul în care te-ai născut. Îl folosim o singură dată, aici pe telefon, și nu-l păstrăm.';

  @override
  String get communityBirthYear => 'Anul nașterii';

  @override
  String get communityBirthYearPick => 'Alege anul';

  @override
  String communityBirthYearChange(String year) {
    return 'Anul nașterii: $year. Schimbă';
  }

  @override
  String get communityClosedLead =>
      'Comunitatea nu e încă pentru tine. Restul aplicației merge la fel ca până acum: planul, antrenamentele și progresul tău.';

  @override
  String get communityClosedCorrect =>
      'Dacă ai ales greșit anul, îl poți corecta o dată din Profil.';

  @override
  String get communityCorrectAge => 'Am greșit anul nașterii';

  @override
  String get communityCorrectAgeTitle => 'Corectezi anul?';

  @override
  String get communityCorrectAgeBody =>
      'Poți face asta o singură dată. Comunitatea îți va cere din nou anul nașterii.';

  @override
  String get communityCorrectAgeConfirm => 'Corectează anul';

  @override
  String get communityResetTitle => 'Setările comunității';

  @override
  String get communityResetBody =>
      'Setările comunității au fost resetate. Persoanele blocate anterior trebuie blocate din nou.';

  @override
  String get communityResetOk => 'Am înțeles';

  @override
  String get communityIntroLead =>
      'Antrenează-te alături de oameni din localitatea ta: întrebări, sfaturi și antrenamentele terminate.';

  @override
  String get communityPrivacyArea =>
      'Grupul e al localității din profil: comuna, orașul sau sectorul. Nu folosim locația telefonului.';

  @override
  String get communityPrivacyCode =>
      'Ceilalți văd doar numele tău scurt și avatarul, niciodată emailul sau telefonul.';

  @override
  String get communityPrivacyPhotos =>
      'Pozele tale de progres nu apar niciodată în comunitate.';

  @override
  String get communityIntroGroup => 'Grupul localității tale';

  @override
  String communityMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de membri',
      few: '$count membri',
      one: '1 membru',
    );
    return '$_temp0';
  }

  @override
  String communityMembersUnder(int count) {
    return 'sub $count membri';
  }

  @override
  String get communityJoin => 'Intră în grup';

  @override
  String get communityChangeLocality => 'Schimbă localitatea';

  @override
  String get communityLoadFailed =>
      'Nu am putut încărca grupul. Verifică internetul și încearcă din nou.';

  @override
  String communitySuspendedLead(String date) {
    return 'Contul tău e suspendat în Comunitate până pe $date.';
  }

  @override
  String get communitySuspendedPermanentLead =>
      'Contul tău are o suspendare definitivă în Comunitate.';

  @override
  String get communitySuspendedReason => 'Motivul';

  @override
  String get communitySuspendedRest =>
      'Planul, antrenamentele și progresul merg ca de obicei.';

  @override
  String get communityAnnouncementLabel => 'Anunț de la echipa Forma';

  @override
  String get communityAnnouncementClose => 'Ascunde anunțul';

  @override
  String get communityAnnouncementOk => 'Am înțeles';

  @override
  String communityLocalityRow(String name) {
    return 'Localitatea: $name';
  }

  @override
  String get communityChange => 'Schimbă';

  @override
  String get communityGroupBeginners => 'Începători';

  @override
  String get communityGroupHome => 'Antrenament acasă';

  @override
  String get communityRulesTitle => 'Regulile grupului';

  @override
  String get communityRuleRespect =>
      'Fii respectuos: fără insulte, hărțuire sau discriminare. Detalii în Termeni, la „Conținut interzis și urmări”.';

  @override
  String get communityRulesTerms => 'Deschide Termenii';

  @override
  String get communityRuleNoSpam => 'Fără reclame, spam sau vânzări.';

  @override
  String get communityRulePrivacy =>
      'Nu publica date personale, nici ale tale, nici ale altora.';

  @override
  String get communityRuleHealth =>
      'Sfaturile din grup nu înlocuiesc un medic sau un antrenor.';

  @override
  String get communityRuleReport =>
      'Mesajele care încalcă regulile se pot raporta, iar autorii lor se pot bloca.';

  @override
  String get communityRulesAcceptLead =>
      'Înainte de primul mesaj, citește regulile și acceptă-le.';

  @override
  String get communityRulesAccept => 'Accept regulile';

  @override
  String get communityInfoTitle => 'Grupul tău';

  @override
  String get communityInfoZone => 'Zona';

  @override
  String get communityBlockedPeople => 'Persoane blocate';

  @override
  String get communityBlockedNone => 'Nimeni';

  @override
  String get communityUnblock => 'Deblochează';

  @override
  String communityUnblockName(String name) {
    return 'Deblochează pe $name';
  }

  @override
  String get communityBlockedEmpty => 'Nu ai blocat pe nimeni.';

  @override
  String get communityReportTitle => 'Raportează mesajul';

  @override
  String get communityReportLead => 'Mesajul dispare din conversația ta.';

  @override
  String get communityReportSpam => 'Spam sau reclamă';

  @override
  String get communityReportHarassment => 'Hărțuire sau insulte';

  @override
  String get communityReportInappropriate => 'Conținut nepotrivit';

  @override
  String get communityReportDangerous => 'Sfat periculos';

  @override
  String get communityReportOther => 'Altceva';

  @override
  String get communityReportConfirm => 'Raportează';

  @override
  String communityBlockName(String name) {
    return 'Blochează pe $name';
  }

  @override
  String communityBlockTitle(String name) {
    return 'Blochezi pe $name?';
  }

  @override
  String get communityBlockBody =>
      'Nu-i vei mai vedea mesajele și antrenamentele. Îl poți debloca oricând din detaliile grupului. Mesajul ajunge și la moderatori.';

  @override
  String get communityBlockConfirm => 'Blochează';

  @override
  String get communityShareTitle => 'Partajează ultimul antrenament';

  @override
  String get communityShareLead =>
      'Grupul vede doar numele antrenamentului, câte exerciții ai făcut și recordurile noi. Fără poze, fără locație.';

  @override
  String communityShareConfirm(String group) {
    return 'Partajează în $group';
  }

  @override
  String get communityShareNone =>
      'Termină un antrenament ca să-l poți partaja.';

  @override
  String get communityYouInitials => 'Tu';

  @override
  String get accountOptional => '· opțional';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountEmailPlaceholder => 'nume@exemplu.ro';

  @override
  String get accountPassword => 'Parolă';

  @override
  String get accountShowPassword => 'Arată parola';

  @override
  String get accountHidePassword => 'Ascunde parola';

  @override
  String get signUpTitle => 'Creează-ți contul';

  @override
  String get signUpLead =>
      'Îți păstrezi planul pe orice telefon și intri în comunitatea din zona ta.';

  @override
  String get signUpFirstName => 'Prenume';

  @override
  String get signUpFirstNamePlaceholder => 'Andrei';

  @override
  String get signUpLastName => 'Nume';

  @override
  String get signUpLastNamePlaceholder => 'Popescu';

  @override
  String signUpCommunityName(String name) {
    return 'În comunitate apari ca „$name”';
  }

  @override
  String get signUpPasswordPlaceholder => 'Minimum 8 caractere';

  @override
  String get signUpPhone => 'Telefon';

  @override
  String get signUpPhoneNote => '· opțional, pentru recuperarea contului';

  @override
  String get signUpPhonePrefix => '+40';

  @override
  String get signUpPhonePlaceholder => '7xx xxx xxx';

  @override
  String get signUpLocality => 'Localitate';

  @override
  String get signUpLocalityPlaceholder => 'Caută, ex. Cluj-Napoca';

  @override
  String get signUpLocalityHint =>
      'Din lista oficială a localităților. Stabilește grupul tău din comunitate.';

  @override
  String get signUpContinue => 'Continuă';

  @override
  String get signUpHaveAccount => 'Ai deja cont?';

  @override
  String get signUpHaveAccountAction => 'Intră';

  @override
  String get accountErrorFirstNameMissing => 'Scrie-ți prenumele.';

  @override
  String get accountErrorNameInvalid =>
      'Doar litere, spații, apostrof, punct și cratimă.';

  @override
  String get accountErrorNameTooLong => 'Cel mult 40 de caractere.';

  @override
  String get accountErrorEmailMissing => 'Scrie adresa de email.';

  @override
  String get accountErrorEmailInvalid => 'Adresa de email nu pare corectă.';

  @override
  String get accountErrorPasswordMissing => 'Scrie parola.';

  @override
  String get accountErrorPasswordShort =>
      'Parola are nevoie de minimum 8 caractere.';

  @override
  String get accountErrorPhoneInvalid =>
      'Scrie un număr românesc, ex. 722 123 456.';

  @override
  String get accountErrorLocalityMissing => 'Alege localitatea din listă.';

  @override
  String get localityTitle => 'Localitatea ta';

  @override
  String get localitySubtitle =>
      'Din lista oficială a localităților. Stabilește grupul tău din comunitate.';

  @override
  String get localitySubtitleChange =>
      'Stabilește grupul tău din Comunitate. Se poate schimba o dată la 30 de zile.';

  @override
  String localityLockedUntil(String date) {
    return 'Poți schimba localitatea din nou de pe $date.';
  }

  @override
  String get localityChangeRule =>
      'Localitatea se poate schimba o dată la 30 de zile, ca grupurile din Comunitate să rămână ale oamenilor din zonă.';

  @override
  String get localitySearchLabel => 'Caută localitatea';

  @override
  String get localityTypeMore => 'Scrie cel puțin 2 litere.';

  @override
  String get localityNone =>
      'Nicio localitate găsită. Verifică numele sau caută comuna.';

  @override
  String get localityError =>
      'Lista nu s-a încărcat. Verifică internetul și încearcă din nou.';

  @override
  String get localityUseLocation => 'Folosește locația aproximativă';

  @override
  String get localityUseLocationDetail =>
      'Găsim localitățile din apropiere, pe telefon';

  @override
  String get localityLocating => 'Caut localitățile din apropiere…';

  @override
  String get localityLocationWhy =>
      'Ca să-ți propunem localitățile din apropiere, folosim o dată locația aproximativă a telefonului.';

  @override
  String get localityLocationPrivacy =>
      'Calculul se face pe telefon. Coordonatele nu pleacă de pe telefon: în cont ajunge doar localitatea pe care o alegi.';

  @override
  String get localityLocationNotNow => 'Nu acum';

  @override
  String get localityNearby => 'Lângă tine';

  @override
  String get localityLocationDenied =>
      'Fără acces la locație. Caută localitatea după nume.';

  @override
  String get localityLocationBlocked =>
      'Locația e oprită pentru Forma. O poți porni din Setări sau poți căuta după nume.';

  @override
  String get localityLocationServiceOff =>
      'Localizarea telefonului e oprită. Pornește-o din setările telefonului sau caută după nume.';

  @override
  String get localityLocationFailed =>
      'Nu am putut afla locația. Încearcă din nou sau caută după nume.';

  @override
  String get profileDataSources => 'Surse de date';

  @override
  String get profileDataSourcesValue => 'SIRUTA, Wikidata, USDA';

  @override
  String get profileGroupHelp => 'Ajutor și contact';

  @override
  String get profileSupportEmail => 'Scrie-ne';

  @override
  String get profileSupportPage => 'Pagina de suport';

  @override
  String get profileSupportSubject => 'Forma: ajutor';

  @override
  String profileSupportCopied(String email) {
    return 'Nu am găsit o aplicație de email. Am copiat adresa: $email';
  }

  @override
  String get dataSourcesTitle => 'Surse de date';

  @override
  String get dataSourcesLead =>
      'Forma folosește aceste date publice. Mulțumim celor care le întrețin.';

  @override
  String get dataSourcesLocalitiesLabel => 'Lista localităților';

  @override
  String get dataSourcesSiruta => 'INS, registrul SIRUTA 2025';

  @override
  String get dataSourcesCcBy => 'Licența CC BY 4.0';

  @override
  String get dataSourcesLocalitiesUse =>
      'Numele localităților, comunelor, orașelor și județelor, la alegerea localității.';

  @override
  String get dataSourcesCoordinatesLabel => 'Coordonatele localităților';

  @override
  String get dataSourcesWikidata => 'Wikidata';

  @override
  String get dataSourcesCc0 => 'Licența CC0 1.0 (domeniu public)';

  @override
  String get dataSourcesCoordinatesUse =>
      'Folosite doar pe telefon, la „Folosește locația aproximativă”.';

  @override
  String get dataSourcesFoodLabel => 'Alimentele';

  @override
  String get dataSourcesUsda => 'USDA FoodData Central';

  @override
  String get dataSourcesFoodUse =>
      'Caloriile și macronutrienții din jurnalul alimentar. Numele în română sunt ale noastre.';

  @override
  String get localityKindMunicipality => 'Municipiu';

  @override
  String get localityKindTown => 'Oraș';

  @override
  String get localityKindCommune => 'Comună';

  @override
  String localityOfMunicipality(String name) {
    return 'Municipiul $name';
  }

  @override
  String localityOfTown(String name) {
    return 'Orașul $name';
  }

  @override
  String localityOfCommune(String name) {
    return 'Comuna $name';
  }

  @override
  String localityDetail(String area, String county) {
    return '$area · $county';
  }

  @override
  String get consentsTitle => 'Acordurile tale';

  @override
  String get consentsLead =>
      'Alegi tu ce date păstrăm în cont. Le poți schimba oricând din Profil.';

  @override
  String get consentsTermsTitle => 'Termeni și confidențialitate';

  @override
  String get consentsRequired => 'OBLIGATORIU';

  @override
  String consentsTermsText(String terms, String privacy) {
    return 'Accept $terms și $privacy.';
  }

  @override
  String get consentsTermsLink => 'Termenii de utilizare';

  @override
  String get consentsPrivacyLink => 'Politica de confidențialitate';

  @override
  String get consentsTermsSemantic =>
      'Accept Termenii și Politica de confidențialitate';

  @override
  String get consentsHealthTitle => 'Datele de sănătate în cont';

  @override
  String get consentsHealthBody =>
      'Accidentările, greutățile, istoricul antrenamentelor și datele de nutriție, ca să-ți sincronizăm planul. Fără acord, rămân doar pe acest telefon și aplicația merge la fel.';

  @override
  String get consentsHealthPhotos =>
      'Pozele de progres nu ajung niciodată pe server.';

  @override
  String get consentsHealthSemantic =>
      'Sunt de acord ca datele de sănătate să fie salvate în cont';

  @override
  String get consentsOptional => 'Opționale';

  @override
  String get consentsAnalyticsTitle => 'Statistici anonime';

  @override
  String get consentsAnalyticsBody =>
      'Statistici de folosire și rapoarte de erori, fără date personale. Ne ajută să vedem ce funcționează și ce se strică.';

  @override
  String get consentsMarketingTitle => 'Noutăți prin notificări';

  @override
  String get consentsMarketingBody =>
      'Funcții noi și provocări din comunitate.';

  @override
  String get consentsRecognitionTitle => 'Recunoaștere aparate în cloud';

  @override
  String get consentsRecognitionBody =>
      'Poza aparatului, micșorată și fără locație, e analizată de Google Vertex AI, în UE. Nu se păstrează la noi.';

  @override
  String get consentsRecognitionWithdrawNote =>
      'Fără acord, la Scanare alegi aparatul din listă, iar pozele nu mai pleacă din telefon.';

  @override
  String get recognitionConsentRenewLead =>
      'Am schimbat textul acestui acord. Până răspunzi din nou, poza nu pleacă din telefon.';

  @override
  String get consentsChangedGroup => 'Au text nou · alege din nou';

  @override
  String get consentsOthersGroup => 'Celelalte';

  @override
  String get consentsNewTextTag => 'TEXT NOU';

  @override
  String consentsRenewalCardSemantics(String title) {
    return '$title, text nou';
  }

  @override
  String get consentsRenewalPendingHealth =>
      'Până alegi, aceste date rămân doar pe telefon.';

  @override
  String get consentsRenewalPendingAnalytics =>
      'Până alegi, statisticile sunt oprite.';

  @override
  String get consentsRenewalPendingMarketing =>
      'Până alegi, nu primești noutăți.';

  @override
  String get consentsRenewalPendingRecognition =>
      'Până alegi, pozele aparatelor nu pleacă din telefon.';

  @override
  String get consentsRenewalWillAccept => 'Vei accepta textul nou.';

  @override
  String get consentsRenewalStaysOff => 'Rămâne oprit.';

  @override
  String get consentsRenewalRead => 'Citește textul nou';

  @override
  String get consentsTermsRowText =>
      'Obligatoriu. Acceptat la crearea contului; îl retragi doar ștergând contul.';

  @override
  String get consentsTermsAcceptedIcon => 'Acceptat';

  @override
  String get consentsHealthShort =>
      'Accidentările, greutățile, istoricul antrenamentelor și datele de nutriție, ca să-ți sincronizăm planul. Pozele de progres nu ajung niciodată pe server.';

  @override
  String get analyticsRenewalLead =>
      'Am schimbat textul acestui acord. Până alegi din nou, statisticile sunt oprite.';

  @override
  String get consentRenewalDetails =>
      'Detalii în Politica de confidențialitate';

  @override
  String consentRenewalBannerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Am schimbat textul a $count de acorduri',
      few: 'Am schimbat textul a $count acorduri',
      one: 'Am schimbat textul unui acord',
    );
    return '$_temp0';
  }

  @override
  String get consentRenewalStopsHealth =>
      'datele de sănătate nu se sincronizează';

  @override
  String get consentRenewalStopsAnalytics => 'statisticile sunt oprite';

  @override
  String get consentRenewalStopsMarketing => 'nu primești noutăți';

  @override
  String consentRenewalUntil1(String first) {
    return 'Până alegi, $first.';
  }

  @override
  String consentRenewalUntil2(String first, String second) {
    return 'Până alegi, $first și $second.';
  }

  @override
  String consentRenewalUntil3(String first, String second, String third) {
    return 'Până alegi, $first, $second și $third.';
  }

  @override
  String get consentRenewalSee => 'Vezi';

  @override
  String get consentRenewalAccept => 'Accept';

  @override
  String get consentRenewalDecline => 'Nu accept';

  @override
  String get healthRenewalLead =>
      'Am schimbat textul acestui acord. Până alegi din nou, datele de sănătate nu se mai sincronizează. Cele de pe telefon rămân.';

  @override
  String get healthRenewalDeclineNote =>
      'La „Nu accept”, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.';

  @override
  String get marketingRenewalLead =>
      'Am schimbat textul acestui acord. Până alegi din nou, nu primești noutăți.';

  @override
  String get profileHealthRenewal => 'Oprite: textul acordului s-a schimbat';

  @override
  String get consentsCreate => 'Creează contul';

  @override
  String get consentsHintRequired =>
      'Bifează Termenii și confidențialitatea ca să continui.';

  @override
  String get consentsHintSaved => 'Salvăm data și versiunea fiecărui acord.';

  @override
  String get consentsDocumentsError =>
      'Acordurile nu s-au încărcat. Verifică internetul și încearcă din nou.';

  @override
  String get accountRetry => 'Încearcă din nou';

  @override
  String get confirmTitle => 'Verifică-ți emailul';

  @override
  String confirmBody(String email) {
    return 'Am trimis un link de confirmare la $email. Deschide-l ca să-ți activezi contul.';
  }

  @override
  String get confirmStep1 => 'Deschide emailul de la Forma.';

  @override
  String get confirmStep2 =>
      'Apasă „Confirmă contul”. Aplicația se deschide singură.';

  @override
  String get confirmStep3 => 'Nu-l găsești? Uită-te și în Spam sau Promoții.';

  @override
  String get confirmOffline =>
      'Până confirmi, aplicația merge normal pe acest telefon.';

  @override
  String get confirmOpenEmail => 'Deschide aplicația de email';

  @override
  String get confirmOpenEmailFailed =>
      'Nu am găsit o aplicație de email pe telefon. Deschide emailul de pe alt dispozitiv.';

  @override
  String get confirmResend => 'Retrimite emailul';

  @override
  String confirmResendIn(String time) {
    return 'Retrimite emailul · $time';
  }

  @override
  String get confirmResent => 'Ți-am trimis din nou emailul.';

  @override
  String get confirmWrongAddress => 'Am greșit adresa';

  @override
  String get signInTitle => 'Bine ai revenit';

  @override
  String get signInLead =>
      'Intră în cont ca să-ți aduci planul, istoricul și grupul din comunitate.';

  @override
  String get signInPasswordPlaceholder => 'Parola ta';

  @override
  String get signInForgot => 'Ai uitat parola?';

  @override
  String get signInResetTitle => 'Resetează parola';

  @override
  String get signInResetBody =>
      'Îți trimitem un link pe email. Din motive de siguranță, linkul e valabil o oră.';

  @override
  String get signInResetSend => 'Trimite linkul';

  @override
  String signInResetSent(String email) {
    return 'Dacă există un cont cu $email, linkul e pe drum. Verifică și Spam sau Promoții.';
  }

  @override
  String get signInSubmit => 'Intră';

  @override
  String get signInNoAccount => 'Nu ai cont?';

  @override
  String get signInNoAccountAction => 'Creează unul';

  @override
  String get newPasswordTitle => 'Parolă nouă';

  @override
  String get newPasswordLead => 'Alege o parolă nouă pentru contul tău.';

  @override
  String get newPasswordLabel => 'Parola nouă';

  @override
  String get newPasswordSave => 'Salvează parola';

  @override
  String get accountFailureInvalidCredentials =>
      'Emailul sau parola nu se potrivesc.';

  @override
  String get accountFailureEmailNotConfirmed =>
      'Confirmă-ți întâi emailul, din linkul primit când ți-ai creat contul.';

  @override
  String get accountFailureWeakPassword =>
      'Parola e prea ușor de ghicit. Alege alta.';

  @override
  String get accountFailureRateLimited =>
      'Prea multe încercări. Mai încearcă peste un minut.';

  @override
  String get accountFailureNetwork =>
      'Nu ne putem conecta. Verifică internetul și încearcă din nou.';

  @override
  String get accountFailureRejected =>
      'Serverul n-a acceptat datele. Verifică formularul și încearcă din nou.';

  @override
  String get accountFailureLinkExpired =>
      'Linkul a expirat sau a fost deja folosit. Cere unul nou.';

  @override
  String get accountFailureAgeLocked =>
      'Categoria de vârstă nu se mai poate schimba în sus.';

  @override
  String get accountFailureLocalityTooSoon =>
      'Localitatea s-a schimbat de curând. O poți schimba din nou peste câteva zile.';

  @override
  String get accountFailureUnknown => 'Ceva n-a mers. Încearcă din nou.';

  @override
  String get profileAccountCreate => 'Creează-ți contul';

  @override
  String get profileAccountSignIn => 'Intră în cont';

  @override
  String profileAccountEmail(String email) {
    return 'Cont: $email';
  }

  @override
  String get profileSignOut => 'Deconectează-te';

  @override
  String get profileChangeAvatar => 'Schimbă avatarul';

  @override
  String profileSubtitle(String locality, String month) {
    return '$locality · membru din $month';
  }

  @override
  String get profileCommunityNote =>
      'În comunitate se văd doar avatarul, prenumele și inițiala.';

  @override
  String get profileGuestTitle => 'Profil';

  @override
  String get profileGuestSubtitle =>
      'Fără cont · totul rămâne pe acest telefon';

  @override
  String get profileGroupAccount => 'Cont';

  @override
  String get profileGroupTraining => 'Antrenament';

  @override
  String get profileGroupPrivacy => 'Confidențialitate';

  @override
  String get profilePersonalData => 'Date personale';

  @override
  String get profileLocality => 'Localitate';

  @override
  String get profileAvatar => 'Avatar';

  @override
  String get profileHealthTwoPlans => 'Două planuri';

  @override
  String get todayTwoPlansBanner => 'Ai două planuri';

  @override
  String get todayTwoPlansBannerDetail => 'Din cont și de pe telefon';

  @override
  String get todayTwoPlansChoose => 'Alege';

  @override
  String get twoPlansTitle => 'Ai două planuri';

  @override
  String get twoPlansLead =>
      'Contul are un plan salvat de pe alt telefon. Alege pe care îl folosești de acum.';

  @override
  String get twoPlansGroupLabel => 'Planul folosit pe acest telefon';

  @override
  String get twoPlansFromAccount => 'Din cont';

  @override
  String get twoPlansOnPhone => 'Pe acest telefon';

  @override
  String twoPlansSavedAccount(String when) {
    return 'salvat $when, alt telefon';
  }

  @override
  String twoPlansCreatedPhone(String when) {
    return 'creat $when';
  }

  @override
  String get twoPlansToday => 'azi';

  @override
  String get twoPlansYesterday => 'ieri';

  @override
  String twoPlansMeta(int count, String profile) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '1 zi',
    );
    return '$_temp0 pe săptămână · $profile';
  }

  @override
  String get twoPlansWorkouts => 'antrenamente';

  @override
  String get twoPlansRecords => 'recorduri';

  @override
  String get twoPlansLast => 'ultimul';

  @override
  String get twoPlansNone => '—';

  @override
  String twoPlansNoteAccount(String when) {
    return 'Istoricul și recordurile de pe ambele se păstrează. Se schimbă doar planul activ: planul creat $when pe acest telefon se înlocuiește.';
  }

  @override
  String get twoPlansNotePhone =>
      'Istoricul și recordurile de pe ambele se păstrează. Se schimbă doar planul activ: planul salvat în cont se înlocuiește cu acesta, și pe celălalt telefon.';

  @override
  String get twoPlansUseAccount => 'Folosește planul din cont';

  @override
  String get twoPlansKeepPhone => 'Păstrează planul de pe telefon';

  @override
  String get twoPlansFailed =>
      'Alegerea nu s-a salvat. Verifică internetul și încearcă din nou.';

  @override
  String twoPlansSince(String date) {
    return 'de la $date';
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
  String get profileRedoPlan => 'Refă planul';

  @override
  String profileRedoPlanValue(String profile, String date) {
    return '$profile · din $date';
  }

  @override
  String redoPlanEyebrow(String date) {
    return 'Planul de acum · din $date';
  }

  @override
  String get redoPlanTitle => 'Refaci planul?';

  @override
  String get redoPlanBody =>
      'Reiei pașii de la echipament: fotografiezi aparatele, verifici greutățile și alegi zilele. Durează cam 3 minute.';

  @override
  String get redoPlanKeeps => 'Rămân';

  @override
  String get redoPlanKeepHistory => 'Istoricul antrenamentelor și recordurile';

  @override
  String get redoPlanKeepWeights =>
      'Greutățile la care ai ajuns, ca punct de plecare';

  @override
  String get redoPlanKeepSettings =>
      'Seria, pozele de progres și setările calendarului';

  @override
  String get redoPlanChanges => 'Se schimbă';

  @override
  String get redoPlanChangeDetail =>
      'Planul de acum se încheie azi. Antrenamentele viitoare din calendar se înlocuiesc cu cele noi.';

  @override
  String get redoPlanConfirm => 'Refă planul';

  @override
  String get redoPlanCancel => 'Renunță';

  @override
  String get profileCalendar => 'Calendar';

  @override
  String profileCalendarOn(String time) {
    return 'Pornit · $time';
  }

  @override
  String get profileCalendarOff => 'Oprit';

  @override
  String get profilePhotos => 'Pozele de progres';

  @override
  String profilePhotosValue(String day, String weeks) {
    return '$day, la $weeks săpt.';
  }

  @override
  String get profilePhotosOff => 'Reminder oprit';

  @override
  String get profileConsents => 'Acorduri';

  @override
  String profileConsentsValue(String active, String total) {
    return '$active din $total active';
  }

  @override
  String get profileCorrectAgeValue => 'o singură dată';

  @override
  String get profileLoadFailed =>
      'Profilul nu s-a încărcat. Verifică internetul și încearcă din nou.';

  @override
  String get profileDeleteAccount => 'Șterge contul';

  @override
  String get deleteAccountCalendarNote =>
      'Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar, ca să ștergem evenimentele Forma.';

  @override
  String get deleteAccountCancel => 'Renunță';

  @override
  String get avatarTitle => 'Avatarul tău';

  @override
  String get avatarPreviewLabel => 'Avatarul ales';

  @override
  String get avatarLead => 'Așa apari în comunitate, lângă mesajele tale.';

  @override
  String get avatarPick => 'Alege unul';

  @override
  String get avatarGroupLabel => 'Avatare';

  @override
  String get avatarNote =>
      'Poza reală de profil va veni într-o versiune viitoare. Pozele de progres nu pot fi folosite ca avatar.';

  @override
  String get avatarSave => 'Salvează avatarul';

  @override
  String avatarSilhouette(String hair, String background) {
    return 'Siluetă, $hair, fundal $background';
  }

  @override
  String avatarInitials(String background) {
    return 'Inițiale pe fundal $background';
  }

  @override
  String get avatarHairShort => 'păr scurt';

  @override
  String get avatarHairLong => 'păr lung';

  @override
  String get avatarHairBun => 'coc';

  @override
  String get avatarHairCurly => 'păr creț';

  @override
  String get avatarHairSidePart => 'cărare laterală';

  @override
  String get avatarHairNone => 'fără păr';

  @override
  String get avatarBgLime => 'lime';

  @override
  String get avatarBgInk => 'negru';

  @override
  String get avatarBgViolet => 'mov';

  @override
  String get avatarBgBlue => 'albastru';

  @override
  String get avatarBgCoral => 'coral';

  @override
  String get avatarBgGrey => 'gri';

  @override
  String get avatarBgPink => 'roz';

  @override
  String get personalTitle => 'Date personale';

  @override
  String get personalLead =>
      'Numele apar în comunitate ca prenume și inițială. Telefonul e doar pentru recuperarea contului.';

  @override
  String get personalEmailNote =>
      'Emailul contului nu se poate schimba încă din aplicație.';

  @override
  String get personalSave => 'Salvează';

  @override
  String get consentsManageSave => 'Salvează acordurile';

  @override
  String get consentsTermsAccepted =>
      'Acceptate la crearea contului. Le retragi doar ștergând contul.';

  @override
  String get consentsHealthOffNote =>
      'Fără acord, datele de sănătate rămân doar pe acest telefon.';

  @override
  String sessionOptionsMeta(String day, String length) {
    return '$day · $length';
  }

  @override
  String get sessionMoveTitle => 'Mută pe altă zi';

  @override
  String get sessionMoveSubtitle => 'Alegi o zi liberă din săptămâna asta.';

  @override
  String get sessionSkipTitle => 'Sari peste';

  @override
  String sessionSkipMovesTo(String session, String day) {
    return '$session trece pe $day. Seria și progresia nu se pierd.';
  }

  @override
  String sessionSkipDropped(String session) {
    return '$session nu mai încape săptămâna asta. Seria și progresia nu se pierd.';
  }

  @override
  String sessionStreakNote(String streak) {
    return 'Seria ta: $streak. O săptămână fără antrenament poate fi „pauză” o dată la 4 săptămâni, fără să pierzi seria.';
  }

  @override
  String get sessionPauseNote =>
      'O săptămână fără antrenament poate fi „pauză” o dată la 4 săptămâni, fără să pierzi seria.';

  @override
  String sessionPauseUsedNote(String streak, String date) {
    return 'Seria ta: $streak. Pauza e folosită; următoarea e disponibilă din $date.';
  }

  @override
  String get sessionExtraPrompt =>
      'Ai chef de încă o sesiune într-o zi liberă?';

  @override
  String get todayOptionsLink => 'Mută sau sari peste';

  @override
  String get todaySkippedTitle => 'Ai sărit peste ziua asta';

  @override
  String get todaySkippedDetail => 'Poți anula până la miezul nopții.';

  @override
  String get todaySkippedUndo => 'Anulează';

  @override
  String get todaySkippedUndone => 'Antrenamentul de azi e din nou în plan.';

  @override
  String get todayRestEyebrow => 'Azi · zi liberă';

  @override
  String todayRestTitle(String day) {
    return 'Odihnește-te,\nreluăm $day';
  }

  @override
  String todayRestSession(String session, String length) {
    return '$session · $length';
  }

  @override
  String get todayRestNote => 'Seria și progresia rămân neschimbate.';

  @override
  String todayPauseUsed(String date) {
    return 'Pauză folosită · următoarea disponibilă din $date';
  }

  @override
  String todayDaySkipped(String day) {
    return '$day, sărit';
  }

  @override
  String planWeekMoved(String day) {
    return 'Săptămâna asta: mutat pe $day';
  }

  @override
  String get planWeekSkipped => 'Săptămâna asta: sărit';

  @override
  String get moveHeader => 'Mută antrenamentul';

  @override
  String get moveTitle => 'Când îl faci?';

  @override
  String moveSubtitleToday(String session, String length) {
    return '$session, $length. Poți alege azi sau o zi liberă de până duminică.';
  }

  @override
  String moveSubtitle(String session, String length) {
    return '$session, $length. Poți alege o zi liberă de azi până duminică.';
  }

  @override
  String get moveDaysLabel => 'Zile disponibile';

  @override
  String get moveRecommended => 'Recomandat';

  @override
  String moveDayToday(String date) {
    return 'Azi, $date';
  }

  @override
  String get movePlannedDay => 'Ziua planificată';

  @override
  String get moveNoWorkoutDay => 'Zi fără antrenament';

  @override
  String moveFreeAt(String time) {
    return 'liber la $time';
  }

  @override
  String get moveFreeAllDay => 'liber toată ziua';

  @override
  String get moveFreeWholeMorning => 'liber toată dimineața';

  @override
  String get moveFreeWholeAfternoon => 'liber toată după-amiaza';

  @override
  String get moveFreeWholeEvening => 'liber toată seara';

  @override
  String get moveFreeMorning => 'liber dimineața';

  @override
  String get moveFreeAfternoon => 'liber după-amiaza';

  @override
  String get moveFreeEvening => 'liber seara';

  @override
  String moveBusy(String range) {
    return 'ocupat $range';
  }

  @override
  String moveStatusPair(String first, String second) {
    return '$first · $second';
  }

  @override
  String get moveCalendarNote =>
      'Din calendarul tău citim doar orele ocupate, fără titluri. Nimic nu pleacă de pe telefon.';

  @override
  String get moveStaysToday => 'Rămâne azi';

  @override
  String moveStaysOn(String day) {
    return 'Rămâne $day';
  }

  @override
  String moveTo(String day) {
    return 'Mută pe $day';
  }

  @override
  String get moveUnchanged => 'Programul rămâne neschimbat.';

  @override
  String movePreview(String session, String day, String next, String nextDay) {
    return 'După mutare: $session $day, apoi $next $nextDay.';
  }

  @override
  String movePreviewLast(String session, String day) {
    return 'După mutare: $session $day.';
  }

  @override
  String get moveCalendarUpdates => 'Evenimentul din calendar se actualizează.';

  @override
  String extraMeta(String date, String length, String profile) {
    return '$date · $length · $profile';
  }

  @override
  String get extraTitleFullBody => 'Corp întreg';

  @override
  String get extraTitleRecovery => 'Mobilitate și cardio ușor';

  @override
  String listAnd(String first, String second) {
    return '$first și $second';
  }

  @override
  String get extraWhyTitle => 'De ce acest antrenament';

  @override
  String get extraWhyFullBody =>
      'N-ai lucrat în ultimele 3 zile, așa că azi lucrezi tot corpul.';

  @override
  String get extraWhyRecovery =>
      'Toate grupele mari au lucrat mult în ultimele zile. Azi te ajută mai mult mobilitatea și puțin cardio ușor.';

  @override
  String extraWhyRecent(String worked, String focus) {
    return 'Ai lucrat $worked. Azi: $focus.';
  }

  @override
  String extraWhyRested(String focus) {
    return 'Azi lucrezi grupele cele mai odihnite: $focus.';
  }

  @override
  String extraWorkedOn(String groups, String when) {
    return '$groups $when';
  }

  @override
  String get extraWhenToday => 'azi';

  @override
  String get extraWhenYesterday => 'ieri';

  @override
  String get extraWhenTwoDaysAgo => 'alaltăieri';

  @override
  String get muscleGroupTheLegs => 'picioarele';

  @override
  String get muscleGroupTheBack => 'spatele';

  @override
  String get muscleGroupTheChest => 'pieptul';

  @override
  String get muscleGroupTheShoulders => 'umerii';

  @override
  String get muscleGroupTheArms => 'brațele';

  @override
  String get muscleGroupTheAbs => 'abdomenul';

  @override
  String get extraMusclesTitle => 'Mușchii tăi, din ultimele 3 zile';

  @override
  String get extraRested => 'odihnit';

  @override
  String get extraPartial => 'parțial';

  @override
  String get extraTired => 'obosit';

  @override
  String extraTiredWhen(String when) {
    return 'obosit · $when';
  }

  @override
  String extraMuscleLabel(String group, String state) {
    return '$group: $state';
  }

  @override
  String extraCardio(String minutes) {
    return 'Cardio ușor · $minutes';
  }

  @override
  String get extraCardioBike => 'Pe bicicletă, în ritm de conversație';

  @override
  String get extraCardioWalk =>
      'Mers alert, afară sau pe loc, în ritm de conversație';

  @override
  String get extraSecondDay =>
      'E a doua zi la rând de antrenament. Dacă mâine vrei încă una, îți recomandăm o zi de pauză.';

  @override
  String get extraThirdDay =>
      'E a treia zi la rând de antrenament. Îți recomandăm o zi de pauză; dacă totuși vrei, mergi mai ușor.';

  @override
  String extraOverWeekly(String count) {
    return 'Ai deja $count antrenamente săptămâna asta. Corpul se reface și crește în zilele de pauză.';
  }

  @override
  String get extraScheduleUnchanged => 'Programul planificat nu se schimbă.';

  @override
  String get extraOtherVariant => 'Altă variantă';

  @override
  String get extraStart => 'Începe';

  @override
  String get calendarSettingsTitle => 'Calendar';

  @override
  String get calendarSyncTitle => 'Antrenamentele în calendar';

  @override
  String get calendarSyncSubtitle =>
      'Următoarele 4 săptămâni, actualizate automat';

  @override
  String get calendarWhich => 'În ce calendar';

  @override
  String get calendarOnThisPhone => 'Pe acest telefon';

  @override
  String get calendarTime => 'Ora antrenamentului';

  @override
  String get calendarEarlier => 'Mai devreme';

  @override
  String get calendarLater => 'Mai târziu';

  @override
  String get calendarDuration => 'Durata';

  @override
  String get calendarFromPlan => 'din planul tău';

  @override
  String get calendarSuggestTitle => 'Sugerează zile libere';

  @override
  String get calendarSuggestSubtitle =>
      'Citim doar orele ocupate, fără titluri, ca să-ți propunem zile la „Mută”.';

  @override
  String get calendarPreviewTitle => 'Așa apare în calendar';

  @override
  String calendarPreviewWhen(String date, String start, String end) {
    return '$date · $start–$end';
  }

  @override
  String get calendarPreviewNote =>
      'Fără exerciții, greutăți sau alte detalii de sănătate în titlu. Nimic din calendar nu pleacă de pe telefon.';

  @override
  String get calendarStop => 'Oprește și șterge evenimentele Forma';

  @override
  String get calendarNoAccess =>
      'Forma nu are acces la calendar. Evenimentele puse deja rămân cum erau.';

  @override
  String get calendarWriteOnly =>
      'Forma poate doar să adauge evenimente. Ca să le poată muta și șterge, dă-i acces complet la calendar din Setări.';

  @override
  String get calendarOpenSettings => 'Deschide Setările';

  @override
  String get calendarMissing =>
      'Calendarul ales nu mai există pe telefon. Alege altul.';

  @override
  String get calendarReadOnly =>
      'În calendarul ales nu se poate scrie. Alege altul.';

  @override
  String get calendarFailed =>
      'Calendarul nu a putut fi actualizat. Încercăm din nou la următoarea schimbare.';

  @override
  String get calendarNoCalendars =>
      'Pe telefon nu e niciun calendar în care să putem adăuga evenimente.';

  @override
  String calendarPermissionWeek(String week) {
    return 'Săpt. $week';
  }

  @override
  String get calendarPermissionTitle => 'Antrenamentele, în calendarul tău';

  @override
  String calendarPermissionAdd(String title) {
    return 'Adăugăm doar antrenamentele planificate, cu titlul $title.';
  }

  @override
  String get calendarPermissionUpdate =>
      'Le mutăm când muți o zi și le ștergem dacă oprești sincronizarea. Nu atingem alte evenimente.';

  @override
  String get calendarPermissionRead =>
      'Nu citim titlurile altor evenimente. Doar dacă vrei, folosim orele ocupate ca să-ți sugerăm zile libere.';

  @override
  String get calendarPermissionNote =>
      'Telefonul îți va cere acces la calendar. Îl poți retrage oricând din Setări.';

  @override
  String get calendarPermissionLater => 'Nu acum';

  @override
  String get profileHealthData => 'Datele de antrenament';

  @override
  String get profileHealthSynced => 'Copie în cont';

  @override
  String get profileHealthLocal => 'Doar pe telefon';

  @override
  String get profileHealthSyncing => 'Se sincronizează…';

  @override
  String get profileHealthFailed => 'Nesincronizate încă';

  @override
  String get consentsHealthWithdrawNote =>
      'Când salvezi, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.';

  @override
  String get profileHealthOtherAccount => 'Legate de alt cont';

  @override
  String get localDataSignOutTitle =>
      'Ștergi datele de antrenament de pe acest telefon?';

  @override
  String get localDataSignOutBody =>
      'Planul, programul, antrenamentele, datele de nutriție și pozele de progres. Dacă le păstrezi, le găsești aici când intri din nou.';

  @override
  String get localDataSwitchTitle => 'Ștergi datele de pe acest telefon?';

  @override
  String get localDataSwitchBody =>
      'Planul, programul, antrenamentele, datele de nutriție și pozele de progres ale contului vechi se șterg de pe acest telefon. Apoi aducem datele contului nou.';

  @override
  String get localDataWorkouts => 'Antrenamente';

  @override
  String get localDataPhotos => 'Poze de progres';

  @override
  String get localDataUnknownCount => '—';

  @override
  String get localDataPhotosNote =>
      'Pozele de progres nu sunt în cont: după ștergere nu mai pot fi recuperate.';

  @override
  String get localDataAccountCopyNote =>
      'Ce e sincronizat rămâne în cont și revine când intri din nou.';

  @override
  String get localDataNoCopyNote =>
      'Fără acordul pentru datele de sănătate, nimic nu e în cont: ștergerea e definitivă.';

  @override
  String get localDataOldAccountNote =>
      'Ce era sincronizat rămâne în contul vechi.';

  @override
  String get localDataKeep => 'Păstrează';

  @override
  String get localDataDelete => 'Șterge de pe telefon';

  @override
  String get localDataSwitchConfirm => 'Șterge și folosește contul nou';

  @override
  String get localDataBack => 'Înapoi';

  @override
  String get accountSwitchEyebrow => 'ALT CONT PE ACEST TELEFON';

  @override
  String get accountSwitchTitle => 'Datele de aici sunt ale altui cont';

  @override
  String accountSwitchLead(String email) {
    return 'Ai intrat ca $email. Planul, antrenamentele și pozele de pe acest telefon sunt ale altui cont Forma, iar datele a două conturi nu se amestecă.';
  }

  @override
  String get accountSwitchOnPhone => 'Pe acest telefon';

  @override
  String get accountSwitchUseNew => 'Folosește contul nou';

  @override
  String get accountSwitchUseNewNote =>
      'Datele de pe telefon se șterg, apoi vin cele ale contului nou.';

  @override
  String get accountSwitchCancel => 'Renunță';

  @override
  String get accountSwitchCancelNote =>
      'Ieși din contul nou. Datele de pe telefon rămân cum sunt.';

  @override
  String get accountSwitchFailed =>
      'Nu am putut șterge toate datele. Încearcă din nou.';

  @override
  String get welcomeCreateAccount => 'Creează cont';

  @override
  String get welcomeWithoutAccount => 'Continuă fără cont';

  @override
  String get confirmContinuePlan => 'Continuă cu planul';

  @override
  String get confirmEmailBanner => 'Confirmă-ți emailul';

  @override
  String get confirmEmailBannerDetail =>
      'Sincronizarea pornește după confirmare.';

  @override
  String get communityAccountLead =>
      'Grupurile sunt doar pentru membrii cu cont, ca să știm cine scrie. Planul și antrenamentele merg la fel și fără cont.';

  @override
  String communityAccountPendingLead(String email) {
    return 'Confirmă-ți emailul ca să intri în comunitate. Linkul e în emailul trimis la $email.';
  }

  @override
  String get confirmExpiredBanner => 'Linkul de confirmare a expirat';

  @override
  String get confirmExpiredBannerDetail =>
      'Creează contul din nou. Planul rămâne pe telefon.';

  @override
  String get confirmExpiredTitle => 'Linkul a expirat';

  @override
  String confirmExpiredBody(String email) {
    return 'Contul pentru $email nu a fost confirmat în 7 zile, așa că l-am șters. Planul și antrenamentele de pe acest telefon rămân.';
  }

  @override
  String get confirmExpiredNote =>
      'Creează contul din nou, cu aceeași adresă sau cu alta.';

  @override
  String get confirmExpiredRecreate => 'Creează contul din nou';

  @override
  String get confirmExpiredLater => 'Nu acum';

  @override
  String get confirmLinkFailed =>
      'Linkul a expirat sau a fost deja folosit. Cere altul cu „Retrimite emailul”.';

  @override
  String communityAccountExpiredLead(String email) {
    return 'Linkul de confirmare trimis la $email a expirat, iar contul a fost șters. Creează-l din nou ca să intri în comunitate.';
  }

  @override
  String get deleteAccountScreenTitle => 'Șterge contul';

  @override
  String get deleteAccountLead =>
      'Ștergerea e definitivă: contul nu mai poate fi recuperat.';

  @override
  String get deleteAccountDeletedLabel => 'Se șterge';

  @override
  String get deleteAccountDeletedAccount =>
      'Contul: emailul, parola și acordurile date';

  @override
  String get deleteAccountDeletedProfile =>
      'Profilul: numele, telefonul, localitatea și avatarul';

  @override
  String get deleteAccountDeletedHealth =>
      'Planul, programul, istoricul antrenamentelor și datele de nutriție din cont';

  @override
  String get deleteAccountDeletedMessages => 'Mesajele tale din Comunitate';

  @override
  String get deleteAccountKeptLabel => 'Ce rămâne';

  @override
  String get deleteAccountKeptReported =>
      'Mesajele raportate, aflate în moderare: le păstrăm cel mult 90 de zile, doar pentru moderare, apoi se șterg automat.';

  @override
  String get deleteAccountKeptLog =>
      'În jurnalul de administrare rămâne doar faptul că un cont a fost șters și când, fără date despre tine.';

  @override
  String get deleteAccountPhoneLabel => 'Pe acest telefon';

  @override
  String get deleteAccountWipe => 'Șterge și datele de pe acest telefon';

  @override
  String get deleteAccountWipeBody =>
      'Planul, programul, antrenamentele, datele de nutriție și pozele de progres.';

  @override
  String get deleteAccountKeepNote =>
      'Dacă nu bifezi, datele rămân pe telefon: le poți folosi fără cont sau într-un cont nou.';

  @override
  String get deleteAccountCalendarOn =>
      'Sincronizarea cu calendarul e pornită: ștergem și evenimentele Forma din calendar.';

  @override
  String get deleteAccountConfirmLabel => 'Confirmare';

  @override
  String get deleteAccountWordField => 'Scrie ȘTERGE ca să confirmi';

  @override
  String get deleteAccountWord => 'ȘTERGE';

  @override
  String get deleteAccountUsePassword => 'Confirm cu parola';

  @override
  String get deleteAccountUseWord => 'Confirm cu ȘTERGE';

  @override
  String get deleteAccountPasswordField => 'Parola contului';

  @override
  String get deleteAccountWrongPassword =>
      'Parola nu e corectă. Contul nu s-a șters.';

  @override
  String get deleteAccountNotDeleted =>
      'Contul nu s-a șters, iar datele de pe telefon au rămas.';

  @override
  String get deleteAccountButton => 'Șterge contul definitiv';

  @override
  String get deleteAccountBusy => 'Se șterge contul…';

  @override
  String get deleteAccountDoneTitle => 'Contul a fost șters';

  @override
  String get deleteAccountCalendarFailed =>
      'Evenimentele Forma nu s-au putut șterge din calendar. Șterge-le din aplicația Calendar.';

  @override
  String get deleteAccountLocalFailed =>
      'Unele date de pe telefon nu s-au putut șterge. Ca să le ștergi, dezinstalează aplicația.';

  @override
  String get deleteAccountDoneOk => 'Am înțeles';

  @override
  String get profileExportData => 'Exportă datele mele';

  @override
  String get profileExportDataValue => 'Fișier JSON';

  @override
  String get exportTitle => 'Exportă datele mele';

  @override
  String get exportLead =>
      'Un fișier JSON cu datele tale din cont și de pe acest telefon. Îl poți deschide cu orice editor de text.';

  @override
  String get exportAccountLabel => 'Din cont';

  @override
  String get exportAccountProfile =>
      'Profilul: numele, emailul, telefonul, localitatea, avatarul și data înscrierii';

  @override
  String get exportAccountConsents =>
      'Jurnalul acordurilor: ce ai acceptat sau retras, cu versiunea documentului și data';

  @override
  String get exportAccountHealth =>
      'Planul, programul, antrenamentele și datele de nutriție sincronizate, dacă ai dat acordul pentru datele de sănătate';

  @override
  String get exportPhoneLabel => 'De pe acest telefon';

  @override
  String get exportPhoneData =>
      'Planul, programul, istoricul antrenamentelor și datele de nutriție';

  @override
  String get exportPhotosNote =>
      'Pozele de progres nu sunt în cont, deci nu intră în fișier.';

  @override
  String get exportPersonalNote =>
      'Fișierul conține date personale: păstrează-l într-un loc sigur și trimite-l doar cui ai încredere.';

  @override
  String get exportDownload => 'Descarcă fișierul';

  @override
  String get exportBusy => 'Se pregătește fișierul…';

  @override
  String exportSaved(String fileName) {
    return 'Am salvat $fileName.';
  }

  @override
  String get exportNotCreated => 'Fișierul nu s-a creat.';

  @override
  String get exportSaveFailed =>
      'Fișierul nu s-a putut salva. Încearcă din nou.';

  @override
  String get deleteAccountExportFirst => 'Exportă-ți întâi datele';

  @override
  String get adminWindowTitle => 'Forma · Administrare';

  @override
  String get adminTitle => 'Administrare';

  @override
  String get adminNotConfigured =>
      'Panoul nu are configurarea serverului. Pornește-l cu --dart-define-from-file=env/dev.json (vezi README, „Panoul de administrare, local”).';

  @override
  String get adminLoading => 'Se încarcă…';

  @override
  String get adminSignInTitle => 'Intră în panou';

  @override
  String get adminSignInLead =>
      'Doar pentru administratori. După parolă, panoul cere codul din aplicația de autentificare.';

  @override
  String get adminEmail => 'Email';

  @override
  String get adminPassword => 'Parola';

  @override
  String get adminSignIn => 'Intră';

  @override
  String get adminSignInMissing => 'Scrie emailul și parola.';

  @override
  String get adminSignInFailed => 'Emailul sau parola nu sunt corecte.';

  @override
  String get adminSignInNote =>
      'Sesiunea nu se păstrează în browser: la reîncărcarea paginii intri din nou, cu codul. După 30 de minute fără activitate, panoul te deconectează.';

  @override
  String adminIdleWarning(int seconds) {
    return 'Nicio activitate de aproape 30 de minute. Te deconectăm în $seconds s.';
  }

  @override
  String get adminIdleAnnounce =>
      'Nicio activitate de aproape 30 de minute. Te deconectăm într-un minut.';

  @override
  String get adminIdleStay => 'Rămân conectat';

  @override
  String get adminIdleSignedOut =>
      'Te-am deconectat după 30 de minute fără activitate. Intră din nou, cu codul.';

  @override
  String get adminRateLimited =>
      'Prea multe încercări. Așteaptă câteva minute.';

  @override
  String get adminVerifyTitle => 'Codul de verificare';

  @override
  String get adminVerifyLead =>
      'Scrie codul de 6 cifre din aplicația de autentificare.';

  @override
  String get adminCodeLabel => 'Codul de 6 cifre';

  @override
  String get adminCodeInvalid => 'Codul are 6 cifre.';

  @override
  String get adminCodeFailed =>
      'Codul nu e corect sau a expirat. Scrie codul nou din aplicație.';

  @override
  String get adminConfirm => 'Confirmă';

  @override
  String get adminSignOut => 'Ieși';

  @override
  String get adminEnrollTitle => 'Autentificarea în doi pași';

  @override
  String get adminEnrollLead =>
      'Panoul cere un cod dintr-o aplicație de autentificare (de exemplu Google Authenticator, Aegis sau 1Password). Fără el, panoul nu arată nimic.';

  @override
  String get adminEnrollStepScan =>
      '1. Scanează codul cu aplicația de autentificare:';

  @override
  String get adminEnrollQrLabel =>
      'Cod QR cu cheia, pentru aplicația de autentificare';

  @override
  String get adminEnrollStepKey =>
      'Sau adaugă contul de mână, cu această cheie:';

  @override
  String adminEnrollKeyLabel(String key) {
    return 'Cheia: $key';
  }

  @override
  String get adminEnrollCopy => 'Copiază cheia';

  @override
  String get adminEnrollCopied => 'Copiată';

  @override
  String get adminEnrollCopyLink => 'Copiază linkul';

  @override
  String get adminEnrollType => 'Tip: bazat pe timp (TOTP), 6 cifre.';

  @override
  String get adminEnrollLink => 'Sau, dacă aplicația acceptă linkuri:';

  @override
  String get adminEnrollStepCode => '2. Scrie primul cod afișat de aplicație:';

  @override
  String get adminNoAccessTitle => 'Contul nu are acces';

  @override
  String get adminNoAccessLead =>
      'Panoul e doar pentru administratori. Rolul se dă doar din consola serverului, nu din aplicație.';

  @override
  String get adminSearchLabel => 'Caută utilizatori';

  @override
  String get adminSearchPlaceholder =>
      'Caută utilizatori (prenume sau email exact)';

  @override
  String adminUserChip(String name) {
    return '$name · Admin';
  }

  @override
  String get adminMfaActive => '2FA ACTIV';

  @override
  String get adminNavLabel => 'Secțiuni';

  @override
  String adminNavCount(String label, int count) {
    return '$label, $count';
  }

  @override
  String get adminNavRequests => 'Cereri de grupuri';

  @override
  String get adminNavReports => 'Raportări';

  @override
  String get adminNavUsers => 'Utilizatori și suspendări';

  @override
  String get adminNavAnnouncements => 'Anunțuri pe zone';

  @override
  String get adminNavModerators => 'Moderatori locali';

  @override
  String get adminNavAudit => 'Jurnalul acțiunilor';

  @override
  String get adminNavVersion => 'Aplicație · versiune minimă';

  @override
  String get adminAuditNote =>
      'Fiecare acțiune se scrie în jurnal, cu adminul, data și motivul. Jurnalul nu poate fi șters, nici de admini; intrările mai vechi de 2 ani se șterg automat.';

  @override
  String get adminRequestsLead =>
      'O cerere pe localitate. La aprobare se creează automat General, Începători și Antrenament acasă.';

  @override
  String get adminStatPending => 'în așteptare';

  @override
  String adminStatApproved(String month) {
    return 'aprobate în $month';
  }

  @override
  String get adminStatRejected => 'respinse';

  @override
  String get adminRequestsEmpty => 'Nicio cerere în așteptare.';

  @override
  String get adminColLocality => 'Localitate';

  @override
  String get adminColCounty => 'Județ';

  @override
  String get adminColRequestedBy => 'Cerut de';

  @override
  String get adminColDate => 'Data';

  @override
  String get adminColModerator => 'Moderator local';

  @override
  String get adminColActions => 'Acțiuni';

  @override
  String get adminColMessage => 'Mesaj';

  @override
  String get adminColGroup => 'Grup';

  @override
  String get adminColReason => 'Motiv';

  @override
  String get adminColReports => 'Raportări';

  @override
  String get adminColStatus => 'Stare';

  @override
  String adminAccountSince(String month) {
    return 'cont din $month';
  }

  @override
  String get adminYes => 'Da';

  @override
  String get adminNo => 'Nu';

  @override
  String get adminApprove => 'Aprobă';

  @override
  String get adminReject => 'Respinge';

  @override
  String get adminRejectEllipsis => 'Respinge…';

  @override
  String adminActionFor(String action, String target) {
    return '$action: $target';
  }

  @override
  String adminRejectTitle(String area) {
    return 'Respinge cererea pentru $area';
  }

  @override
  String get adminRejectLead =>
      'Motivul îl vede cel care a cerut grupul, în aplicație.';

  @override
  String get adminRejectReason => 'Motivul';

  @override
  String get adminRecentReports => 'Raportări recente';

  @override
  String get adminReportsNote =>
      'Mesajele cu 3 raportări se ascund automat până la verificare. Se păstrează maximum 90 de zile.';

  @override
  String adminAllReports(int count) {
    return 'Vezi toate raportările ($count)';
  }

  @override
  String get adminReportsOpen => 'De verificat';

  @override
  String get adminReportsHidden => 'Ascunse de moderare';

  @override
  String get adminReportsEmpty => 'Nicio raportare.';

  @override
  String adminReportWorkout(String title) {
    return 'Antrenament: $title';
  }

  @override
  String adminReportGroup(String area, String group) {
    return '$area · $group';
  }

  @override
  String get adminGroupGeneral => 'General';

  @override
  String adminToday(String time) {
    return 'azi, $time';
  }

  @override
  String adminYesterday(String time) {
    return 'ieri, $time';
  }

  @override
  String get adminStatusAutoHidden => 'Ascuns automat';

  @override
  String get adminStatusInReview => 'În verificare';

  @override
  String get adminStatusHidden => 'Ascuns';

  @override
  String get adminHide => 'Ascunde';

  @override
  String get adminDismissReport => 'Respinge raportul';

  @override
  String get adminSuspendAuthor => 'Suspendă autorul…';

  @override
  String adminSuspendTitle(String name) {
    return 'Suspendă pe $name';
  }

  @override
  String get adminSuspendLead =>
      'Contul nu mai are acces la Comunitate (nu citește, nu scrie, nu raportează). Planul și antrenamentele merg mai departe.';

  @override
  String get adminSuspendLength => 'Durata';

  @override
  String get adminSuspendDay => 'O zi';

  @override
  String get adminSuspendWeek => '7 zile';

  @override
  String get adminSuspendMonth => '30 de zile';

  @override
  String get adminSuspendPermanent => 'Definitivă';

  @override
  String get adminSuspendReason => 'Motivul';

  @override
  String get adminSuspendReasonHint =>
      'Îl vede omul suspendat, în aplicație. Cel mult 300 de caractere.';

  @override
  String get adminSuspend => 'Suspendă';

  @override
  String get adminFailureNotAdmin => 'Contul nu mai are rolul de admin.';

  @override
  String get adminFailureMfa => 'Sesiunea cere din nou codul de verificare.';

  @override
  String get adminFailureStale =>
      'Între timp s-a schimbat ceva (poate a decis alt admin). Lista s-a actualizat.';

  @override
  String get adminFailureReasonRequired => 'Scrie motivul.';

  @override
  String get adminFailureReasonTooLong =>
      'Motivul are cel mult 300 de caractere.';

  @override
  String get adminFailureInvalidUntil =>
      'Data de final trebuie să fie în viitor.';

  @override
  String get adminFailureSuspendSelf => 'Nu te poți suspenda pe tine.';

  @override
  String get adminFailureSuspendAdmin =>
      'Un admin nu poate fi suspendat din panou.';

  @override
  String get adminFailureAlreadySuspended =>
      'Contul are deja o suspendare activă.';

  @override
  String get adminFailureNoSuspension => 'Contul nu are o suspendare activă.';

  @override
  String get adminFailureUserNotFound => 'Contul nu mai există.';

  @override
  String get adminFailureQueryTooShort => 'Scrie cel puțin 2 litere.';

  @override
  String get adminFailureTitleRequired => 'Scrie titlul.';

  @override
  String get adminFailureTitleTooLong => 'Titlul are cel mult 80 de caractere.';

  @override
  String get adminFailureBodyRequired => 'Scrie textul anunțului.';

  @override
  String get adminFailureBodyTooLong => 'Textul are cel mult 500 de caractere.';

  @override
  String get adminFailureAreaNotFound => 'Zona nu există.';

  @override
  String get adminFailureAnnouncementEnded => 'Anunțul e deja oprit.';

  @override
  String get adminFailureInvalidVersion =>
      'Versiunea are forma 1.3.0 (trei numere).';

  @override
  String get adminFailureModeratorAdult =>
      'Moderatorii locali au cel puțin 18 ani.';

  @override
  String get adminFailureModeratorArea =>
      'Moderatorul local trebuie să locuiască în zona lui.';

  @override
  String get adminFailureGroupMissing => 'Zona nu are încă grupuri.';

  @override
  String get adminFailureAlreadyModerator =>
      'E deja moderator local în această zonă.';

  @override
  String get adminFailureNetwork =>
      'Serverul nu răspunde. Verifică internetul și încearcă din nou.';

  @override
  String get adminNone => '—';

  @override
  String get adminSearchAction => 'Caută';

  @override
  String get adminSearchEmpty => 'Niciun rezultat.';

  @override
  String get adminChange => 'Schimbă';

  @override
  String get adminClose => 'Închide';

  @override
  String get adminColName => 'Nume';

  @override
  String get adminColArea => 'Zona';

  @override
  String get adminColAge => 'Vârsta';

  @override
  String get adminColStart => 'Început';

  @override
  String get adminColEnd => 'Sfârșit';

  @override
  String get adminColBy => 'Dată de';

  @override
  String get adminColAnnouncement => 'Anunț';

  @override
  String get adminColPeriod => 'Perioada';

  @override
  String get adminColSince => 'Din';

  @override
  String get adminColWhen => 'Când';

  @override
  String get adminColWho => 'Cine';

  @override
  String get adminColAction => 'Acțiunea';

  @override
  String get adminColTarget => 'Cui';

  @override
  String get adminColDetails => 'Detalii';

  @override
  String adminPlace(String locality, String county) {
    return '$locality, $county';
  }

  @override
  String get adminUsersLead =>
      'Caută după prenume („Andrei”, „Andrei P”) sau după emailul scris exact. Rezultatele nu arată emailul sau telefonul.';

  @override
  String get adminUsersPrompt =>
      'Scrie un prenume sau un email și apasă „Caută”.';

  @override
  String get adminUsersEmpty => 'Niciun cont găsit.';

  @override
  String get adminAgeUnder16 => 'sub 16';

  @override
  String get adminAgeTeen => '16–17';

  @override
  String get adminAgeAdult => '18+';

  @override
  String get adminTagAdmin => 'Admin';

  @override
  String get adminTagModerator => 'Moderator local';

  @override
  String get adminTagSuspended => 'Suspendat';

  @override
  String get adminTagActive => 'Activ';

  @override
  String adminSuspendedUntil(String date) {
    return 'până la $date';
  }

  @override
  String get adminSuspendedPermanent => 'suspendare definitivă';

  @override
  String adminModeratorIn(String areas) {
    return 'moderator în $areas';
  }

  @override
  String get adminHistory => 'Istoric';

  @override
  String get adminSuspendEllipsis => 'Suspendă…';

  @override
  String get adminLiftEllipsis => 'Ridică suspendarea…';

  @override
  String get adminLift => 'Ridică suspendarea';

  @override
  String adminLiftTitle(String name) {
    return 'Ridică suspendarea pentru $name';
  }

  @override
  String get adminLiftLead =>
      'Contul primește înapoi accesul la Comunitate. Motivul rămâne în jurnal.';

  @override
  String get adminGrantEllipsis => 'Moderator local…';

  @override
  String adminHistoryTitle(String name) {
    return 'Suspendările lui $name';
  }

  @override
  String get adminHistoryEmpty => 'Nicio suspendare.';

  @override
  String get adminSuspensionPermanent => 'definitivă';

  @override
  String get adminSuspensionActive => 'Activă';

  @override
  String get adminSuspensionLifted => 'Ridicată';

  @override
  String get adminSuspensionEnded => 'Încheiată';

  @override
  String adminSuspensionLiftedDetail(String date, String reason) {
    return 'pe $date: $reason';
  }

  @override
  String get adminAnnouncementsLead =>
      'Apar sus în chatul Comunității, pentru membrii zonei, până la final sau până le oprești. Fiecare om poate închide anunțul la el.';

  @override
  String get adminNewAnnouncement => 'Anunț nou…';

  @override
  String get adminAnnouncementsEmpty => 'Niciun anunț.';

  @override
  String get adminAllAreas => 'Toate zonele';

  @override
  String adminPeriodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String adminPeriodOpen(String start) {
    return 'din $start, până la oprire';
  }

  @override
  String get adminStatusActive => 'Activ';

  @override
  String get adminStatusEnded => 'Oprit';

  @override
  String get adminEnd => 'Oprește';

  @override
  String adminEndTitle(String title) {
    return 'Oprești anunțul „$title”?';
  }

  @override
  String get adminEndLead =>
      'Dispare din chat pentru toți membrii zonei. Rămâne în listă și în jurnal.';

  @override
  String get adminAnnouncementDialogTitle => 'Anunț nou';

  @override
  String get adminAnnouncementArea => 'Zona';

  @override
  String get adminAnnouncementOneArea => 'O zonă';

  @override
  String get adminAnnouncementTitleLabel => 'Titlul';

  @override
  String get adminAnnouncementBodyLabel => 'Textul';

  @override
  String get adminAnnouncementBodyHint =>
      'Cel mult 500 de caractere. Apare întreg când omul apasă pe anunț.';

  @override
  String get adminAnnouncementLength => 'Cât timp';

  @override
  String get adminAnnouncementOpen => 'Până la oprire';

  @override
  String get adminPublish => 'Publică';

  @override
  String get adminAreaSearchLabel => 'Caută localitatea sau sectorul';

  @override
  String get adminAreaRequired => 'Alege zona.';

  @override
  String get adminAreaNoGroups => 'fără grupuri încă';

  @override
  String adminAreaOption(String name, String county) {
    return '$name, $county';
  }

  @override
  String get adminModeratorsLead =>
      'Moderează doar grupurile din zona lor: ascund și restabilesc mesajele raportate. Sunt adulți și locuiesc în zonă; dacă nu mai e așa, rolul nu se mai aplică.';

  @override
  String get adminAddModerator => 'Adaugă moderator…';

  @override
  String get adminModeratorsEmpty => 'Niciun moderator local.';

  @override
  String get adminModeratorInactive => 'Inactiv';

  @override
  String get adminModeratorInactiveNote => 'nu mai îndeplinește condițiile';

  @override
  String get adminRevoke => 'Retrage rolul';

  @override
  String adminRevokeTitle(String name, String area) {
    return 'Retragi rolul lui $name în $area?';
  }

  @override
  String get adminRevokeLead =>
      'Nu mai poate ascunde sau restabili mesaje în zona aceasta. Rămâne membru al grupurilor.';

  @override
  String get adminGrantTitle => 'Moderator local nou';

  @override
  String adminGrantTitleFor(String name) {
    return '$name: moderator local';
  }

  @override
  String get adminGrantLead =>
      'Trebuie să aibă cel puțin 18 ani și să locuiască în zonă; zona trebuie să aibă deja grupuri.';

  @override
  String get adminUserSearchLabel => 'Caută contul (prenume sau email exact)';

  @override
  String get adminUserRequired => 'Alege contul.';

  @override
  String get adminGrant => 'Dă rolul';

  @override
  String get adminAuditLead =>
      'Doar de citit: cine, ce, cui și când. Jurnalul nu poate fi șters, nici de admini; intrările mai vechi de 2 ani se șterg automat.';

  @override
  String get adminAuditEmpty => 'Jurnalul e gol.';

  @override
  String get adminAuditSystem => 'Sistemul';

  @override
  String get adminAuditOlder => 'Mai vechi';

  @override
  String get adminAuditReload => 'Reîncarcă';

  @override
  String get adminAuditStart => 'Începutul jurnalului.';

  @override
  String get adminAuditRoleSet => 'Rol schimbat';

  @override
  String get adminAuditAccountDeleted => 'Cont șters';

  @override
  String get adminAuditGroupsCreated => 'Grupuri create';

  @override
  String get adminAuditTermAdded => 'Cuvânt adăugat în filtru';

  @override
  String get adminAuditTermRemoved => 'Cuvânt scos din filtru';

  @override
  String get adminAuditRequestApproved => 'Cerere de grup aprobată';

  @override
  String get adminAuditRequestRejected => 'Cerere de grup respinsă';

  @override
  String get adminAuditModeratorGranted => 'Moderator local numit';

  @override
  String get adminAuditModeratorRevoked => 'Rol de moderator retras';

  @override
  String get adminAuditMessageHidden => 'Mesaj ascuns';

  @override
  String get adminAuditMessageRestored => 'Mesaj restabilit';

  @override
  String get adminAuditUserSuspended => 'Cont suspendat';

  @override
  String get adminAuditUserUnsuspended => 'Suspendare ridicată';

  @override
  String get adminAuditAnnouncementCreated => 'Anunț publicat';

  @override
  String get adminAuditAnnouncementEnded => 'Anunț oprit';

  @override
  String get adminAuditMinVersion => 'Versiune minimă schimbată';

  @override
  String get adminAuditRetentionPurged => 'Curățare automată';

  @override
  String adminDetailReason(String reason) {
    return 'motiv: $reason';
  }

  @override
  String adminDetailUntil(String date) {
    return 'până la $date';
  }

  @override
  String adminDetailQuoted(String text) {
    return '„$text”';
  }

  @override
  String adminDetailRole(String role) {
    return 'rol: $role';
  }

  @override
  String adminDetailVersion(String platform, String version) {
    return '$platform: $version';
  }

  @override
  String adminDetailRetention(int log, int suspensions, int accounts) {
    return 'Jurnal: $log · suspendări: $suspensions · conturi neconfirmate: $accounts';
  }

  @override
  String get adminVersionLead =>
      'Telefoanele cu o versiune mai veche văd „Actualizează aplicația” și nu pot folosi aplicația până la actualizare. Fără minim, nu se cere nimic.';

  @override
  String get adminVersionAndroid => 'Android';

  @override
  String get adminVersionIos => 'iOS';

  @override
  String adminVersionCurrent(String version) {
    return 'Acum: $version';
  }

  @override
  String get adminVersionNone => 'fără minim';

  @override
  String adminVersionLabel(String platform) {
    return 'Versiunea minimă $platform';
  }

  @override
  String get adminVersionSave => 'Salvează…';

  @override
  String get adminVersionClear => 'Fără minim…';

  @override
  String adminVersionConfirmTitle(String platform, String version) {
    return '$platform: minim $version';
  }

  @override
  String adminVersionConfirmLead(String platform, String version) {
    return 'Cine are o versiune mai veche pe $platform nu mai poate folosi aplicația până actualizează. Verifică întâi că versiunea $version e publicată în magazin.';
  }

  @override
  String get adminVersionSet => 'Setează';

  @override
  String adminVersionClearTitle(String platform) {
    return '$platform: fără minim?';
  }

  @override
  String adminVersionClearLead(String platform) {
    return 'Nicio versiune nu mai e blocată pe $platform.';
  }

  @override
  String get adminVersionRemove => 'Scoate minimul';

  @override
  String get adminVersionSaved => 'Salvat.';

  @override
  String get communityHomeRole => 'Acasă';

  @override
  String get communitySecondRole => 'Unde studiezi';

  @override
  String get communitySwitcherLabel => 'Comunitățile tale';

  @override
  String communityZoneMeta(String county, String members) {
    return '$county · $members · zonă aproximativă';
  }

  @override
  String communityZoneMetaNoCounty(String members) {
    return '$members · zonă aproximativă';
  }

  @override
  String communityGroupsOf(String name) {
    return 'Grupuri din $name';
  }

  @override
  String get communityInfoTwo => 'Comunitățile tale și detaliile grupului';

  @override
  String communityCountOfTwo(int count) {
    return '$count din 2';
  }

  @override
  String get communitiesTitle => 'Comunitățile tale';

  @override
  String get communitiesLead =>
      'Poți fi în cel mult două localități. Ceilalți membri nu văd în ce altă comunitate mai ești.';

  @override
  String get communitiesBack => 'Înapoi la Comunitate';

  @override
  String get communitiesHomeLabel => 'Acasă · localitatea contului';

  @override
  String get communitiesSecondLabel => 'Unde studiezi sau lucrezi';

  @override
  String communitiesGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de grupuri',
      few: '$count grupuri',
      one: '1 grup',
      zero: 'fără grup încă',
    );
    return '$_temp0';
  }

  @override
  String communitiesSince(String date) {
    return 'din $date';
  }

  @override
  String get communitiesLeave => 'Ieși';

  @override
  String communitiesLeaveName(String name) {
    return 'Ieși din $name';
  }

  @override
  String get communitiesAdd => 'Adaugă a doua comunitate';

  @override
  String get communitiesAddLead =>
      'Pentru orașul în care studiezi sau lucrezi.';

  @override
  String communitiesRejoin(String name) {
    return 'Intră din nou în $name';
  }

  @override
  String get communitiesRejoinLead => 'Comunitatea localității contului.';

  @override
  String communitiesWaitingTitle(String date) {
    return 'A doua comunitate, de pe $date';
  }

  @override
  String communitiesWaitingLeft(String name, String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Mai sunt $days de zile.',
      few: 'Mai sunt $days zile.',
      one: 'Mai e o zi.',
    );
    return 'Ai ieșit din $name pe $date. $_temp0';
  }

  @override
  String communitiesWaitingChanged(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Mai sunt $days de zile.',
      few: 'Mai sunt $days zile.',
      one: 'Mai e o zi.',
    );
    return 'Ultima schimbare: $date. $_temp0';
  }

  @override
  String communitiesWaitingProgress(int percent) {
    return 'Au trecut $percent la sută din cele 30 de zile';
  }

  @override
  String get communitiesHow => 'Cum funcționează';

  @override
  String get communitiesRule1 =>
      'Ieși oricând dintr-o comunitate, fără nicio așteptare.';

  @override
  String get communitiesRule2 =>
      'În primele 7 zile schimbi liber. După aceea, intri într-o comunitate nouă cel mult o dată la 30 de zile.';

  @override
  String get communitiesRule3 =>
      'Regula de 30 de zile se aplică și când schimbi localitatea contului.';

  @override
  String get communitiesRule4 => 'O suspendare se aplică în ambele comunități.';

  @override
  String communitiesLeaveTitle(String name) {
    return 'Ieși din $name?';
  }

  @override
  String communitiesLeaveNext(String date) {
    return 'Vei putea intra într-o comunitate nouă de pe $date.';
  }

  @override
  String get communitiesLeaveFree =>
      'Ești în primele 7 zile: poți intra în alta oricând.';

  @override
  String get communitiesNoneLead =>
      'Nu mai ești în nicio comunitate. Poți intra din nou din Comunitățile tale.';

  @override
  String communityChangeTooSoon(String date) {
    return 'Poți intra într-o comunitate nouă de pe $date.';
  }

  @override
  String get communityChangeLimit =>
      'Ești deja în două comunități. Ieși din una ca să intri în alta.';

  @override
  String get communityChangeAlready => 'Ești deja în comunitatea asta.';

  @override
  String get communityChangeNoGroups =>
      'Comunitatea nu are încă grupuri. Cere grupul mai întâi.';

  @override
  String get communityChangeSuspended =>
      'Contul tău e suspendat în Comunitate.';

  @override
  String get communityChangeNetwork => 'Fără internet. Încearcă din nou.';

  @override
  String get communityChangeRejected => 'Nu a mers. Încearcă din nou.';

  @override
  String get secondTitle => 'A doua comunitate';

  @override
  String get secondLead =>
      'Pentru orașul în care studiezi sau lucrezi. O alegi din listă; nu folosim locația telefonului.';

  @override
  String get secondBack => 'Înapoi la Comunitățile tale';

  @override
  String get secondField => 'Localitatea';

  @override
  String get secondPlaceholder => 'ex. Cluj-Napoca, Iași, Timișoara';

  @override
  String get secondResults => 'Rezultate';

  @override
  String secondResultMeta(String county, String groups, String members) {
    return 'jud. $county · $groups · $members';
  }

  @override
  String secondResultNoGroup(String county) {
    return 'jud. $county · fără grup încă, îl poți cere';
  }

  @override
  String get secondNoResults => 'Nu am găsit nicio localitate.';

  @override
  String secondNoticeFree(String date) {
    return 'Ești în primele 7 zile: până pe $date poți schimba liber. După aceea, o schimbare la 30 de zile.';
  }

  @override
  String secondNoticeNormal(String date) {
    return 'După ce intri, următoarea comunitate nouă o poți alege de pe $date. Poți ieși oricând.';
  }

  @override
  String secondNoticeLocked(String date) {
    return 'Poți intra într-o comunitate nouă de pe $date. Poți ieși oricând.';
  }

  @override
  String secondJoin(String name) {
    return 'Intră în comunitatea din $name';
  }

  @override
  String secondRequest(String name) {
    return 'Cere un grup pentru $name';
  }

  @override
  String get secondRequestBack => 'Înapoi la A doua comunitate';

  @override
  String get nutritionDataTitle => 'Datele tale';

  @override
  String get nutritionDataLead =>
      'Din ele calculăm câte calorii îți trebuie pe zi. Le poți schimba oricând.';

  @override
  String get nutritionWeight => 'Greutate';

  @override
  String get nutritionHeight => 'Înălțime';

  @override
  String get nutritionAge => 'Vârsta';

  @override
  String get nutritionUnitKg => 'kg';

  @override
  String get nutritionUnitCm => 'cm';

  @override
  String get nutritionUnitYears => 'ani';

  @override
  String get nutritionWeightError => 'Între 30 și 300 kg.';

  @override
  String get nutritionHeightError => 'Între 120 și 230 cm.';

  @override
  String get nutritionAgeError => 'Între 16 și 100 de ani.';

  @override
  String get nutritionSexLabel => 'Sexul, pentru formulă';

  @override
  String get nutritionSexUnspecified => 'Nu specific';

  @override
  String get nutritionSexUnspecifiedNote =>
      'Folosim media celor două formule: rezultatul e mai puțin exact.';

  @override
  String get nutritionActivityLabel => 'Cât te miști în afara sălii';

  @override
  String get nutritionActivitySitting => 'Mai mult stau jos';

  @override
  String get nutritionActivitySittingHint => 'Birou, cursuri, acasă';

  @override
  String get nutritionActivityStanding => 'Pe picioare o parte din zi';

  @override
  String get nutritionActivityStandingHint => 'Vânzări, predare, mers mult';

  @override
  String get nutritionActivityPhysical => 'Muncă fizică';

  @override
  String get nutritionActivityPhysicalHint => 'Construcții, livrări, depozit';

  @override
  String get nutritionActivityError => 'Alege varianta care ți se potrivește.';

  @override
  String nutritionWorkoutsFromPlan(int count) {
    return 'Antrenamentele le luăm din planul tău: $count pe săptămână.';
  }

  @override
  String get nutritionLocalNote =>
      'Rămân pe telefon. În cont ajung doar cu acordul pentru datele de sănătate.';

  @override
  String get nutritionGoalTitle => 'Ce vrei să obții?';

  @override
  String get nutritionGoalGroup => 'Scopul';

  @override
  String get nutritionGoalMaintain => 'Menținere';

  @override
  String get nutritionGoalLose => 'Slăbire';

  @override
  String get nutritionGoalGain => 'Masă musculară';

  @override
  String get nutritionRestrictionUnder18 =>
      'Sub 18 ani calculăm doar menținerea: corpul încă crește și are nevoie de toată energia.';

  @override
  String get nutritionRestrictionAgeCategory =>
      'La Comunitate ai spus că ai sub 18 ani, așa că aici calculăm doar menținerea.';

  @override
  String get nutritionRestrictionLowBmi =>
      'Pentru greutatea ta nu propunem slăbire. Dacă vrei să slăbești, vorbește întâi cu un medic.';

  @override
  String get nutritionMovedToMaintenance =>
      'Scopul ales nu mai e disponibil pentru datele tale, așa că ținta e acum pe Menținere.';

  @override
  String get nutritionTargetLabel => 'Ținta ta pe zi';

  @override
  String get nutritionKcal => 'kcal';

  @override
  String get nutritionMaintainLine => 'Păstrezi greutatea de acum.';

  @override
  String nutritionPaceLine(String maintenance, String pace) {
    return 'Menținere: $maintenance kcal · ritm estimat: $pace kg pe săptămână';
  }

  @override
  String nutritionMaintenanceLine(String maintenance) {
    return 'Menținere: $maintenance kcal';
  }

  @override
  String get nutritionProtein => 'Proteine';

  @override
  String get nutritionFat => 'Grăsimi';

  @override
  String get nutritionCarbs => 'Carbohidrați';

  @override
  String nutritionGrams(String grams) {
    return '$grams g';
  }

  @override
  String get nutritionHow => 'Cum am calculat';

  @override
  String get nutritionEstimateNote =>
      'Sunt estimări, nu sfat medical. Dacă ești însărcinată, ai diabet sau altă afecțiune, vorbește întâi cu un medic sau cu un nutriționist.';

  @override
  String get nutritionSaveTarget => 'Salvează ținta';

  @override
  String get nutritionHowResting => 'Metabolismul de repaus';

  @override
  String nutritionHowRestingMale(String kg, int cm, int years) {
    return 'Formula Mifflin-St Jeor: 10 × $kg kg + 6,25 × $cm cm − 5 × $years ani + 5.';
  }

  @override
  String nutritionHowRestingFemale(String kg, int cm, int years) {
    return 'Formula Mifflin-St Jeor: 10 × $kg kg + 6,25 × $cm cm − 5 × $years ani − 161.';
  }

  @override
  String nutritionHowRestingAverage(String kg, int cm, int years) {
    return 'Formula Mifflin-St Jeor: 10 × $kg kg + 6,25 × $cm cm − 5 × $years ani − 78, media dintre femei și bărbați. Rezultatul e mai puțin exact.';
  }

  @override
  String get nutritionHowMaintenance => 'Menținerea';

  @override
  String nutritionHowMaintenanceDetail(
    String factor,
    String activity,
    int count,
  ) {
    return 'Metabolismul de repaus × $factor, factorul pentru „$activity” și $count antrenamente pe săptămână.';
  }

  @override
  String nutritionHowGoal(String goal) {
    return 'Ținta: $goal';
  }

  @override
  String get nutritionHowMaintainDetail => 'Cât menținerea.';

  @override
  String get nutritionHowLoseDetail =>
      'Menținerea − 15%, cel mult − 500 kcal și niciodată sub metabolismul de repaus.';

  @override
  String get nutritionHowGainDetail => 'Menținerea + 250 kcal.';

  @override
  String get nutritionHowMacros => 'Macronutrienți';

  @override
  String get nutritionHowMacrosDetail =>
      'Proteine: 1,6 g pe kg. Grăsimi: 27% din calorii, cel puțin 0,6 g pe kg. Carbohidrați: restul caloriilor.';

  @override
  String get nutritionHowPace => 'Ritmul estimat';

  @override
  String get nutritionHowPaceDetail =>
      'Diferența zilnică față de menținere × 7 zile, împărțită la 7 700 kcal pe kg.';

  @override
  String get nutritionHowRounding =>
      'Caloriile sunt rotunjite la 10 kcal, iar macronutrienții la 1 g.';

  @override
  String nutritionKcalValue(String kcal) {
    return '$kcal kcal';
  }

  @override
  String nutritionPaceValue(String pace) {
    return '$pace kg/săpt.';
  }

  @override
  String get nutritionToday => 'Nutriție azi';

  @override
  String get nutritionAddMeal => 'Adaugă masa';

  @override
  String get nutritionJournalLink => 'Jurnal';

  @override
  String nutritionOfTarget(String kcal) {
    return 'din $kcal kcal';
  }

  @override
  String get nutritionCaloriesToday => 'Calorii azi';

  @override
  String get nutritionCaloriesDay => 'Caloriile zilei';

  @override
  String nutritionMacroOf(String eaten, String target) {
    return '$eaten / $target g';
  }

  @override
  String nutritionMacroSemantics(String name, String eaten, String target) {
    return '$name: $eaten din $target g';
  }

  @override
  String get nutritionJournalTitle => 'Jurnalul zilei';

  @override
  String nutritionDayToday(String date) {
    return 'Azi, $date';
  }

  @override
  String nutritionDayYesterday(String date) {
    return 'Ieri, $date';
  }

  @override
  String get nutritionPreviousDay => 'Ziua dinainte';

  @override
  String get nutritionNextDay => 'Ziua următoare';

  @override
  String nutritionLeft(String kcal) {
    return 'mai ai $kcal';
  }

  @override
  String nutritionOver(String kcal) {
    return 'ai trecut de țintă cu $kcal kcal';
  }

  @override
  String nutritionSummaryProtein(String target) {
    return '/ $target g proteine';
  }

  @override
  String nutritionSummaryFat(String target) {
    return '/ $target g grăsimi';
  }

  @override
  String nutritionSummaryCarbs(String target) {
    return '/ $target g carb.';
  }

  @override
  String get nutritionMealBreakfast => 'Mic dejun';

  @override
  String get nutritionMealLunch => 'Prânz';

  @override
  String get nutritionMealDinner => 'Cină';

  @override
  String get nutritionMealSnacks => 'Gustări';

  @override
  String nutritionAddTo(String meal) {
    return 'Adaugă la $meal';
  }

  @override
  String get nutritionMealEmpty => 'Nimic încă. Adaugă ce ai mâncat.';

  @override
  String get nutritionSearchFood => 'Caută aliment';

  @override
  String get nutritionSearchLabel => 'Caută un aliment';

  @override
  String get nutritionSearchPlaceholder => 'ex. ou fiert, orez, banană';

  @override
  String nutritionNoResults(String query) {
    return 'Nu am găsit „$query”. Încearcă un nume mai scurt sau un aliment asemănător.';
  }

  @override
  String get nutritionFoodsFailed => 'Lista de alimente nu s-a putut încărca.';

  @override
  String get nutritionRetry => 'Încearcă din nou';

  @override
  String get nutritionUnknownFood => 'Aliment necunoscut';

  @override
  String get nutritionUnknownFoodNote =>
      'Alimentul nu e în lista acestei versiuni a aplicației. Îl poți muta la altă masă sau șterge.';

  @override
  String nutritionPer100g(String kcal) {
    return '$kcal kcal la 100 g';
  }

  @override
  String nutritionPerPiece(String kcal) {
    return '$kcal kcal bucata';
  }

  @override
  String nutritionPerSlice(String kcal) {
    return '$kcal kcal felia';
  }

  @override
  String nutritionPerTablespoon(String kcal) {
    return '$kcal kcal la o lingură';
  }

  @override
  String nutritionPerTeaspoon(String kcal) {
    return '$kcal kcal la o linguriță';
  }

  @override
  String nutritionPerCup(String kcal) {
    return '$kcal kcal la o cană';
  }

  @override
  String nutritionFoodLine(String detail, String energy) {
    return '$detail · $energy';
  }

  @override
  String get nutritionSource => 'Sursa: USDA FoodData Central';

  @override
  String get nutritionUnitGroup => 'Unitatea';

  @override
  String get nutritionUnitPiece => 'bucată';

  @override
  String nutritionAmountPiece(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount de bucăți',
      few: '$amount bucăți',
      one: '$amount bucată',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitSlice => 'felie';

  @override
  String nutritionAmountSlice(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount de felii',
      few: '$amount felii',
      one: '$amount felie',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitTablespoon => 'lingură';

  @override
  String nutritionAmountTablespoon(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount de linguri',
      few: '$amount linguri',
      one: '$amount lingură',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitTeaspoon => 'linguriță';

  @override
  String nutritionAmountTeaspoon(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount de lingurițe',
      few: '$amount lingurițe',
      one: '$amount linguriță',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitCup => 'cană';

  @override
  String nutritionAmountCup(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount de căni',
      few: '$amount căni',
      one: '$amount cană',
    );
    return '$_temp0';
  }

  @override
  String get nutritionUnitGram => 'grame';

  @override
  String get nutritionLess => 'Mai puțin';

  @override
  String get nutritionMore => 'Mai mult';

  @override
  String nutritionApprox(String grams) {
    return '≈ $grams g';
  }

  @override
  String nutritionApproxNote(String grams, String note) {
    return '≈ $grams g, $note';
  }

  @override
  String get nutritionWeighed => 'cântărit';

  @override
  String get nutritionAmountField => 'Cantitatea';

  @override
  String get nutritionUnitG => 'g';

  @override
  String get nutritionGramsError => 'Între 1 și 2000 g.';

  @override
  String get nutritionProteinLower => 'proteine';

  @override
  String get nutritionFatLower => 'grăsimi';

  @override
  String get nutritionCarbsLower => 'carbohidrați';

  @override
  String get nutritionMealGroup => 'Masa';

  @override
  String get nutritionSaveEntry => 'Salvează';

  @override
  String get nutritionDeleteEntry => 'Șterge din jurnal';

  @override
  String get profileNutrition => 'Nutriție';

  @override
  String get profileNutritionOff => 'Oprită';

  @override
  String profileNutritionTarget(String kcal) {
    return 'Ținta: $kcal kcal';
  }

  @override
  String get nutritionSwitchTitle => 'Nutriția pornită';

  @override
  String get nutritionSwitchSubtitle =>
      'Oprită, cardul de pe Azi și jurnalul dispar. Datele rămân pentru când o repornești.';

  @override
  String get nutritionSettingsData => 'Datele și ținta';

  @override
  String get nutritionDelete => 'Șterge datele de nutriție';

  @override
  String get nutritionDeleteTitle => 'Ștergi datele de nutriție?';

  @override
  String get nutritionDeleteBody =>
      'Se șterg jurnalul alimentar, ținta și datele din care e calculată: greutatea, înălțimea, vârsta, sexul și cât te miști. Nu se mai pot recupera.';

  @override
  String get nutritionDeleteAccountNote =>
      'Se șterg de pe telefon și din cont. Dispar și de pe celelalte telefoane cu același cont, la următoarea sincronizare.';

  @override
  String get nutritionDeletePhoneOnlyNote =>
      'Acum se șterg doar de pe acest telefon. Copia din contul cu care au fost sincronizate rămâne: intră în acel cont ca s-o ștergi și pe ea.';

  @override
  String get nutritionDeleteKeptNote =>
      'Planul, antrenamentele și pozele rămân.';

  @override
  String get nutritionDeleteConfirm => 'Șterge';

  @override
  String get nutritionDeleteBusy => 'Se șterg…';

  @override
  String get nutritionDeleteCancel => 'Păstrează datele';

  @override
  String get nutritionDeleteAccountFailed =>
      'Nu am putut șterge datele din cont, așa că nu am șters nimic. Verifică internetul și încearcă din nou.';

  @override
  String get nutritionDeletePhoneFailed =>
      'Datele nu s-au șters toate de pe telefon. Încearcă din nou.';
}
