import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ro.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ro'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ro, this message translates to:
  /// **'Forma'**
  String get appTitle;

  /// No description provided for @actionBack.
  ///
  /// In ro, this message translates to:
  /// **'Înapoi'**
  String get actionBack;

  /// No description provided for @actionClose.
  ///
  /// In ro, this message translates to:
  /// **'Închide'**
  String get actionClose;

  /// No description provided for @actionContinue.
  ///
  /// In ro, this message translates to:
  /// **'Continuă'**
  String get actionContinue;

  /// No description provided for @actionConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Confirmă'**
  String get actionConfirm;

  /// No description provided for @statusConfirmed.
  ///
  /// In ro, this message translates to:
  /// **'Confirmat'**
  String get statusConfirmed;

  /// No description provided for @languageToggle.
  ///
  /// In ro, this message translates to:
  /// **'RO · EN'**
  String get languageToggle;

  /// No description provided for @languageToggleLabel.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă limba'**
  String get languageToggleLabel;

  /// No description provided for @actionRegeneratePlan.
  ///
  /// In ro, this message translates to:
  /// **'Generează alt plan'**
  String get actionRegeneratePlan;

  /// No description provided for @actionFavorite.
  ///
  /// In ro, this message translates to:
  /// **'Salvează la favorite'**
  String get actionFavorite;

  /// No description provided for @actionSend.
  ///
  /// In ro, this message translates to:
  /// **'Trimite'**
  String get actionSend;

  /// No description provided for @actionAttach.
  ///
  /// In ro, this message translates to:
  /// **'Atașează'**
  String get actionAttach;

  /// No description provided for @actionPreviousMonth.
  ///
  /// In ro, this message translates to:
  /// **'Luna anterioară'**
  String get actionPreviousMonth;

  /// No description provided for @actionNextMonth.
  ///
  /// In ro, this message translates to:
  /// **'Luna următoare'**
  String get actionNextMonth;

  /// No description provided for @actionReminderSettings.
  ///
  /// In ro, this message translates to:
  /// **'Setări reminder'**
  String get actionReminderSettings;

  /// No description provided for @actionFlash.
  ///
  /// In ro, this message translates to:
  /// **'Bliț'**
  String get actionFlash;

  /// No description provided for @actionVoiceCues.
  ///
  /// In ro, this message translates to:
  /// **'Indicații vocale pornite'**
  String get actionVoiceCues;

  /// No description provided for @onboardingStepCount.
  ///
  /// In ro, this message translates to:
  /// **'{current}/{total}'**
  String onboardingStepCount(int current, int total);

  /// No description provided for @onboardingStepLabel.
  ///
  /// In ro, this message translates to:
  /// **'Pasul {current} din {total}'**
  String onboardingStepLabel(int current, int total);

  /// No description provided for @welcomeTitle.
  ///
  /// In ro, this message translates to:
  /// **'Știi exact ce să faci în sală.'**
  String get welcomeTitle;

  /// No description provided for @welcomeLead.
  ///
  /// In ro, this message translates to:
  /// **'Fotografiezi aparatele pe care le ai. Forma îți face planul. Fără să ghicești.'**
  String get welcomeLead;

  /// No description provided for @welcomeStart.
  ///
  /// In ro, this message translates to:
  /// **'Începe · durează 2 minute'**
  String get welcomeStart;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In ro, this message translates to:
  /// **'Am deja cont'**
  String get welcomeHaveAccount;

  /// No description provided for @goalTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ce vrei să obții?'**
  String get goalTitle;

  /// No description provided for @goalGroupLabel.
  ///
  /// In ro, this message translates to:
  /// **'Obiectiv'**
  String get goalGroupLabel;

  /// No description provided for @goalLoseTitle.
  ///
  /// In ro, this message translates to:
  /// **'Slăbesc'**
  String get goalLoseTitle;

  /// No description provided for @goalLoseSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Ard grăsime, păstrez mușchii'**
  String get goalLoseSubtitle;

  /// No description provided for @goalStrengthTitle.
  ///
  /// In ro, this message translates to:
  /// **'Prind forță'**
  String get goalStrengthTitle;

  /// No description provided for @goalStrengthSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Ridic mai mult, lună de lună'**
  String get goalStrengthSubtitle;

  /// No description provided for @goalToneTitle.
  ///
  /// In ro, this message translates to:
  /// **'Mă tonifiez'**
  String get goalToneTitle;

  /// No description provided for @goalToneSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Corp definit, fără volum mare'**
  String get goalToneSubtitle;

  /// No description provided for @goalHealthTitle.
  ///
  /// In ro, this message translates to:
  /// **'Mă mișc pentru sănătate'**
  String get goalHealthTitle;

  /// No description provided for @goalHealthSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Energie și postură mai bună'**
  String get goalHealthSubtitle;

  /// No description provided for @levelQuestion.
  ///
  /// In ro, this message translates to:
  /// **'Cât de des te-ai antrenat până acum'**
  String get levelQuestion;

  /// No description provided for @levelNone.
  ///
  /// In ro, this message translates to:
  /// **'Deloc'**
  String get levelNone;

  /// No description provided for @levelSome.
  ///
  /// In ro, this message translates to:
  /// **'Puțin'**
  String get levelSome;

  /// No description provided for @levelRegular.
  ///
  /// In ro, this message translates to:
  /// **'Regulat'**
  String get levelRegular;

  /// No description provided for @levelBeginner.
  ///
  /// In ro, this message translates to:
  /// **'Începător'**
  String get levelBeginner;

  /// No description provided for @sessionLengthLabel.
  ///
  /// In ro, this message translates to:
  /// **'Timp pe antrenament'**
  String get sessionLengthLabel;

  /// No description provided for @minutesShort.
  ///
  /// In ro, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @unknownYet.
  ///
  /// In ro, this message translates to:
  /// **'Nu știu încă'**
  String get unknownYet;

  /// No description provided for @photosOptional.
  ///
  /// In ro, this message translates to:
  /// **'Opțional'**
  String get photosOptional;

  /// No description provided for @photosTake.
  ///
  /// In ro, this message translates to:
  /// **'Fă pozele'**
  String get photosTake;

  /// No description provided for @photosTakeNow.
  ///
  /// In ro, this message translates to:
  /// **'Fă pozele acum'**
  String get photosTakeNow;

  /// No description provided for @photosSkip.
  ///
  /// In ro, this message translates to:
  /// **'Sari peste, poate mai târziu'**
  String get photosSkip;

  /// No description provided for @photosLocalOnlyTitle.
  ///
  /// In ro, this message translates to:
  /// **'Păstrează doar pe acest telefon'**
  String get photosLocalOnlyTitle;

  /// No description provided for @photosLocalOnlySubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Fără copie în cloud'**
  String get photosLocalOnlySubtitle;

  /// No description provided for @photosReminderTitle.
  ///
  /// In ro, this message translates to:
  /// **'Reminder lunar'**
  String get photosReminderTitle;

  /// No description provided for @photosReminderSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Pe 1 ale lunii, la 09:00'**
  String get photosReminderSubtitle;

  /// No description provided for @photosPrivate.
  ///
  /// In ro, this message translates to:
  /// **'Privat'**
  String get photosPrivate;

  /// No description provided for @photosCompareLabel.
  ///
  /// In ro, this message translates to:
  /// **'Comparator înainte și după'**
  String get photosCompareLabel;

  /// No description provided for @equipmentProfileLabel.
  ///
  /// In ro, this message translates to:
  /// **'Profil echipament'**
  String get equipmentProfileLabel;

  /// No description provided for @equipmentProfileGym.
  ///
  /// In ro, this message translates to:
  /// **'Sală'**
  String get equipmentProfileGym;

  /// No description provided for @equipmentProfileHome.
  ///
  /// In ro, this message translates to:
  /// **'Acasă'**
  String get equipmentProfileHome;

  /// No description provided for @equipmentProfileNew.
  ///
  /// In ro, this message translates to:
  /// **'+ Profil nou'**
  String get equipmentProfileNew;

  /// No description provided for @equipmentAddPhoto.
  ///
  /// In ro, this message translates to:
  /// **'Încă o poză'**
  String get equipmentAddPhoto;

  /// No description provided for @equipmentAddManual.
  ///
  /// In ro, this message translates to:
  /// **'Adaugă manual'**
  String get equipmentAddManual;

  /// No description provided for @equipmentChestPress.
  ///
  /// In ro, this message translates to:
  /// **'Presă piept'**
  String get equipmentChestPress;

  /// No description provided for @equipmentChestPressDetail.
  ///
  /// In ro, this message translates to:
  /// **'Aparat cu greutăți pe ghidaj'**
  String get equipmentChestPressDetail;

  /// No description provided for @equipmentDumbbells.
  ///
  /// In ro, this message translates to:
  /// **'Gantere'**
  String get equipmentDumbbells;

  /// No description provided for @equipmentDumbbellsDetail.
  ///
  /// In ro, this message translates to:
  /// **'Set fix, 2–24 kg'**
  String get equipmentDumbbellsDetail;

  /// No description provided for @equipmentAdjustableDumbbells.
  ///
  /// In ro, this message translates to:
  /// **'Gantere reglabile'**
  String get equipmentAdjustableDumbbells;

  /// No description provided for @equipmentBarbell.
  ///
  /// In ro, this message translates to:
  /// **'Bară cu discuri'**
  String get equipmentBarbell;

  /// No description provided for @equipmentBarbellUnsure.
  ///
  /// In ro, this message translates to:
  /// **'Nu sunt sigur: bară dreaptă sau EZ?'**
  String get equipmentBarbellUnsure;

  /// No description provided for @equipmentNone.
  ///
  /// In ro, this message translates to:
  /// **'Fără aparat'**
  String get equipmentNone;

  /// No description provided for @equipmentBench.
  ///
  /// In ro, this message translates to:
  /// **'Bancă reglabilă'**
  String get equipmentBench;

  /// No description provided for @equipmentCable.
  ///
  /// In ro, this message translates to:
  /// **'Scripete cu cablu'**
  String get equipmentCable;

  /// No description provided for @weightLabel.
  ///
  /// In ro, this message translates to:
  /// **'Greutate'**
  String get weightLabel;

  /// No description provided for @repsLabel.
  ///
  /// In ro, this message translates to:
  /// **'Repetări'**
  String get repsLabel;

  /// No description provided for @unitKg.
  ///
  /// In ro, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @weightKg.
  ///
  /// In ro, this message translates to:
  /// **'{kg} kg'**
  String weightKg(double kg);

  /// No description provided for @weightKgPerHand.
  ///
  /// In ro, this message translates to:
  /// **'2 × {kg} kg'**
  String weightKgPerHand(double kg);

  /// No description provided for @repsShort.
  ///
  /// In ro, this message translates to:
  /// **'{reps} rep.'**
  String repsShort(int reps);

  /// No description provided for @weightDecrease.
  ///
  /// In ro, this message translates to:
  /// **'Scade greutatea'**
  String get weightDecrease;

  /// No description provided for @weightIncrease.
  ///
  /// In ro, this message translates to:
  /// **'Crește greutatea'**
  String get weightIncrease;

  /// No description provided for @repsDecrease.
  ///
  /// In ro, this message translates to:
  /// **'Mai puține repetări'**
  String get repsDecrease;

  /// No description provided for @repsIncrease.
  ///
  /// In ro, this message translates to:
  /// **'Mai multe repetări'**
  String get repsIncrease;

  /// No description provided for @weightDecreaseFor.
  ///
  /// In ro, this message translates to:
  /// **'Scade greutatea la {exercise}'**
  String weightDecreaseFor(String exercise);

  /// No description provided for @weightIncreaseFor.
  ///
  /// In ro, this message translates to:
  /// **'Crește greutatea la {exercise}'**
  String weightIncreaseFor(String exercise);

  /// No description provided for @repsDecreaseFor.
  ///
  /// In ro, this message translates to:
  /// **'Mai puține repetări la {exercise}'**
  String repsDecreaseFor(String exercise);

  /// No description provided for @repsIncreaseFor.
  ///
  /// In ro, this message translates to:
  /// **'Mai multe repetări la {exercise}'**
  String repsIncreaseFor(String exercise);

  /// No description provided for @daysGroupLabel.
  ///
  /// In ro, this message translates to:
  /// **'Zile de antrenament'**
  String get daysGroupLabel;

  /// No description provided for @dayShortMon.
  ///
  /// In ro, this message translates to:
  /// **'Lu'**
  String get dayShortMon;

  /// No description provided for @dayShortTue.
  ///
  /// In ro, this message translates to:
  /// **'Ma'**
  String get dayShortTue;

  /// No description provided for @dayShortWed.
  ///
  /// In ro, this message translates to:
  /// **'Mi'**
  String get dayShortWed;

  /// No description provided for @dayShortThu.
  ///
  /// In ro, this message translates to:
  /// **'Jo'**
  String get dayShortThu;

  /// No description provided for @dayShortFri.
  ///
  /// In ro, this message translates to:
  /// **'Vi'**
  String get dayShortFri;

  /// No description provided for @dayShortSat.
  ///
  /// In ro, this message translates to:
  /// **'Sâ'**
  String get dayShortSat;

  /// No description provided for @dayShortSun.
  ///
  /// In ro, this message translates to:
  /// **'Du'**
  String get dayShortSun;

  /// No description provided for @dayMon.
  ///
  /// In ro, this message translates to:
  /// **'Luni'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In ro, this message translates to:
  /// **'Marți'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In ro, this message translates to:
  /// **'Miercuri'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In ro, this message translates to:
  /// **'Joi'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In ro, this message translates to:
  /// **'Vineri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In ro, this message translates to:
  /// **'Sâmbătă'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In ro, this message translates to:
  /// **'Duminică'**
  String get daySun;

  /// No description provided for @planSetsReps.
  ///
  /// In ro, this message translates to:
  /// **'{sets} × {reps}'**
  String planSetsReps(int sets, int reps);

  /// No description provided for @planWarmup.
  ///
  /// In ro, this message translates to:
  /// **'Încălzire · {minutes} min'**
  String planWarmup(int minutes);

  /// No description provided for @planWarmupDetail.
  ///
  /// In ro, this message translates to:
  /// **'· bicicletă + mobilitate'**
  String get planWarmupDetail;

  /// No description provided for @planCooldown.
  ///
  /// In ro, this message translates to:
  /// **'Revenire · {minutes} min'**
  String planCooldown(int minutes);

  /// No description provided for @planCooldownDetail.
  ///
  /// In ro, this message translates to:
  /// **'· întinderi ușoare'**
  String get planCooldownDetail;

  /// No description provided for @planAuto.
  ///
  /// In ro, this message translates to:
  /// **'AUTO'**
  String get planAuto;

  /// No description provided for @planWeekOf.
  ///
  /// In ro, this message translates to:
  /// **'Săptămâna {week} din {total}'**
  String planWeekOf(int week, int total);

  /// No description provided for @planGoalStrength.
  ///
  /// In ro, this message translates to:
  /// **'Forță'**
  String get planGoalStrength;

  /// No description provided for @planPerWorkout.
  ///
  /// In ro, this message translates to:
  /// **'pe antrenament'**
  String get planPerWorkout;

  /// No description provided for @planMachinesFromGym.
  ///
  /// In ro, this message translates to:
  /// **'aparate din sala ta'**
  String get planMachinesFromGym;

  /// No description provided for @planLevel.
  ///
  /// In ro, this message translates to:
  /// **'nivel'**
  String get planLevel;

  /// No description provided for @exerciseChestPress.
  ///
  /// In ro, this message translates to:
  /// **'Presă piept la aparat'**
  String get exerciseChestPress;

  /// No description provided for @exerciseShoulderPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins umeri cu gantere'**
  String get exerciseShoulderPress;

  /// No description provided for @exerciseShoulderPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Împins umeri'**
  String get exerciseShoulderPressShort;

  /// No description provided for @exerciseLegPress.
  ///
  /// In ro, this message translates to:
  /// **'Presă picioare'**
  String get exerciseLegPress;

  /// No description provided for @exerciseDumbbellBenchPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins cu gantere pe bancă'**
  String get exerciseDumbbellBenchPress;

  /// No description provided for @exerciseDumbbellBenchPressShort.
  ///
  /// In ro, this message translates to:
  /// **'împins cu gantere'**
  String get exerciseDumbbellBenchPressShort;

  /// No description provided for @exerciseCableFly.
  ///
  /// In ro, this message translates to:
  /// **'Fluturări la scripete'**
  String get exerciseCableFly;

  /// No description provided for @workoutStart.
  ///
  /// In ro, this message translates to:
  /// **'Începe antrenamentul'**
  String get workoutStart;

  /// No description provided for @workoutSeeExercises.
  ///
  /// In ro, this message translates to:
  /// **'Vezi exercițiile'**
  String get workoutSeeExercises;

  /// No description provided for @workoutSetDone.
  ///
  /// In ro, this message translates to:
  /// **'Am terminat seria'**
  String get workoutSetDone;

  /// No description provided for @workoutSkipRest.
  ///
  /// In ro, this message translates to:
  /// **'Sari peste'**
  String get workoutSkipRest;

  /// No description provided for @workoutHowTo.
  ///
  /// In ro, this message translates to:
  /// **'Cum se face'**
  String get workoutHowTo;

  /// No description provided for @workoutMachineBusy.
  ///
  /// In ro, this message translates to:
  /// **'Aparat ocupat?'**
  String get workoutMachineBusy;

  /// No description provided for @replaceAction.
  ///
  /// In ro, this message translates to:
  /// **'Înlocuiește'**
  String get replaceAction;

  /// No description provided for @replaceTitle.
  ///
  /// In ro, this message translates to:
  /// **'Înlocuiește exercițiul'**
  String get replaceTitle;

  /// No description provided for @replaceSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Aceiași mușchi, doar cu echipamentul din profilul {profile}.'**
  String replaceSubtitle(String profile);

  /// No description provided for @replaceReasonLabel.
  ///
  /// In ro, this message translates to:
  /// **'De ce?'**
  String get replaceReasonLabel;

  /// No description provided for @replaceReasonBusy.
  ///
  /// In ro, this message translates to:
  /// **'Aparat ocupat'**
  String get replaceReasonBusy;

  /// No description provided for @replaceReasonDislike.
  ///
  /// In ro, this message translates to:
  /// **'Nu-mi place'**
  String get replaceReasonDislike;

  /// No description provided for @replaceReasonDiscomfort.
  ///
  /// In ro, this message translates to:
  /// **'Simt disconfort'**
  String get replaceReasonDiscomfort;

  /// No description provided for @replaceClosest.
  ///
  /// In ro, this message translates to:
  /// **'Cea mai apropiată'**
  String get replaceClosest;

  /// No description provided for @replaceScopeLabel.
  ///
  /// In ro, this message translates to:
  /// **'Pentru cât timp'**
  String get replaceScopeLabel;

  /// No description provided for @replaceScopeToday.
  ///
  /// In ro, this message translates to:
  /// **'Doar azi'**
  String get replaceScopeToday;

  /// No description provided for @replaceScopePermanent.
  ///
  /// In ro, this message translates to:
  /// **'Permanent în plan'**
  String get replaceScopePermanent;

  /// No description provided for @replaceWith.
  ///
  /// In ro, this message translates to:
  /// **'Înlocuiește cu {exercise}'**
  String replaceWith(String exercise);

  /// No description provided for @musclesChestFrontDeltTriceps.
  ///
  /// In ro, this message translates to:
  /// **'Piept · umăr anterior, triceps'**
  String get musclesChestFrontDeltTriceps;

  /// No description provided for @musclesChestFrontDelt.
  ///
  /// In ro, this message translates to:
  /// **'Piept · umăr anterior'**
  String get musclesChestFrontDelt;

  /// No description provided for @streakWeeks.
  ///
  /// In ro, this message translates to:
  /// **'{count} săpt. la rând'**
  String streakWeeks(int count);

  /// No description provided for @todayMusclesLabel.
  ///
  /// In ro, this message translates to:
  /// **'Mușchii lucrați azi: {muscles}'**
  String todayMusclesLabel(String muscles);

  /// No description provided for @statWorkouts.
  ///
  /// In ro, this message translates to:
  /// **'Antrenamente'**
  String get statWorkouts;

  /// No description provided for @statLastFourWeeks.
  ///
  /// In ro, this message translates to:
  /// **'în ultimele 4 săptămâni'**
  String get statLastFourWeeks;

  /// No description provided for @statOutOf.
  ///
  /// In ro, this message translates to:
  /// **' / {total}'**
  String statOutOf(int total);

  /// No description provided for @progressWorkouts.
  ///
  /// In ro, this message translates to:
  /// **'antrenamente'**
  String get progressWorkouts;

  /// No description provided for @progressStreak.
  ///
  /// In ro, this message translates to:
  /// **'serie la rând'**
  String get progressStreak;

  /// No description provided for @progressWeeksSuffix.
  ///
  /// In ro, this message translates to:
  /// **' săpt.'**
  String get progressWeeksSuffix;

  /// No description provided for @progressNewRecords.
  ///
  /// In ro, this message translates to:
  /// **'recorduri noi'**
  String get progressNewRecords;

  /// No description provided for @recordDelta.
  ///
  /// In ro, this message translates to:
  /// **'+{kg} kg'**
  String recordDelta(double kg);

  /// No description provided for @bodyFront.
  ///
  /// In ro, this message translates to:
  /// **'Față'**
  String get bodyFront;

  /// No description provided for @bodyBack.
  ///
  /// In ro, this message translates to:
  /// **'Spate'**
  String get bodyBack;

  /// No description provided for @tabBarLabel.
  ///
  /// In ro, this message translates to:
  /// **'Navigare principală'**
  String get tabBarLabel;

  /// No description provided for @tabToday.
  ///
  /// In ro, this message translates to:
  /// **'Azi'**
  String get tabToday;

  /// No description provided for @tabPlan.
  ///
  /// In ro, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @tabProgress.
  ///
  /// In ro, this message translates to:
  /// **'Progres'**
  String get tabProgress;

  /// No description provided for @tabCommunity.
  ///
  /// In ro, this message translates to:
  /// **'Comunitate'**
  String get tabCommunity;

  /// No description provided for @tabProfile.
  ///
  /// In ro, this message translates to:
  /// **'Profil'**
  String get tabProfile;

  /// No description provided for @playerLoop.
  ///
  /// In ro, this message translates to:
  /// **'În buclă'**
  String get playerLoop;

  /// No description provided for @playerTempo.
  ///
  /// In ro, this message translates to:
  /// **'Tempo'**
  String get playerTempo;

  /// No description provided for @playerPhaseUp.
  ///
  /// In ro, this message translates to:
  /// **'Sus'**
  String get playerPhaseUp;

  /// No description provided for @playerPhaseDown.
  ///
  /// In ro, this message translates to:
  /// **'Jos'**
  String get playerPhaseDown;

  /// No description provided for @playerSeconds.
  ///
  /// In ro, this message translates to:
  /// **'{seconds} s'**
  String playerSeconds(double seconds);

  /// No description provided for @playerDoseCaption.
  ///
  /// In ro, this message translates to:
  /// **'Serii × repetări'**
  String get playerDoseCaption;

  /// No description provided for @playerPause.
  ///
  /// In ro, this message translates to:
  /// **'Oprește animația'**
  String get playerPause;

  /// No description provided for @playerPlay.
  ///
  /// In ro, this message translates to:
  /// **'Pornește animația'**
  String get playerPlay;

  /// No description provided for @playerAngle.
  ///
  /// In ro, this message translates to:
  /// **'{degrees}°'**
  String playerAngle(int degrees);

  /// No description provided for @playerShoulderPressDescription.
  ///
  /// In ro, this message translates to:
  /// **'Manechin în buclă: împinge ganterele deasupra capului în 1 secundă și le coboară în 2 secunde. Umerii sunt evidențiați.'**
  String get playerShoulderPressDescription;

  /// No description provided for @cueElbowsUnderWrists.
  ///
  /// In ro, this message translates to:
  /// **'Coatele sub\nîncheieturi'**
  String get cueElbowsUnderWrists;

  /// No description provided for @cueArmsNearlyVertical.
  ///
  /// In ro, this message translates to:
  /// **'Brațe aproape\nverticale'**
  String get cueArmsNearlyVertical;

  /// No description provided for @communityMentor.
  ///
  /// In ro, this message translates to:
  /// **'Mentor'**
  String get communityMentor;

  /// No description provided for @communityCheer.
  ///
  /// In ro, this message translates to:
  /// **'Bravo · {count}'**
  String communityCheer(int count);

  /// No description provided for @communitySentSeen.
  ///
  /// In ro, this message translates to:
  /// **'{time} · Văzut'**
  String communitySentSeen(String time);

  /// No description provided for @communityFinished.
  ///
  /// In ro, this message translates to:
  /// **'{name} a terminat {workout}'**
  String communityFinished(String name, String workout);

  /// No description provided for @communityActivityDetail.
  ///
  /// In ro, this message translates to:
  /// **'{exercises} exerciții · {records} recorduri noi'**
  String communityActivityDetail(int exercises, int records);

  /// No description provided for @communityGroupsLabel.
  ///
  /// In ro, this message translates to:
  /// **'Grupuri'**
  String get communityGroupsLabel;

  /// No description provided for @actionDone.
  ///
  /// In ro, this message translates to:
  /// **'Gata'**
  String get actionDone;

  /// No description provided for @listTwo.
  ///
  /// In ro, this message translates to:
  /// **'{first} și {second}'**
  String listTwo(String first, String second);

  /// No description provided for @welcomeHeroLabel.
  ///
  /// In ro, this message translates to:
  /// **'Recunoaștere aparat'**
  String get welcomeHeroLabel;

  /// No description provided for @welcomeHeroDetail.
  ///
  /// In ro, this message translates to:
  /// **'· 2–24 kg'**
  String get welcomeHeroDetail;

  /// No description provided for @welcomeStep1.
  ///
  /// In ro, this message translates to:
  /// **'Fotografiezi aparatele pe care le ai'**
  String get welcomeStep1;

  /// No description provided for @welcomeStep2.
  ///
  /// In ro, this message translates to:
  /// **'Alegi zilele în care te antrenezi'**
  String get welcomeStep2;

  /// No description provided for @welcomeStep3.
  ///
  /// In ro, this message translates to:
  /// **'Primești planul, pas cu pas'**
  String get welcomeStep3;

  /// No description provided for @goalLead.
  ///
  /// In ro, this message translates to:
  /// **'Alege obiectivul principal. Planul se adaptează după el și îl poți schimba oricând.'**
  String get goalLead;

  /// No description provided for @injuriesAdd.
  ///
  /// In ro, this message translates to:
  /// **'Accidentări sau dureri? Adaugă (opțional)'**
  String get injuriesAdd;

  /// No description provided for @injuriesSummary.
  ///
  /// In ro, this message translates to:
  /// **'Dureri: {areas} · Modifică'**
  String injuriesSummary(String areas);

  /// No description provided for @injuriesSheetTitle.
  ///
  /// In ro, this message translates to:
  /// **'Accidentări sau dureri'**
  String get injuriesSheetTitle;

  /// No description provided for @injuriesSheetSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Planul ocolește exercițiile care solicită zonele marcate.'**
  String get injuriesSheetSubtitle;

  /// No description provided for @injuriesGroupLabel.
  ///
  /// In ro, this message translates to:
  /// **'Zone cu dureri'**
  String get injuriesGroupLabel;

  /// No description provided for @bodyAreaShoulder.
  ///
  /// In ro, this message translates to:
  /// **'Umăr'**
  String get bodyAreaShoulder;

  /// No description provided for @bodyAreaElbow.
  ///
  /// In ro, this message translates to:
  /// **'Cot'**
  String get bodyAreaElbow;

  /// No description provided for @bodyAreaWrist.
  ///
  /// In ro, this message translates to:
  /// **'Încheietură'**
  String get bodyAreaWrist;

  /// No description provided for @bodyAreaLowerBack.
  ///
  /// In ro, this message translates to:
  /// **'Spate jos'**
  String get bodyAreaLowerBack;

  /// No description provided for @bodyAreaHip.
  ///
  /// In ro, this message translates to:
  /// **'Șold'**
  String get bodyAreaHip;

  /// No description provided for @bodyAreaKnee.
  ///
  /// In ro, this message translates to:
  /// **'Genunchi'**
  String get bodyAreaKnee;

  /// No description provided for @bodyAreaAnkle.
  ///
  /// In ro, this message translates to:
  /// **'Gleznă'**
  String get bodyAreaAnkle;

  /// No description provided for @photosTitle.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de start'**
  String get photosTitle;

  /// No description provided for @photosLead.
  ///
  /// In ro, this message translates to:
  /// **'Peste o lună le compari cu pozele noi. Progresul se vede mai bine decât pe cântar.'**
  String get photosLead;

  /// No description provided for @photoAngleFront.
  ///
  /// In ro, this message translates to:
  /// **'Față'**
  String get photoAngleFront;

  /// No description provided for @photoAngleSide.
  ///
  /// In ro, this message translates to:
  /// **'Profil'**
  String get photoAngleSide;

  /// No description provided for @photoAngleBack.
  ///
  /// In ro, this message translates to:
  /// **'Spate'**
  String get photoAngleBack;

  /// No description provided for @photoAdd.
  ///
  /// In ro, this message translates to:
  /// **'Adaugă poza din {angle}'**
  String photoAdd(String angle);

  /// No description provided for @photoRetake.
  ///
  /// In ro, this message translates to:
  /// **'Refă poza din {angle}'**
  String photoRetake(String angle);

  /// No description provided for @photosPrivateTitle.
  ///
  /// In ro, this message translates to:
  /// **'Le vezi doar tu'**
  String get photosPrivateTitle;

  /// No description provided for @photosPrivateEncrypted.
  ///
  /// In ro, this message translates to:
  /// **'Criptate pe telefon și în cloud'**
  String get photosPrivateEncrypted;

  /// No description provided for @photosPrivateBiometric.
  ///
  /// In ro, this message translates to:
  /// **'Deschise doar cu Face ID sau amprentă'**
  String get photosPrivateBiometric;

  /// No description provided for @photosPrivateNowhere.
  ///
  /// In ro, this message translates to:
  /// **'Nu apar nicăieri altundeva, nici în comunitate'**
  String get photosPrivateNowhere;

  /// No description provided for @captureTitle.
  ///
  /// In ro, this message translates to:
  /// **'{angle} · {current}/{total}'**
  String captureTitle(String angle, int current, int total);

  /// No description provided for @captureHintFront.
  ///
  /// In ro, this message translates to:
  /// **'Cu fața spre cameră, brațele ușor depărtate de corp.'**
  String get captureHintFront;

  /// No description provided for @captureHintSide.
  ///
  /// In ro, this message translates to:
  /// **'Cu profilul spre cameră, brațele pe lângă corp.'**
  String get captureHintSide;

  /// No description provided for @captureHintBack.
  ///
  /// In ro, this message translates to:
  /// **'Cu spatele spre cameră, brațele ușor depărtate de corp.'**
  String get captureHintBack;

  /// No description provided for @captureHintTimer.
  ///
  /// In ro, this message translates to:
  /// **'Sprijină telefonul și intră în cadru: ai {seconds} secunde.'**
  String captureHintTimer(int seconds);

  /// No description provided for @captureTimerOn.
  ///
  /// In ro, this message translates to:
  /// **'Temporizator {seconds} s'**
  String captureTimerOn(int seconds);

  /// No description provided for @captureTimerOff.
  ///
  /// In ro, this message translates to:
  /// **'Fără temporizator'**
  String get captureTimerOff;

  /// No description provided for @captureTimerToggle.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă temporizatorul'**
  String get captureTimerToggle;

  /// No description provided for @captureSwitchCamera.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă camera'**
  String get captureSwitchCamera;

  /// No description provided for @captureShutter.
  ///
  /// In ro, this message translates to:
  /// **'Fă poza'**
  String get captureShutter;

  /// No description provided for @captureCancelTimer.
  ///
  /// In ro, this message translates to:
  /// **'Oprește numărătoarea'**
  String get captureCancelTimer;

  /// No description provided for @captureRetake.
  ///
  /// In ro, this message translates to:
  /// **'Refă'**
  String get captureRetake;

  /// No description provided for @captureUse.
  ///
  /// In ro, this message translates to:
  /// **'Folosește poza'**
  String get captureUse;

  /// No description provided for @captureNotSaved.
  ///
  /// In ro, this message translates to:
  /// **'Poza nu se salvează în galeria telefonului.'**
  String get captureNotSaved;

  /// No description provided for @cameraPermissionTitle.
  ///
  /// In ro, this message translates to:
  /// **'Pornește camera'**
  String get cameraPermissionTitle;

  /// No description provided for @cameraPermissionScanBody.
  ///
  /// In ro, this message translates to:
  /// **'Forma folosește camera doar ca să recunoască aparatele. Pozele nu ajung în galeria telefonului.'**
  String get cameraPermissionScanBody;

  /// No description provided for @cameraPermissionPhotosBody.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de start rămân doar în aplicație, nu în galeria telefonului.'**
  String get cameraPermissionPhotosBody;

  /// No description provided for @cameraPermissionAllow.
  ///
  /// In ro, this message translates to:
  /// **'Permite accesul la cameră'**
  String get cameraPermissionAllow;

  /// No description provided for @cameraBlockedTitle.
  ///
  /// In ro, this message translates to:
  /// **'Camera e blocată'**
  String get cameraBlockedTitle;

  /// No description provided for @cameraBlockedBody.
  ///
  /// In ro, this message translates to:
  /// **'Ai refuzat accesul la cameră. Îl poți porni din Setări.'**
  String get cameraBlockedBody;

  /// No description provided for @cameraOpenSettings.
  ///
  /// In ro, this message translates to:
  /// **'Deschide Setările'**
  String get cameraOpenSettings;

  /// No description provided for @cameraUnavailableTitle.
  ///
  /// In ro, this message translates to:
  /// **'Camera nu e disponibilă'**
  String get cameraUnavailableTitle;

  /// No description provided for @cameraUnavailableBody.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut porni camera.'**
  String get cameraUnavailableBody;

  /// No description provided for @scanHint.
  ///
  /// In ro, this message translates to:
  /// **'Încadrează un aparat întreg.\nPoți fotografia oricâte, pe rând.'**
  String get scanHint;

  /// No description provided for @scanProfile.
  ///
  /// In ro, this message translates to:
  /// **'Profil: {profile}'**
  String scanProfile(String profile);

  /// No description provided for @scanProfileSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Aparatele fotografiate se salvează în profilul ales.'**
  String get scanProfileSubtitle;

  /// No description provided for @scanConfidence.
  ///
  /// In ro, this message translates to:
  /// **'· sigur {percent}%'**
  String scanConfidence(int percent);

  /// No description provided for @scanSuggestion.
  ///
  /// In ro, this message translates to:
  /// **'{name}?'**
  String scanSuggestion(String name);

  /// No description provided for @scanSavedCount.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{1 aparat} few{{count} aparate} other{{count} de aparate}}'**
  String scanSavedCount(int count);

  /// No description provided for @scanSavedSuffix.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{salvat} other{salvate}}'**
  String scanSavedSuffix(int count);

  /// No description provided for @scanDone.
  ///
  /// In ro, this message translates to:
  /// **'Gata ({count})'**
  String scanDone(int count);

  /// No description provided for @scanGallery.
  ///
  /// In ro, this message translates to:
  /// **'Alege din galerie'**
  String get scanGallery;

  /// No description provided for @scanShutter.
  ///
  /// In ro, this message translates to:
  /// **'Fotografiază'**
  String get scanShutter;

  /// No description provided for @scanFlashOn.
  ///
  /// In ro, this message translates to:
  /// **'Pornește blițul'**
  String get scanFlashOn;

  /// No description provided for @scanFlashOff.
  ///
  /// In ro, this message translates to:
  /// **'Oprește blițul'**
  String get scanFlashOff;

  /// No description provided for @scanNothingFound.
  ///
  /// In ro, this message translates to:
  /// **'N-am recunoscut niciun aparat nou. Încearcă din alt unghi sau adaugă-l manual.'**
  String get scanNothingFound;

  /// No description provided for @scanAnalyzing.
  ///
  /// In ro, this message translates to:
  /// **'Recunosc aparatul…'**
  String get scanAnalyzing;

  /// No description provided for @scanAddManually.
  ///
  /// In ro, this message translates to:
  /// **'Adaugă aparatele manual'**
  String get scanAddManually;

  /// No description provided for @equipmentTitle.
  ///
  /// In ro, this message translates to:
  /// **'Echipamentul tău'**
  String get equipmentTitle;

  /// No description provided for @equipmentBackToCamera.
  ///
  /// In ro, this message translates to:
  /// **'Înapoi la cameră'**
  String get equipmentBackToCamera;

  /// No description provided for @equipmentFound.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, =0{Niciun aparat încă} one{Am găsit un aparat} few{Am găsit {count} aparate} other{Am găsit {count} de aparate}}'**
  String equipmentFound(int count);

  /// No description provided for @equipmentLead.
  ///
  /// In ro, this message translates to:
  /// **'Verifică lista. Atinge un aparat ca să-l corectezi.'**
  String get equipmentLead;

  /// No description provided for @equipmentEmptyLead.
  ///
  /// In ro, this message translates to:
  /// **'Fotografiază aparatele sau adaugă-le manual. Poți continua și fără ele: planul folosește greutatea corpului.'**
  String get equipmentEmptyLead;

  /// No description provided for @equipmentContinue.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, =0{Continuă fără aparate} one{Continuă cu un aparat} few{Continuă cu {count} aparate} other{Continuă cu {count} de aparate}}'**
  String equipmentContinue(int count);

  /// No description provided for @equipmentUnsure.
  ///
  /// In ro, this message translates to:
  /// **'Nu sunt sigur: {first} sau {second}?'**
  String equipmentUnsure(String first, String second);

  /// No description provided for @equipmentConfirmTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ce aparat e?'**
  String get equipmentConfirmTitle;

  /// No description provided for @equipmentConfirmSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Alege varianta corectă. Planul folosește doar aparatele confirmate.'**
  String get equipmentConfirmSubtitle;

  /// No description provided for @equipmentRemove.
  ///
  /// In ro, this message translates to:
  /// **'Nu am acest aparat'**
  String get equipmentRemove;

  /// No description provided for @equipmentRemoveDetail.
  ///
  /// In ro, this message translates to:
  /// **'Îl scot din listă'**
  String get equipmentRemoveDetail;

  /// No description provided for @equipmentAddSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Atinge un aparat pe care îl ai.'**
  String get equipmentAddSubtitle;

  /// No description provided for @equipmentAllAdded.
  ///
  /// In ro, this message translates to:
  /// **'Ai adăugat toate aparatele pe care le cunosc.'**
  String get equipmentAllAdded;

  /// No description provided for @equipmentChestPressLong.
  ///
  /// In ro, this message translates to:
  /// **'Presă piept la aparat'**
  String get equipmentChestPressLong;

  /// No description provided for @equipmentShoulderPress.
  ///
  /// In ro, this message translates to:
  /// **'Presă umeri'**
  String get equipmentShoulderPress;

  /// No description provided for @equipmentShoulderPressDetail.
  ///
  /// In ro, this message translates to:
  /// **'Șezând, cu greutăți pe ghidaj'**
  String get equipmentShoulderPressDetail;

  /// No description provided for @equipmentLatPulldown.
  ///
  /// In ro, this message translates to:
  /// **'Aparat tras la piept'**
  String get equipmentLatPulldown;

  /// No description provided for @equipmentLatPulldownDetail.
  ///
  /// In ro, this message translates to:
  /// **'Bară lată, de sus'**
  String get equipmentLatPulldownDetail;

  /// No description provided for @equipmentSeatedRow.
  ///
  /// In ro, this message translates to:
  /// **'Aparat ramat'**
  String get equipmentSeatedRow;

  /// No description provided for @equipmentSeatedRowDetail.
  ///
  /// In ro, this message translates to:
  /// **'Șezând, cu sprijin la piept'**
  String get equipmentSeatedRowDetail;

  /// No description provided for @equipmentCableDetail.
  ///
  /// In ro, this message translates to:
  /// **'Reglabil sus–jos, 2 mânere'**
  String get equipmentCableDetail;

  /// No description provided for @equipmentLegPress.
  ///
  /// In ro, this message translates to:
  /// **'Presă picioare'**
  String get equipmentLegPress;

  /// No description provided for @equipmentLegPressDetail.
  ///
  /// In ro, this message translates to:
  /// **'Înclinată la 45°'**
  String get equipmentLegPressDetail;

  /// No description provided for @equipmentLegExtension.
  ///
  /// In ro, this message translates to:
  /// **'Aparat extensii picioare'**
  String get equipmentLegExtension;

  /// No description provided for @equipmentLegExtensionDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pentru coapsa din față'**
  String get equipmentLegExtensionDetail;

  /// No description provided for @equipmentLegCurl.
  ///
  /// In ro, this message translates to:
  /// **'Aparat flexii picioare'**
  String get equipmentLegCurl;

  /// No description provided for @equipmentLegCurlDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pentru coapsa din spate'**
  String get equipmentLegCurlDetail;

  /// No description provided for @equipmentBenchDetail.
  ///
  /// In ro, this message translates to:
  /// **'Plată, înclinată, declinată'**
  String get equipmentBenchDetail;

  /// No description provided for @equipmentFlatBench.
  ///
  /// In ro, this message translates to:
  /// **'Bancă plată'**
  String get equipmentFlatBench;

  /// No description provided for @equipmentFlatBenchDetail.
  ///
  /// In ro, this message translates to:
  /// **'Fixă'**
  String get equipmentFlatBenchDetail;

  /// No description provided for @equipmentAdjustableDumbbellsDetail.
  ///
  /// In ro, this message translates to:
  /// **'Cu discuri sau selector'**
  String get equipmentAdjustableDumbbellsDetail;

  /// No description provided for @equipmentStraightBar.
  ///
  /// In ro, this message translates to:
  /// **'Bară dreaptă'**
  String get equipmentStraightBar;

  /// No description provided for @equipmentEzBar.
  ///
  /// In ro, this message translates to:
  /// **'Bară EZ'**
  String get equipmentEzBar;

  /// No description provided for @equipmentBike.
  ///
  /// In ro, this message translates to:
  /// **'Bicicletă'**
  String get equipmentBike;

  /// No description provided for @equipmentBikeDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pentru încălzire'**
  String get equipmentBikeDetail;

  /// No description provided for @strengthTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ce ridici acum?'**
  String get strengthTitle;

  /// No description provided for @strengthLead.
  ///
  /// In ro, this message translates to:
  /// **'Greutatea cu care lucrezi deja și câte repetări faci cu ea. Așa nu stagnezi.'**
  String get strengthLead;

  /// No description provided for @strengthStart.
  ///
  /// In ro, this message translates to:
  /// **'Pornești cu {sets} × {reps} la {load}'**
  String strengthStart(int sets, int reps, String load);

  /// No description provided for @strengthMax.
  ///
  /// In ro, this message translates to:
  /// **'· maxim ~{kg} kg'**
  String strengthMax(double kg);

  /// No description provided for @strengthTestSet.
  ///
  /// In ro, this message translates to:
  /// **'Set de test'**
  String get strengthTestSet;

  /// No description provided for @strengthTestSetRest.
  ///
  /// In ro, this message translates to:
  /// **'la primul antrenament'**
  String get strengthTestSetRest;

  /// No description provided for @strengthNote.
  ///
  /// In ro, this message translates to:
  /// **'Pornim la ~75% din maximul estimat, ca să faci 10 repetări curate. Când devin ușoare, creștem greutatea.'**
  String get strengthNote;

  /// No description provided for @strengthGearChestPress.
  ///
  /// In ro, this message translates to:
  /// **'Aparat presă piept'**
  String get strengthGearChestPress;

  /// No description provided for @strengthGearLegPress.
  ///
  /// In ro, this message translates to:
  /// **'Aparat la 45°'**
  String get strengthGearLegPress;

  /// No description provided for @daysTitle.
  ///
  /// In ro, this message translates to:
  /// **'Când te antrenezi?'**
  String get daysTitle;

  /// No description provided for @daysLead.
  ///
  /// In ro, this message translates to:
  /// **'La început recomandăm 3 zile, cu o zi de pauză între ele.'**
  String get daysLead;

  /// No description provided for @daysPerWeek.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{zi pe săptămână} other{zile pe săptămână}}'**
  String daysPerWeek(int count);

  /// No description provided for @daysNone.
  ///
  /// In ro, this message translates to:
  /// **'Alege cel puțin o zi.'**
  String get daysNone;

  /// No description provided for @daysTipTooMany.
  ///
  /// In ro, this message translates to:
  /// **'Ca începător, 5+ zile cresc riscul de oboseală. Poți începe cu 3 și adaugi mai târziu.'**
  String get daysTipTooMany;

  /// No description provided for @daysTipConsecutive.
  ///
  /// In ro, this message translates to:
  /// **'Ai zile la rând. Planul le alternează pe grupe musculare, ca să te poți reface.'**
  String get daysTipConsecutive;

  /// No description provided for @daysPlanLength.
  ///
  /// In ro, this message translates to:
  /// **'Plan pe {weeks} săptămâni, cu progresie automată'**
  String daysPlanLength(int weeks);

  /// No description provided for @daysBuild.
  ///
  /// In ro, this message translates to:
  /// **'Construiește planul'**
  String get daysBuild;

  /// No description provided for @splitFullBody.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg'**
  String get splitFullBody;

  /// No description provided for @splitUpperLower.
  ///
  /// In ro, this message translates to:
  /// **'Sus / Jos'**
  String get splitUpperLower;

  /// No description provided for @splitPushPullLegs.
  ///
  /// In ro, this message translates to:
  /// **'Împins / Tras / Picioare'**
  String get splitPushPullLegs;

  /// No description provided for @sessionFullBody.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg'**
  String get sessionFullBody;

  /// No description provided for @sessionFullBodyA.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg A'**
  String get sessionFullBodyA;

  /// No description provided for @sessionFullBodyB.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg B'**
  String get sessionFullBodyB;

  /// No description provided for @sessionUpper.
  ///
  /// In ro, this message translates to:
  /// **'Partea de sus'**
  String get sessionUpper;

  /// No description provided for @sessionLegs.
  ///
  /// In ro, this message translates to:
  /// **'Picioare'**
  String get sessionLegs;

  /// No description provided for @sessionPush.
  ///
  /// In ro, this message translates to:
  /// **'Împins'**
  String get sessionPush;

  /// No description provided for @sessionPull.
  ///
  /// In ro, this message translates to:
  /// **'Tras'**
  String get sessionPull;

  /// No description provided for @sessionMobility.
  ///
  /// In ro, this message translates to:
  /// **'Mobilitate'**
  String get sessionMobility;

  /// No description provided for @planTitle.
  ///
  /// In ro, this message translates to:
  /// **'Planul tău'**
  String get planTitle;

  /// No description provided for @planHeroTitle.
  ///
  /// In ro, this message translates to:
  /// **'{split} · {count, plural, one{1 zi} few{{count} zile} other{{count} de zile}}'**
  String planHeroTitle(String split, int count);

  /// No description provided for @planGoalLose.
  ///
  /// In ro, this message translates to:
  /// **'Slăbire'**
  String get planGoalLose;

  /// No description provided for @planGoalTone.
  ///
  /// In ro, this message translates to:
  /// **'Tonifiere'**
  String get planGoalTone;

  /// No description provided for @planGoalHealth.
  ///
  /// In ro, this message translates to:
  /// **'Sănătate'**
  String get planGoalHealth;

  /// No description provided for @planMachinesFromHome.
  ///
  /// In ro, this message translates to:
  /// **'aparate de acasă'**
  String get planMachinesFromHome;

  /// No description provided for @levelIntermediate.
  ///
  /// In ro, this message translates to:
  /// **'Intermediar'**
  String get levelIntermediate;

  /// No description provided for @planDaysLabel.
  ///
  /// In ro, this message translates to:
  /// **'Zilele planului'**
  String get planDaysLabel;

  /// No description provided for @planSetsHold.
  ///
  /// In ro, this message translates to:
  /// **'{sets} × {seconds} s'**
  String planSetsHold(int sets, int seconds);

  /// No description provided for @planBodyweight.
  ///
  /// In ro, this message translates to:
  /// **'greutatea corpului'**
  String get planBodyweight;

  /// No description provided for @planPerLeg.
  ///
  /// In ro, this message translates to:
  /// **'pe picior'**
  String get planPerLeg;

  /// No description provided for @planPerArm.
  ///
  /// In ro, this message translates to:
  /// **'pe braț'**
  String get planPerArm;

  /// No description provided for @planPerSide.
  ///
  /// In ro, this message translates to:
  /// **'pe parte'**
  String get planPerSide;

  /// No description provided for @planTestSet.
  ///
  /// In ro, this message translates to:
  /// **'set de test'**
  String get planTestSet;

  /// No description provided for @planWarmupMobilityDetail.
  ///
  /// In ro, this message translates to:
  /// **'· mobilitate articulară'**
  String get planWarmupMobilityDetail;

  /// No description provided for @planProgressionTitle.
  ///
  /// In ro, this message translates to:
  /// **'Cum progresezi.'**
  String get planProgressionTitle;

  /// No description provided for @planProgressionBody.
  ///
  /// In ro, this message translates to:
  /// **'Când faci toate repetările două antrenamente la rând, cresc greutatea cu 2,5 kg. Tu doar urmezi planul.'**
  String get planProgressionBody;

  /// No description provided for @planInjuryNote.
  ///
  /// In ro, this message translates to:
  /// **'Am evitat exercițiile pentru {areas}. Dacă durerea persistă, consultă un medic.'**
  String planInjuryNote(String areas);

  /// No description provided for @planSaveAndStart.
  ///
  /// In ro, this message translates to:
  /// **'Salvează și începe'**
  String get planSaveAndStart;

  /// No description provided for @tabPlaceholderBody.
  ///
  /// In ro, this message translates to:
  /// **'Ecranul vine într-o etapă următoare.'**
  String get tabPlaceholderBody;

  /// No description provided for @debugResetData.
  ///
  /// In ro, this message translates to:
  /// **'Resetează datele (versiunea de test)'**
  String get debugResetData;

  /// No description provided for @dataLossNotice.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut citi datele salvate, așa că am pornit de la zero.'**
  String get dataLossNotice;

  /// No description provided for @exerciseChestPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Presă piept'**
  String get exerciseChestPressShort;

  /// No description provided for @exerciseSeatedCableRowShort.
  ///
  /// In ro, this message translates to:
  /// **'Ramat la scripete'**
  String get exerciseSeatedCableRowShort;

  /// No description provided for @exerciseInclineDumbbellPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins înclinat cu gantere'**
  String get exerciseInclineDumbbellPress;

  /// No description provided for @exerciseCableChestPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins la scripete, din picioare'**
  String get exerciseCableChestPress;

  /// No description provided for @exerciseDumbbellFloorPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins cu gantere de pe podea'**
  String get exerciseDumbbellFloorPress;

  /// No description provided for @exercisePushUp.
  ///
  /// In ro, this message translates to:
  /// **'Flotări'**
  String get exercisePushUp;

  /// No description provided for @exerciseMachineShoulderPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins umeri la aparat'**
  String get exerciseMachineShoulderPress;

  /// No description provided for @exerciseDumbbellLateralRaise.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări laterale cu gantere'**
  String get exerciseDumbbellLateralRaise;

  /// No description provided for @exerciseSeatedCableRow.
  ///
  /// In ro, this message translates to:
  /// **'Ramat la scripete, șezând'**
  String get exerciseSeatedCableRow;

  /// No description provided for @exerciseMachineRow.
  ///
  /// In ro, this message translates to:
  /// **'Ramat la aparat'**
  String get exerciseMachineRow;

  /// No description provided for @exerciseOneArmDumbbellRow.
  ///
  /// In ro, this message translates to:
  /// **'Ramat cu gantera, un braț'**
  String get exerciseOneArmDumbbellRow;

  /// No description provided for @exerciseBarbellRow.
  ///
  /// In ro, this message translates to:
  /// **'Ramat cu bara'**
  String get exerciseBarbellRow;

  /// No description provided for @exerciseProneYRaise.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări în Y, pe burtă'**
  String get exerciseProneYRaise;

  /// No description provided for @exerciseCableFacePull.
  ///
  /// In ro, this message translates to:
  /// **'Tras la față la scripete'**
  String get exerciseCableFacePull;

  /// No description provided for @exerciseMachineLatPulldown.
  ///
  /// In ro, this message translates to:
  /// **'Tras la piept la aparat'**
  String get exerciseMachineLatPulldown;

  /// No description provided for @exerciseCableLatPulldown.
  ///
  /// In ro, this message translates to:
  /// **'Tras la piept la scripete'**
  String get exerciseCableLatPulldown;

  /// No description provided for @exerciseGobletSquat.
  ///
  /// In ro, this message translates to:
  /// **'Genuflexiuni goblet'**
  String get exerciseGobletSquat;

  /// No description provided for @exerciseChairSquat.
  ///
  /// In ro, this message translates to:
  /// **'Genuflexiuni la scaun'**
  String get exerciseChairSquat;

  /// No description provided for @exerciseDumbbellLunge.
  ///
  /// In ro, this message translates to:
  /// **'Fandări cu gantere'**
  String get exerciseDumbbellLunge;

  /// No description provided for @exerciseBodyweightLunge.
  ///
  /// In ro, this message translates to:
  /// **'Fandări fără greutăți'**
  String get exerciseBodyweightLunge;

  /// No description provided for @exerciseLegExtension.
  ///
  /// In ro, this message translates to:
  /// **'Extensii picioare la aparat'**
  String get exerciseLegExtension;

  /// No description provided for @exerciseLegCurl.
  ///
  /// In ro, this message translates to:
  /// **'Flexii picioare la aparat'**
  String get exerciseLegCurl;

  /// No description provided for @exerciseDumbbellRomanianDeadlift.
  ///
  /// In ro, this message translates to:
  /// **'Îndreptări românești cu gantere'**
  String get exerciseDumbbellRomanianDeadlift;

  /// No description provided for @exerciseBarbellRomanianDeadlift.
  ///
  /// In ro, this message translates to:
  /// **'Îndreptări românești cu bara'**
  String get exerciseBarbellRomanianDeadlift;

  /// No description provided for @exerciseGluteBridge.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări de bazin'**
  String get exerciseGluteBridge;

  /// No description provided for @exerciseCalfRaise.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări pe vârfuri'**
  String get exerciseCalfRaise;

  /// No description provided for @exerciseCableTricepsPushdown.
  ///
  /// In ro, this message translates to:
  /// **'Extensii triceps la scripete'**
  String get exerciseCableTricepsPushdown;

  /// No description provided for @exerciseDumbbellKickback.
  ///
  /// In ro, this message translates to:
  /// **'Extensii triceps cu gantera'**
  String get exerciseDumbbellKickback;

  /// No description provided for @exerciseDumbbellCurl.
  ///
  /// In ro, this message translates to:
  /// **'Flexii biceps cu gantere'**
  String get exerciseDumbbellCurl;

  /// No description provided for @exerciseCableCurl.
  ///
  /// In ro, this message translates to:
  /// **'Flexii biceps la scripete'**
  String get exerciseCableCurl;

  /// No description provided for @exerciseBarbellCurl.
  ///
  /// In ro, this message translates to:
  /// **'Flexii biceps cu bara'**
  String get exerciseBarbellCurl;

  /// No description provided for @exercisePlank.
  ///
  /// In ro, this message translates to:
  /// **'Plank'**
  String get exercisePlank;

  /// No description provided for @exerciseDeadBug.
  ///
  /// In ro, this message translates to:
  /// **'Dead bug'**
  String get exerciseDeadBug;

  /// No description provided for @exerciseSidePlank.
  ///
  /// In ro, this message translates to:
  /// **'Plank lateral'**
  String get exerciseSidePlank;

  /// No description provided for @exerciseCatCow.
  ///
  /// In ro, this message translates to:
  /// **'Pisică–cămilă'**
  String get exerciseCatCow;

  /// No description provided for @exerciseHipFlexorStretch.
  ///
  /// In ro, this message translates to:
  /// **'Întindere flexori șold'**
  String get exerciseHipFlexorStretch;

  /// No description provided for @exerciseThoracicRotation.
  ///
  /// In ro, this message translates to:
  /// **'Rotații toracice'**
  String get exerciseThoracicRotation;

  /// No description provided for @exerciseHamstringStretch.
  ///
  /// In ro, this message translates to:
  /// **'Întindere coapsă spate'**
  String get exerciseHamstringStretch;

  /// No description provided for @captureTimerShort.
  ///
  /// In ro, this message translates to:
  /// **'{seconds} s'**
  String captureTimerShort(int seconds);

  /// No description provided for @captureTimerOffShort.
  ///
  /// In ro, this message translates to:
  /// **'Oprit'**
  String get captureTimerOffShort;

  /// No description provided for @galleryTitle.
  ///
  /// In ro, this message translates to:
  /// **'Galerie componente'**
  String get galleryTitle;

  /// No description provided for @galleryBackgroundLabel.
  ///
  /// In ro, this message translates to:
  /// **'Fundal'**
  String get galleryBackgroundLabel;

  /// No description provided for @galleryLightBackground.
  ///
  /// In ro, this message translates to:
  /// **'Fundal deschis'**
  String get galleryLightBackground;

  /// No description provided for @galleryDarkBackground.
  ///
  /// In ro, this message translates to:
  /// **'Fundal închis'**
  String get galleryDarkBackground;

  /// No description provided for @galleryStateNormal.
  ///
  /// In ro, this message translates to:
  /// **'Normal'**
  String get galleryStateNormal;

  /// No description provided for @galleryStateSelected.
  ///
  /// In ro, this message translates to:
  /// **'Selectat'**
  String get galleryStateSelected;

  /// No description provided for @galleryStateDisabled.
  ///
  /// In ro, this message translates to:
  /// **'Dezactivat'**
  String get galleryStateDisabled;

  /// No description provided for @galleryStatePressed.
  ///
  /// In ro, this message translates to:
  /// **'Apăsat'**
  String get galleryStatePressed;

  /// No description provided for @galleryHapticNote.
  ///
  /// In ro, this message translates to:
  /// **'Cu vibrație ușoară la atingere'**
  String get galleryHapticNote;

  /// No description provided for @galleryDerivedNote.
  ///
  /// In ro, this message translates to:
  /// **'Pe fundal închis, unele variante nu există în design și sunt derivate din tokenuri.'**
  String get galleryDerivedNote;

  /// No description provided for @galleryOpenSheet.
  ///
  /// In ro, this message translates to:
  /// **'Deschide bottom sheet'**
  String get galleryOpenSheet;

  /// No description provided for @gallerySectionTypography.
  ///
  /// In ro, this message translates to:
  /// **'Tipografie'**
  String get gallerySectionTypography;

  /// No description provided for @gallerySectionPrimaryButton.
  ///
  /// In ro, this message translates to:
  /// **'PrimaryButton'**
  String get gallerySectionPrimaryButton;

  /// No description provided for @gallerySectionSecondaryButton.
  ///
  /// In ro, this message translates to:
  /// **'SecondaryButton · GhostLink'**
  String get gallerySectionSecondaryButton;

  /// No description provided for @gallerySectionIconButton.
  ///
  /// In ro, this message translates to:
  /// **'BackButton · AppIconButton'**
  String get gallerySectionIconButton;

  /// No description provided for @gallerySectionOnboardingProgress.
  ///
  /// In ro, this message translates to:
  /// **'OnboardingProgress'**
  String get gallerySectionOnboardingProgress;

  /// No description provided for @gallerySectionSegmentedControl.
  ///
  /// In ro, this message translates to:
  /// **'SegmentedControl'**
  String get gallerySectionSegmentedControl;

  /// No description provided for @gallerySectionChoiceCard.
  ///
  /// In ro, this message translates to:
  /// **'ChoiceCard'**
  String get gallerySectionChoiceCard;

  /// No description provided for @gallerySectionChip.
  ///
  /// In ro, this message translates to:
  /// **'Chip · Pill · Tag'**
  String get gallerySectionChip;

  /// No description provided for @gallerySectionDayToggle.
  ///
  /// In ro, this message translates to:
  /// **'DayToggle'**
  String get gallerySectionDayToggle;

  /// No description provided for @gallerySectionStepper.
  ///
  /// In ro, this message translates to:
  /// **'Stepper'**
  String get gallerySectionStepper;

  /// No description provided for @gallerySectionToggleSwitch.
  ///
  /// In ro, this message translates to:
  /// **'ToggleSwitch'**
  String get gallerySectionToggleSwitch;

  /// No description provided for @gallerySectionListCard.
  ///
  /// In ro, this message translates to:
  /// **'ListCard · ListRow'**
  String get gallerySectionListCard;

  /// No description provided for @gallerySectionStatBlock.
  ///
  /// In ro, this message translates to:
  /// **'StatBlock'**
  String get gallerySectionStatBlock;

  /// No description provided for @gallerySectionBodyMap.
  ///
  /// In ro, this message translates to:
  /// **'BodyMap'**
  String get gallerySectionBodyMap;

  /// No description provided for @gallerySectionExercisePlayer.
  ///
  /// In ro, this message translates to:
  /// **'ExercisePlayer'**
  String get gallerySectionExercisePlayer;

  /// No description provided for @gallerySectionTabBar.
  ///
  /// In ro, this message translates to:
  /// **'AppTabBar'**
  String get gallerySectionTabBar;

  /// No description provided for @gallerySectionBottomSheet.
  ///
  /// In ro, this message translates to:
  /// **'BottomSheet'**
  String get gallerySectionBottomSheet;

  /// No description provided for @gallerySectionChat.
  ///
  /// In ro, this message translates to:
  /// **'ChatBubble · ActivityCard'**
  String get gallerySectionChat;

  /// No description provided for @gallerySectionBeforeAfter.
  ///
  /// In ro, this message translates to:
  /// **'BeforeAfterSlider'**
  String get gallerySectionBeforeAfter;

  /// No description provided for @galleryPlanHeroTitle.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg · 3 zile'**
  String get galleryPlanHeroTitle;

  /// No description provided for @galleryTodayWorkout.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg B'**
  String get galleryTodayWorkout;

  /// No description provided for @galleryWorkoutA.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg A'**
  String get galleryWorkoutA;

  /// No description provided for @galleryMusclesToday.
  ///
  /// In ro, this message translates to:
  /// **'picioare, umeri, abdomen'**
  String get galleryMusclesToday;

  /// No description provided for @galleryDetectedDetail.
  ///
  /// In ro, this message translates to:
  /// **'· 2–24 kg'**
  String get galleryDetectedDetail;

  /// No description provided for @galleryRecordDate.
  ///
  /// In ro, this message translates to:
  /// **'Miercuri, 16 dec.'**
  String get galleryRecordDate;

  /// No description provided for @galleryBeforeDate.
  ///
  /// In ro, this message translates to:
  /// **'1 octombrie'**
  String get galleryBeforeDate;

  /// No description provided for @galleryAfterDate.
  ///
  /// In ro, this message translates to:
  /// **'1 decembrie'**
  String get galleryAfterDate;

  /// No description provided for @galleryGroupLocal.
  ///
  /// In ro, this message translates to:
  /// **'Mărăști'**
  String get galleryGroupLocal;

  /// No description provided for @galleryGroupBeginners.
  ///
  /// In ro, this message translates to:
  /// **'Începători Cluj'**
  String get galleryGroupBeginners;

  /// No description provided for @galleryGroupHome.
  ///
  /// In ro, this message translates to:
  /// **'Antrenament acasă'**
  String get galleryGroupHome;

  /// No description provided for @galleryChatMentorName.
  ///
  /// In ro, this message translates to:
  /// **'Ioana M.'**
  String get galleryChatMentorName;

  /// No description provided for @galleryChatMentorText.
  ///
  /// In ro, this message translates to:
  /// **'La presa de picioare nu bloca genunchii la final. Mai bine o greutate mai mică și mișcarea completă.'**
  String get galleryChatMentorText;

  /// No description provided for @galleryChatMemberName.
  ///
  /// In ro, this message translates to:
  /// **'Radu T.'**
  String get galleryChatMemberName;

  /// No description provided for @galleryChatMemberText.
  ///
  /// In ro, this message translates to:
  /// **'Merge cineva sâmbătă dimineață la sala de pe Fabricii? Caut partener de antrenament.'**
  String get galleryChatMemberText;

  /// No description provided for @galleryChatOwnText.
  ///
  /// In ro, this message translates to:
  /// **'Eu merg, pe la 10. Sunt în săptămâna 3 din plan.'**
  String get galleryChatOwnText;

  /// No description provided for @galleryActivityName.
  ///
  /// In ro, this message translates to:
  /// **'Mara P.'**
  String get galleryActivityName;

  /// No description provided for @galleryRecordsInDecember.
  ///
  /// In ro, this message translates to:
  /// **'Recorduri în decembrie'**
  String get galleryRecordsInDecember;

  /// No description provided for @galleryLastRecord.
  ///
  /// In ro, this message translates to:
  /// **'ultimul: presă piept 20 kg'**
  String get galleryLastRecord;

  /// No description provided for @todayGreeting.
  ///
  /// In ro, this message translates to:
  /// **'Salut!'**
  String get todayGreeting;

  /// No description provided for @todayWeekLabel.
  ///
  /// In ro, this message translates to:
  /// **'Săptămâna aceasta'**
  String get todayWeekLabel;

  /// No description provided for @todayDayDone.
  ///
  /// In ro, this message translates to:
  /// **'{day}, făcut'**
  String todayDayDone(String day);

  /// No description provided for @todayDayToday.
  ///
  /// In ro, this message translates to:
  /// **'{day}, azi'**
  String todayDayToday(String day);

  /// No description provided for @todayDayTodayDone.
  ///
  /// In ro, this message translates to:
  /// **'{day}, azi, făcut'**
  String todayDayTodayDone(String day);

  /// No description provided for @todayWhenToday.
  ///
  /// In ro, this message translates to:
  /// **'Azi'**
  String get todayWhenToday;

  /// No description provided for @todayWhenTomorrow.
  ///
  /// In ro, this message translates to:
  /// **'Mâine'**
  String get todayWhenTomorrow;

  /// No description provided for @todayWhenYesterday.
  ///
  /// In ro, this message translates to:
  /// **'Ieri'**
  String get todayWhenYesterday;

  /// No description provided for @todayCardMeta.
  ///
  /// In ro, this message translates to:
  /// **'{when} · {length} · {profile}'**
  String todayCardMeta(String when, String length, String profile);

  /// No description provided for @todayExercisesWarmup.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{1 exercițiu + încălzire} few{{count} exerciții + încălzire} other{{count} de exerciții + încălzire}}'**
  String todayExercisesWarmup(int count);

  /// No description provided for @todayExercisesDone.
  ///
  /// In ro, this message translates to:
  /// **'{done} din {total} exerciții făcute'**
  String todayExercisesDone(int done, int total);

  /// No description provided for @todayContinue.
  ///
  /// In ro, this message translates to:
  /// **'Continuă antrenamentul'**
  String get todayContinue;

  /// No description provided for @todayEndWorkout.
  ///
  /// In ro, this message translates to:
  /// **'Încheie antrenamentul'**
  String get todayEndWorkout;

  /// No description provided for @sessionMusclesLabel.
  ///
  /// In ro, this message translates to:
  /// **'Mușchii lucrați: {muscles}'**
  String sessionMusclesLabel(String muscles);

  /// No description provided for @todayRecordsIn.
  ///
  /// In ro, this message translates to:
  /// **'Recorduri în {month}'**
  String todayRecordsIn(String month);

  /// No description provided for @todayLastRecord.
  ///
  /// In ro, this message translates to:
  /// **'ultimul: {record}'**
  String todayLastRecord(String record);

  /// No description provided for @todayNoRecords.
  ///
  /// In ro, this message translates to:
  /// **'încă niciunul'**
  String get todayNoRecords;

  /// No description provided for @todayPhotosIn.
  ///
  /// In ro, this message translates to:
  /// **'{days, plural, one{Pozele lunare, mâine} few{Pozele lunare, peste {days} zile} other{Pozele lunare, peste {days} de zile}}'**
  String todayPhotosIn(int days);

  /// No description provided for @todayPhotosToday.
  ///
  /// In ro, this message translates to:
  /// **'Pozele lunare, azi'**
  String get todayPhotosToday;

  /// No description provided for @todayPhotosDate.
  ///
  /// In ro, this message translates to:
  /// **'{date} · doar tu le vezi'**
  String todayPhotosDate(String date);

  /// No description provided for @historyLossNotice.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut citi istoricul antrenamentelor, așa că a pornit de la zero.'**
  String get historyLossNotice;

  /// No description provided for @secondsShort.
  ///
  /// In ro, this message translates to:
  /// **'{seconds} s'**
  String secondsShort(int seconds);

  /// No description provided for @muscleGroupLegs.
  ///
  /// In ro, this message translates to:
  /// **'picioare'**
  String get muscleGroupLegs;

  /// No description provided for @muscleGroupBack.
  ///
  /// In ro, this message translates to:
  /// **'spate'**
  String get muscleGroupBack;

  /// No description provided for @muscleGroupChest.
  ///
  /// In ro, this message translates to:
  /// **'piept'**
  String get muscleGroupChest;

  /// No description provided for @muscleGroupShoulders.
  ///
  /// In ro, this message translates to:
  /// **'umeri'**
  String get muscleGroupShoulders;

  /// No description provided for @muscleGroupArms.
  ///
  /// In ro, this message translates to:
  /// **'brațe'**
  String get muscleGroupArms;

  /// No description provided for @muscleGroupAbs.
  ///
  /// In ro, this message translates to:
  /// **'abdomen'**
  String get muscleGroupAbs;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ro'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ro':
      return AppLocalizationsRo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
