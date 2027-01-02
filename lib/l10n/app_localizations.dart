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

  /// No description provided for @appUpdateTitle.
  ///
  /// In ro, this message translates to:
  /// **'Actualizează aplicația'**
  String get appUpdateTitle;

  /// No description provided for @appUpdateLead.
  ///
  /// In ro, this message translates to:
  /// **'Versiunea {version} nu mai e acceptată. Instalează cea mai nouă versiune din magazinul de aplicații ca să continui.'**
  String appUpdateLead(String version);

  /// No description provided for @appUpdateData.
  ///
  /// In ro, this message translates to:
  /// **'Planul, antrenamentele și pozele rămân pe telefon.'**
  String get appUpdateData;

  /// No description provided for @appUpdateRetry.
  ///
  /// In ro, this message translates to:
  /// **'Verifică din nou'**
  String get appUpdateRetry;

  /// No description provided for @appUpdateOpenStore.
  ///
  /// In ro, this message translates to:
  /// **'Deschide magazinul'**
  String get appUpdateOpenStore;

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

  /// No description provided for @sexQuestion.
  ///
  /// In ro, this message translates to:
  /// **'Sex · opțional'**
  String get sexQuestion;

  /// No description provided for @sexFemale.
  ///
  /// In ro, this message translates to:
  /// **'Femeie'**
  String get sexFemale;

  /// No description provided for @sexMale.
  ///
  /// In ro, this message translates to:
  /// **'Bărbat'**
  String get sexMale;

  /// No description provided for @sexUnspecified.
  ///
  /// In ro, this message translates to:
  /// **'Prefer să nu spun'**
  String get sexUnspecified;

  /// No description provided for @sexNote.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă doar greutățile de pornire și silueta.'**
  String get sexNote;

  /// No description provided for @focusQuestion.
  ///
  /// In ro, this message translates to:
  /// **'Pe ce vrei să insiști'**
  String get focusQuestion;

  /// No description provided for @focusBalanced.
  ///
  /// In ro, this message translates to:
  /// **'Echilibrat'**
  String get focusBalanced;

  /// No description provided for @focusLowerBody.
  ///
  /// In ro, this message translates to:
  /// **'Picioare și fesieri'**
  String get focusLowerBody;

  /// No description provided for @focusUpperBody.
  ///
  /// In ro, this message translates to:
  /// **'Partea de sus'**
  String get focusUpperBody;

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
  /// **'Reminder pentru poze'**
  String get photosReminderTitle;

  /// No description provided for @photosReminderSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'La 4 săptămâni, dimineața'**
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

  /// No description provided for @planWarmupTreadmillDetail.
  ///
  /// In ro, this message translates to:
  /// **'· mers pe bandă + mobilitate'**
  String get planWarmupTreadmillDetail;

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
  /// **'Împins cu gantere'**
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

  /// No description provided for @restNotificationTitle.
  ///
  /// In ro, this message translates to:
  /// **'Pauza s-a terminat'**
  String get restNotificationTitle;

  /// No description provided for @restNotificationBody.
  ///
  /// In ro, this message translates to:
  /// **'Urmează seria {set} din {total}: {exercise}.'**
  String restNotificationBody(int set, int total, String exercise);

  /// No description provided for @restNotificationChannel.
  ///
  /// In ro, this message translates to:
  /// **'Pauza dintre serii'**
  String get restNotificationChannel;

  /// No description provided for @restNotificationChannelDescription.
  ///
  /// In ro, this message translates to:
  /// **'Te anunță când se termină pauza, dacă ieși din aplicație în timpul antrenamentului.'**
  String get restNotificationChannelDescription;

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
  /// **'{count, plural, one{antrenament} other{antrenamente}}'**
  String progressWorkouts(int count);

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
  /// **'{count, plural, one{record nou} other{recorduri noi}}'**
  String progressNewRecords(int count);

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

  /// No description provided for @tabUnread.
  ///
  /// In ro, this message translates to:
  /// **'{tab}, mesaje noi'**
  String tabUnread(String tab);

  /// Tabul Comunitate cu punctul pentru moderatori (raportări deschise în grupurile lor), pentru cititorul de ecran.
  ///
  /// In ro, this message translates to:
  /// **'{tab}, raportări noi de verificat'**
  String tabModeration(String tab);

  /// No description provided for @tabGroupAnswer.
  ///
  /// In ro, this message translates to:
  /// **'{tab}, răspuns la cererea de grup'**
  String tabGroupAnswer(String tab);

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
  /// **'Peste 4 săptămâni le compari cu pozele noi. Progresul se vede mai bine decât pe cântar.'**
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
  /// **'Criptate pe telefon'**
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

  /// No description provided for @captureGalleryCopy.
  ///
  /// In ro, this message translates to:
  /// **'Aplicația păstrează o copie privată. Originalul rămâne în galerie, neatins.'**
  String get captureGalleryCopy;

  /// No description provided for @captureChooseAnother.
  ///
  /// In ro, this message translates to:
  /// **'Alege alta'**
  String get captureChooseAnother;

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

  /// No description provided for @scanUnsure.
  ///
  /// In ro, this message translates to:
  /// **'Nu sunt sigur ce aparat e. L-am pus în listă, cu „Confirmă”.'**
  String get scanUnsure;

  /// No description provided for @recognitionManualNoAccount.
  ///
  /// In ro, this message translates to:
  /// **'Recunoașterea automată merge doar cu un cont. Alege aparatul din listă.'**
  String get recognitionManualNoAccount;

  /// No description provided for @recognitionManualNoConsent.
  ///
  /// In ro, this message translates to:
  /// **'Fără acordul pentru recunoașterea în cloud, alegi tu aparatul din listă.'**
  String get recognitionManualNoConsent;

  /// No description provided for @recognitionManualOffline.
  ///
  /// In ro, this message translates to:
  /// **'Fără internet. Alege aparatul din listă.'**
  String get recognitionManualOffline;

  /// No description provided for @recognitionManualDailyLimit.
  ///
  /// In ro, this message translates to:
  /// **'Ai folosit toate scanările de azi. Alege aparatul din listă.'**
  String get recognitionManualDailyLimit;

  /// No description provided for @recognitionManualFailed.
  ///
  /// In ro, this message translates to:
  /// **'Recunoașterea n-a mers acum. Alege aparatul din listă.'**
  String get recognitionManualFailed;

  /// No description provided for @recognitionPickerUnsure.
  ///
  /// In ro, this message translates to:
  /// **'Nu sunt sigur ce aparat e. Alege varianta potrivită sau caută-l în listă.'**
  String get recognitionPickerUnsure;

  /// No description provided for @recognitionPickerPhoto.
  ///
  /// In ro, this message translates to:
  /// **'Poza aparatului'**
  String get recognitionPickerPhoto;

  /// No description provided for @recognitionPickerSearch.
  ///
  /// In ro, this message translates to:
  /// **'Caută aparatul'**
  String get recognitionPickerSearch;

  /// No description provided for @recognitionPickerSearchPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'ex. bancă, scripete, gantere'**
  String get recognitionPickerSearchPlaceholder;

  /// No description provided for @recognitionPickerVariants.
  ///
  /// In ro, this message translates to:
  /// **'Variante'**
  String get recognitionPickerVariants;

  /// No description provided for @recognitionPickerAll.
  ///
  /// In ro, this message translates to:
  /// **'Toate aparatele'**
  String get recognitionPickerAll;

  /// No description provided for @recognitionPickerEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Niciun aparat nu se potrivește. Încearcă alt cuvânt.'**
  String get recognitionPickerEmpty;

  /// No description provided for @recognitionPickerEnable.
  ///
  /// In ro, this message translates to:
  /// **'Recunoaștere automată: activează'**
  String get recognitionPickerEnable;

  /// Subtitlul scurt al alegerii manuale pe ecranele joase (AlegereManuala320); motivul întreg rămâne în eticheta citită de cititorul de ecran.
  ///
  /// In ro, this message translates to:
  /// **'Alege-l din listă.'**
  String get recognitionPickerShort;

  /// Subtitlul alegerii manuale compacte (sub 700 px): motivul scurt (recognitionReason*, cu punct), apoi îndemnul.
  ///
  /// In ro, this message translates to:
  /// **'{reason} Alege-l din listă.'**
  String recognitionPickerWithReason(String reason);

  /// Motivul scurt din subtitlul alegerii manuale compacte; se pune în recognitionPickerWithReason. Cu „Alege-l din listă.”, cel mult două rânduri la 320 px.
  ///
  /// In ro, this message translates to:
  /// **'Recunoașterea cere un cont.'**
  String get recognitionReasonNoAccount;

  /// No description provided for @recognitionReasonNoConsent.
  ///
  /// In ro, this message translates to:
  /// **'Fără acordul pentru cloud.'**
  String get recognitionReasonNoConsent;

  /// No description provided for @recognitionReasonOffline.
  ///
  /// In ro, this message translates to:
  /// **'Fără internet.'**
  String get recognitionReasonOffline;

  /// No description provided for @recognitionReasonDailyLimit.
  ///
  /// In ro, this message translates to:
  /// **'Ai folosit toate scanările de azi.'**
  String get recognitionReasonDailyLimit;

  /// No description provided for @recognitionReasonFailed.
  ///
  /// In ro, this message translates to:
  /// **'Recunoașterea n-a mers acum.'**
  String get recognitionReasonFailed;

  /// No description provided for @recognitionReasonUnsure.
  ///
  /// In ro, this message translates to:
  /// **'Nu l-am recunoscut sigur.'**
  String get recognitionReasonUnsure;

  /// No description provided for @scanPeopleHint.
  ///
  /// In ro, this message translates to:
  /// **'Fotografiază doar aparatul, fără oameni.'**
  String get scanPeopleHint;

  /// No description provided for @recognitionConsentTitle.
  ///
  /// In ro, this message translates to:
  /// **'Recunoaștere aparate în cloud'**
  String get recognitionConsentTitle;

  /// No description provided for @recognitionConsentLead.
  ///
  /// In ro, this message translates to:
  /// **'Ca să recunoască aparatul, Forma trimite poza la un model din cloud. Acordul e separat de celelalte.'**
  String get recognitionConsentLead;

  /// No description provided for @recognitionConsentWhat.
  ///
  /// In ro, this message translates to:
  /// **'Ce pleacă: doar poza, micșorată, fără locație și fără numele tău.'**
  String get recognitionConsentWhat;

  /// No description provided for @recognitionConsentWhere.
  ///
  /// In ro, this message translates to:
  /// **'Unde: Google Vertex AI, cu procesarea în Uniunea Europeană.'**
  String get recognitionConsentWhere;

  /// No description provided for @recognitionConsentKept.
  ///
  /// In ro, this message translates to:
  /// **'Poza nu se păstrează la noi: nu se salvează pe serverul Forma și nu apare în jurnale.'**
  String get recognitionConsentKept;

  /// No description provided for @recognitionConsentWithdraw.
  ///
  /// In ro, this message translates to:
  /// **'Îl retragi oricând din Profil › Acordurile tale. Fără el, alegi aparatul din listă.'**
  String get recognitionConsentWithdraw;

  /// No description provided for @recognitionConsentDetails.
  ///
  /// In ro, this message translates to:
  /// **'Detalii în Politica de confidențialitate'**
  String get recognitionConsentDetails;

  /// No description provided for @recognitionConsentAccept.
  ///
  /// In ro, this message translates to:
  /// **'Accept'**
  String get recognitionConsentAccept;

  /// No description provided for @recognitionConsentManual.
  ///
  /// In ro, this message translates to:
  /// **'Aleg manual'**
  String get recognitionConsentManual;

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
  /// **'Cu sprijin la piept'**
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

  /// No description provided for @equipmentTreadmill.
  ///
  /// In ro, this message translates to:
  /// **'Bandă de alergat'**
  String get equipmentTreadmill;

  /// No description provided for @equipmentTreadmillDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pentru încălzire'**
  String get equipmentTreadmillDetail;

  /// No description provided for @equipmentBenchPressStation.
  ///
  /// In ro, this message translates to:
  /// **'Bancă cu suport pentru împins'**
  String get equipmentBenchPressStation;

  /// No description provided for @equipmentBenchPressStationDetail.
  ///
  /// In ro, this message translates to:
  /// **'Cu suporturi fixe pentru bară'**
  String get equipmentBenchPressStationDetail;

  /// No description provided for @equipmentSitUpBench.
  ///
  /// In ro, this message translates to:
  /// **'Bancă pentru abdomene'**
  String get equipmentSitUpBench;

  /// No description provided for @equipmentSitUpBenchDetail.
  ///
  /// In ro, this message translates to:
  /// **'Înclinată, cu role pentru picioare'**
  String get equipmentSitUpBenchDetail;

  /// No description provided for @equipmentRecognizeTitle.
  ///
  /// In ro, this message translates to:
  /// **'Cum îl recunoști'**
  String get equipmentRecognizeTitle;

  /// No description provided for @equipmentNotThis.
  ///
  /// In ro, this message translates to:
  /// **'Nu e acesta'**
  String get equipmentNotThis;

  /// No description provided for @equipmentHaveThis.
  ///
  /// In ro, this message translates to:
  /// **'Am acest aparat'**
  String get equipmentHaveThis;

  /// No description provided for @equipmentPlaceGym.
  ///
  /// In ro, this message translates to:
  /// **'La sală'**
  String get equipmentPlaceGym;

  /// No description provided for @equipmentPlaceHome.
  ///
  /// In ro, this message translates to:
  /// **'Acasă'**
  String get equipmentPlaceHome;

  /// No description provided for @equipmentPlaceBoth.
  ///
  /// In ro, this message translates to:
  /// **'La sală sau acasă'**
  String get equipmentPlaceBoth;

  /// No description provided for @equipmentPlaceDetail.
  ///
  /// In ro, this message translates to:
  /// **'{place} · {detail}'**
  String equipmentPlaceDetail(String place, String detail);

  /// Citit de TalkBack / VoiceOver pe miniatura care deschide foaia cu imaginea mare.
  ///
  /// In ro, this message translates to:
  /// **'Cum arată: {name}'**
  String equipmentImageOpen(String name);

  /// No description provided for @equipmentImageAlt.
  ///
  /// In ro, this message translates to:
  /// **'{name}: {description}'**
  String equipmentImageAlt(String name, String description);

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Stai pe scaun, cu spatele pe spătar. Mânerele sunt în fața pieptului și le împingi înainte. Greutățile sunt într-o coloană, în spate, cu un știft pentru alegere.'**
  String get equipmentRecognizeChestPress;

  /// No description provided for @equipmentImageChestPress.
  ///
  /// In ro, this message translates to:
  /// **'aparat cu scaun și spătar, cu mânere în fața pieptului și o coloană de greutăți în spate'**
  String get equipmentImageChestPress;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Stai pe scaun, cu spatele pe spătar. Mânerele sunt la înălțimea umerilor sau mai sus și le împingi în sus, deasupra capului. Greutățile sunt într-o coloană, în spate, cu un știft pentru alegere.'**
  String get equipmentRecognizeShoulderPress;

  /// No description provided for @equipmentImageShoulderPress.
  ///
  /// In ro, this message translates to:
  /// **'aparat cu scaun și spătar, cu mânere deasupra umerilor și o coloană de greutăți în spate'**
  String get equipmentImageShoulderPress;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Are o bară lată, prinsă de un cablu deasupra capului, pe care o tragi în jos. Stai pe scaun, cu coapsele sub două role care te țin pe loc. Greutățile sunt într-o coloană, cu un știft pentru alegere.'**
  String get equipmentRecognizeLatPulldown;

  /// No description provided for @equipmentImageLatPulldown.
  ///
  /// In ro, this message translates to:
  /// **'aparat cu scaun, două role pentru coapse și o bară lată prinsă sus de un cablu'**
  String get equipmentImageLatPulldown;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Are o pernă înclinată, pe care îți sprijini pieptul, și două mânere pe care le tragi spre tine. La presa de piept e invers: ai spatele pe spătar și împingi.'**
  String get equipmentRecognizeSeatedRow;

  /// No description provided for @equipmentImageSeatedRow.
  ///
  /// In ro, this message translates to:
  /// **'cadru înclinat, cu perne pentru piept sus, două mânere și discuri pe un braț jos'**
  String get equipmentImageSeatedRow;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Are doi stâlpi, fiecare cu un cablu și un mâner. Scripetele urcă și coboară pe stâlp, deci poți trage de sus, din mijloc sau de jos. Fiecare parte are coloana ei de greutăți.'**
  String get equipmentRecognizeCable;

  /// No description provided for @equipmentImageCable.
  ///
  /// In ro, this message translates to:
  /// **'doi stâlpi uniți sus, fiecare cu un scripete reglabil, un mâner și o coloană de greutăți'**
  String get equipmentImageCable;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Stai pe un scaun lăsat pe spate, cu tălpile pe o placă mare. Împingi placa în sus, pe două șine înclinate. Discurile de greutate se pun pe părțile ei laterale.'**
  String get equipmentRecognizeLegPress;

  /// No description provided for @equipmentImageLegPress.
  ///
  /// In ro, this message translates to:
  /// **'aparat cu scaun lăsat pe spate și o placă pentru tălpi pe șine înclinate, cu discuri pe laterale'**
  String get equipmentImageLegPress;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Stai pe scaun, cu spatele pe spătar. O rolă moale stă în fața gambelor, deasupra gleznelor, și o ridici îndreptând genunchii.'**
  String get equipmentRecognizeLegExtension;

  /// No description provided for @equipmentImageLegExtension.
  ///
  /// In ro, this message translates to:
  /// **'aparat cu scaun și spătar, cu o rolă jos, în fața gambelor, și o coloană de greutăți'**
  String get equipmentImageLegExtension;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Te întinzi cu fața în jos pe o banchetă. O rolă moale stă în spatele gleznelor și o tragi spre fesieri, îndoind genunchii. Există și varianta în care stai pe scaun, tot cu rola în spatele gleznelor.'**
  String get equipmentRecognizeLegCurl;

  /// No description provided for @equipmentImageLegCurl.
  ///
  /// In ro, this message translates to:
  /// **'aparat cu o banchetă pe care te întinzi, role pentru picioare la un capăt și o coloană de greutăți'**
  String get equipmentImageLegCurl;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o banchetă cu spătar care se ridică și se coboară în mai multe trepte. Sub spătar vezi un reglaj cu găuri sau cu trepte. Dacă spătarul nu se mișcă, e o bancă plată.'**
  String get equipmentRecognizeBench;

  /// No description provided for @equipmentImageBench.
  ///
  /// In ro, this message translates to:
  /// **'bancă cu șezut și spătar ridicat, cu un reglaj cu găuri sub spătar'**
  String get equipmentImageBench;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o banchetă dreaptă, dintr-o singură bucată. Nu are spătar care se ridică și nicio piesă de reglaj.'**
  String get equipmentRecognizeFlatBench;

  /// No description provided for @equipmentImageFlatBench.
  ///
  /// In ro, this message translates to:
  /// **'bancă dreaptă, dintr-o singură bucată, pe două picioare metalice'**
  String get equipmentImageFlatBench;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Sunt greutăți pentru câte o mână, cu capete care nu se schimbă. Au de obicei numărul de kilograme scris pe ele și stau perechi, pe un suport.'**
  String get equipmentRecognizeDumbbells;

  /// No description provided for @equipmentImageDumbbells.
  ///
  /// In ro, this message translates to:
  /// **'două gantere cu capete hexagonale fixe'**
  String get equipmentImageDumbbells;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Sunt gantere la care schimbi greutatea. Unele au discuri prinse cu câte o piuliță la capete, altele stau într-un suport și au un selector.'**
  String get equipmentRecognizeAdjustableDumbbells;

  /// No description provided for @equipmentImageAdjustableDumbbells.
  ///
  /// In ro, this message translates to:
  /// **'două gantere cu discuri prinse cu piulițe la capete'**
  String get equipmentImageAdjustableDumbbells;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o bară lungă, cu loc pentru discuri la ambele capete. Partea de care o ții e dreaptă pe toată lungimea.'**
  String get equipmentRecognizeStraightBar;

  /// No description provided for @equipmentImageStraightBar.
  ///
  /// In ro, this message translates to:
  /// **'bară lungă și dreaptă, cu câte un disc la fiecare capăt'**
  String get equipmentImageStraightBar;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o bară mai scurtă, cu partea de care o ții îndoită în zigzag. Discurile se pun la capete, ca la bara dreaptă.'**
  String get equipmentRecognizeEzBar;

  /// No description provided for @equipmentImageEzBar.
  ///
  /// In ro, this message translates to:
  /// **'bară îndoită în zigzag la mijloc, cu câte un disc la fiecare capăt'**
  String get equipmentImageEzBar;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E un cadru metalic înalt, cu găuri în stâlpi. Are suporturi pentru bară, două brațe de siguranță și o bară de tracțiuni sus.'**
  String get equipmentRecognizePowerRack;

  /// No description provided for @equipmentImagePowerRack.
  ///
  /// In ro, this message translates to:
  /// **'cadru metalic înalt, cu bară de tracțiuni sus, suporturi pentru bară și două brațe de siguranță'**
  String get equipmentImagePowerRack;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E un singur stâlp, prins de perete, cu un cablu sus și unul jos. Greutatea o pui tu: discuri așezate pe o tijă, nu o coloană cu știft.'**
  String get equipmentRecognizeWallCable;

  /// No description provided for @equipmentImageWallCable.
  ///
  /// In ro, this message translates to:
  /// **'stâlp prins de perete, cu un mâner sus, unul jos și discuri pe o tijă'**
  String get equipmentImageWallCable;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o bancă înclinată, cu perne pentru șolduri și role care îți țin gleznele. Stai cu tălpile pe o placă, iar corpul rămâne liber de la șolduri în sus.'**
  String get equipmentRecognizeRomanChair;

  /// No description provided for @equipmentImageRomanChair.
  ///
  /// In ro, this message translates to:
  /// **'cadru înclinat, cu două perne pentru șolduri sus și două role pentru glezne jos'**
  String get equipmentImageRomanChair;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o piesă prinsă la capătul unei bănci, cu role moi pentru picioare. Discurile se pun pe o tijă scurtă. Dacă are o coloană de greutăți, e un aparat de sală, nu un atașament.'**
  String get equipmentRecognizeLegAttachment;

  /// No description provided for @equipmentImageLegAttachment.
  ///
  /// In ro, this message translates to:
  /// **'bancă având la un capăt un braț cu role pentru picioare și un disc pe o tijă'**
  String get equipmentImageLegAttachment;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o roată mică, cu câte un mâner în fiecare parte. Nu are cadru sau greutăți: o rulezi pe podea, ținând de mânere.'**
  String get equipmentRecognizeAbWheel;

  /// No description provided for @equipmentImageAbWheel.
  ///
  /// In ro, this message translates to:
  /// **'roată mică, cu câte un mâner în fiecare parte'**
  String get equipmentImageAbWheel;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Sunt benzi din cauciuc, închise ca o buclă. Au lățimi diferite: cu cât banda e mai lată, cu atât se întinde mai greu.'**
  String get equipmentRecognizeBands;

  /// No description provided for @equipmentImageBands.
  ///
  /// In ro, this message translates to:
  /// **'patru benzi elastice în formă de buclă, de lățimi diferite'**
  String get equipmentImageBands;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Are șa, pedale și ghidon, ca o bicicletă, dar stă pe loc. Unele au o roată grea în față, altele un scaun cu spătar.'**
  String get equipmentRecognizeBike;

  /// No description provided for @equipmentImageBike.
  ///
  /// In ro, this message translates to:
  /// **'bicicletă staționară cu șa, pedale, ghidon și o roată mare în față'**
  String get equipmentImageBike;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Are o bandă lată care se mișcă sub tine, bare de care te poți ține și un ecran în față. De obicei are și un buton de oprire și o cheie de siguranță cu șnur.'**
  String get equipmentRecognizeTreadmill;

  /// No description provided for @equipmentImageTreadmill.
  ///
  /// In ro, this message translates to:
  /// **'bandă lată pe un cadru jos, cu bare de sprijin și un ecran în față'**
  String get equipmentImageTreadmill;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o bancă plată lipită de doi stâlpi, cu suporturi pe care stă bara. Spre deosebire de un rack, nu are brațe de siguranță și nici bară de tracțiuni. Bara și discurile se adaugă separat, ca „Bară dreaptă”.'**
  String get equipmentRecognizeBenchPressStation;

  /// No description provided for @equipmentImageBenchPressStation.
  ///
  /// In ro, this message translates to:
  /// **'bancă plată cu doi stâlpi la un capăt, pe care stă o bară cu discuri'**
  String get equipmentImageBenchPressStation;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'E o bancă înclinată, cu role din burete la capătul înalt, sub care îți fixezi picioarele. Te întinzi pe ea cu capul în jos. La banca romană, pernele sunt la șolduri, iar trunchiul rămâne liber.'**
  String get equipmentRecognizeSitUpBench;

  /// No description provided for @equipmentImageSitUpBench.
  ///
  /// In ro, this message translates to:
  /// **'bancă înclinată, cu două perechi de role din burete la capătul înalt'**
  String get equipmentImageSitUpBench;

  /// No description provided for @equipmentPowerRack.
  ///
  /// In ro, this message translates to:
  /// **'Rack cu bară de tracțiuni'**
  String get equipmentPowerRack;

  /// No description provided for @equipmentPowerRackDetail.
  ///
  /// In ro, this message translates to:
  /// **'Cu suporturi și brațe de siguranță'**
  String get equipmentPowerRackDetail;

  /// No description provided for @equipmentWallCable.
  ///
  /// In ro, this message translates to:
  /// **'Scripete de perete'**
  String get equipmentWallCable;

  /// No description provided for @equipmentWallCableDetail.
  ///
  /// In ro, this message translates to:
  /// **'Cablu sus și jos, discuri pe tijă'**
  String get equipmentWallCableDetail;

  /// No description provided for @equipmentRomanChair.
  ///
  /// In ro, this message translates to:
  /// **'Bancă romană 45°'**
  String get equipmentRomanChair;

  /// No description provided for @equipmentRomanChairDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pentru hiperextensii'**
  String get equipmentRomanChairDetail;

  /// No description provided for @equipmentLegAttachment.
  ///
  /// In ro, this message translates to:
  /// **'Atașament picioare la bancă'**
  String get equipmentLegAttachment;

  /// No description provided for @equipmentLegAttachmentDetail.
  ///
  /// In ro, this message translates to:
  /// **'Extensii și flexii, discuri pe tijă'**
  String get equipmentLegAttachmentDetail;

  /// No description provided for @equipmentAbWheel.
  ///
  /// In ro, this message translates to:
  /// **'Roată pentru abdomen'**
  String get equipmentAbWheel;

  /// No description provided for @equipmentAbWheelDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pentru abdomen'**
  String get equipmentAbWheelDetail;

  /// No description provided for @equipmentBands.
  ///
  /// In ro, this message translates to:
  /// **'Benzi elastice'**
  String get equipmentBands;

  /// No description provided for @equipmentBandsDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pentru tracțiuni asistate'**
  String get equipmentBandsDetail;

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

  /// No description provided for @sessionExtra.
  ///
  /// In ro, this message translates to:
  /// **'Antrenament în plus'**
  String get sessionExtra;

  /// Titlul neutru al evenimentelor din calendarul telefonului (fără exerciții sau detalii de sănătate).
  ///
  /// In ro, this message translates to:
  /// **'Forma · Antrenament'**
  String get calendarEventTitle;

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

  /// Butonul „Salvează și începe” / „Folosește poza” cât timp pozele se micșorează și se criptează.
  ///
  /// In ro, this message translates to:
  /// **'Se salvează în siguranță…'**
  String get photosSavingSecurely;

  /// No description provided for @photosSaveFailedNotice.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de start nu au putut fi salvate pe telefon.'**
  String get photosSaveFailedNotice;

  /// No description provided for @debugResetData.
  ///
  /// In ro, this message translates to:
  /// **'Resetează datele (versiunea de test)'**
  String get debugResetData;

  /// No description provided for @debugSendPhotoNotification.
  ///
  /// In ro, this message translates to:
  /// **'Trimite notificarea pozelor acum'**
  String get debugSendPhotoNotification;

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

  /// No description provided for @exerciseInclineDumbbellPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Împins înclinat'**
  String get exerciseInclineDumbbellPressShort;

  /// No description provided for @exerciseCableChestPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Împins la scripete'**
  String get exerciseCableChestPressShort;

  /// No description provided for @exerciseDumbbellFloorPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Împins de pe podea'**
  String get exerciseDumbbellFloorPressShort;

  /// No description provided for @exerciseMachineShoulderPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Umeri la aparat'**
  String get exerciseMachineShoulderPressShort;

  /// No description provided for @exerciseDumbbellLateralRaiseShort.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări laterale'**
  String get exerciseDumbbellLateralRaiseShort;

  /// No description provided for @exerciseOneArmDumbbellRowShort.
  ///
  /// In ro, this message translates to:
  /// **'Ramat cu un braț'**
  String get exerciseOneArmDumbbellRowShort;

  /// No description provided for @exerciseProneYRaiseShort.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări în Y'**
  String get exerciseProneYRaiseShort;

  /// No description provided for @exerciseCableFacePullShort.
  ///
  /// In ro, this message translates to:
  /// **'Tras la față'**
  String get exerciseCableFacePullShort;

  /// No description provided for @exerciseMachineLatPulldownShort.
  ///
  /// In ro, this message translates to:
  /// **'Tras la aparat'**
  String get exerciseMachineLatPulldownShort;

  /// No description provided for @exerciseCableLatPulldownShort.
  ///
  /// In ro, this message translates to:
  /// **'Tras la scripete'**
  String get exerciseCableLatPulldownShort;

  /// No description provided for @exerciseLegExtensionShort.
  ///
  /// In ro, this message translates to:
  /// **'Extensii picioare'**
  String get exerciseLegExtensionShort;

  /// No description provided for @exerciseLegCurlShort.
  ///
  /// In ro, this message translates to:
  /// **'Flexii picioare'**
  String get exerciseLegCurlShort;

  /// No description provided for @exerciseDumbbellRomanianDeadliftShort.
  ///
  /// In ro, this message translates to:
  /// **'Îndreptări cu gantere'**
  String get exerciseDumbbellRomanianDeadliftShort;

  /// No description provided for @exerciseBarbellRomanianDeadliftShort.
  ///
  /// In ro, this message translates to:
  /// **'Îndreptări cu bara'**
  String get exerciseBarbellRomanianDeadliftShort;

  /// No description provided for @exerciseCableTricepsPushdownShort.
  ///
  /// In ro, this message translates to:
  /// **'Triceps la scripete'**
  String get exerciseCableTricepsPushdownShort;

  /// No description provided for @exerciseDumbbellKickbackShort.
  ///
  /// In ro, this message translates to:
  /// **'Triceps cu gantera'**
  String get exerciseDumbbellKickbackShort;

  /// No description provided for @exerciseDumbbellCurlShort.
  ///
  /// In ro, this message translates to:
  /// **'Biceps cu gantere'**
  String get exerciseDumbbellCurlShort;

  /// No description provided for @exerciseCableCurlShort.
  ///
  /// In ro, this message translates to:
  /// **'Biceps la scripete'**
  String get exerciseCableCurlShort;

  /// No description provided for @exerciseHipFlexorStretchShort.
  ///
  /// In ro, this message translates to:
  /// **'Întindere șold'**
  String get exerciseHipFlexorStretchShort;

  /// No description provided for @exerciseHamstringStretchShort.
  ///
  /// In ro, this message translates to:
  /// **'Întindere coapsă'**
  String get exerciseHamstringStretchShort;

  /// No description provided for @exerciseBarbellBenchPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Împins cu bara'**
  String get exerciseBarbellBenchPressShort;

  /// No description provided for @exerciseBarbellOverheadPressShort.
  ///
  /// In ro, this message translates to:
  /// **'Împins umeri cu bara'**
  String get exerciseBarbellOverheadPressShort;

  /// No description provided for @exerciseCableKneelingPulldownShort.
  ///
  /// In ro, this message translates to:
  /// **'Tras din genunchi'**
  String get exerciseCableKneelingPulldownShort;

  /// No description provided for @exerciseBandAssistedPullUpShort.
  ///
  /// In ro, this message translates to:
  /// **'Tracțiuni cu bandă'**
  String get exerciseBandAssistedPullUpShort;

  /// No description provided for @exerciseBarbellHipThrustShort.
  ///
  /// In ro, this message translates to:
  /// **'Hip thrust cu bara'**
  String get exerciseBarbellHipThrustShort;

  /// No description provided for @exerciseLegExtensionBenchShort.
  ///
  /// In ro, this message translates to:
  /// **'Extensii la bancă'**
  String get exerciseLegExtensionBenchShort;

  /// No description provided for @exerciseLegCurlBenchLyingShort.
  ///
  /// In ro, this message translates to:
  /// **'Flexii la bancă'**
  String get exerciseLegCurlBenchLyingShort;

  /// No description provided for @exerciseCableGluteKickbackShort.
  ///
  /// In ro, this message translates to:
  /// **'Fesieri la scripete'**
  String get exerciseCableGluteKickbackShort;

  /// No description provided for @exerciseEzBarSkullCrusherShort.
  ///
  /// In ro, this message translates to:
  /// **'Triceps cu bara EZ'**
  String get exerciseEzBarSkullCrusherShort;

  /// No description provided for @exerciseCableKneelingCrunchShort.
  ///
  /// In ro, this message translates to:
  /// **'Abdomene la scripete'**
  String get exerciseCableKneelingCrunchShort;

  /// No description provided for @exerciseAbWheelRolloutKneelingShort.
  ///
  /// In ro, this message translates to:
  /// **'Roata pentru abdomen'**
  String get exerciseAbWheelRolloutKneelingShort;

  /// No description provided for @exerciseDeclineBenchCrunchShort.
  ///
  /// In ro, this message translates to:
  /// **'Abdomene pe bancă'**
  String get exerciseDeclineBenchCrunchShort;

  /// No description provided for @exerciseDeclineBenchKneeRaiseShort.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări de genunchi'**
  String get exerciseDeclineBenchKneeRaiseShort;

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

  /// No description provided for @exerciseBarbellBenchPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins la piept cu bara'**
  String get exerciseBarbellBenchPress;

  /// No description provided for @exerciseBarbellOverheadPress.
  ///
  /// In ro, this message translates to:
  /// **'Împins deasupra capului cu bara'**
  String get exerciseBarbellOverheadPress;

  /// No description provided for @exerciseCableKneelingPulldown.
  ///
  /// In ro, this message translates to:
  /// **'Tras la scripete din genunchi'**
  String get exerciseCableKneelingPulldown;

  /// No description provided for @exerciseBandAssistedPullUp.
  ///
  /// In ro, this message translates to:
  /// **'Tracțiuni asistate cu bandă'**
  String get exerciseBandAssistedPullUp;

  /// No description provided for @exerciseBarbellBackSquat.
  ///
  /// In ro, this message translates to:
  /// **'Genuflexiuni cu bara'**
  String get exerciseBarbellBackSquat;

  /// No description provided for @exerciseBarbellHipThrust.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări de bazin cu bara'**
  String get exerciseBarbellHipThrust;

  /// No description provided for @exerciseBackExtension45.
  ///
  /// In ro, this message translates to:
  /// **'Hiperextensii la 45°'**
  String get exerciseBackExtension45;

  /// No description provided for @exerciseLegExtensionBench.
  ///
  /// In ro, this message translates to:
  /// **'Extensii picioare la bancă'**
  String get exerciseLegExtensionBench;

  /// No description provided for @exerciseLegCurlBenchLying.
  ///
  /// In ro, this message translates to:
  /// **'Flexii picioare culcat, la bancă'**
  String get exerciseLegCurlBenchLying;

  /// No description provided for @exerciseCableGluteKickback.
  ///
  /// In ro, this message translates to:
  /// **'Extensii fesieri la scripete'**
  String get exerciseCableGluteKickback;

  /// No description provided for @exerciseEzBarSkullCrusher.
  ///
  /// In ro, this message translates to:
  /// **'Extensii triceps culcat cu bara EZ'**
  String get exerciseEzBarSkullCrusher;

  /// No description provided for @exerciseCableKneelingCrunch.
  ///
  /// In ro, this message translates to:
  /// **'Abdomene la scripete, din genunchi'**
  String get exerciseCableKneelingCrunch;

  /// No description provided for @exerciseAbWheelRolloutKneeling.
  ///
  /// In ro, this message translates to:
  /// **'Roata pentru abdomen, din genunchi'**
  String get exerciseAbWheelRolloutKneeling;

  /// No description provided for @exerciseDeclineBenchCrunch.
  ///
  /// In ro, this message translates to:
  /// **'Abdomene pe banca declinată'**
  String get exerciseDeclineBenchCrunch;

  /// No description provided for @exerciseDeclineBenchKneeRaise.
  ///
  /// In ro, this message translates to:
  /// **'Ridicări de genunchi pe banca declinată'**
  String get exerciseDeclineBenchKneeRaise;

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

  /// No description provided for @todayPhotosWhen.
  ///
  /// In ro, this message translates to:
  /// **'{days, plural, =0{Azi · doar tu le vezi} =1{Mâine · doar tu le vezi} few{Peste {days} zile · doar tu le vezi} other{Peste {days} de zile · doar tu le vezi}}'**
  String todayPhotosWhen(int days);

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

  /// No description provided for @exerciseIndex.
  ///
  /// In ro, this message translates to:
  /// **'{index} / {total}'**
  String exerciseIndex(String index, String total);

  /// No description provided for @exerciseEyebrow.
  ///
  /// In ro, this message translates to:
  /// **'{muscle} · {gear} · {position}'**
  String exerciseEyebrow(String muscle, String gear, String position);

  /// No description provided for @exercisePrimary.
  ///
  /// In ro, this message translates to:
  /// **'Principal'**
  String get exercisePrimary;

  /// No description provided for @exerciseSecondary.
  ///
  /// In ro, this message translates to:
  /// **'Secundar'**
  String get exerciseSecondary;

  /// No description provided for @exerciseRest.
  ///
  /// In ro, this message translates to:
  /// **'pauză {seconds} s'**
  String exerciseRest(int seconds);

  /// No description provided for @exerciseMistakeLabel.
  ///
  /// In ro, this message translates to:
  /// **'Greșeală frecventă:'**
  String get exerciseMistakeLabel;

  /// No description provided for @exerciseStartSet.
  ///
  /// In ro, this message translates to:
  /// **'Începe seria'**
  String get exerciseStartSet;

  /// No description provided for @exerciseStepsLabel.
  ///
  /// In ro, this message translates to:
  /// **'Pașii'**
  String get exerciseStepsLabel;

  /// No description provided for @playerDoseCaptionHold.
  ///
  /// In ro, this message translates to:
  /// **'Serii × secunde'**
  String get playerDoseCaptionHold;

  /// No description provided for @playerSilhouetteDescription.
  ///
  /// In ro, this message translates to:
  /// **'Silueta cu mușchii lucrați evidențiați: {muscles}.'**
  String playerSilhouetteDescription(String muscles);

  /// No description provided for @playerClipDescription.
  ///
  /// In ro, this message translates to:
  /// **'Clip în buclă care arată mișcarea. Mușchii lucrați: {muscles}.'**
  String playerClipDescription(String muscles);

  /// No description provided for @positionStanding.
  ///
  /// In ro, this message translates to:
  /// **'în picioare'**
  String get positionStanding;

  /// No description provided for @positionSeated.
  ///
  /// In ro, this message translates to:
  /// **'așezat'**
  String get positionSeated;

  /// No description provided for @positionLying.
  ///
  /// In ro, this message translates to:
  /// **'culcat'**
  String get positionLying;

  /// No description provided for @positionFaceDown.
  ///
  /// In ro, this message translates to:
  /// **'pe burtă'**
  String get positionFaceDown;

  /// No description provided for @positionPlank.
  ///
  /// In ro, this message translates to:
  /// **'în sprijin'**
  String get positionPlank;

  /// No description provided for @positionSide.
  ///
  /// In ro, this message translates to:
  /// **'pe o parte'**
  String get positionSide;

  /// No description provided for @positionAllFours.
  ///
  /// In ro, this message translates to:
  /// **'în patru labe'**
  String get positionAllFours;

  /// No description provided for @positionKneeling.
  ///
  /// In ro, this message translates to:
  /// **'pe un genunchi'**
  String get positionKneeling;

  /// No description provided for @positionBenchSupported.
  ///
  /// In ro, this message translates to:
  /// **'sprijinit pe bancă'**
  String get positionBenchSupported;

  /// No description provided for @positionHandSupported.
  ///
  /// In ro, this message translates to:
  /// **'sprijinit pe o mână'**
  String get positionHandSupported;

  /// No description provided for @positionBentOver.
  ///
  /// In ro, this message translates to:
  /// **'aplecat'**
  String get positionBentOver;

  /// No description provided for @positionOnKnees.
  ///
  /// In ro, this message translates to:
  /// **'pe genunchi'**
  String get positionOnKnees;

  /// No description provided for @positionHanging.
  ///
  /// In ro, this message translates to:
  /// **'atârnat'**
  String get positionHanging;

  /// No description provided for @muscleShoulders.
  ///
  /// In ro, this message translates to:
  /// **'umeri (deltoid)'**
  String get muscleShoulders;

  /// No description provided for @muscleChest.
  ///
  /// In ro, this message translates to:
  /// **'piept'**
  String get muscleChest;

  /// No description provided for @muscleBiceps.
  ///
  /// In ro, this message translates to:
  /// **'biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In ro, this message translates to:
  /// **'triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleForearms.
  ///
  /// In ro, this message translates to:
  /// **'antebrațe'**
  String get muscleForearms;

  /// No description provided for @muscleAbs.
  ///
  /// In ro, this message translates to:
  /// **'abdomen'**
  String get muscleAbs;

  /// No description provided for @muscleUpperBack.
  ///
  /// In ro, this message translates to:
  /// **'spatele de sus'**
  String get muscleUpperBack;

  /// No description provided for @muscleLowerBack.
  ///
  /// In ro, this message translates to:
  /// **'zona lombară'**
  String get muscleLowerBack;

  /// No description provided for @muscleGlutes.
  ///
  /// In ro, this message translates to:
  /// **'fesieri'**
  String get muscleGlutes;

  /// No description provided for @muscleHips.
  ///
  /// In ro, this message translates to:
  /// **'șolduri'**
  String get muscleHips;

  /// No description provided for @muscleQuads.
  ///
  /// In ro, this message translates to:
  /// **'cvadriceps'**
  String get muscleQuads;

  /// No description provided for @muscleHamstrings.
  ///
  /// In ro, this message translates to:
  /// **'ischiogambieri'**
  String get muscleHamstrings;

  /// No description provided for @muscleCalves.
  ///
  /// In ro, this message translates to:
  /// **'gambe'**
  String get muscleCalves;

  /// No description provided for @cueExhaleOnPush.
  ///
  /// In ro, this message translates to:
  /// **'Expiră când\nîmpingi'**
  String get cueExhaleOnPush;

  /// No description provided for @cueControlDown.
  ///
  /// In ro, this message translates to:
  /// **'Coboară\ncontrolat'**
  String get cueControlDown;

  /// No description provided for @cueShoulderBladesBack.
  ///
  /// In ro, this message translates to:
  /// **'Strânge\nomoplații'**
  String get cueShoulderBladesBack;

  /// No description provided for @cueChestUp.
  ///
  /// In ro, this message translates to:
  /// **'Pieptul\nsus'**
  String get cueChestUp;

  /// No description provided for @cueBackStraight.
  ///
  /// In ro, this message translates to:
  /// **'Spatele\ndrept'**
  String get cueBackStraight;

  /// No description provided for @cueCoreTight.
  ///
  /// In ro, this message translates to:
  /// **'Abdomenul\nstrâns'**
  String get cueCoreTight;

  /// No description provided for @cueKneesOverToes.
  ///
  /// In ro, this message translates to:
  /// **'Genunchii spre\nvârfuri'**
  String get cueKneesOverToes;

  /// No description provided for @cueHipsBack.
  ///
  /// In ro, this message translates to:
  /// **'Șoldurile\nspre spate'**
  String get cueHipsBack;

  /// No description provided for @cueSqueezeGlutes.
  ///
  /// In ro, this message translates to:
  /// **'Strânge\nfesierii'**
  String get cueSqueezeGlutes;

  /// No description provided for @cueElbowsStill.
  ///
  /// In ro, this message translates to:
  /// **'Coatele\nnemișcate'**
  String get cueElbowsStill;

  /// No description provided for @cuePullElbows.
  ///
  /// In ro, this message translates to:
  /// **'Trage cu\ncoatele'**
  String get cuePullElbows;

  /// No description provided for @cueShouldersDown.
  ///
  /// In ro, this message translates to:
  /// **'Umerii\njos'**
  String get cueShouldersDown;

  /// No description provided for @cueBreatheSteady.
  ///
  /// In ro, this message translates to:
  /// **'Respiră\nconstant'**
  String get cueBreatheSteady;

  /// No description provided for @cueHipsLevel.
  ///
  /// In ro, this message translates to:
  /// **'Șoldurile\nîn linie'**
  String get cueHipsLevel;

  /// No description provided for @cueSlowAndSmooth.
  ///
  /// In ro, this message translates to:
  /// **'Lent și\nfluid'**
  String get cueSlowAndSmooth;

  /// No description provided for @cueHeelsDown.
  ///
  /// In ro, this message translates to:
  /// **'Călcâiele\npe sol'**
  String get cueHeelsDown;

  /// No description provided for @cuePauseAtTop.
  ///
  /// In ro, this message translates to:
  /// **'Pauză\nscurtă sus'**
  String get cuePauseAtTop;

  /// No description provided for @cueLowerBackDown.
  ///
  /// In ro, this message translates to:
  /// **'Zona lombară\nlipită de sol'**
  String get cueLowerBackDown;

  /// No description provided for @cueStretchNoPain.
  ///
  /// In ro, this message translates to:
  /// **'Întinde fără\ndurere'**
  String get cueStretchNoPain;

  /// No description provided for @guideMachineChestPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Reglează scaunul astfel încât mânerele să fie la nivelul pieptului.'**
  String get guideMachineChestPressStep1;

  /// No description provided for @guideMachineChestPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge mânerele înainte într-o secundă, fără să blochezi coatele.'**
  String get guideMachineChestPressStep2;

  /// No description provided for @guideMachineChestPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat în 2 secunde, până simți o întindere ușoară în piept.'**
  String get guideMachineChestPressStep3;

  /// No description provided for @guideMachineChestPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici umerii spre urechi. Ține-i jos, lipiți de spătar.'**
  String get guideMachineChestPressMistake;

  /// No description provided for @guideDumbbellBenchPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Culcă-te pe bancă, cu tălpile pe sol și ganterele deasupra pieptului.'**
  String get guideDumbbellBenchPressStep1;

  /// No description provided for @guideDumbbellBenchPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat până când coatele ajung puțin sub nivelul băncii.'**
  String get guideDumbbellBenchPressStep2;

  /// No description provided for @guideDumbbellBenchPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Împinge înapoi în sus, aducând ganterele ușor una spre alta.'**
  String get guideDumbbellBenchPressStep3;

  /// No description provided for @guideDumbbellBenchPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'depărtezi coatele la 90° de corp. Ține-le la aproximativ 45°.'**
  String get guideDumbbellBenchPressMistake;

  /// No description provided for @guideInclineDumbbellPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Reglează banca la 30–45° și sprijină bine spatele și capul.'**
  String get guideInclineDumbbellPressStep1;

  /// No description provided for @guideInclineDumbbellPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge ganterele în sus, deasupra umerilor, fără să le lovești.'**
  String get guideInclineDumbbellPressStep2;

  /// No description provided for @guideInclineDumbbellPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat până la nivelul pieptului de sus.'**
  String get guideInclineDumbbellPressStep3;

  /// No description provided for @guideInclineDumbbellPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici fesele de pe bancă. Ține-le lipite și tălpile pe sol.'**
  String get guideInclineDumbbellPressMistake;

  /// No description provided for @guideCableChestPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai cu spatele la aparat, cu un picior în față, și ține mânerele la piept.'**
  String get guideCableChestPressStep1;

  /// No description provided for @guideCableChestPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge înainte până aproape de brațe întinse, fără să blochezi coatele.'**
  String get guideCableChestPressStep2;

  /// No description provided for @guideCableChestPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat, cu mâinile la nivelul pieptului.'**
  String get guideCableChestPressStep3;

  /// No description provided for @guideCableChestPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'te apleci mult în față. Stai drept, cu abdomenul strâns.'**
  String get guideCableChestPressMistake;

  /// No description provided for @guideDumbbellFloorPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Culcă-te pe spate, cu genunchii îndoiți și ganterele deasupra pieptului.'**
  String get guideDumbbellFloorPressStep1;

  /// No description provided for @guideDumbbellFloorPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară până când brațele ating ușor solul.'**
  String get guideDumbbellFloorPressStep2;

  /// No description provided for @guideDumbbellFloorPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Împinge înapoi în sus, fără să blochezi coatele.'**
  String get guideDumbbellFloorPressStep3;

  /// No description provided for @guideDumbbellFloorPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași brațele să cadă pe sol. Coboară lent și atinge-l ușor.'**
  String get guideDumbbellFloorPressMistake;

  /// No description provided for @guidePushUpStep1.
  ///
  /// In ro, this message translates to:
  /// **'Sprijină mâinile puțin mai larg decât umerii; genunchii pot sta pe sol.'**
  String get guidePushUpStep1;

  /// No description provided for @guidePushUpStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară pieptul spre sol, cu corpul în linie dreaptă.'**
  String get guidePushUpStep2;

  /// No description provided for @guidePushUpStep3.
  ///
  /// In ro, this message translates to:
  /// **'Împinge înapoi în sus, expirând.'**
  String get guidePushUpStep3;

  /// No description provided for @guidePushUpMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași șoldurile să cadă. Strânge abdomenul și fesierii.'**
  String get guidePushUpMistake;

  /// No description provided for @guideCableFlyStep1.
  ///
  /// In ro, this message translates to:
  /// **'Prinde mânerele cu coatele ușor îndoite și fă un pas în față.'**
  String get guideCableFlyStep1;

  /// No description provided for @guideCableFlyStep2.
  ///
  /// In ro, this message translates to:
  /// **'Adu mâinile în fața pieptului, ca și cum ai îmbrățișa un copac.'**
  String get guideCableFlyStep2;

  /// No description provided for @guideCableFlyStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat, până simți o întindere ușoară în piept.'**
  String get guideCableFlyStep3;

  /// No description provided for @guideCableFlyMistake.
  ///
  /// In ro, this message translates to:
  /// **'îndoi și întinzi coatele. Păstrează-le la același unghi tot timpul.'**
  String get guideCableFlyMistake;

  /// No description provided for @guideMachineShoulderPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Reglează scaunul astfel încât mânerele să fie la nivelul umerilor.'**
  String get guideMachineShoulderPressStep1;

  /// No description provided for @guideMachineShoulderPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge în sus până aproape de brațe întinse.'**
  String get guideMachineShoulderPressStep2;

  /// No description provided for @guideMachineShoulderPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat până la nivelul urechilor.'**
  String get guideMachineShoulderPressStep3;

  /// No description provided for @guideMachineShoulderPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'te desprinzi de spătar și arcuiești spatele. Ține spatele lipit.'**
  String get guideMachineShoulderPressMistake;

  /// No description provided for @guideDumbbellShoulderPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Ține ganterele la nivelul urechilor, cu coatele sub încheieturi.'**
  String get guideDumbbellShoulderPressStep1;

  /// No description provided for @guideDumbbellShoulderPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge deasupra capului într-o secundă, până aproape de vertical.'**
  String get guideDumbbellShoulderPressStep2;

  /// No description provided for @guideDumbbellShoulderPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat în 2 secunde, până la 90° la cot.'**
  String get guideDumbbellShoulderPressStep3;

  /// No description provided for @guideDumbbellShoulderPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'arcuiești spatele. Strânge abdomenul.'**
  String get guideDumbbellShoulderPressMistake;

  /// No description provided for @guideDumbbellLateralRaiseStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai drept, cu ganterele lângă corp și coatele ușor îndoite.'**
  String get guideDumbbellLateralRaiseStep1;

  /// No description provided for @guideDumbbellLateralRaiseStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică brațele lateral până la nivelul umerilor.'**
  String get guideDumbbellLateralRaiseStep2;

  /// No description provided for @guideDumbbellLateralRaiseStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent, fără să lași ganterele să cadă.'**
  String get guideDumbbellLateralRaiseStep3;

  /// No description provided for @guideDumbbellLateralRaiseMistake.
  ///
  /// In ro, this message translates to:
  /// **'balansezi corpul ca să ridici greutatea. Alege gantere mai ușoare.'**
  String get guideDumbbellLateralRaiseMistake;

  /// No description provided for @guideSeatedCableRowStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai cu spatele drept, cu genunchii ușor îndoiți și brațele întinse în față.'**
  String get guideSeatedCableRowStep1;

  /// No description provided for @guideSeatedCableRowStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage mânerul spre abdomen, strângând omoplații.'**
  String get guideSeatedCableRowStep2;

  /// No description provided for @guideSeatedCableRowStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat până la brațe întinse, fără să te apleci în față.'**
  String get guideSeatedCableRowStep3;

  /// No description provided for @guideSeatedCableRowMistake.
  ///
  /// In ro, this message translates to:
  /// **'te lași pe spate ca să tragi. Mișcă doar brațele și omoplații.'**
  String get guideSeatedCableRowMistake;

  /// No description provided for @guideMachineRowStep1.
  ///
  /// In ro, this message translates to:
  /// **'Reglează pieptarul astfel încât să ajungi la mânere cu brațele întinse.'**
  String get guideMachineRowStep1;

  /// No description provided for @guideMachineRowStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage mânerele spre tine, ducând coatele pe lângă corp.'**
  String get guideMachineRowStep2;

  /// No description provided for @guideMachineRowStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat, lăsând omoplații să se depărteze.'**
  String get guideMachineRowStep3;

  /// No description provided for @guideMachineRowMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici umerii spre urechi. Ține-i jos în timp ce tragi.'**
  String get guideMachineRowMistake;

  /// Text schimbat (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Sprijină o mână pe bancă, pe un scaun stabil sau pe genunchi, cu spatele drept.'**
  String get guideOneArmDumbbellRowStep1;

  /// No description provided for @guideOneArmDumbbellRowStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage gantera spre șold, cu cotul aproape de corp.'**
  String get guideOneArmDumbbellRowStep2;

  /// No description provided for @guideOneArmDumbbellRowStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat până la braț întins. Schimbă brațul.'**
  String get guideOneArmDumbbellRowStep3;

  /// No description provided for @guideOneArmDumbbellRowMistake.
  ///
  /// In ro, this message translates to:
  /// **'rotești trunchiul ca să ridici gantera. Ține umerii paraleli cu solul.'**
  String get guideOneArmDumbbellRowMistake;

  /// No description provided for @guideBarbellRowStep1.
  ///
  /// In ro, this message translates to:
  /// **'Apleacă-te din șolduri, cu spatele drept și genunchii ușor îndoiți.'**
  String get guideBarbellRowStep1;

  /// No description provided for @guideBarbellRowStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage bara spre partea de jos a abdomenului.'**
  String get guideBarbellRowStep2;

  /// No description provided for @guideBarbellRowStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat până la brațe întinse.'**
  String get guideBarbellRowStep3;

  /// No description provided for @guideBarbellRowMistake.
  ///
  /// In ro, this message translates to:
  /// **'rotunjești spatele. Ține pieptul sus și alege o greutate mai mică.'**
  String get guideBarbellRowMistake;

  /// No description provided for @guideProneYRaiseStep1.
  ///
  /// In ro, this message translates to:
  /// **'Culcă-te pe burtă, cu brațele întinse în față, în formă de Y.'**
  String get guideProneYRaiseStep1;

  /// No description provided for @guideProneYRaiseStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică brațele de pe sol, strângând omoplații.'**
  String get guideProneYRaiseStep2;

  /// No description provided for @guideProneYRaiseStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent înapoi.'**
  String get guideProneYRaiseStep3;

  /// No description provided for @guideProneYRaiseMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici capul și arcuiești gâtul. Privește în jos, spre sol.'**
  String get guideProneYRaiseMistake;

  /// No description provided for @guideCableFacePullStep1.
  ///
  /// In ro, this message translates to:
  /// **'Prinde funia, cu scripetele reglat la nivelul feței.'**
  String get guideCableFacePullStep1;

  /// No description provided for @guideCableFacePullStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage funia spre față, depărtând mâinile și ținând coatele sus.'**
  String get guideCableFacePullStep2;

  /// No description provided for @guideCableFacePullStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat până la brațe întinse.'**
  String get guideCableFacePullStep3;

  /// No description provided for @guideCableFacePullMistake.
  ///
  /// In ro, this message translates to:
  /// **'te lași pe spate ca să tragi. Stai drept și mișcă doar brațele.'**
  String get guideCableFacePullMistake;

  /// No description provided for @guideMachineLatPulldownStep1.
  ///
  /// In ro, this message translates to:
  /// **'Fixează genunchii sub pernă și prinde bara puțin mai larg decât umerii.'**
  String get guideMachineLatPulldownStep1;

  /// No description provided for @guideMachineLatPulldownStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage bara spre partea de sus a pieptului, ducând coatele în jos.'**
  String get guideMachineLatPulldownStep2;

  /// No description provided for @guideMachineLatPulldownStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat până la brațe întinse.'**
  String get guideMachineLatPulldownStep3;

  /// No description provided for @guideMachineLatPulldownMistake.
  ///
  /// In ro, this message translates to:
  /// **'tragi bara la ceafă. Trage-o mereu prin fața capului.'**
  String get guideMachineLatPulldownMistake;

  /// No description provided for @guideCableLatPulldownStep1.
  ///
  /// In ro, this message translates to:
  /// **'Așază-te sub scripetele de sus și prinde bara puțin mai larg decât umerii.'**
  String get guideCableLatPulldownStep1;

  /// No description provided for @guideCableLatPulldownStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage bara spre partea de sus a pieptului, cu pieptul sus.'**
  String get guideCableLatPulldownStep2;

  /// No description provided for @guideCableLatPulldownStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat, lăsând brațele să se întindă.'**
  String get guideCableLatPulldownStep3;

  /// No description provided for @guideCableLatPulldownMistake.
  ///
  /// In ro, this message translates to:
  /// **'te lași mult pe spate. Înclină-te doar puțin.'**
  String get guideCableLatPulldownMistake;

  /// No description provided for @guideLegPressStep1.
  ///
  /// In ro, this message translates to:
  /// **'Pune tălpile pe platformă la lățimea umerilor, cu spatele lipit de spătar.'**
  String get guideLegPressStep1;

  /// No description provided for @guideLegPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge platforma până aproape de picioare întinse, fără să blochezi genunchii.'**
  String get guideLegPressStep2;

  /// No description provided for @guideLegPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat cât poți fără să ridici fesele de pe scaun.'**
  String get guideLegPressStep3;

  /// No description provided for @guideLegPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași genunchii să cadă spre interior. Ține-i în direcția vârfurilor.'**
  String get guideLegPressMistake;

  /// No description provided for @guideGobletSquatStep1.
  ///
  /// In ro, this message translates to:
  /// **'Ține o ganteră vertical la piept, cu tălpile puțin mai larg decât umerii.'**
  String get guideGobletSquatStep1;

  /// No description provided for @guideGobletSquatStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară ca și cum te-ai așeza, cu pieptul sus.'**
  String get guideGobletSquatStep2;

  /// No description provided for @guideGobletSquatStep3.
  ///
  /// In ro, this message translates to:
  /// **'Ridică-te împingând prin toată talpa.'**
  String get guideGobletSquatStep3;

  /// No description provided for @guideGobletSquatMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici călcâiele de pe sol. Ține greutatea pe toată talpa.'**
  String get guideGobletSquatMistake;

  /// No description provided for @guideChairSquatStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai în fața unui scaun stabil, cu tălpile la lățimea umerilor.'**
  String get guideChairSquatStep1;

  /// No description provided for @guideChairSquatStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat până atingi ușor scaunul cu fesele.'**
  String get guideChairSquatStep2;

  /// No description provided for @guideChairSquatStep3.
  ///
  /// In ro, this message translates to:
  /// **'Ridică-te fără să te împingi cu mâinile.'**
  String get guideChairSquatStep3;

  /// No description provided for @guideChairSquatMistake.
  ///
  /// In ro, this message translates to:
  /// **'te lași să cazi pe scaun. Coboară lent, până doar atingi scaunul.'**
  String get guideChairSquatMistake;

  /// No description provided for @guideDumbbellLungeStep1.
  ///
  /// In ro, this message translates to:
  /// **'Ține câte o ganteră în fiecare mână și fă un pas mare în față.'**
  String get guideDumbbellLungeStep1;

  /// No description provided for @guideDumbbellLungeStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară până când ambii genunchi sunt îndoiți la aproximativ 90°.'**
  String get guideDumbbellLungeStep2;

  /// No description provided for @guideDumbbellLungeStep3.
  ///
  /// In ro, this message translates to:
  /// **'Împinge prin piciorul din față și revino. Schimbă piciorul.'**
  String get guideDumbbellLungeStep3;

  /// No description provided for @guideDumbbellLungeMistake.
  ///
  /// In ro, this message translates to:
  /// **'genunchiul din față trece mult peste vârf. Fă un pas mai lung.'**
  String get guideDumbbellLungeMistake;

  /// No description provided for @guideBodyweightLungeStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai drept, cu mâinile pe șolduri, și fă un pas mare în față.'**
  String get guideBodyweightLungeStep1;

  /// No description provided for @guideBodyweightLungeStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară până când genunchiul din spate se apropie de sol.'**
  String get guideBodyweightLungeStep2;

  /// No description provided for @guideBodyweightLungeStep3.
  ///
  /// In ro, this message translates to:
  /// **'Împinge prin piciorul din față și revino. Schimbă piciorul.'**
  String get guideBodyweightLungeStep3;

  /// No description provided for @guideBodyweightLungeMistake.
  ///
  /// In ro, this message translates to:
  /// **'te apleci în față. Ține trunchiul drept.'**
  String get guideBodyweightLungeMistake;

  /// No description provided for @guideLegExtensionStep1.
  ///
  /// In ro, this message translates to:
  /// **'Reglează aparatul astfel încât perna să stea pe glezne.'**
  String get guideLegExtensionStep1;

  /// No description provided for @guideLegExtensionStep2.
  ///
  /// In ro, this message translates to:
  /// **'Întinde picioarele într-o secundă, până aproape de drept.'**
  String get guideLegExtensionStep2;

  /// No description provided for @guideLegExtensionStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat în 2 secunde.'**
  String get guideLegExtensionStep3;

  /// No description provided for @guideLegExtensionMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici greutatea cu elan. Mișcă-te lent, cu o pauză scurtă sus.'**
  String get guideLegExtensionMistake;

  /// No description provided for @guideLegCurlStep1.
  ///
  /// In ro, this message translates to:
  /// **'Reglează aparatul astfel încât perna să stea puțin deasupra călcâielor.'**
  String get guideLegCurlStep1;

  /// No description provided for @guideLegCurlStep2.
  ///
  /// In ro, this message translates to:
  /// **'Îndoaie genunchii, trăgând perna spre fese.'**
  String get guideLegCurlStep2;

  /// No description provided for @guideLegCurlStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat până aproape de picioare întinse.'**
  String get guideLegCurlStep3;

  /// No description provided for @guideLegCurlMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici șoldurile de pe aparat. Ține-le lipite de pernă.'**
  String get guideLegCurlMistake;

  /// No description provided for @guideDumbbellRomanianDeadliftStep1.
  ///
  /// In ro, this message translates to:
  /// **'Ține ganterele în fața coapselor, cu genunchii ușor îndoiți.'**
  String get guideDumbbellRomanianDeadliftStep1;

  /// No description provided for @guideDumbbellRomanianDeadliftStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge șoldurile spre spate și coboară ganterele pe lângă picioare, cu spatele drept.'**
  String get guideDumbbellRomanianDeadliftStep2;

  /// No description provided for @guideDumbbellRomanianDeadliftStep3.
  ///
  /// In ro, this message translates to:
  /// **'Ridică-te strângând fesierii, până ești drept.'**
  String get guideDumbbellRomanianDeadliftStep3;

  /// No description provided for @guideDumbbellRomanianDeadliftMistake.
  ///
  /// In ro, this message translates to:
  /// **'rotunjești spatele ca să cobori mai jos. Coboară doar cât îți rămâne spatele drept.'**
  String get guideDumbbellRomanianDeadliftMistake;

  /// No description provided for @guideBarbellRomanianDeadliftStep1.
  ///
  /// In ro, this message translates to:
  /// **'Ține bara în fața coapselor, cu mâinile la lățimea umerilor.'**
  String get guideBarbellRomanianDeadliftStep1;

  /// No description provided for @guideBarbellRomanianDeadliftStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge șoldurile spre spate și coboară bara pe lângă picioare, cu spatele drept.'**
  String get guideBarbellRomanianDeadliftStep2;

  /// No description provided for @guideBarbellRomanianDeadliftStep3.
  ///
  /// In ro, this message translates to:
  /// **'Ridică-te strângând fesierii, până ești drept.'**
  String get guideBarbellRomanianDeadliftStep3;

  /// No description provided for @guideBarbellRomanianDeadliftMistake.
  ///
  /// In ro, this message translates to:
  /// **'îndepărtezi bara de picioare. Ține-o aproape de corp tot timpul.'**
  String get guideBarbellRomanianDeadliftMistake;

  /// No description provided for @guideGluteBridgeStep1.
  ///
  /// In ro, this message translates to:
  /// **'Culcă-te pe spate, cu genunchii îndoiți și tălpile pe sol.'**
  String get guideGluteBridgeStep1;

  /// No description provided for @guideGluteBridgeStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică șoldurile strângând fesierii, până corpul e în linie de la umeri la genunchi.'**
  String get guideGluteBridgeStep2;

  /// No description provided for @guideGluteBridgeStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent înapoi.'**
  String get guideGluteBridgeStep3;

  /// No description provided for @guideGluteBridgeMistake.
  ///
  /// In ro, this message translates to:
  /// **'arcuiești zona lombară sus. Oprește-te când corpul e în linie.'**
  String get guideGluteBridgeMistake;

  /// No description provided for @guideCalfRaiseStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai drept, cu tălpile la lățimea șoldurilor; te poți sprijini de un perete.'**
  String get guideCalfRaiseStep1;

  /// No description provided for @guideCalfRaiseStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică-te pe vârfuri cât de sus poți.'**
  String get guideCalfRaiseStep2;

  /// No description provided for @guideCalfRaiseStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent călcâiele înapoi.'**
  String get guideCalfRaiseStep3;

  /// No description provided for @guideCalfRaiseMistake.
  ///
  /// In ro, this message translates to:
  /// **'sari în loc să te ridici. Mișcă-te lent, cu o pauză scurtă sus.'**
  String get guideCalfRaiseMistake;

  /// No description provided for @guideCableTricepsPushdownStep1.
  ///
  /// In ro, this message translates to:
  /// **'Prinde mânerul cu coatele lângă corp.'**
  String get guideCableTricepsPushdownStep1;

  /// No description provided for @guideCableTricepsPushdownStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge în jos până la brațe întinse.'**
  String get guideCableTricepsPushdownStep2;

  /// No description provided for @guideCableTricepsPushdownStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat, fără să miști coatele.'**
  String get guideCableTricepsPushdownStep3;

  /// No description provided for @guideCableTricepsPushdownMistake.
  ///
  /// In ro, this message translates to:
  /// **'îți duci coatele în față. Ține-le lipite de corp.'**
  String get guideCableTricepsPushdownMistake;

  /// Text schimbat (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Sprijină o mână pe bancă, pe un scaun stabil sau pe genunchi și ține brațul cu gantera lipit de corp, cu cotul îndoit.'**
  String get guideDumbbellKickbackStep1;

  /// No description provided for @guideDumbbellKickbackStep2.
  ///
  /// In ro, this message translates to:
  /// **'Întinde brațul spre spate, până e drept.'**
  String get guideDumbbellKickbackStep2;

  /// No description provided for @guideDumbbellKickbackStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino lent, mișcând doar antebrațul. Schimbă brațul.'**
  String get guideDumbbellKickbackStep3;

  /// No description provided for @guideDumbbellKickbackMistake.
  ///
  /// In ro, this message translates to:
  /// **'balansezi brațul. Ține partea de sus a brațului nemișcată.'**
  String get guideDumbbellKickbackMistake;

  /// No description provided for @guideDumbbellCurlStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai drept, cu ganterele lângă corp și palmele spre înainte.'**
  String get guideDumbbellCurlStep1;

  /// No description provided for @guideDumbbellCurlStep2.
  ///
  /// In ro, this message translates to:
  /// **'Îndoaie coatele și ridică ganterele spre umeri.'**
  String get guideDumbbellCurlStep2;

  /// No description provided for @guideDumbbellCurlStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent până la brațe întinse.'**
  String get guideDumbbellCurlStep3;

  /// No description provided for @guideDumbbellCurlMistake.
  ///
  /// In ro, this message translates to:
  /// **'balansezi corpul ca să ridici. Ține coatele lângă corp.'**
  String get guideDumbbellCurlMistake;

  /// No description provided for @guideCableCurlStep1.
  ///
  /// In ro, this message translates to:
  /// **'Prinde bara de la scripetele de jos, cu palmele în sus.'**
  String get guideCableCurlStep1;

  /// No description provided for @guideCableCurlStep2.
  ///
  /// In ro, this message translates to:
  /// **'Îndoaie coatele și adu bara spre piept.'**
  String get guideCableCurlStep2;

  /// No description provided for @guideCableCurlStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent, fără să miști coatele.'**
  String get guideCableCurlStep3;

  /// No description provided for @guideCableCurlMistake.
  ///
  /// In ro, this message translates to:
  /// **'îți duci coatele în față. Ține-le lângă corp.'**
  String get guideCableCurlMistake;

  /// Text schimbat (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Prinde bara la lățimea umerilor, cu palmele în sus; la bara EZ, pe porțiunile înclinate.'**
  String get guideBarbellCurlStep1;

  /// No description provided for @guideBarbellCurlStep2.
  ///
  /// In ro, this message translates to:
  /// **'Îndoaie coatele și ridică bara spre piept.'**
  String get guideBarbellCurlStep2;

  /// No description provided for @guideBarbellCurlStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent până la brațe întinse.'**
  String get guideBarbellCurlStep3;

  /// No description provided for @guideBarbellCurlMistake.
  ///
  /// In ro, this message translates to:
  /// **'te lași pe spate ca să ridici. Stai drept și alege o greutate mai mică.'**
  String get guideBarbellCurlMistake;

  /// No description provided for @guidePlankStep1.
  ///
  /// In ro, this message translates to:
  /// **'Sprijină antebrațele pe sol, cu coatele sub umeri.'**
  String get guidePlankStep1;

  /// No description provided for @guidePlankStep2.
  ///
  /// In ro, this message translates to:
  /// **'Întinde picioarele și ține corpul în linie dreaptă de la cap la călcâie.'**
  String get guidePlankStep2;

  /// No description provided for @guidePlankStep3.
  ///
  /// In ro, this message translates to:
  /// **'Respiră constant; oprește-te când nu mai poți păstra poziția.'**
  String get guidePlankStep3;

  /// No description provided for @guidePlankMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași șoldurile să cadă. Strânge abdomenul și fesierii.'**
  String get guidePlankMistake;

  /// No description provided for @guideDeadBugStep1.
  ///
  /// In ro, this message translates to:
  /// **'Culcă-te pe spate, cu brațele în sus și genunchii îndoiți la 90°.'**
  String get guideDeadBugStep1;

  /// No description provided for @guideDeadBugStep2.
  ///
  /// In ro, this message translates to:
  /// **'Întinde încet un braț și piciorul opus spre sol.'**
  String get guideDeadBugStep2;

  /// No description provided for @guideDeadBugStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino și schimbă partea.'**
  String get guideDeadBugStep3;

  /// No description provided for @guideDeadBugMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici zona lombară de pe sol. Ține-o lipită tot timpul.'**
  String get guideDeadBugMistake;

  /// No description provided for @guideSidePlankStep1.
  ///
  /// In ro, this message translates to:
  /// **'Culcă-te pe o parte, sprijinit pe antebraț, cu cotul sub umăr.'**
  String get guideSidePlankStep1;

  /// No description provided for @guideSidePlankStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică șoldurile până corpul e în linie dreaptă.'**
  String get guideSidePlankStep2;

  /// No description provided for @guideSidePlankStep3.
  ///
  /// In ro, this message translates to:
  /// **'Menține poziția, apoi schimbă partea.'**
  String get guideSidePlankStep3;

  /// No description provided for @guideSidePlankMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași șoldul să coboare. Împinge-l ușor în sus.'**
  String get guideSidePlankMistake;

  /// No description provided for @guideCatCowStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai în patru labe, cu mâinile sub umeri și genunchii sub șolduri.'**
  String get guideCatCowStep1;

  /// No description provided for @guideCatCowStep2.
  ///
  /// In ro, this message translates to:
  /// **'Rotunjește spatele spre tavan, expirând.'**
  String get guideCatCowStep2;

  /// No description provided for @guideCatCowStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară abdomenul și ridică privirea, inspirând.'**
  String get guideCatCowStep3;

  /// No description provided for @guideCatCowMistake.
  ///
  /// In ro, this message translates to:
  /// **'te grăbești. Mișcă-te lent, în ritmul respirației.'**
  String get guideCatCowMistake;

  /// No description provided for @guideHipFlexorStretchStep1.
  ///
  /// In ro, this message translates to:
  /// **'Așază-te pe un genunchi, cu celălalt picior în față.'**
  String get guideHipFlexorStretchStep1;

  /// No description provided for @guideHipFlexorStretchStep2.
  ///
  /// In ro, this message translates to:
  /// **'Împinge ușor șoldurile înainte, până simți o întindere în fața coapsei din spate.'**
  String get guideHipFlexorStretchStep2;

  /// No description provided for @guideHipFlexorStretchStep3.
  ///
  /// In ro, this message translates to:
  /// **'Menține poziția și respiră, apoi schimbă piciorul.'**
  String get guideHipFlexorStretchStep3;

  /// No description provided for @guideHipFlexorStretchMistake.
  ///
  /// In ro, this message translates to:
  /// **'arcuiești zona lombară. Strânge fesierul piciorului din spate.'**
  String get guideHipFlexorStretchMistake;

  /// No description provided for @guideThoracicRotationStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai în patru labe și pune o mână la ceafă.'**
  String get guideThoracicRotationStep1;

  /// No description provided for @guideThoracicRotationStep2.
  ///
  /// In ro, this message translates to:
  /// **'Rotește cotul spre tavan, urmărindu-l cu privirea.'**
  String get guideThoracicRotationStep2;

  /// No description provided for @guideThoracicRotationStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino lent, apoi schimbă partea.'**
  String get guideThoracicRotationStep3;

  /// No description provided for @guideThoracicRotationMistake.
  ///
  /// In ro, this message translates to:
  /// **'miști șoldurile odată cu umerii. Ține șoldurile nemișcate.'**
  String get guideThoracicRotationMistake;

  /// No description provided for @guideHamstringStretchStep1.
  ///
  /// In ro, this message translates to:
  /// **'Stai pe sol, cu un picior întins și celălalt îndoit.'**
  String get guideHamstringStretchStep1;

  /// No description provided for @guideHamstringStretchStep2.
  ///
  /// In ro, this message translates to:
  /// **'Apleacă-te din șolduri spre piciorul întins, cu spatele drept.'**
  String get guideHamstringStretchStep2;

  /// No description provided for @guideHamstringStretchStep3.
  ///
  /// In ro, this message translates to:
  /// **'Menține poziția fără să forțezi, apoi schimbă piciorul.'**
  String get guideHamstringStretchStep3;

  /// No description provided for @guideHamstringStretchMistake.
  ///
  /// In ro, this message translates to:
  /// **'rotunjești spatele ca să ajungi la vârf. Apleacă-te doar cât rămâne spatele drept.'**
  String get guideHamstringStretchMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Întins pe bancă, cu ochii sub bară și tălpile pe sol, prinde bara puțin mai larg decât umerii.'**
  String get guideBarbellBenchPressStep1;

  /// No description provided for @guideBarbellBenchPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară bara controlat până atinge ușor pieptul, cu coatele puțin spre corp.'**
  String get guideBarbellBenchPressStep2;

  /// Recomandarea cu cineva alături e nouă (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Împinge bara în sus, expirând, până la brațe întinse. La greutăți mari, lucrează cu cineva lângă tine.'**
  String get guideBarbellBenchPressStep3;

  /// No description provided for @guideBarbellBenchPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași coatele să plece lateral, în linie cu umerii. Ține-le puțin spre corp.'**
  String get guideBarbellBenchPressMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Ține bara pe umeri, cu mâinile puțin mai larg decât umerii și picioarele la lățimea șoldurilor.'**
  String get guideBarbellOverheadPressStep1;

  /// No description provided for @guideBarbellOverheadPressStep2.
  ///
  /// In ro, this message translates to:
  /// **'Strânge abdomenul și fesierii, apoi împinge bara drept în sus, ducând capul puțin înapoi.'**
  String get guideBarbellOverheadPressStep2;

  /// No description provided for @guideBarbellOverheadPressStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară bara controlat înapoi pe umeri.'**
  String get guideBarbellOverheadPressStep3;

  /// No description provided for @guideBarbellOverheadPressMistake.
  ///
  /// In ro, this message translates to:
  /// **'te arcuiești pe spate ca să împingi. Strânge abdomenul și fesierii.'**
  String get guideBarbellOverheadPressMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Îngenunchează în fața scripetelui de sus și prinde mânerele cu brațele întinse.'**
  String get guideCableKneelingPulldownStep1;

  /// No description provided for @guideCableKneelingPulldownStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage coatele în jos, spre coaste, cu pieptul sus.'**
  String get guideCableKneelingPulldownStep2;

  /// No description provided for @guideCableKneelingPulldownStep3.
  ///
  /// In ro, this message translates to:
  /// **'Lasă mânerele să urce controlat până la brațe întinse.'**
  String get guideCableKneelingPulldownStep3;

  /// No description provided for @guideCableKneelingPulldownMistake.
  ///
  /// In ro, this message translates to:
  /// **'tragi cu tot corpul, lăsându-te pe spate. Ține trunchiul nemișcat.'**
  String get guideCableKneelingPulldownMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Prinde banda de bară și pune un genunchi sau o talpă în ea; apucă bara puțin mai larg decât umerii.'**
  String get guideBandAssistedPullUpStep1;

  /// No description provided for @guideBandAssistedPullUpStep2.
  ///
  /// In ro, this message translates to:
  /// **'Trage coatele în jos până ajunge bărbia deasupra barei.'**
  String get guideBandAssistedPullUpStep2;

  /// No description provided for @guideBandAssistedPullUpStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent până la brațe întinse.'**
  String get guideBandAssistedPullUpStep3;

  /// No description provided for @guideBandAssistedPullUpMistake.
  ///
  /// In ro, this message translates to:
  /// **'te balansezi ca să urci. Pornește fiecare repetare din brațe întinse, fără elan.'**
  String get guideBandAssistedPullUpMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Așază bara pe spatele umerilor, ieși din suport și pune picioarele la lățimea umerilor.'**
  String get guideBarbellBackSquatStep1;

  /// No description provided for @guideBarbellBackSquatStep2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară ca și cum te-ai așeza, cu pieptul sus și genunchii în direcția vârfurilor.'**
  String get guideBarbellBackSquatStep2;

  /// No description provided for @guideBarbellBackSquatStep3.
  ///
  /// In ro, this message translates to:
  /// **'Ridică-te împingând în tălpi, până ești drept.'**
  String get guideBarbellBackSquatStep3;

  /// No description provided for @guideBarbellBackSquatMistake.
  ///
  /// In ro, this message translates to:
  /// **'ți se rotunjește spatele jos. Coboară doar cât rămâne spatele drept.'**
  String get guideBarbellBackSquatMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Sprijină partea de sus a spatelui de marginea băncii, cu bara peste șolduri și tălpile pe sol.'**
  String get guideBarbellHipThrustStep1;

  /// No description provided for @guideBarbellHipThrustStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică șoldurile strângând fesierii, până corpul e drept de la umeri la genunchi.'**
  String get guideBarbellHipThrustStep2;

  /// No description provided for @guideBarbellHipThrustStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat.'**
  String get guideBarbellHipThrustStep3;

  /// No description provided for @guideBarbellHipThrustMistake.
  ///
  /// In ro, this message translates to:
  /// **'te arcuiești din spate sus. Privește în față și ridică din fesieri.'**
  String get guideBarbellHipThrustMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Fixează gleznele sub suport, cu marginea pernei puțin sub șolduri.'**
  String get guideBackExtension45Step1;

  /// No description provided for @guideBackExtension45Step2.
  ///
  /// In ro, this message translates to:
  /// **'Coboară trunchiul din șolduri, cu spatele drept.'**
  String get guideBackExtension45Step2;

  /// No description provided for @guideBackExtension45Step3.
  ///
  /// In ro, this message translates to:
  /// **'Ridică-te strângând fesierii, până corpul e în linie dreaptă.'**
  String get guideBackExtension45Step3;

  /// No description provided for @guideBackExtension45Mistake.
  ///
  /// In ro, this message translates to:
  /// **'urci peste linia corpului, arcuind spatele. Oprește-te când ești drept.'**
  String get guideBackExtension45Mistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Stai pe bancă, cu gleznele sub rola de jos a atașamentului.'**
  String get guideLegExtensionBenchStep1;

  /// No description provided for @guideLegExtensionBenchStep2.
  ///
  /// In ro, this message translates to:
  /// **'Întinde picioarele până sunt drepte, cu o scurtă pauză sus.'**
  String get guideLegExtensionBenchStep2;

  /// No description provided for @guideLegExtensionBenchStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară controlat.'**
  String get guideLegExtensionBenchStep3;

  /// No description provided for @guideLegExtensionBenchMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași greutatea să cadă. Coboară lent, în 2 secunde.'**
  String get guideLegExtensionBenchMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Culcă-te cu fața în jos pe bancă, cu rola deasupra călcâielor.'**
  String get guideLegCurlBenchLyingStep1;

  /// No description provided for @guideLegCurlBenchLyingStep2.
  ///
  /// In ro, this message translates to:
  /// **'Îndoaie genunchii și adu rola spre fesieri, cu șoldurile lipite de bancă.'**
  String get guideLegCurlBenchLyingStep2;

  /// No description provided for @guideLegCurlBenchLyingStep3.
  ///
  /// In ro, this message translates to:
  /// **'Întinde picioarele controlat.'**
  String get guideLegCurlBenchLyingStep3;

  /// No description provided for @guideLegCurlBenchLyingMistake.
  ///
  /// In ro, this message translates to:
  /// **'îți ridici șoldurile de pe bancă. Ține-le lipite și folosește o greutate mai mică.'**
  String get guideLegCurlBenchLyingMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Prinde manșeta de gleznă la cablul de jos și ține-te de cadru cu mâinile.'**
  String get guideCableGluteKickbackStep1;

  /// No description provided for @guideCableGluteKickbackStep2.
  ///
  /// In ro, this message translates to:
  /// **'Du piciorul în spate strângând fesierul, cu spatele drept.'**
  String get guideCableGluteKickbackStep2;

  /// No description provided for @guideCableGluteKickbackStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino controlat, apoi schimbă piciorul.'**
  String get guideCableGluteKickbackStep3;

  /// No description provided for @guideCableGluteKickbackMistake.
  ///
  /// In ro, this message translates to:
  /// **'arcuiești spatele ca să duci piciorul mai sus. Mișcă doar din șold.'**
  String get guideCableGluteKickbackMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Întins pe bancă, ține bara EZ deasupra pieptului, cu brațele întinse.'**
  String get guideEzBarSkullCrusherStep1;

  /// No description provided for @guideEzBarSkullCrusherStep2.
  ///
  /// In ro, this message translates to:
  /// **'Îndoaie doar coatele și coboară bara spre frunte.'**
  String get guideEzBarSkullCrusherStep2;

  /// No description provided for @guideEzBarSkullCrusherStep3.
  ///
  /// In ro, this message translates to:
  /// **'Întinde brațele la loc, cu coatele nemișcate.'**
  String get guideEzBarSkullCrusherStep3;

  /// No description provided for @guideEzBarSkullCrusherMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași coatele să se depărteze. Ține-le îndreptate în sus, la lățimea umerilor.'**
  String get guideEzBarSkullCrusherMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Îngenunchează în fața scripetelui de sus și ține funia lângă cap.'**
  String get guideCableKneelingCrunchStep1;

  /// No description provided for @guideCableKneelingCrunchStep2.
  ///
  /// In ro, this message translates to:
  /// **'Rulează trunchiul în jos, adunând coastele spre bazin.'**
  String get guideCableKneelingCrunchStep2;

  /// No description provided for @guideCableKneelingCrunchStep3.
  ///
  /// In ro, this message translates to:
  /// **'Revino lent, fără să lași greutatea să te tragă.'**
  String get guideCableKneelingCrunchStep3;

  /// No description provided for @guideCableKneelingCrunchMistake.
  ///
  /// In ro, this message translates to:
  /// **'tragi cu brațele și te lași pe călcâie. Ține mâinile lângă cap și îndoaie doar spatele.'**
  String get guideCableKneelingCrunchMistake;

  /// Pasul 14E: ghid nou, de verificat de un antrenor înainte de lansare (TODO).
  ///
  /// In ro, this message translates to:
  /// **'Îngenunchează și prinde roata sub umeri.'**
  String get guideAbWheelRolloutKneelingStep1;

  /// No description provided for @guideAbWheelRolloutKneelingStep2.
  ///
  /// In ro, this message translates to:
  /// **'Rulează roata în față doar cât poți ține spatele drept și abdomenul strâns.'**
  String get guideAbWheelRolloutKneelingStep2;

  /// No description provided for @guideAbWheelRolloutKneelingStep3.
  ///
  /// In ro, this message translates to:
  /// **'Trage roata înapoi spre genunchi, din abdomen.'**
  String get guideAbWheelRolloutKneelingStep3;

  /// No description provided for @guideAbWheelRolloutKneelingMistake.
  ///
  /// In ro, this message translates to:
  /// **'ți se lasă spatele jos spre sol. Mergi mai puțin în față.'**
  String get guideAbWheelRolloutKneelingMistake;

  /// Ghid nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Alege un unghi mic al băncii, fixează-ți picioarele sub role și întinde-te pe spate, cu mâinile pe piept.'**
  String get guideDeclineBenchCrunchStep1;

  /// No description provided for @guideDeclineBenchCrunchStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică umerii și partea de sus a spatelui, expirând, ca și cum ai aduna coastele spre bazin.'**
  String get guideDeclineBenchCrunchStep2;

  /// No description provided for @guideDeclineBenchCrunchStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară lent, până când omoplații ating banca; după ultima repetare, ridică-te încet.'**
  String get guideDeclineBenchCrunchStep3;

  /// No description provided for @guideDeclineBenchCrunchMistake.
  ///
  /// In ro, this message translates to:
  /// **'te tragi cu mâinile de ceafă sau te ridici cu avânt. Ține mâinile pe piept și mișcă-te lent.'**
  String get guideDeclineBenchCrunchMistake;

  /// Ghid nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Alege un unghi mic al băncii, întinde-te pe spate cu capul spre capătul înalt și ține-te de role.'**
  String get guideDeclineBenchKneeRaiseStep1;

  /// No description provided for @guideDeclineBenchKneeRaiseStep2.
  ///
  /// In ro, this message translates to:
  /// **'Adu genunchii spre piept, expirând, până când bazinul se desprinde puțin de bancă.'**
  String get guideDeclineBenchKneeRaiseStep2;

  /// No description provided for @guideDeclineBenchKneeRaiseStep3.
  ///
  /// In ro, this message translates to:
  /// **'Coboară picioarele lent, doar cât poți ține zona lombară lipită de bancă.'**
  String get guideDeclineBenchKneeRaiseStep3;

  /// No description provided for @guideDeclineBenchKneeRaiseMistake.
  ///
  /// In ro, this message translates to:
  /// **'lași picioarele să cadă și arcuiești spatele. Coboară-le mai puțin și mai lent.'**
  String get guideDeclineBenchKneeRaiseMistake;

  /// No description provided for @workoutClose.
  ///
  /// In ro, this message translates to:
  /// **'Închide antrenamentul'**
  String get workoutClose;

  /// No description provided for @workoutProgress.
  ///
  /// In ro, this message translates to:
  /// **'{session} · exercițiul {index} din {total}'**
  String workoutProgress(String session, int index, int total);

  /// No description provided for @workoutWarmupProgress.
  ///
  /// In ro, this message translates to:
  /// **'{session} · încălzire'**
  String workoutWarmupProgress(String session);

  /// No description provided for @workoutElapsedLabel.
  ///
  /// In ro, this message translates to:
  /// **'Durata antrenamentului: {time}'**
  String workoutElapsedLabel(String time);

  /// No description provided for @workoutSetOf.
  ///
  /// In ro, this message translates to:
  /// **'Seria {set} din {total}'**
  String workoutSetOf(int set, int total);

  /// No description provided for @workoutTestSet.
  ///
  /// In ro, this message translates to:
  /// **'Set de test'**
  String get workoutTestSet;

  /// No description provided for @workoutExerciseDone.
  ///
  /// In ro, this message translates to:
  /// **'Exercițiu terminat'**
  String get workoutExerciseDone;

  /// No description provided for @workoutWeightPerHand.
  ///
  /// In ro, this message translates to:
  /// **'Greutate pe mână'**
  String get workoutWeightPerHand;

  /// No description provided for @workoutSecondsLabel.
  ///
  /// In ro, this message translates to:
  /// **'Secunde'**
  String get workoutSecondsLabel;

  /// No description provided for @secondsDecrease.
  ///
  /// In ro, this message translates to:
  /// **'Mai puține secunde'**
  String get secondsDecrease;

  /// No description provided for @secondsIncrease.
  ///
  /// In ro, this message translates to:
  /// **'Mai multe secunde'**
  String get secondsIncrease;

  /// No description provided for @workoutSetRow.
  ///
  /// In ro, this message translates to:
  /// **'Seria {set}'**
  String workoutSetRow(int set);

  /// No description provided for @workoutSetRepsWeight.
  ///
  /// In ro, this message translates to:
  /// **'{reps} × {kg} kg'**
  String workoutSetRepsWeight(int reps, double kg);

  /// No description provided for @workoutSetStateDone.
  ///
  /// In ro, this message translates to:
  /// **'{set}, făcută: {value}'**
  String workoutSetStateDone(String set, String value);

  /// No description provided for @workoutSetStateCurrent.
  ///
  /// In ro, this message translates to:
  /// **'{set}, acum: {value}'**
  String workoutSetStateCurrent(String set, String value);

  /// No description provided for @workoutSetStateNext.
  ///
  /// In ro, this message translates to:
  /// **'{set}, urmează: {value}'**
  String workoutSetStateNext(String set, String value);

  /// No description provided for @workoutHintIncrease.
  ///
  /// In ro, this message translates to:
  /// **'Data trecută: {last}. Azi urcăm la {target}.'**
  String workoutHintIncrease(String last, String target);

  /// No description provided for @workoutHintKeep.
  ///
  /// In ro, this message translates to:
  /// **'Data trecută: {last}. Azi rămânem la {target}.'**
  String workoutHintKeep(String last, String target);

  /// No description provided for @workoutHintFirst.
  ///
  /// In ro, this message translates to:
  /// **'Prima dată: învață mișcarea, fără grabă.'**
  String get workoutHintFirst;

  /// No description provided for @workoutWarmupSet.
  ///
  /// In ro, this message translates to:
  /// **'Serie de încălzire'**
  String get workoutWarmupSet;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Serie ușoară, înainte de {work}. Nu se numără la serii și recorduri.'**
  String workoutHintWarmupSet(String work);

  /// No description provided for @workoutHintTest.
  ///
  /// In ro, this message translates to:
  /// **'Fă câte repetări poți cu formă corectă și oprește-te cu 1–2 repetări înainte să nu mai poți.'**
  String get workoutHintTest;

  /// No description provided for @workoutHintFromTest.
  ///
  /// In ro, this message translates to:
  /// **'Din setul de test: azi lucrezi cu {target}.'**
  String workoutHintFromTest(String target);

  /// No description provided for @workoutRest.
  ///
  /// In ro, this message translates to:
  /// **'Pauză'**
  String get workoutRest;

  /// No description provided for @workoutRestLabel.
  ///
  /// In ro, this message translates to:
  /// **'Pauză, mai sunt {time}'**
  String workoutRestLabel(String time);

  /// No description provided for @workoutNextExercise.
  ///
  /// In ro, this message translates to:
  /// **'Următorul exercițiu'**
  String get workoutNextExercise;

  /// No description provided for @workoutWarmupTitle.
  ///
  /// In ro, this message translates to:
  /// **'Încălzire'**
  String get workoutWarmupTitle;

  /// No description provided for @workoutWarmupTimeLeft.
  ///
  /// In ro, this message translates to:
  /// **'Timp rămas'**
  String get workoutWarmupTimeLeft;

  /// No description provided for @workoutWarmupDone.
  ///
  /// In ro, this message translates to:
  /// **'Am terminat încălzirea'**
  String get workoutWarmupDone;

  /// No description provided for @workoutWarmupSkip.
  ///
  /// In ro, this message translates to:
  /// **'Sari peste'**
  String get workoutWarmupSkip;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'3 minute pe bicicletă, într-un ritm ușor.'**
  String get warmupBike;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'3 minute de mers alert pe bandă, fără să alergi.'**
  String get warmupTreadmill;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'3 minute de mers pe loc cu genunchii sus, într-un ritm ușor.'**
  String get warmupHighKnees;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'3 minute de pași laterali cu brațele sus, într-un ritm ușor.'**
  String get warmupSideSteps;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'3 minute de mers pe loc, într-un ritm ușor.'**
  String get warmupEasyMarch;

  /// No description provided for @warmupSheetSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Cardio-ul din încălzire, cu echipamentul din profilul {profile} sau fără aparat.'**
  String warmupSheetSubtitle(String profile);

  /// No description provided for @warmupChoose.
  ///
  /// In ro, this message translates to:
  /// **'Alege varianta'**
  String get warmupChoose;

  /// No description provided for @warmupBikeName.
  ///
  /// In ro, this message translates to:
  /// **'Bicicletă'**
  String get warmupBikeName;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Reglează șaua cât genunchiul să rămână ușor îndoit când pedala e jos.'**
  String get warmupBikeStep1;

  /// No description provided for @warmupBikeStep2.
  ///
  /// In ro, this message translates to:
  /// **'Pedalează lin, cu rezistență mică.'**
  String get warmupBikeStep2;

  /// No description provided for @warmupBikeStep3.
  ///
  /// In ro, this message translates to:
  /// **'Păstrează un ritm la care poți vorbi.'**
  String get warmupBikeStep3;

  /// No description provided for @warmupBikeMistake.
  ///
  /// In ro, this message translates to:
  /// **'pornești cu rezistență mare. Începe ușor, ca să te încălzești treptat.'**
  String get warmupBikeMistake;

  /// No description provided for @warmupTreadmillName.
  ///
  /// In ro, this message translates to:
  /// **'Mers alert pe bandă'**
  String get warmupTreadmillName;

  /// Text nou (31.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Prinde cheia de siguranță de haine și pornește banda la viteza cea mai mică, cu panta la 0.'**
  String get warmupTreadmillStep1;

  /// No description provided for @warmupTreadmillStep2.
  ///
  /// In ro, this message translates to:
  /// **'Crește viteza treptat, până la un mers alert la care poți vorbi.'**
  String get warmupTreadmillStep2;

  /// No description provided for @warmupTreadmillStep3.
  ///
  /// In ro, this message translates to:
  /// **'La final, redu viteza treptat și coboară doar când banda s-a oprit.'**
  String get warmupTreadmillStep3;

  /// No description provided for @warmupTreadmillMistake.
  ///
  /// In ro, this message translates to:
  /// **'te ții tot timpul de bare. Dacă ai nevoie de ele, redu viteza.'**
  String get warmupTreadmillMistake;

  /// No description provided for @warmupHighKneesName.
  ///
  /// In ro, this message translates to:
  /// **'Mers pe loc cu genunchii sus'**
  String get warmupHighKneesName;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Stai drept, cu tălpile la lățimea șoldurilor.'**
  String get warmupHighKneesStep1;

  /// No description provided for @warmupHighKneesStep2.
  ///
  /// In ro, this message translates to:
  /// **'Ridică pe rând câte un genunchi, cel mult până la nivelul șoldului.'**
  String get warmupHighKneesStep2;

  /// No description provided for @warmupHighKneesStep3.
  ///
  /// In ro, this message translates to:
  /// **'Pune talpa jos ușor și mișcă brațele ca la mers.'**
  String get warmupHighKneesStep3;

  /// No description provided for @warmupHighKneesMistake.
  ///
  /// In ro, this message translates to:
  /// **'te lași pe spate ca să ridici genunchiul mai sus. Stai drept și ridică-l doar cât poți.'**
  String get warmupHighKneesMistake;

  /// No description provided for @warmupSideStepsName.
  ///
  /// In ro, this message translates to:
  /// **'Pași laterali cu brațele sus'**
  String get warmupSideStepsName;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Stai drept, cu genunchii ușor îndoiți.'**
  String get warmupSideStepsStep1;

  /// No description provided for @warmupSideStepsStep2.
  ///
  /// In ro, this message translates to:
  /// **'Fă un pas lateral și apropie celălalt picior, apoi întoarce-te în partea cealaltă.'**
  String get warmupSideStepsStep2;

  /// No description provided for @warmupSideStepsStep3.
  ///
  /// In ro, this message translates to:
  /// **'La fiecare pas ridică brațele lateral, apoi în sus, și coboară-le.'**
  String get warmupSideStepsStep3;

  /// No description provided for @warmupSideStepsMistake.
  ///
  /// In ro, this message translates to:
  /// **'ridici umerii spre urechi. Ține-i jos și ridică brațele doar cât e comod.'**
  String get warmupSideStepsMistake;

  /// No description provided for @warmupEasyMarchName.
  ///
  /// In ro, this message translates to:
  /// **'Mers pe loc'**
  String get warmupEasyMarchName;

  /// Text nou (28.12.2026), de verificat de un antrenor înainte de lansare (LANSARE.md).
  ///
  /// In ro, this message translates to:
  /// **'Stai drept, cu brațele pe lângă corp.'**
  String get warmupEasyMarchStep1;

  /// No description provided for @warmupEasyMarchStep2.
  ///
  /// In ro, this message translates to:
  /// **'Mergi pe loc cu pași mici, ridicând puțin tălpile.'**
  String get warmupEasyMarchStep2;

  /// No description provided for @warmupEasyMarchStep3.
  ///
  /// In ro, this message translates to:
  /// **'Păstrează un ritm la care poți vorbi.'**
  String get warmupEasyMarchStep3;

  /// No description provided for @warmupEasyMarchMistake.
  ///
  /// In ro, this message translates to:
  /// **'calci apăsat. Pune talpa jos ușor.'**
  String get warmupEasyMarchMistake;

  /// No description provided for @warmupShoulders.
  ///
  /// In ro, this message translates to:
  /// **'Rotiri de umeri și brațe, câte 10 în fiecare sens.'**
  String get warmupShoulders;

  /// No description provided for @warmupSquats.
  ///
  /// In ro, this message translates to:
  /// **'10 genuflexiuni ușoare, fără greutate.'**
  String get warmupSquats;

  /// No description provided for @warmupHips.
  ///
  /// In ro, this message translates to:
  /// **'10 rotiri ale șoldurilor, lent și controlat.'**
  String get warmupHips;

  /// No description provided for @replaceScopeNextTime.
  ///
  /// In ro, this message translates to:
  /// **'Doar data viitoare'**
  String get replaceScopeNextTime;

  /// No description provided for @replaceNone.
  ///
  /// In ro, this message translates to:
  /// **'Nu am găsit altă variantă pentru acești mușchi cu echipamentul tău.'**
  String get replaceNone;

  /// No description provided for @replaceOptionsLabel.
  ///
  /// In ro, this message translates to:
  /// **'Variante'**
  String get replaceOptionsLabel;

  /// No description provided for @replaceOptionDetail.
  ///
  /// In ro, this message translates to:
  /// **'{gear} · {load}'**
  String replaceOptionDetail(String gear, String load);

  /// No description provided for @replaceMuscles.
  ///
  /// In ro, this message translates to:
  /// **'{primary} · {secondary}'**
  String replaceMuscles(String primary, String secondary);

  /// No description provided for @summaryTitle.
  ///
  /// In ro, this message translates to:
  /// **'Antrenament terminat'**
  String get summaryTitle;

  /// No description provided for @summaryEyebrow.
  ///
  /// In ro, this message translates to:
  /// **'{session} · {date}'**
  String summaryEyebrow(String session, String date);

  /// No description provided for @summaryMinutesSuffix.
  ///
  /// In ro, this message translates to:
  /// **' min'**
  String get summaryMinutesSuffix;

  /// No description provided for @summaryDuration.
  ///
  /// In ro, this message translates to:
  /// **'durată'**
  String get summaryDuration;

  /// No description provided for @summarySets.
  ///
  /// In ro, this message translates to:
  /// **'serii'**
  String get summarySets;

  /// No description provided for @summaryKgSuffix.
  ///
  /// In ro, this message translates to:
  /// **' kg'**
  String get summaryKgSuffix;

  /// No description provided for @summaryVolume.
  ///
  /// In ro, this message translates to:
  /// **'volum total'**
  String get summaryVolume;

  /// No description provided for @summaryRecords.
  ///
  /// In ro, this message translates to:
  /// **'Recorduri noi'**
  String get summaryRecords;

  /// No description provided for @summaryRecordBefore.
  ///
  /// In ro, this message translates to:
  /// **'înainte: {value}'**
  String summaryRecordBefore(String value);

  /// No description provided for @recordDeltaReps.
  ///
  /// In ro, this message translates to:
  /// **'+{reps} rep.'**
  String recordDeltaReps(int reps);

  /// No description provided for @recordDeltaSeconds.
  ///
  /// In ro, this message translates to:
  /// **'+{seconds} s'**
  String recordDeltaSeconds(int seconds);

  /// No description provided for @summaryNext.
  ///
  /// In ro, this message translates to:
  /// **'Următorul antrenament'**
  String get summaryNext;

  /// No description provided for @progressCalendar.
  ///
  /// In ro, this message translates to:
  /// **'Calendar'**
  String get progressCalendar;

  /// No description provided for @progressLegendDone.
  ///
  /// In ro, this message translates to:
  /// **'Făcut'**
  String get progressLegendDone;

  /// No description provided for @progressLegendPlanned.
  ///
  /// In ro, this message translates to:
  /// **'Planificat'**
  String get progressLegendPlanned;

  /// No description provided for @progressLegendToday.
  ///
  /// In ro, this message translates to:
  /// **'Azi'**
  String get progressLegendToday;

  /// No description provided for @progressDayDone.
  ///
  /// In ro, this message translates to:
  /// **'{date}, antrenament făcut'**
  String progressDayDone(String date);

  /// No description provided for @progressDayToday.
  ///
  /// In ro, this message translates to:
  /// **'{date}, azi'**
  String progressDayToday(String date);

  /// No description provided for @progressDayTodayDone.
  ///
  /// In ro, this message translates to:
  /// **'{date}, azi, antrenament făcut'**
  String progressDayTodayDone(String date);

  /// No description provided for @progressDayPlanned.
  ///
  /// In ro, this message translates to:
  /// **'{date}, planificat'**
  String progressDayPlanned(String date);

  /// No description provided for @progressRecordsTitle.
  ///
  /// In ro, this message translates to:
  /// **'Recorduri personale'**
  String get progressRecordsTitle;

  /// No description provided for @progressRecordsAll.
  ///
  /// In ro, this message translates to:
  /// **'Toate'**
  String get progressRecordsAll;

  /// No description provided for @progressNoRecords.
  ///
  /// In ro, this message translates to:
  /// **'Încă niciun record. Primul apare când faci mai mult decât data trecută.'**
  String get progressNoRecords;

  /// No description provided for @progressComparePhotos.
  ///
  /// In ro, this message translates to:
  /// **'Compară pozele'**
  String get progressComparePhotos;

  /// No description provided for @progressPhotosRange.
  ///
  /// In ro, this message translates to:
  /// **'{from} → {to} · privat'**
  String progressPhotosRange(String from, String to);

  /// No description provided for @progressPhotosOneSession.
  ///
  /// In ro, this message translates to:
  /// **'{date} · privat'**
  String progressPhotosOneSession(String date);

  /// No description provided for @progressPhotosNone.
  ///
  /// In ro, this message translates to:
  /// **'Încă nicio poză · privat'**
  String get progressPhotosNone;

  /// No description provided for @actionCancel.
  ///
  /// In ro, this message translates to:
  /// **'Renunță'**
  String get actionCancel;

  /// Motivul din dialogul de deblocare (iOS: sub Touch ID / cod; Android: descrierea).
  ///
  /// In ro, this message translates to:
  /// **'Deschide pozele private'**
  String get photosUnlockReason;

  /// No description provided for @photosUnlockTitle.
  ///
  /// In ro, this message translates to:
  /// **'Pozele private'**
  String get photosUnlockTitle;

  /// No description provided for @photosUnlockHint.
  ///
  /// In ro, this message translates to:
  /// **'Confirmă că ești tu'**
  String get photosUnlockHint;

  /// No description provided for @comparatorPrivate.
  ///
  /// In ro, this message translates to:
  /// **'Privat'**
  String get comparatorPrivate;

  /// No description provided for @comparatorAngleLabel.
  ///
  /// In ro, this message translates to:
  /// **'Unghi'**
  String get comparatorAngleLabel;

  /// No description provided for @comparatorBeforeSession.
  ///
  /// In ro, this message translates to:
  /// **'Înainte: {date}. Schimbă data'**
  String comparatorBeforeSession(String date);

  /// No description provided for @comparatorAfterSession.
  ///
  /// In ro, this message translates to:
  /// **'După: {date}. Schimbă data'**
  String comparatorAfterSession(String date);

  /// No description provided for @comparatorPickBefore.
  ///
  /// In ro, this message translates to:
  /// **'Înainte'**
  String get comparatorPickBefore;

  /// No description provided for @comparatorPickAfter.
  ///
  /// In ro, this message translates to:
  /// **'După'**
  String get comparatorPickAfter;

  /// Cititorul de ecran, pe slider: „Față, înainte 1 octombrie, după 1 decembrie”.
  ///
  /// In ro, this message translates to:
  /// **'{angle}, înainte {before}, după {after}'**
  String comparatorSlider(String angle, String before, String after);

  /// No description provided for @comparatorNoPhoto.
  ///
  /// In ro, this message translates to:
  /// **'{date} · fără poză'**
  String comparatorNoPhoto(String date);

  /// No description provided for @comparatorEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Încă nicio poză. Fă primele poze, apoi le compari cu următoarele.'**
  String get comparatorEmpty;

  /// No description provided for @comparatorOneSession.
  ///
  /// In ro, this message translates to:
  /// **'Comparația apare după următoarele poze.'**
  String get comparatorOneSession;

  /// Cititorul de ecran, pe poza singură: „Față, 18 decembrie”.
  ///
  /// In ro, this message translates to:
  /// **'{angle}, {date}'**
  String comparatorPhotoLabel(String angle, String date);

  /// No description provided for @comparatorReadFailed.
  ///
  /// In ro, this message translates to:
  /// **'Pozele nu pot fi deschise acum. Încearcă din nou mai târziu.'**
  String get comparatorReadFailed;

  /// No description provided for @comparatorTakePhotos.
  ///
  /// In ro, this message translates to:
  /// **'Fă pozele acum'**
  String get comparatorTakePhotos;

  /// No description provided for @comparatorNoteFaceId.
  ///
  /// In ro, this message translates to:
  /// **'Doar tu vezi aceste poze. Criptate și deschise cu Face ID.'**
  String get comparatorNoteFaceId;

  /// No description provided for @comparatorNoteTouchId.
  ///
  /// In ro, this message translates to:
  /// **'Doar tu vezi aceste poze. Criptate și deschise cu Touch ID.'**
  String get comparatorNoteTouchId;

  /// No description provided for @comparatorNoteScreenLock.
  ///
  /// In ro, this message translates to:
  /// **'Doar tu vezi aceste poze. Criptate și deschise cu deblocarea telefonului.'**
  String get comparatorNoteScreenLock;

  /// No description provided for @comparatorNoteNoLock.
  ///
  /// In ro, this message translates to:
  /// **'Doar tu vezi aceste poze. Criptate pe telefon.'**
  String get comparatorNoteNoLock;

  /// No description provided for @comparatorSetLock.
  ///
  /// In ro, this message translates to:
  /// **'Pune o blocare pe telefon ca să-ți protejezi pozele.'**
  String get comparatorSetLock;

  /// No description provided for @comparatorLockedTitle.
  ///
  /// In ro, this message translates to:
  /// **'Pozele sunt blocate'**
  String get comparatorLockedTitle;

  /// No description provided for @comparatorLockedFaceId.
  ///
  /// In ro, this message translates to:
  /// **'Deschide-le cu Face ID.'**
  String get comparatorLockedFaceId;

  /// No description provided for @comparatorLockedTouchId.
  ///
  /// In ro, this message translates to:
  /// **'Deschide-le cu Touch ID.'**
  String get comparatorLockedTouchId;

  /// No description provided for @comparatorLockedScreenLock.
  ///
  /// In ro, this message translates to:
  /// **'Deschide-le cu deblocarea telefonului.'**
  String get comparatorLockedScreenLock;

  /// No description provided for @comparatorLockedOut.
  ///
  /// In ro, this message translates to:
  /// **'Prea multe încercări. Deblochează telefonul, apoi încearcă din nou.'**
  String get comparatorLockedOut;

  /// No description provided for @comparatorUnlockFailed.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut verifica deblocarea. Încearcă din nou.'**
  String get comparatorUnlockFailed;

  /// No description provided for @comparatorUnlock.
  ///
  /// In ro, this message translates to:
  /// **'Deblochează'**
  String get comparatorUnlock;

  /// No description provided for @captureSaveFailed.
  ///
  /// In ro, this message translates to:
  /// **'Poza nu a putut fi salvată. Încearcă din nou.'**
  String get captureSaveFailed;

  /// No description provided for @comparatorNextPhotos.
  ///
  /// In ro, this message translates to:
  /// **'Următoarele poze: {date}'**
  String comparatorNextPhotos(String date);

  /// No description provided for @comparatorReminderOn.
  ///
  /// In ro, this message translates to:
  /// **'{weeks, plural, one{Îți amintim dimineața, în fiecare săptămână} few{Îți amintim dimineața, la {weeks} săptămâni} other{Îți amintim dimineața, la {weeks} de săptămâni}}'**
  String comparatorReminderOn(int weeks);

  /// No description provided for @comparatorReminderOff.
  ///
  /// In ro, this message translates to:
  /// **'Reminderul e oprit'**
  String get comparatorReminderOff;

  /// No description provided for @comparatorNotificationsOff.
  ///
  /// In ro, this message translates to:
  /// **'Notificări oprite'**
  String get comparatorNotificationsOff;

  /// No description provided for @comparatorNotificationsAllow.
  ///
  /// In ro, this message translates to:
  /// **'Pornește notificările'**
  String get comparatorNotificationsAllow;

  /// No description provided for @comparatorNotificationsSettings.
  ///
  /// In ro, this message translates to:
  /// **'Deschide Setările'**
  String get comparatorNotificationsSettings;

  /// No description provided for @reminderSchedule.
  ///
  /// In ro, this message translates to:
  /// **'{weeks, plural, one{{day}, în fiecare săptămână} few{{day}, la {weeks} săptămâni} other{{day}, la {weeks} de săptămâni}}'**
  String reminderSchedule(String day, int weeks);

  /// No description provided for @reminderEveryTwoWeeks.
  ///
  /// In ro, this message translates to:
  /// **'La fiecare 2 săptămâni'**
  String get reminderEveryTwoWeeks;

  /// No description provided for @reminderEveryTwoWeeksDetail.
  ///
  /// In ro, this message translates to:
  /// **'Altfel, la 4 săptămâni'**
  String get reminderEveryTwoWeeksDetail;

  /// No description provided for @reminderDayTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ziua pozelor'**
  String get reminderDayTitle;

  /// No description provided for @reminderDayChange.
  ///
  /// In ro, this message translates to:
  /// **'Ziua pozelor: {day}. Schimbă ziua'**
  String reminderDayChange(String day);

  /// No description provided for @reminderDayHint.
  ///
  /// In ro, this message translates to:
  /// **'Fă pozele în aceeași zi și în condiții asemănătoare (dimineața, aceeași lumină), ca să le poți compara.'**
  String get reminderDayHint;

  /// No description provided for @comparatorDeleteFailed.
  ///
  /// In ro, this message translates to:
  /// **'Pozele nu au putut fi șterse. Încearcă din nou.'**
  String get comparatorDeleteFailed;

  /// No description provided for @reminderDeletePhotos.
  ///
  /// In ro, this message translates to:
  /// **'Șterge toate pozele'**
  String get reminderDeletePhotos;

  /// No description provided for @reminderDeletePhotosDetail.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de start și toate sesiunile'**
  String get reminderDeletePhotosDetail;

  /// No description provided for @deletePhotosTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ștergi toate pozele?'**
  String get deletePhotosTitle;

  /// No description provided for @deletePhotosBody.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de start și toate sesiunile foto se șterg de pe acest telefon și nu mai pot fi recuperate.'**
  String get deletePhotosBody;

  /// No description provided for @deletePhotosConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Șterge pozele'**
  String get deletePhotosConfirm;

  /// No description provided for @notificationsExplainTitle.
  ///
  /// In ro, this message translates to:
  /// **'Reminderul pentru poze'**
  String get notificationsExplainTitle;

  /// No description provided for @notificationsExplainBody.
  ///
  /// In ro, this message translates to:
  /// **'{weeks, plural, one{O dată pe săptămână} few{La fiecare {weeks} săptămâni} other{La fiecare {weeks} de săptămâni}}, dimineața, îți amintim să faci pozele, în aceeași lumină. Pentru asta, telefonul îți cere acum voie să-ți trimitem notificări.'**
  String notificationsExplainBody(int weeks);

  /// No description provided for @notificationsExplainAllow.
  ///
  /// In ro, this message translates to:
  /// **'Permite notificările'**
  String get notificationsExplainAllow;

  /// No description provided for @notificationsExplainLater.
  ///
  /// In ro, this message translates to:
  /// **'Nu acum'**
  String get notificationsExplainLater;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ziua pozelor'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In ro, this message translates to:
  /// **'Fă pozele de progres: față, profil și spate, în aceeași lumină.'**
  String get reminderNotificationBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In ro, this message translates to:
  /// **'Reminderul pentru poze'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In ro, this message translates to:
  /// **'Dimineața, în ziua aleasă pentru poze'**
  String get reminderChannelDescription;

  /// No description provided for @comparatorTitle.
  ///
  /// In ro, this message translates to:
  /// **'Înainte / după'**
  String get comparatorTitle;

  /// No description provided for @communityInfo.
  ///
  /// In ro, this message translates to:
  /// **'Detalii grup'**
  String get communityInfo;

  /// No description provided for @communityZoneName.
  ///
  /// In ro, this message translates to:
  /// **'{city} · {district}'**
  String communityZoneName(String city, String district);

  /// Lângă numele zonei, în antet; members e communityMemberCount sau communityMembersUnder.
  ///
  /// In ro, this message translates to:
  /// **'· {members}'**
  String communityMembers(String members);

  /// No description provided for @communityApproximateNote.
  ///
  /// In ro, this message translates to:
  /// **'Grupul localității din profilul tău.'**
  String get communityApproximateNote;

  /// No description provided for @communityModeratedStrong.
  ///
  /// In ro, this message translates to:
  /// **'Grup moderat.'**
  String get communityModeratedStrong;

  /// No description provided for @communityModeratedText.
  ///
  /// In ro, this message translates to:
  /// **'Ține apăsat un mesaj ca să-l raportezi.'**
  String get communityModeratedText;

  /// No description provided for @communityMessagePlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'Scrie un mesaj grupului…'**
  String get communityMessagePlaceholder;

  /// No description provided for @communityMessageLabel.
  ///
  /// In ro, this message translates to:
  /// **'Mesaj'**
  String get communityMessageLabel;

  /// No description provided for @communityEmptyGroup.
  ///
  /// In ro, this message translates to:
  /// **'Niciun mesaj încă. Scrie primul.'**
  String get communityEmptyGroup;

  /// No description provided for @communityYouFinished.
  ///
  /// In ro, this message translates to:
  /// **'Ai terminat {workout}'**
  String communityYouFinished(String workout);

  /// No description provided for @communityExerciseCount.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{1 exercițiu} few{{count} exerciții} other{{count} de exerciții}}'**
  String communityExerciseCount(int count);

  /// No description provided for @communityRecordCount.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{1 record nou} few{{count} recorduri noi} other{{count} de recorduri noi}}'**
  String communityRecordCount(int count);

  /// No description provided for @communityBravoGive.
  ///
  /// In ro, this message translates to:
  /// **'Spune bravo lui {name}. {count, plural, one{1 bravo} other{{count} bravo}} până acum.'**
  String communityBravoGive(String name, int count);

  /// No description provided for @communityBravoTake.
  ///
  /// In ro, this message translates to:
  /// **'Retrage bravo-ul pentru {name}. {count, plural, one{1 bravo} other{{count} bravo}} până acum.'**
  String communityBravoTake(String name, int count);

  /// No description provided for @communityTooLong.
  ///
  /// In ro, this message translates to:
  /// **'Mesajul e prea lung: cel mult {max} de caractere.'**
  String communityTooLong(int max);

  /// No description provided for @communitySendRateLimited.
  ///
  /// In ro, this message translates to:
  /// **'Ai trimis multe mesaje în ultima oră. Poți scrie din nou de la {time}.'**
  String communitySendRateLimited(String time);

  /// No description provided for @communitySendLinks.
  ///
  /// In ro, this message translates to:
  /// **'În primele 7 zile de la crearea contului, mesajele nu pot avea linkuri.'**
  String get communitySendLinks;

  /// No description provided for @communitySendDuplicate.
  ///
  /// In ro, this message translates to:
  /// **'Ai trimis deja același mesaj în ultimele 24 de ore.'**
  String get communitySendDuplicate;

  /// No description provided for @communitySendNetwork.
  ///
  /// In ro, this message translates to:
  /// **'Mesajul n-a plecat. Verifică internetul și încearcă din nou.'**
  String get communitySendNetwork;

  /// No description provided for @communitySendRejected.
  ///
  /// In ro, this message translates to:
  /// **'Mesajul n-a putut fi trimis. Încearcă din nou.'**
  String get communitySendRejected;

  /// No description provided for @communityHiddenPending.
  ///
  /// In ro, this message translates to:
  /// **'Ascuns până la verificare'**
  String get communityHiddenPending;

  /// No description provided for @communityHiddenWhat.
  ///
  /// In ro, this message translates to:
  /// **'Ce înseamnă?'**
  String get communityHiddenWhat;

  /// No description provided for @communityHiddenTitle.
  ///
  /// In ro, this message translates to:
  /// **'Mesaj ascuns'**
  String get communityHiddenTitle;

  /// No description provided for @communityHiddenBody.
  ///
  /// In ro, this message translates to:
  /// **'Un moderator verifică mesajul. Dacă respectă regulile, devine vizibil pentru toți.'**
  String get communityHiddenBody;

  /// No description provided for @groupRequestNoGroup.
  ///
  /// In ro, this message translates to:
  /// **'Încă nu există un grup în {area}'**
  String groupRequestNoGroup(String area);

  /// No description provided for @groupRequestLead.
  ///
  /// In ro, this message translates to:
  /// **'Poți cere crearea lui. După aprobare, grupul primește automat trei subgrupuri:'**
  String get groupRequestLead;

  /// No description provided for @groupRequestGeneral.
  ///
  /// In ro, this message translates to:
  /// **'General'**
  String get groupRequestGeneral;

  /// No description provided for @groupRequestModerator.
  ///
  /// In ro, this message translates to:
  /// **'Vreau să fiu moderator local'**
  String get groupRequestModerator;

  /// No description provided for @groupRequestModeratorBody.
  ///
  /// In ro, this message translates to:
  /// **'Vezi raportările din grup și poți ascunde mesaje care încalcă regulile. Poți renunța oricând.'**
  String get groupRequestModeratorBody;

  /// No description provided for @groupRequestReview.
  ///
  /// In ro, this message translates to:
  /// **'Un admin verifică cererea, de obicei în 1–2 zile. Te anunțăm în aplicație.'**
  String get groupRequestReview;

  /// No description provided for @groupRequestOnePending.
  ///
  /// In ro, this message translates to:
  /// **'Pentru o localitate poate exista o singură cerere în așteptare.'**
  String get groupRequestOnePending;

  /// No description provided for @groupRequestSend.
  ///
  /// In ro, this message translates to:
  /// **'Cere grupul {area}'**
  String groupRequestSend(String area);

  /// No description provided for @groupRequestLocality.
  ///
  /// In ro, this message translates to:
  /// **'{locality}, jud. {county}'**
  String groupRequestLocality(String locality, String county);

  /// No description provided for @groupRequestOtherTitle.
  ///
  /// In ro, this message translates to:
  /// **'Grupul {area} e în curs de aprobare'**
  String groupRequestOtherTitle(String area);

  /// No description provided for @groupRequestOtherLead.
  ///
  /// In ro, this message translates to:
  /// **'Cineva din localitate l-a cerut deja. După aprobare, apare aici, cu trei subgrupuri:'**
  String get groupRequestOtherLead;

  /// No description provided for @groupRequestSentTitle.
  ///
  /// In ro, this message translates to:
  /// **'Grupul {area}'**
  String groupRequestSentTitle(String area);

  /// No description provided for @groupRequestInReview.
  ///
  /// In ro, this message translates to:
  /// **'În verificare'**
  String get groupRequestInReview;

  /// No description provided for @groupRequestStepSent.
  ///
  /// In ro, this message translates to:
  /// **'Cerere trimisă'**
  String get groupRequestStepSent;

  /// No description provided for @groupRequestStepSentModerator.
  ///
  /// In ro, this message translates to:
  /// **'{date} · cu tine ca moderator local'**
  String groupRequestStepSentModerator(String date);

  /// No description provided for @groupRequestStepReview.
  ///
  /// In ro, this message translates to:
  /// **'Verificare de către un admin'**
  String get groupRequestStepReview;

  /// No description provided for @groupRequestStepReviewTime.
  ///
  /// In ro, this message translates to:
  /// **'De obicei 1–2 zile'**
  String get groupRequestStepReviewTime;

  /// No description provided for @groupRequestStepGroup.
  ///
  /// In ro, this message translates to:
  /// **'Grupul apare în aplicație'**
  String get groupRequestStepGroup;

  /// No description provided for @groupRequestWithdraw.
  ///
  /// In ro, this message translates to:
  /// **'Retrage cererea'**
  String get groupRequestWithdraw;

  /// No description provided for @groupRequestAnswerLabel.
  ///
  /// In ro, this message translates to:
  /// **'Cum arată răspunsul'**
  String get groupRequestAnswerLabel;

  /// No description provided for @groupRequestApproved.
  ///
  /// In ro, this message translates to:
  /// **'Grupul {area} a fost aprobat'**
  String groupRequestApproved(String area);

  /// No description provided for @groupRequestApprovedModerator.
  ///
  /// In ro, this message translates to:
  /// **'Ești moderatorul local. Primul mesaj îl poți scrie tu.'**
  String get groupRequestApprovedModerator;

  /// No description provided for @groupRequestApprovedBody.
  ///
  /// In ro, this message translates to:
  /// **'Primul mesaj îl poți scrie tu.'**
  String get groupRequestApprovedBody;

  /// No description provided for @groupRequestRejected.
  ///
  /// In ro, this message translates to:
  /// **'Cererea nu a fost aprobată'**
  String get groupRequestRejected;

  /// No description provided for @groupRequestRejectedReason.
  ///
  /// In ro, this message translates to:
  /// **'Motiv: {reason}'**
  String groupRequestRejectedReason(String reason);

  /// No description provided for @groupRequestRejectedExample.
  ///
  /// In ro, this message translates to:
  /// **'Motivul îl scrie adminul care a verificat cererea.'**
  String get groupRequestRejectedExample;

  /// No description provided for @groupRequestWithdrawTitle.
  ///
  /// In ro, this message translates to:
  /// **'Retragi cererea?'**
  String get groupRequestWithdrawTitle;

  /// No description provided for @groupRequestWithdrawBody.
  ///
  /// In ro, this message translates to:
  /// **'Grupul {area} nu mai e cerut. Oricine din localitate îl poate cere din nou, inclusiv tu.'**
  String groupRequestWithdrawBody(String area);

  /// No description provided for @groupRequestFailurePending.
  ///
  /// In ro, this message translates to:
  /// **'Între timp, altcineva a cerut grupul.'**
  String get groupRequestFailurePending;

  /// No description provided for @groupRequestFailureExists.
  ///
  /// In ro, this message translates to:
  /// **'Grupul există deja.'**
  String get groupRequestFailureExists;

  /// No description provided for @groupRequestFailureTooSoon.
  ///
  /// In ro, this message translates to:
  /// **'Poți cere din nou grupul de pe {date}.'**
  String groupRequestFailureTooSoon(String date);

  /// No description provided for @groupRequestFailureLimit.
  ///
  /// In ro, this message translates to:
  /// **'Ai trimis mai multe cereri azi. Încearcă din nou mâine.'**
  String get groupRequestFailureLimit;

  /// No description provided for @groupRequestFailureNetwork.
  ///
  /// In ro, this message translates to:
  /// **'Cererea n-a plecat. Verifică internetul și încearcă din nou.'**
  String get groupRequestFailureNetwork;

  /// No description provided for @groupRequestFailureRejected.
  ///
  /// In ro, this message translates to:
  /// **'Cererea n-a putut fi trimisă. Încearcă din nou mai târziu.'**
  String get groupRequestFailureRejected;

  /// No description provided for @groupRequestWithdrawFailed.
  ///
  /// In ro, this message translates to:
  /// **'Cererea n-a putut fi retrasă. Verifică internetul și încearcă din nou.'**
  String get groupRequestWithdrawFailed;

  /// No description provided for @moderationRow.
  ///
  /// In ro, this message translates to:
  /// **'Moderare'**
  String get moderationRow;

  /// No description provided for @moderationRowCount.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, =0{Nimic de verificat} one{Un mesaj de verificat} few{{count} mesaje de verificat} other{{count} de mesaje de verificat}}'**
  String moderationRowCount(int count);

  /// No description provided for @moderationTitle.
  ///
  /// In ro, this message translates to:
  /// **'Moderare'**
  String get moderationTitle;

  /// No description provided for @moderationLead.
  ///
  /// In ro, this message translates to:
  /// **'Mesajele raportate din grupurile {area}. Decizia ta se vede la toți membrii.'**
  String moderationLead(String area);

  /// No description provided for @moderationOpen.
  ///
  /// In ro, this message translates to:
  /// **'De verificat'**
  String get moderationOpen;

  /// No description provided for @moderationHidden.
  ///
  /// In ro, this message translates to:
  /// **'Ascunse de moderare'**
  String get moderationHidden;

  /// No description provided for @moderationEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Nimic de verificat acum.'**
  String get moderationEmpty;

  /// No description provided for @moderationHiddenEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Niciun mesaj ascuns de moderare.'**
  String get moderationHiddenEmpty;

  /// No description provided for @moderationNote.
  ///
  /// In ro, this message translates to:
  /// **'Nu vezi cine a raportat. Fiecare decizie se scrie în jurnal.'**
  String get moderationNote;

  /// No description provided for @moderationStatusInReview.
  ///
  /// In ro, this message translates to:
  /// **'În verificare'**
  String get moderationStatusInReview;

  /// No description provided for @moderationStatusAutoHidden.
  ///
  /// In ro, this message translates to:
  /// **'Ascuns automat'**
  String get moderationStatusAutoHidden;

  /// No description provided for @moderationStatusHidden.
  ///
  /// In ro, this message translates to:
  /// **'Ascuns'**
  String get moderationStatusHidden;

  /// No description provided for @moderationReports.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{o raportare} few{{count} raportări} other{{count} de raportări}}'**
  String moderationReports(int count);

  /// No description provided for @moderationFiltered.
  ///
  /// In ro, this message translates to:
  /// **'cuvânt din listă'**
  String get moderationFiltered;

  /// No description provided for @moderationBlocked.
  ///
  /// In ro, this message translates to:
  /// **'autor blocat'**
  String get moderationBlocked;

  /// No description provided for @moderationAuthorDeleted.
  ///
  /// In ro, this message translates to:
  /// **'Cont șters'**
  String get moderationAuthorDeleted;

  /// No description provided for @moderationMeta.
  ///
  /// In ro, this message translates to:
  /// **'{author} · {time} · {group}'**
  String moderationMeta(String author, String time, String group);

  /// No description provided for @moderationCaseTitle.
  ///
  /// In ro, this message translates to:
  /// **'Mesaj raportat'**
  String get moderationCaseTitle;

  /// No description provided for @moderationCaseHiddenTitle.
  ///
  /// In ro, this message translates to:
  /// **'Mesaj ascuns'**
  String get moderationCaseHiddenTitle;

  /// No description provided for @moderationCaseExplain.
  ///
  /// In ro, this message translates to:
  /// **'„Ascunde” îl scoate din grup pentru toți. „Restabilește” îl face din nou vizibil și închide raportările.'**
  String get moderationCaseExplain;

  /// No description provided for @moderationCaseAuthorDeleted.
  ///
  /// In ro, this message translates to:
  /// **'Autorul și-a șters contul. La închiderea cazului, mesajul se șterge.'**
  String get moderationCaseAuthorDeleted;

  /// No description provided for @moderationHide.
  ///
  /// In ro, this message translates to:
  /// **'Ascunde mesajul'**
  String get moderationHide;

  /// No description provided for @moderationKeepHidden.
  ///
  /// In ro, this message translates to:
  /// **'Păstrează ascuns'**
  String get moderationKeepHidden;

  /// No description provided for @moderationRestore.
  ///
  /// In ro, this message translates to:
  /// **'Restabilește'**
  String get moderationRestore;

  /// No description provided for @moderationDismiss.
  ///
  /// In ro, this message translates to:
  /// **'Respinge raportarea'**
  String get moderationDismiss;

  /// No description provided for @moderationHiddenDone.
  ///
  /// In ro, this message translates to:
  /// **'Mesajul a fost ascuns.'**
  String get moderationHiddenDone;

  /// No description provided for @moderationRestoredDone.
  ///
  /// In ro, this message translates to:
  /// **'Mesajul a fost restabilit.'**
  String get moderationRestoredDone;

  /// No description provided for @moderationFailureStale.
  ///
  /// In ro, this message translates to:
  /// **'Între timp, cazul s-a schimbat. Lista s-a reîncărcat.'**
  String get moderationFailureStale;

  /// No description provided for @moderationFailureNotAllowed.
  ///
  /// In ro, this message translates to:
  /// **'Nu mai ești moderator pentru această zonă.'**
  String get moderationFailureNotAllowed;

  /// No description provided for @moderationFailureNetwork.
  ///
  /// In ro, this message translates to:
  /// **'Decizia n-a plecat. Verifică internetul și încearcă din nou.'**
  String get moderationFailureNetwork;

  /// No description provided for @communityReportedAnnounce.
  ///
  /// In ro, this message translates to:
  /// **'Mesajul a fost raportat și nu-ți mai apare.'**
  String get communityReportedAnnounce;

  /// No description provided for @communityBlockedAnnounce.
  ///
  /// In ro, this message translates to:
  /// **'L-ai blocat pe {name}.'**
  String communityBlockedAnnounce(String name);

  /// No description provided for @communityAgeLead.
  ///
  /// In ro, this message translates to:
  /// **'Înainte să intri, spune-ne anul în care te-ai născut. Îl folosim o singură dată, aici pe telefon, și nu-l păstrăm.'**
  String get communityAgeLead;

  /// No description provided for @communityBirthYear.
  ///
  /// In ro, this message translates to:
  /// **'Anul nașterii'**
  String get communityBirthYear;

  /// No description provided for @communityBirthYearPick.
  ///
  /// In ro, this message translates to:
  /// **'Alege anul'**
  String get communityBirthYearPick;

  /// No description provided for @communityBirthYearChange.
  ///
  /// In ro, this message translates to:
  /// **'Anul nașterii: {year}. Schimbă'**
  String communityBirthYearChange(String year);

  /// No description provided for @communityClosedLead.
  ///
  /// In ro, this message translates to:
  /// **'Comunitatea nu e încă pentru tine. Restul aplicației merge la fel ca până acum: planul, antrenamentele și progresul tău.'**
  String get communityClosedLead;

  /// No description provided for @communityClosedCorrect.
  ///
  /// In ro, this message translates to:
  /// **'Dacă ai ales greșit anul, îl poți corecta o dată din Profil.'**
  String get communityClosedCorrect;

  /// No description provided for @communityCorrectAge.
  ///
  /// In ro, this message translates to:
  /// **'Am greșit anul nașterii'**
  String get communityCorrectAge;

  /// No description provided for @communityCorrectAgeTitle.
  ///
  /// In ro, this message translates to:
  /// **'Corectezi anul?'**
  String get communityCorrectAgeTitle;

  /// No description provided for @communityCorrectAgeBody.
  ///
  /// In ro, this message translates to:
  /// **'Poți face asta o singură dată. Comunitatea îți va cere din nou anul nașterii.'**
  String get communityCorrectAgeBody;

  /// No description provided for @communityCorrectAgeConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Corectează anul'**
  String get communityCorrectAgeConfirm;

  /// No description provided for @communityResetTitle.
  ///
  /// In ro, this message translates to:
  /// **'Setările comunității'**
  String get communityResetTitle;

  /// No description provided for @communityResetBody.
  ///
  /// In ro, this message translates to:
  /// **'Setările comunității au fost resetate. Persoanele blocate anterior trebuie blocate din nou.'**
  String get communityResetBody;

  /// No description provided for @communityResetOk.
  ///
  /// In ro, this message translates to:
  /// **'Am înțeles'**
  String get communityResetOk;

  /// No description provided for @communityIntroLead.
  ///
  /// In ro, this message translates to:
  /// **'Antrenează-te alături de oameni din localitatea ta: întrebări, sfaturi și antrenamentele terminate.'**
  String get communityIntroLead;

  /// No description provided for @communityPrivacyArea.
  ///
  /// In ro, this message translates to:
  /// **'Grupul e al localității din profil: comuna, orașul sau sectorul. Nu folosim locația telefonului.'**
  String get communityPrivacyArea;

  /// No description provided for @communityPrivacyCode.
  ///
  /// In ro, this message translates to:
  /// **'Ceilalți văd doar numele tău scurt și avatarul, niciodată emailul sau telefonul.'**
  String get communityPrivacyCode;

  /// No description provided for @communityPrivacyPhotos.
  ///
  /// In ro, this message translates to:
  /// **'Pozele tale de progres nu apar niciodată în comunitate.'**
  String get communityPrivacyPhotos;

  /// No description provided for @communityIntroGroup.
  ///
  /// In ro, this message translates to:
  /// **'Grupul localității tale'**
  String get communityIntroGroup;

  /// No description provided for @communityMemberCount.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{1 membru} few{{count} membri} other{{count} de membri}}'**
  String communityMemberCount(int count);

  /// Zonele mici: serverul nu trimite numărul exact sub acest prag (10).
  ///
  /// In ro, this message translates to:
  /// **'sub {count} membri'**
  String communityMembersUnder(int count);

  /// No description provided for @communityJoin.
  ///
  /// In ro, this message translates to:
  /// **'Intră în grup'**
  String get communityJoin;

  /// No description provided for @communityChangeLocality.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă localitatea'**
  String get communityChangeLocality;

  /// No description provided for @communityLoadFailed.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut încărca grupul. Verifică internetul și încearcă din nou.'**
  String get communityLoadFailed;

  /// No description provided for @communitySuspendedLead.
  ///
  /// In ro, this message translates to:
  /// **'Contul tău e suspendat în Comunitate până pe {date}.'**
  String communitySuspendedLead(String date);

  /// No description provided for @communitySuspendedPermanentLead.
  ///
  /// In ro, this message translates to:
  /// **'Contul tău are o suspendare definitivă în Comunitate.'**
  String get communitySuspendedPermanentLead;

  /// No description provided for @communitySuspendedReason.
  ///
  /// In ro, this message translates to:
  /// **'Motivul'**
  String get communitySuspendedReason;

  /// No description provided for @communitySuspendedRest.
  ///
  /// In ro, this message translates to:
  /// **'Planul, antrenamentele și progresul merg ca de obicei.'**
  String get communitySuspendedRest;

  /// No description provided for @communityAnnouncementLabel.
  ///
  /// In ro, this message translates to:
  /// **'Anunț de la echipa Forma'**
  String get communityAnnouncementLabel;

  /// No description provided for @communityAnnouncementClose.
  ///
  /// In ro, this message translates to:
  /// **'Ascunde anunțul'**
  String get communityAnnouncementClose;

  /// No description provided for @communityAnnouncementOk.
  ///
  /// In ro, this message translates to:
  /// **'Am înțeles'**
  String get communityAnnouncementOk;

  /// No description provided for @communityLocalityRow.
  ///
  /// In ro, this message translates to:
  /// **'Localitatea: {name}'**
  String communityLocalityRow(String name);

  /// No description provided for @communityChange.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă'**
  String get communityChange;

  /// No description provided for @communityGroupBeginners.
  ///
  /// In ro, this message translates to:
  /// **'Începători'**
  String get communityGroupBeginners;

  /// No description provided for @communityGroupHome.
  ///
  /// In ro, this message translates to:
  /// **'Antrenament acasă'**
  String get communityGroupHome;

  /// No description provided for @communityRulesTitle.
  ///
  /// In ro, this message translates to:
  /// **'Regulile grupului'**
  String get communityRulesTitle;

  /// No description provided for @communityRuleRespect.
  ///
  /// In ro, this message translates to:
  /// **'Fii respectuos: fără insulte, hărțuire sau discriminare. Detalii în Termeni, la „Conținut interzis și urmări”.'**
  String get communityRuleRespect;

  /// No description provided for @communityRulesTerms.
  ///
  /// In ro, this message translates to:
  /// **'Deschide Termenii'**
  String get communityRulesTerms;

  /// No description provided for @communityRuleNoSpam.
  ///
  /// In ro, this message translates to:
  /// **'Fără reclame, spam sau vânzări.'**
  String get communityRuleNoSpam;

  /// No description provided for @communityRulePrivacy.
  ///
  /// In ro, this message translates to:
  /// **'Nu publica date personale, nici ale tale, nici ale altora.'**
  String get communityRulePrivacy;

  /// No description provided for @communityRuleHealth.
  ///
  /// In ro, this message translates to:
  /// **'Sfaturile din grup nu înlocuiesc un medic sau un antrenor.'**
  String get communityRuleHealth;

  /// No description provided for @communityRuleReport.
  ///
  /// In ro, this message translates to:
  /// **'Mesajele care încalcă regulile se pot raporta, iar autorii lor se pot bloca.'**
  String get communityRuleReport;

  /// No description provided for @communityRulesAcceptLead.
  ///
  /// In ro, this message translates to:
  /// **'Înainte de primul mesaj, citește regulile și acceptă-le.'**
  String get communityRulesAcceptLead;

  /// No description provided for @communityRulesAccept.
  ///
  /// In ro, this message translates to:
  /// **'Accept regulile'**
  String get communityRulesAccept;

  /// No description provided for @communityInfoTitle.
  ///
  /// In ro, this message translates to:
  /// **'Grupul tău'**
  String get communityInfoTitle;

  /// No description provided for @communityInfoZone.
  ///
  /// In ro, this message translates to:
  /// **'Zona'**
  String get communityInfoZone;

  /// No description provided for @communityBlockedPeople.
  ///
  /// In ro, this message translates to:
  /// **'Persoane blocate'**
  String get communityBlockedPeople;

  /// No description provided for @communityBlockedNone.
  ///
  /// In ro, this message translates to:
  /// **'Nimeni'**
  String get communityBlockedNone;

  /// No description provided for @communityUnblock.
  ///
  /// In ro, this message translates to:
  /// **'Deblochează'**
  String get communityUnblock;

  /// No description provided for @communityUnblockName.
  ///
  /// In ro, this message translates to:
  /// **'Deblochează pe {name}'**
  String communityUnblockName(String name);

  /// No description provided for @communityBlockedEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Nu ai blocat pe nimeni.'**
  String get communityBlockedEmpty;

  /// No description provided for @communityReportTitle.
  ///
  /// In ro, this message translates to:
  /// **'Raportează mesajul'**
  String get communityReportTitle;

  /// No description provided for @communityReportLead.
  ///
  /// In ro, this message translates to:
  /// **'Mesajul dispare din conversația ta.'**
  String get communityReportLead;

  /// No description provided for @communityReportSpam.
  ///
  /// In ro, this message translates to:
  /// **'Spam sau reclamă'**
  String get communityReportSpam;

  /// No description provided for @communityReportHarassment.
  ///
  /// In ro, this message translates to:
  /// **'Hărțuire sau insulte'**
  String get communityReportHarassment;

  /// No description provided for @communityReportInappropriate.
  ///
  /// In ro, this message translates to:
  /// **'Conținut nepotrivit'**
  String get communityReportInappropriate;

  /// No description provided for @communityReportDangerous.
  ///
  /// In ro, this message translates to:
  /// **'Sfat periculos'**
  String get communityReportDangerous;

  /// No description provided for @communityReportOther.
  ///
  /// In ro, this message translates to:
  /// **'Altceva'**
  String get communityReportOther;

  /// No description provided for @communityReportConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Raportează'**
  String get communityReportConfirm;

  /// No description provided for @communityBlockName.
  ///
  /// In ro, this message translates to:
  /// **'Blochează pe {name}'**
  String communityBlockName(String name);

  /// No description provided for @communityBlockTitle.
  ///
  /// In ro, this message translates to:
  /// **'Blochezi pe {name}?'**
  String communityBlockTitle(String name);

  /// No description provided for @communityBlockBody.
  ///
  /// In ro, this message translates to:
  /// **'Nu-i vei mai vedea mesajele și antrenamentele. Îl poți debloca oricând din detaliile grupului. Mesajul ajunge și la moderatori.'**
  String get communityBlockBody;

  /// No description provided for @communityBlockConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Blochează'**
  String get communityBlockConfirm;

  /// No description provided for @communityShareTitle.
  ///
  /// In ro, this message translates to:
  /// **'Partajează ultimul antrenament'**
  String get communityShareTitle;

  /// No description provided for @communityShareLead.
  ///
  /// In ro, this message translates to:
  /// **'Grupul vede doar numele antrenamentului, câte exerciții ai făcut și recordurile noi. Fără poze, fără locație.'**
  String get communityShareLead;

  /// No description provided for @communityShareConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Partajează în {group}'**
  String communityShareConfirm(String group);

  /// No description provided for @communityShareNone.
  ///
  /// In ro, this message translates to:
  /// **'Termină un antrenament ca să-l poți partaja.'**
  String get communityShareNone;

  /// No description provided for @communityYouInitials.
  ///
  /// In ro, this message translates to:
  /// **'Tu'**
  String get communityYouInitials;

  /// No description provided for @accountOptional.
  ///
  /// In ro, this message translates to:
  /// **'· opțional'**
  String get accountOptional;

  /// No description provided for @accountEmail.
  ///
  /// In ro, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountEmailPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'nume@exemplu.ro'**
  String get accountEmailPlaceholder;

  /// No description provided for @accountPassword.
  ///
  /// In ro, this message translates to:
  /// **'Parolă'**
  String get accountPassword;

  /// No description provided for @accountShowPassword.
  ///
  /// In ro, this message translates to:
  /// **'Arată parola'**
  String get accountShowPassword;

  /// No description provided for @accountHidePassword.
  ///
  /// In ro, this message translates to:
  /// **'Ascunde parola'**
  String get accountHidePassword;

  /// No description provided for @signUpTitle.
  ///
  /// In ro, this message translates to:
  /// **'Creează-ți contul'**
  String get signUpTitle;

  /// No description provided for @signUpLead.
  ///
  /// In ro, this message translates to:
  /// **'Îți păstrezi planul pe orice telefon și intri în comunitatea din zona ta.'**
  String get signUpLead;

  /// No description provided for @signUpFirstName.
  ///
  /// In ro, this message translates to:
  /// **'Prenume'**
  String get signUpFirstName;

  /// No description provided for @signUpFirstNamePlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'Andrei'**
  String get signUpFirstNamePlaceholder;

  /// No description provided for @signUpLastName.
  ///
  /// In ro, this message translates to:
  /// **'Nume'**
  String get signUpLastName;

  /// No description provided for @signUpLastNamePlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'Popescu'**
  String get signUpLastNamePlaceholder;

  /// No description provided for @signUpCommunityName.
  ///
  /// In ro, this message translates to:
  /// **'În comunitate apari ca „{name}”'**
  String signUpCommunityName(String name);

  /// No description provided for @signUpPasswordPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'Minimum 8 caractere'**
  String get signUpPasswordPlaceholder;

  /// No description provided for @signUpPhone.
  ///
  /// In ro, this message translates to:
  /// **'Telefon'**
  String get signUpPhone;

  /// No description provided for @signUpPhoneNote.
  ///
  /// In ro, this message translates to:
  /// **'· opțional, pentru recuperarea contului'**
  String get signUpPhoneNote;

  /// No description provided for @signUpPhonePrefix.
  ///
  /// In ro, this message translates to:
  /// **'+40'**
  String get signUpPhonePrefix;

  /// No description provided for @signUpPhonePlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'7xx xxx xxx'**
  String get signUpPhonePlaceholder;

  /// No description provided for @signUpLocality.
  ///
  /// In ro, this message translates to:
  /// **'Localitate'**
  String get signUpLocality;

  /// No description provided for @signUpLocalityPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'Caută, ex. Cluj-Napoca'**
  String get signUpLocalityPlaceholder;

  /// No description provided for @signUpLocalityHint.
  ///
  /// In ro, this message translates to:
  /// **'Din lista oficială a localităților. Stabilește grupul tău din comunitate.'**
  String get signUpLocalityHint;

  /// No description provided for @signUpContinue.
  ///
  /// In ro, this message translates to:
  /// **'Continuă'**
  String get signUpContinue;

  /// No description provided for @signUpHaveAccount.
  ///
  /// In ro, this message translates to:
  /// **'Ai deja cont?'**
  String get signUpHaveAccount;

  /// No description provided for @signUpHaveAccountAction.
  ///
  /// In ro, this message translates to:
  /// **'Intră'**
  String get signUpHaveAccountAction;

  /// No description provided for @accountErrorFirstNameMissing.
  ///
  /// In ro, this message translates to:
  /// **'Scrie-ți prenumele.'**
  String get accountErrorFirstNameMissing;

  /// No description provided for @accountErrorNameInvalid.
  ///
  /// In ro, this message translates to:
  /// **'Doar litere, spații, apostrof, punct și cratimă.'**
  String get accountErrorNameInvalid;

  /// No description provided for @accountErrorNameTooLong.
  ///
  /// In ro, this message translates to:
  /// **'Cel mult 40 de caractere.'**
  String get accountErrorNameTooLong;

  /// No description provided for @accountErrorEmailMissing.
  ///
  /// In ro, this message translates to:
  /// **'Scrie adresa de email.'**
  String get accountErrorEmailMissing;

  /// No description provided for @accountErrorEmailInvalid.
  ///
  /// In ro, this message translates to:
  /// **'Adresa de email nu pare corectă.'**
  String get accountErrorEmailInvalid;

  /// No description provided for @accountErrorPasswordMissing.
  ///
  /// In ro, this message translates to:
  /// **'Scrie parola.'**
  String get accountErrorPasswordMissing;

  /// No description provided for @accountErrorPasswordShort.
  ///
  /// In ro, this message translates to:
  /// **'Parola are nevoie de minimum 8 caractere.'**
  String get accountErrorPasswordShort;

  /// No description provided for @accountErrorPhoneInvalid.
  ///
  /// In ro, this message translates to:
  /// **'Scrie un număr românesc, ex. 722 123 456.'**
  String get accountErrorPhoneInvalid;

  /// No description provided for @accountErrorLocalityMissing.
  ///
  /// In ro, this message translates to:
  /// **'Alege localitatea din listă.'**
  String get accountErrorLocalityMissing;

  /// No description provided for @localityTitle.
  ///
  /// In ro, this message translates to:
  /// **'Localitatea ta'**
  String get localityTitle;

  /// No description provided for @localitySubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Din lista oficială a localităților. Stabilește grupul tău din comunitate.'**
  String get localitySubtitle;

  /// No description provided for @localitySubtitleChange.
  ///
  /// In ro, this message translates to:
  /// **'Stabilește grupul tău din Comunitate. Se poate schimba o dată la 30 de zile.'**
  String get localitySubtitleChange;

  /// No description provided for @localityLockedUntil.
  ///
  /// In ro, this message translates to:
  /// **'Poți schimba localitatea din nou de pe {date}.'**
  String localityLockedUntil(String date);

  /// No description provided for @localityChangeRule.
  ///
  /// In ro, this message translates to:
  /// **'Localitatea se poate schimba o dată la 30 de zile, ca grupurile din Comunitate să rămână ale oamenilor din zonă.'**
  String get localityChangeRule;

  /// No description provided for @localitySearchLabel.
  ///
  /// In ro, this message translates to:
  /// **'Caută localitatea'**
  String get localitySearchLabel;

  /// No description provided for @localityTypeMore.
  ///
  /// In ro, this message translates to:
  /// **'Scrie cel puțin 2 litere.'**
  String get localityTypeMore;

  /// No description provided for @localityNone.
  ///
  /// In ro, this message translates to:
  /// **'Nicio localitate găsită. Verifică numele sau caută comuna.'**
  String get localityNone;

  /// No description provided for @localityError.
  ///
  /// In ro, this message translates to:
  /// **'Lista nu s-a încărcat. Verifică internetul și încearcă din nou.'**
  String get localityError;

  /// No description provided for @localityUseLocation.
  ///
  /// In ro, this message translates to:
  /// **'Folosește locația aproximativă'**
  String get localityUseLocation;

  /// No description provided for @localityUseLocationDetail.
  ///
  /// In ro, this message translates to:
  /// **'Găsim localitățile din apropiere, pe telefon'**
  String get localityUseLocationDetail;

  /// No description provided for @localityLocating.
  ///
  /// In ro, this message translates to:
  /// **'Caut localitățile din apropiere…'**
  String get localityLocating;

  /// No description provided for @localityLocationWhy.
  ///
  /// In ro, this message translates to:
  /// **'Ca să-ți propunem localitățile din apropiere, folosim o dată locația aproximativă a telefonului.'**
  String get localityLocationWhy;

  /// No description provided for @localityLocationPrivacy.
  ///
  /// In ro, this message translates to:
  /// **'Calculul se face pe telefon. Coordonatele nu pleacă de pe telefon: în cont ajunge doar localitatea pe care o alegi.'**
  String get localityLocationPrivacy;

  /// No description provided for @localityLocationNotNow.
  ///
  /// In ro, this message translates to:
  /// **'Nu acum'**
  String get localityLocationNotNow;

  /// No description provided for @localityNearby.
  ///
  /// In ro, this message translates to:
  /// **'Lângă tine'**
  String get localityNearby;

  /// No description provided for @localityLocationDenied.
  ///
  /// In ro, this message translates to:
  /// **'Fără acces la locație. Caută localitatea după nume.'**
  String get localityLocationDenied;

  /// No description provided for @localityLocationBlocked.
  ///
  /// In ro, this message translates to:
  /// **'Locația e oprită pentru Forma. O poți porni din Setări sau poți căuta după nume.'**
  String get localityLocationBlocked;

  /// No description provided for @localityLocationServiceOff.
  ///
  /// In ro, this message translates to:
  /// **'Localizarea telefonului e oprită. Pornește-o din setările telefonului sau caută după nume.'**
  String get localityLocationServiceOff;

  /// No description provided for @localityLocationFailed.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut afla locația. Încearcă din nou sau caută după nume.'**
  String get localityLocationFailed;

  /// No description provided for @profileDataSources.
  ///
  /// In ro, this message translates to:
  /// **'Surse de date'**
  String get profileDataSources;

  /// No description provided for @profileDataSourcesValue.
  ///
  /// In ro, this message translates to:
  /// **'SIRUTA, Wikidata, USDA'**
  String get profileDataSourcesValue;

  /// No description provided for @profileGroupHelp.
  ///
  /// In ro, this message translates to:
  /// **'Ajutor și contact'**
  String get profileGroupHelp;

  /// No description provided for @profileSupportEmail.
  ///
  /// In ro, this message translates to:
  /// **'Scrie-ne'**
  String get profileSupportEmail;

  /// No description provided for @profileSupportPage.
  ///
  /// In ro, this message translates to:
  /// **'Pagina de suport'**
  String get profileSupportPage;

  /// No description provided for @profileSupportSubject.
  ///
  /// In ro, this message translates to:
  /// **'Forma: ajutor'**
  String get profileSupportSubject;

  /// No description provided for @profileSupportCopied.
  ///
  /// In ro, this message translates to:
  /// **'Nu am găsit o aplicație de email. Am copiat adresa: {email}'**
  String profileSupportCopied(String email);

  /// No description provided for @dataSourcesTitle.
  ///
  /// In ro, this message translates to:
  /// **'Surse de date'**
  String get dataSourcesTitle;

  /// No description provided for @dataSourcesLead.
  ///
  /// In ro, this message translates to:
  /// **'Forma folosește aceste date publice. Mulțumim celor care le întrețin.'**
  String get dataSourcesLead;

  /// No description provided for @dataSourcesLocalitiesLabel.
  ///
  /// In ro, this message translates to:
  /// **'Lista localităților'**
  String get dataSourcesLocalitiesLabel;

  /// No description provided for @dataSourcesSiruta.
  ///
  /// In ro, this message translates to:
  /// **'INS, registrul SIRUTA 2025'**
  String get dataSourcesSiruta;

  /// No description provided for @dataSourcesCcBy.
  ///
  /// In ro, this message translates to:
  /// **'Licența CC BY 4.0'**
  String get dataSourcesCcBy;

  /// No description provided for @dataSourcesLocalitiesUse.
  ///
  /// In ro, this message translates to:
  /// **'Numele localităților, comunelor, orașelor și județelor, la alegerea localității.'**
  String get dataSourcesLocalitiesUse;

  /// No description provided for @dataSourcesCoordinatesLabel.
  ///
  /// In ro, this message translates to:
  /// **'Coordonatele localităților'**
  String get dataSourcesCoordinatesLabel;

  /// No description provided for @dataSourcesWikidata.
  ///
  /// In ro, this message translates to:
  /// **'Wikidata'**
  String get dataSourcesWikidata;

  /// No description provided for @dataSourcesCc0.
  ///
  /// In ro, this message translates to:
  /// **'Licența CC0 1.0 (domeniu public)'**
  String get dataSourcesCc0;

  /// No description provided for @dataSourcesCoordinatesUse.
  ///
  /// In ro, this message translates to:
  /// **'Folosite doar pe telefon, la „Folosește locația aproximativă”.'**
  String get dataSourcesCoordinatesUse;

  /// No description provided for @dataSourcesFoodLabel.
  ///
  /// In ro, this message translates to:
  /// **'Alimentele'**
  String get dataSourcesFoodLabel;

  /// No description provided for @dataSourcesUsda.
  ///
  /// In ro, this message translates to:
  /// **'USDA FoodData Central'**
  String get dataSourcesUsda;

  /// No description provided for @dataSourcesFoodUse.
  ///
  /// In ro, this message translates to:
  /// **'Caloriile și macronutrienții din jurnalul alimentar. Numele în română sunt ale noastre.'**
  String get dataSourcesFoodUse;

  /// No description provided for @localityKindMunicipality.
  ///
  /// In ro, this message translates to:
  /// **'Municipiu'**
  String get localityKindMunicipality;

  /// No description provided for @localityKindTown.
  ///
  /// In ro, this message translates to:
  /// **'Oraș'**
  String get localityKindTown;

  /// No description provided for @localityKindCommune.
  ///
  /// In ro, this message translates to:
  /// **'Comună'**
  String get localityKindCommune;

  /// No description provided for @localityOfMunicipality.
  ///
  /// In ro, this message translates to:
  /// **'Municipiul {name}'**
  String localityOfMunicipality(String name);

  /// No description provided for @localityOfTown.
  ///
  /// In ro, this message translates to:
  /// **'Orașul {name}'**
  String localityOfTown(String name);

  /// No description provided for @localityOfCommune.
  ///
  /// In ro, this message translates to:
  /// **'Comuna {name}'**
  String localityOfCommune(String name);

  /// No description provided for @localityDetail.
  ///
  /// In ro, this message translates to:
  /// **'{area} · {county}'**
  String localityDetail(String area, String county);

  /// No description provided for @consentsTitle.
  ///
  /// In ro, this message translates to:
  /// **'Acordurile tale'**
  String get consentsTitle;

  /// No description provided for @consentsLead.
  ///
  /// In ro, this message translates to:
  /// **'Alegi tu ce date păstrăm în cont. Le poți schimba oricând din Profil.'**
  String get consentsLead;

  /// No description provided for @consentsTermsTitle.
  ///
  /// In ro, this message translates to:
  /// **'Termeni și confidențialitate'**
  String get consentsTermsTitle;

  /// No description provided for @consentsRequired.
  ///
  /// In ro, this message translates to:
  /// **'OBLIGATORIU'**
  String get consentsRequired;

  /// No description provided for @consentsTermsText.
  ///
  /// In ro, this message translates to:
  /// **'Accept {terms} și {privacy}.'**
  String consentsTermsText(String terms, String privacy);

  /// No description provided for @consentsTermsLink.
  ///
  /// In ro, this message translates to:
  /// **'Termenii de utilizare'**
  String get consentsTermsLink;

  /// No description provided for @consentsPrivacyLink.
  ///
  /// In ro, this message translates to:
  /// **'Politica de confidențialitate'**
  String get consentsPrivacyLink;

  /// No description provided for @consentsTermsSemantic.
  ///
  /// In ro, this message translates to:
  /// **'Accept Termenii și Politica de confidențialitate'**
  String get consentsTermsSemantic;

  /// No description provided for @consentsHealthTitle.
  ///
  /// In ro, this message translates to:
  /// **'Datele de sănătate în cont'**
  String get consentsHealthTitle;

  /// No description provided for @consentsHealthBody.
  ///
  /// In ro, this message translates to:
  /// **'Accidentările, greutățile, istoricul antrenamentelor și datele de nutriție, ca să-ți sincronizăm planul. Fără acord, rămân doar pe acest telefon și aplicația merge la fel.'**
  String get consentsHealthBody;

  /// No description provided for @consentsHealthPhotos.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de progres nu ajung niciodată pe server.'**
  String get consentsHealthPhotos;

  /// No description provided for @consentsHealthSemantic.
  ///
  /// In ro, this message translates to:
  /// **'Sunt de acord ca datele de sănătate să fie salvate în cont'**
  String get consentsHealthSemantic;

  /// No description provided for @consentsOptional.
  ///
  /// In ro, this message translates to:
  /// **'Opționale'**
  String get consentsOptional;

  /// No description provided for @consentsAnalyticsTitle.
  ///
  /// In ro, this message translates to:
  /// **'Statistici anonime'**
  String get consentsAnalyticsTitle;

  /// No description provided for @consentsAnalyticsBody.
  ///
  /// In ro, this message translates to:
  /// **'Statistici de folosire și rapoarte de erori, fără date personale. Ne ajută să vedem ce funcționează și ce se strică.'**
  String get consentsAnalyticsBody;

  /// No description provided for @consentsMarketingTitle.
  ///
  /// In ro, this message translates to:
  /// **'Noutăți prin notificări'**
  String get consentsMarketingTitle;

  /// No description provided for @consentsMarketingBody.
  ///
  /// In ro, this message translates to:
  /// **'Funcții noi și provocări din comunitate.'**
  String get consentsMarketingBody;

  /// No description provided for @consentsRecognitionTitle.
  ///
  /// In ro, this message translates to:
  /// **'Recunoaștere aparate în cloud'**
  String get consentsRecognitionTitle;

  /// No description provided for @consentsRecognitionBody.
  ///
  /// In ro, this message translates to:
  /// **'Poza aparatului, micșorată și fără locație, e analizată de Google Vertex AI, în UE. Nu se păstrează la noi.'**
  String get consentsRecognitionBody;

  /// No description provided for @consentsRecognitionWithdrawNote.
  ///
  /// In ro, this message translates to:
  /// **'Fără acord, la Scanare alegi aparatul din listă, iar pozele nu mai pleacă din telefon.'**
  String get consentsRecognitionWithdrawNote;

  /// No description provided for @recognitionConsentRenewLead.
  ///
  /// In ro, this message translates to:
  /// **'Am schimbat textul acestui acord. Până răspunzi din nou, poza nu pleacă din telefon.'**
  String get recognitionConsentRenewLead;

  /// Acordurile tale: titlul grupului cu acordurile al căror text s-a schimbat (AcorduriTextNou).
  ///
  /// In ro, this message translates to:
  /// **'Au text nou · alege din nou'**
  String get consentsChangedGroup;

  /// No description provided for @consentsOthersGroup.
  ///
  /// In ro, this message translates to:
  /// **'Celelalte'**
  String get consentsOthersGroup;

  /// No description provided for @consentsNewTextTag.
  ///
  /// In ro, this message translates to:
  /// **'TEXT NOU'**
  String get consentsNewTextTag;

  /// Eticheta grupului unui card cu text nou, citită de TalkBack / VoiceOver.
  ///
  /// In ro, this message translates to:
  /// **'{title}, text nou'**
  String consentsRenewalCardSemantics(String title);

  /// No description provided for @consentsRenewalPendingHealth.
  ///
  /// In ro, this message translates to:
  /// **'Până alegi, aceste date rămân doar pe telefon.'**
  String get consentsRenewalPendingHealth;

  /// No description provided for @consentsRenewalPendingAnalytics.
  ///
  /// In ro, this message translates to:
  /// **'Până alegi, statisticile sunt oprite.'**
  String get consentsRenewalPendingAnalytics;

  /// No description provided for @consentsRenewalPendingMarketing.
  ///
  /// In ro, this message translates to:
  /// **'Până alegi, nu primești noutăți.'**
  String get consentsRenewalPendingMarketing;

  /// No description provided for @consentsRenewalPendingRecognition.
  ///
  /// In ro, this message translates to:
  /// **'Până alegi, pozele aparatelor nu pleacă din telefon.'**
  String get consentsRenewalPendingRecognition;

  /// No description provided for @consentsRenewalWillAccept.
  ///
  /// In ro, this message translates to:
  /// **'Vei accepta textul nou.'**
  String get consentsRenewalWillAccept;

  /// No description provided for @consentsRenewalStaysOff.
  ///
  /// In ro, this message translates to:
  /// **'Rămâne oprit.'**
  String get consentsRenewalStaysOff;

  /// No description provided for @consentsRenewalRead.
  ///
  /// In ro, this message translates to:
  /// **'Citește textul nou'**
  String get consentsRenewalRead;

  /// No description provided for @consentsTermsRowText.
  ///
  /// In ro, this message translates to:
  /// **'Obligatoriu. Acceptat la crearea contului; îl retragi doar ștergând contul.'**
  String get consentsTermsRowText;

  /// No description provided for @consentsTermsAcceptedIcon.
  ///
  /// In ro, this message translates to:
  /// **'Acceptat'**
  String get consentsTermsAcceptedIcon;

  /// No description provided for @consentsHealthShort.
  ///
  /// In ro, this message translates to:
  /// **'Accidentările, greutățile, istoricul antrenamentelor și datele de nutriție, ca să-ți sincronizăm planul. Pozele de progres nu ajung niciodată pe server.'**
  String get consentsHealthShort;

  /// No description provided for @analyticsRenewalLead.
  ///
  /// In ro, this message translates to:
  /// **'Am schimbat textul acestui acord. Până alegi din nou, statisticile sunt oprite.'**
  String get analyticsRenewalLead;

  /// No description provided for @consentRenewalDetails.
  ///
  /// In ro, this message translates to:
  /// **'Detalii în Politica de confidențialitate'**
  String get consentRenewalDetails;

  /// Bannerul unic de pe Azi pentru acordurile cu text nou (AziBannerAcorduri).
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{Am schimbat textul unui acord} few{Am schimbat textul a {count} acorduri} other{Am schimbat textul a {count} de acorduri}}'**
  String consentRenewalBannerTitle(int count);

  /// Bucată din textul bannerului: ce e oprit până la răspuns. Se pune în consentRenewalUntil1/2/3.
  ///
  /// In ro, this message translates to:
  /// **'datele de sănătate nu se sincronizează'**
  String get consentRenewalStopsHealth;

  /// No description provided for @consentRenewalStopsAnalytics.
  ///
  /// In ro, this message translates to:
  /// **'statisticile sunt oprite'**
  String get consentRenewalStopsAnalytics;

  /// No description provided for @consentRenewalStopsMarketing.
  ///
  /// In ro, this message translates to:
  /// **'nu primești noutăți'**
  String get consentRenewalStopsMarketing;

  /// No description provided for @consentRenewalUntil1.
  ///
  /// In ro, this message translates to:
  /// **'Până alegi, {first}.'**
  String consentRenewalUntil1(String first);

  /// No description provided for @consentRenewalUntil2.
  ///
  /// In ro, this message translates to:
  /// **'Până alegi, {first} și {second}.'**
  String consentRenewalUntil2(String first, String second);

  /// No description provided for @consentRenewalUntil3.
  ///
  /// In ro, this message translates to:
  /// **'Până alegi, {first}, {second} și {third}.'**
  String consentRenewalUntil3(String first, String second, String third);

  /// No description provided for @consentRenewalSee.
  ///
  /// In ro, this message translates to:
  /// **'Vezi'**
  String get consentRenewalSee;

  /// No description provided for @consentRenewalAccept.
  ///
  /// In ro, this message translates to:
  /// **'Accept'**
  String get consentRenewalAccept;

  /// No description provided for @consentRenewalDecline.
  ///
  /// In ro, this message translates to:
  /// **'Nu accept'**
  String get consentRenewalDecline;

  /// No description provided for @healthRenewalLead.
  ///
  /// In ro, this message translates to:
  /// **'Am schimbat textul acestui acord. Până alegi din nou, datele de sănătate nu se mai sincronizează. Cele de pe telefon rămân.'**
  String get healthRenewalLead;

  /// No description provided for @healthRenewalDeclineNote.
  ///
  /// In ro, this message translates to:
  /// **'La „Nu accept”, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.'**
  String get healthRenewalDeclineNote;

  /// No description provided for @marketingRenewalLead.
  ///
  /// In ro, this message translates to:
  /// **'Am schimbat textul acestui acord. Până alegi din nou, nu primești noutăți.'**
  String get marketingRenewalLead;

  /// No description provided for @profileHealthRenewal.
  ///
  /// In ro, this message translates to:
  /// **'Oprite: textul acordului s-a schimbat'**
  String get profileHealthRenewal;

  /// No description provided for @consentsCreate.
  ///
  /// In ro, this message translates to:
  /// **'Creează contul'**
  String get consentsCreate;

  /// No description provided for @consentsHintRequired.
  ///
  /// In ro, this message translates to:
  /// **'Bifează Termenii și confidențialitatea ca să continui.'**
  String get consentsHintRequired;

  /// No description provided for @consentsHintSaved.
  ///
  /// In ro, this message translates to:
  /// **'Salvăm data și versiunea fiecărui acord.'**
  String get consentsHintSaved;

  /// No description provided for @consentsDocumentsError.
  ///
  /// In ro, this message translates to:
  /// **'Acordurile nu s-au încărcat. Verifică internetul și încearcă din nou.'**
  String get consentsDocumentsError;

  /// No description provided for @accountRetry.
  ///
  /// In ro, this message translates to:
  /// **'Încearcă din nou'**
  String get accountRetry;

  /// No description provided for @confirmTitle.
  ///
  /// In ro, this message translates to:
  /// **'Verifică-ți emailul'**
  String get confirmTitle;

  /// No description provided for @confirmBody.
  ///
  /// In ro, this message translates to:
  /// **'Am trimis un link de confirmare la {email}. Deschide-l ca să-ți activezi contul.'**
  String confirmBody(String email);

  /// No description provided for @confirmStep1.
  ///
  /// In ro, this message translates to:
  /// **'Deschide emailul de la Forma.'**
  String get confirmStep1;

  /// No description provided for @confirmStep2.
  ///
  /// In ro, this message translates to:
  /// **'Apasă „Confirmă contul”. Aplicația se deschide singură.'**
  String get confirmStep2;

  /// No description provided for @confirmStep3.
  ///
  /// In ro, this message translates to:
  /// **'Nu-l găsești? Uită-te și în Spam sau Promoții.'**
  String get confirmStep3;

  /// No description provided for @confirmOffline.
  ///
  /// In ro, this message translates to:
  /// **'Până confirmi, aplicația merge normal pe acest telefon.'**
  String get confirmOffline;

  /// No description provided for @confirmOpenEmail.
  ///
  /// In ro, this message translates to:
  /// **'Deschide aplicația de email'**
  String get confirmOpenEmail;

  /// No description provided for @confirmOpenEmailFailed.
  ///
  /// In ro, this message translates to:
  /// **'Nu am găsit o aplicație de email pe telefon. Deschide emailul de pe alt dispozitiv.'**
  String get confirmOpenEmailFailed;

  /// No description provided for @confirmResend.
  ///
  /// In ro, this message translates to:
  /// **'Retrimite emailul'**
  String get confirmResend;

  /// No description provided for @confirmResendIn.
  ///
  /// In ro, this message translates to:
  /// **'Retrimite emailul · {time}'**
  String confirmResendIn(String time);

  /// No description provided for @confirmResent.
  ///
  /// In ro, this message translates to:
  /// **'Ți-am trimis din nou emailul.'**
  String get confirmResent;

  /// No description provided for @confirmWrongAddress.
  ///
  /// In ro, this message translates to:
  /// **'Am greșit adresa'**
  String get confirmWrongAddress;

  /// No description provided for @signInTitle.
  ///
  /// In ro, this message translates to:
  /// **'Bine ai revenit'**
  String get signInTitle;

  /// No description provided for @signInLead.
  ///
  /// In ro, this message translates to:
  /// **'Intră în cont ca să-ți aduci planul, istoricul și grupul din comunitate.'**
  String get signInLead;

  /// No description provided for @signInPasswordPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'Parola ta'**
  String get signInPasswordPlaceholder;

  /// No description provided for @signInForgot.
  ///
  /// In ro, this message translates to:
  /// **'Ai uitat parola?'**
  String get signInForgot;

  /// No description provided for @signInResetTitle.
  ///
  /// In ro, this message translates to:
  /// **'Resetează parola'**
  String get signInResetTitle;

  /// No description provided for @signInResetBody.
  ///
  /// In ro, this message translates to:
  /// **'Îți trimitem un link pe email. Din motive de siguranță, linkul e valabil o oră.'**
  String get signInResetBody;

  /// No description provided for @signInResetSend.
  ///
  /// In ro, this message translates to:
  /// **'Trimite linkul'**
  String get signInResetSend;

  /// No description provided for @signInResetSent.
  ///
  /// In ro, this message translates to:
  /// **'Dacă există un cont cu {email}, linkul e pe drum. Verifică și Spam sau Promoții.'**
  String signInResetSent(String email);

  /// No description provided for @signInSubmit.
  ///
  /// In ro, this message translates to:
  /// **'Intră'**
  String get signInSubmit;

  /// No description provided for @signInNoAccount.
  ///
  /// In ro, this message translates to:
  /// **'Nu ai cont?'**
  String get signInNoAccount;

  /// No description provided for @signInNoAccountAction.
  ///
  /// In ro, this message translates to:
  /// **'Creează unul'**
  String get signInNoAccountAction;

  /// No description provided for @newPasswordTitle.
  ///
  /// In ro, this message translates to:
  /// **'Parolă nouă'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordLead.
  ///
  /// In ro, this message translates to:
  /// **'Alege o parolă nouă pentru contul tău.'**
  String get newPasswordLead;

  /// No description provided for @newPasswordLabel.
  ///
  /// In ro, this message translates to:
  /// **'Parola nouă'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordSave.
  ///
  /// In ro, this message translates to:
  /// **'Salvează parola'**
  String get newPasswordSave;

  /// No description provided for @accountFailureInvalidCredentials.
  ///
  /// In ro, this message translates to:
  /// **'Emailul sau parola nu se potrivesc.'**
  String get accountFailureInvalidCredentials;

  /// No description provided for @accountFailureEmailNotConfirmed.
  ///
  /// In ro, this message translates to:
  /// **'Confirmă-ți întâi emailul, din linkul primit când ți-ai creat contul.'**
  String get accountFailureEmailNotConfirmed;

  /// No description provided for @accountFailureWeakPassword.
  ///
  /// In ro, this message translates to:
  /// **'Parola e prea ușor de ghicit. Alege alta.'**
  String get accountFailureWeakPassword;

  /// No description provided for @accountFailureRateLimited.
  ///
  /// In ro, this message translates to:
  /// **'Prea multe încercări. Mai încearcă peste un minut.'**
  String get accountFailureRateLimited;

  /// No description provided for @accountFailureNetwork.
  ///
  /// In ro, this message translates to:
  /// **'Nu ne putem conecta. Verifică internetul și încearcă din nou.'**
  String get accountFailureNetwork;

  /// No description provided for @accountFailureRejected.
  ///
  /// In ro, this message translates to:
  /// **'Serverul n-a acceptat datele. Verifică formularul și încearcă din nou.'**
  String get accountFailureRejected;

  /// No description provided for @accountFailureLinkExpired.
  ///
  /// In ro, this message translates to:
  /// **'Linkul a expirat sau a fost deja folosit. Cere unul nou.'**
  String get accountFailureLinkExpired;

  /// No description provided for @accountFailureAgeLocked.
  ///
  /// In ro, this message translates to:
  /// **'Categoria de vârstă nu se mai poate schimba în sus.'**
  String get accountFailureAgeLocked;

  /// No description provided for @accountFailureLocalityTooSoon.
  ///
  /// In ro, this message translates to:
  /// **'Localitatea s-a schimbat de curând. O poți schimba din nou peste câteva zile.'**
  String get accountFailureLocalityTooSoon;

  /// No description provided for @accountFailureUnknown.
  ///
  /// In ro, this message translates to:
  /// **'Ceva n-a mers. Încearcă din nou.'**
  String get accountFailureUnknown;

  /// No description provided for @profileAccountCreate.
  ///
  /// In ro, this message translates to:
  /// **'Creează-ți contul'**
  String get profileAccountCreate;

  /// No description provided for @profileAccountSignIn.
  ///
  /// In ro, this message translates to:
  /// **'Intră în cont'**
  String get profileAccountSignIn;

  /// No description provided for @profileAccountEmail.
  ///
  /// In ro, this message translates to:
  /// **'Cont: {email}'**
  String profileAccountEmail(String email);

  /// No description provided for @profileSignOut.
  ///
  /// In ro, this message translates to:
  /// **'Deconectează-te'**
  String get profileSignOut;

  /// No description provided for @profileChangeAvatar.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă avatarul'**
  String get profileChangeAvatar;

  /// No description provided for @profileSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'{locality} · membru din {month}'**
  String profileSubtitle(String locality, String month);

  /// No description provided for @profileCommunityNote.
  ///
  /// In ro, this message translates to:
  /// **'În comunitate se văd doar avatarul, prenumele și inițiala.'**
  String get profileCommunityNote;

  /// No description provided for @profileGuestTitle.
  ///
  /// In ro, this message translates to:
  /// **'Profil'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Fără cont · totul rămâne pe acest telefon'**
  String get profileGuestSubtitle;

  /// No description provided for @profileGroupAccount.
  ///
  /// In ro, this message translates to:
  /// **'Cont'**
  String get profileGroupAccount;

  /// No description provided for @profileGroupTraining.
  ///
  /// In ro, this message translates to:
  /// **'Antrenament'**
  String get profileGroupTraining;

  /// No description provided for @profileGroupPrivacy.
  ///
  /// In ro, this message translates to:
  /// **'Confidențialitate'**
  String get profileGroupPrivacy;

  /// No description provided for @profilePersonalData.
  ///
  /// In ro, this message translates to:
  /// **'Date personale'**
  String get profilePersonalData;

  /// No description provided for @profileLocality.
  ///
  /// In ro, this message translates to:
  /// **'Localitate'**
  String get profileLocality;

  /// No description provided for @profileAvatar.
  ///
  /// In ro, this message translates to:
  /// **'Avatar'**
  String get profileAvatar;

  /// Valoarea rândului „Datele de antrenament” când contul are alt plan decât telefonul (AduPlanul).
  ///
  /// In ro, this message translates to:
  /// **'Două planuri'**
  String get profileHealthTwoPlans;

  /// Bannerul de pe Azi cât timp contul și telefonul au planuri diferite (AduPlanul).
  ///
  /// In ro, this message translates to:
  /// **'Ai două planuri'**
  String get todayTwoPlansBanner;

  /// No description provided for @todayTwoPlansBannerDetail.
  ///
  /// In ro, this message translates to:
  /// **'Din cont și de pe telefon'**
  String get todayTwoPlansBannerDetail;

  /// În dreapta bannerului: deschide ecranul „Ai două planuri”.
  ///
  /// In ro, this message translates to:
  /// **'Alege'**
  String get todayTwoPlansChoose;

  /// No description provided for @twoPlansTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ai două planuri'**
  String get twoPlansTitle;

  /// No description provided for @twoPlansLead.
  ///
  /// In ro, this message translates to:
  /// **'Contul are un plan salvat de pe alt telefon. Alege pe care îl folosești de acum.'**
  String get twoPlansLead;

  /// Numele grupului de carduri radio, pentru cititorul de ecran.
  ///
  /// In ro, this message translates to:
  /// **'Planul folosit pe acest telefon'**
  String get twoPlansGroupLabel;

  /// No description provided for @twoPlansFromAccount.
  ///
  /// In ro, this message translates to:
  /// **'Din cont'**
  String get twoPlansFromAccount;

  /// No description provided for @twoPlansOnPhone.
  ///
  /// In ro, this message translates to:
  /// **'Pe acest telefon'**
  String get twoPlansOnPhone;

  /// {when}: azi, ieri, ziua săptămânii (cu literă mică) sau data.
  ///
  /// In ro, this message translates to:
  /// **'salvat {when}, alt telefon'**
  String twoPlansSavedAccount(String when);

  /// No description provided for @twoPlansCreatedPhone.
  ///
  /// In ro, this message translates to:
  /// **'creat {when}'**
  String twoPlansCreatedPhone(String when);

  /// No description provided for @twoPlansToday.
  ///
  /// In ro, this message translates to:
  /// **'azi'**
  String get twoPlansToday;

  /// No description provided for @twoPlansYesterday.
  ///
  /// In ro, this message translates to:
  /// **'ieri'**
  String get twoPlansYesterday;

  /// No description provided for @twoPlansMeta.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{1 zi} few{{count} zile} other{{count} de zile}} pe săptămână · {profile}'**
  String twoPlansMeta(int count, String profile);

  /// No description provided for @twoPlansWorkouts.
  ///
  /// In ro, this message translates to:
  /// **'antrenamente'**
  String get twoPlansWorkouts;

  /// No description provided for @twoPlansRecords.
  ///
  /// In ro, this message translates to:
  /// **'recorduri'**
  String get twoPlansRecords;

  /// No description provided for @twoPlansLast.
  ///
  /// In ro, this message translates to:
  /// **'ultimul'**
  String get twoPlansLast;

  /// Fără antrenament încă.
  ///
  /// In ro, this message translates to:
  /// **'—'**
  String get twoPlansNone;

  /// No description provided for @twoPlansNoteAccount.
  ///
  /// In ro, this message translates to:
  /// **'Istoricul și recordurile de pe ambele se păstrează. Se schimbă doar planul activ: planul creat {when} pe acest telefon se înlocuiește.'**
  String twoPlansNoteAccount(String when);

  /// No description provided for @twoPlansNotePhone.
  ///
  /// In ro, this message translates to:
  /// **'Istoricul și recordurile de pe ambele se păstrează. Se schimbă doar planul activ: planul salvat în cont se înlocuiește cu acesta, și pe celălalt telefon.'**
  String get twoPlansNotePhone;

  /// No description provided for @twoPlansUseAccount.
  ///
  /// In ro, this message translates to:
  /// **'Folosește planul din cont'**
  String get twoPlansUseAccount;

  /// No description provided for @twoPlansKeepPhone.
  ///
  /// In ro, this message translates to:
  /// **'Păstrează planul de pe telefon'**
  String get twoPlansKeepPhone;

  /// No description provided for @twoPlansFailed.
  ///
  /// In ro, this message translates to:
  /// **'Alegerea nu s-a salvat. Verifică internetul și încearcă din nou.'**
  String get twoPlansFailed;

  /// Sub cifrele de pe carduri: de când se numără antrenamentele și recordurile (data de start a planului).
  ///
  /// In ro, this message translates to:
  /// **'de la {date}'**
  String twoPlansSince(String date);

  /// Ce citește cititorul de ecran pentru un card.
  ///
  /// In ro, this message translates to:
  /// **'{where}, {saved}. {plan}, {meta}. {workouts} {workoutsLabel}, {records} {recordsLabel}, {since}, {lastLabel}: {last}'**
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
  );

  /// No description provided for @profileRedoPlan.
  ///
  /// In ro, this message translates to:
  /// **'Refă planul'**
  String get profileRedoPlan;

  /// Valoarea rândului „Refă planul” din Profil: profilul de echipament și data de start a planului (ex. „Sală · din 18 dec.”).
  ///
  /// In ro, this message translates to:
  /// **'{profile} · din {date}'**
  String profileRedoPlanValue(String profile, String date);

  /// Rândul de deasupra titlului în foaia „Refaci planul?” (RefaPlanul).
  ///
  /// In ro, this message translates to:
  /// **'Planul de acum · din {date}'**
  String redoPlanEyebrow(String date);

  /// No description provided for @redoPlanTitle.
  ///
  /// In ro, this message translates to:
  /// **'Refaci planul?'**
  String get redoPlanTitle;

  /// No description provided for @redoPlanBody.
  ///
  /// In ro, this message translates to:
  /// **'Reiei pașii de la echipament: fotografiezi aparatele, verifici greutățile și alegi zilele. Durează cam 3 minute.'**
  String get redoPlanBody;

  /// No description provided for @redoPlanKeeps.
  ///
  /// In ro, this message translates to:
  /// **'Rămân'**
  String get redoPlanKeeps;

  /// No description provided for @redoPlanKeepHistory.
  ///
  /// In ro, this message translates to:
  /// **'Istoricul antrenamentelor și recordurile'**
  String get redoPlanKeepHistory;

  /// No description provided for @redoPlanKeepWeights.
  ///
  /// In ro, this message translates to:
  /// **'Greutățile la care ai ajuns, ca punct de plecare'**
  String get redoPlanKeepWeights;

  /// No description provided for @redoPlanKeepSettings.
  ///
  /// In ro, this message translates to:
  /// **'Seria, pozele de progres și setările calendarului'**
  String get redoPlanKeepSettings;

  /// No description provided for @redoPlanChanges.
  ///
  /// In ro, this message translates to:
  /// **'Se schimbă'**
  String get redoPlanChanges;

  /// No description provided for @redoPlanChangeDetail.
  ///
  /// In ro, this message translates to:
  /// **'Planul de acum se încheie azi. Antrenamentele viitoare din calendar se înlocuiesc cu cele noi.'**
  String get redoPlanChangeDetail;

  /// No description provided for @redoPlanConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Refă planul'**
  String get redoPlanConfirm;

  /// No description provided for @redoPlanCancel.
  ///
  /// In ro, this message translates to:
  /// **'Renunță'**
  String get redoPlanCancel;

  /// No description provided for @profileCalendar.
  ///
  /// In ro, this message translates to:
  /// **'Calendar'**
  String get profileCalendar;

  /// No description provided for @profileCalendarOn.
  ///
  /// In ro, this message translates to:
  /// **'Pornit · {time}'**
  String profileCalendarOn(String time);

  /// No description provided for @profileCalendarOff.
  ///
  /// In ro, this message translates to:
  /// **'Oprit'**
  String get profileCalendarOff;

  /// No description provided for @profilePhotos.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de progres'**
  String get profilePhotos;

  /// No description provided for @profilePhotosValue.
  ///
  /// In ro, this message translates to:
  /// **'{day}, la {weeks} săpt.'**
  String profilePhotosValue(String day, String weeks);

  /// No description provided for @profilePhotosOff.
  ///
  /// In ro, this message translates to:
  /// **'Reminder oprit'**
  String get profilePhotosOff;

  /// No description provided for @profileConsents.
  ///
  /// In ro, this message translates to:
  /// **'Acorduri'**
  String get profileConsents;

  /// No description provided for @profileConsentsValue.
  ///
  /// In ro, this message translates to:
  /// **'{active} din {total} active'**
  String profileConsentsValue(String active, String total);

  /// No description provided for @profileCorrectAgeValue.
  ///
  /// In ro, this message translates to:
  /// **'o singură dată'**
  String get profileCorrectAgeValue;

  /// No description provided for @profileLoadFailed.
  ///
  /// In ro, this message translates to:
  /// **'Profilul nu s-a încărcat. Verifică internetul și încearcă din nou.'**
  String get profileLoadFailed;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In ro, this message translates to:
  /// **'Șterge contul'**
  String get profileDeleteAccount;

  /// No description provided for @deleteAccountCalendarNote.
  ///
  /// In ro, this message translates to:
  /// **'Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar, ca să ștergem evenimentele Forma.'**
  String get deleteAccountCalendarNote;

  /// No description provided for @deleteAccountCancel.
  ///
  /// In ro, this message translates to:
  /// **'Renunță'**
  String get deleteAccountCancel;

  /// No description provided for @avatarTitle.
  ///
  /// In ro, this message translates to:
  /// **'Avatarul tău'**
  String get avatarTitle;

  /// No description provided for @avatarPreviewLabel.
  ///
  /// In ro, this message translates to:
  /// **'Avatarul ales'**
  String get avatarPreviewLabel;

  /// No description provided for @avatarLead.
  ///
  /// In ro, this message translates to:
  /// **'Așa apari în comunitate, lângă mesajele tale.'**
  String get avatarLead;

  /// No description provided for @avatarPick.
  ///
  /// In ro, this message translates to:
  /// **'Alege unul'**
  String get avatarPick;

  /// No description provided for @avatarGroupLabel.
  ///
  /// In ro, this message translates to:
  /// **'Avatare'**
  String get avatarGroupLabel;

  /// No description provided for @avatarNote.
  ///
  /// In ro, this message translates to:
  /// **'Poza reală de profil va veni într-o versiune viitoare. Pozele de progres nu pot fi folosite ca avatar.'**
  String get avatarNote;

  /// No description provided for @avatarSave.
  ///
  /// In ro, this message translates to:
  /// **'Salvează avatarul'**
  String get avatarSave;

  /// No description provided for @avatarSilhouette.
  ///
  /// In ro, this message translates to:
  /// **'Siluetă, {hair}, fundal {background}'**
  String avatarSilhouette(String hair, String background);

  /// No description provided for @avatarInitials.
  ///
  /// In ro, this message translates to:
  /// **'Inițiale pe fundal {background}'**
  String avatarInitials(String background);

  /// No description provided for @avatarHairShort.
  ///
  /// In ro, this message translates to:
  /// **'păr scurt'**
  String get avatarHairShort;

  /// No description provided for @avatarHairLong.
  ///
  /// In ro, this message translates to:
  /// **'păr lung'**
  String get avatarHairLong;

  /// No description provided for @avatarHairBun.
  ///
  /// In ro, this message translates to:
  /// **'coc'**
  String get avatarHairBun;

  /// No description provided for @avatarHairCurly.
  ///
  /// In ro, this message translates to:
  /// **'păr creț'**
  String get avatarHairCurly;

  /// No description provided for @avatarHairSidePart.
  ///
  /// In ro, this message translates to:
  /// **'cărare laterală'**
  String get avatarHairSidePart;

  /// No description provided for @avatarHairNone.
  ///
  /// In ro, this message translates to:
  /// **'fără păr'**
  String get avatarHairNone;

  /// No description provided for @avatarBgLime.
  ///
  /// In ro, this message translates to:
  /// **'lime'**
  String get avatarBgLime;

  /// No description provided for @avatarBgInk.
  ///
  /// In ro, this message translates to:
  /// **'negru'**
  String get avatarBgInk;

  /// No description provided for @avatarBgViolet.
  ///
  /// In ro, this message translates to:
  /// **'mov'**
  String get avatarBgViolet;

  /// No description provided for @avatarBgBlue.
  ///
  /// In ro, this message translates to:
  /// **'albastru'**
  String get avatarBgBlue;

  /// No description provided for @avatarBgCoral.
  ///
  /// In ro, this message translates to:
  /// **'coral'**
  String get avatarBgCoral;

  /// No description provided for @avatarBgGrey.
  ///
  /// In ro, this message translates to:
  /// **'gri'**
  String get avatarBgGrey;

  /// No description provided for @avatarBgPink.
  ///
  /// In ro, this message translates to:
  /// **'roz'**
  String get avatarBgPink;

  /// No description provided for @personalTitle.
  ///
  /// In ro, this message translates to:
  /// **'Date personale'**
  String get personalTitle;

  /// No description provided for @personalLead.
  ///
  /// In ro, this message translates to:
  /// **'Numele apar în comunitate ca prenume și inițială. Telefonul e doar pentru recuperarea contului.'**
  String get personalLead;

  /// No description provided for @personalEmailNote.
  ///
  /// In ro, this message translates to:
  /// **'Emailul contului nu se poate schimba încă din aplicație.'**
  String get personalEmailNote;

  /// No description provided for @personalSave.
  ///
  /// In ro, this message translates to:
  /// **'Salvează'**
  String get personalSave;

  /// No description provided for @consentsManageSave.
  ///
  /// In ro, this message translates to:
  /// **'Salvează acordurile'**
  String get consentsManageSave;

  /// No description provided for @consentsTermsAccepted.
  ///
  /// In ro, this message translates to:
  /// **'Acceptate la crearea contului. Le retragi doar ștergând contul.'**
  String get consentsTermsAccepted;

  /// No description provided for @consentsHealthOffNote.
  ///
  /// In ro, this message translates to:
  /// **'Fără acord, datele de sănătate rămân doar pe acest telefon.'**
  String get consentsHealthOffNote;

  /// No description provided for @sessionOptionsMeta.
  ///
  /// In ro, this message translates to:
  /// **'{day} · {length}'**
  String sessionOptionsMeta(String day, String length);

  /// No description provided for @sessionMoveTitle.
  ///
  /// In ro, this message translates to:
  /// **'Mută pe altă zi'**
  String get sessionMoveTitle;

  /// No description provided for @sessionMoveSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Alegi o zi liberă din săptămâna asta.'**
  String get sessionMoveSubtitle;

  /// No description provided for @sessionSkipTitle.
  ///
  /// In ro, this message translates to:
  /// **'Sari peste'**
  String get sessionSkipTitle;

  /// No description provided for @sessionSkipMovesTo.
  ///
  /// In ro, this message translates to:
  /// **'{session} trece pe {day}. Seria și progresia nu se pierd.'**
  String sessionSkipMovesTo(String session, String day);

  /// No description provided for @sessionSkipDropped.
  ///
  /// In ro, this message translates to:
  /// **'{session} nu mai încape săptămâna asta. Seria și progresia nu se pierd.'**
  String sessionSkipDropped(String session);

  /// No description provided for @sessionStreakNote.
  ///
  /// In ro, this message translates to:
  /// **'Seria ta: {streak}. O săptămână fără antrenament poate fi „pauză” o dată la 4 săptămâni, fără să pierzi seria.'**
  String sessionStreakNote(String streak);

  /// No description provided for @sessionPauseNote.
  ///
  /// In ro, this message translates to:
  /// **'O săptămână fără antrenament poate fi „pauză” o dată la 4 săptămâni, fără să pierzi seria.'**
  String get sessionPauseNote;

  /// No description provided for @sessionPauseUsedNote.
  ///
  /// In ro, this message translates to:
  /// **'Seria ta: {streak}. Pauza e folosită; următoarea e disponibilă din {date}.'**
  String sessionPauseUsedNote(String streak, String date);

  /// No description provided for @sessionExtraPrompt.
  ///
  /// In ro, this message translates to:
  /// **'Ai chef de încă o sesiune într-o zi liberă?'**
  String get sessionExtraPrompt;

  /// No description provided for @todayOptionsLink.
  ///
  /// In ro, this message translates to:
  /// **'Mută sau sari peste'**
  String get todayOptionsLink;

  /// Rândul de sub săptămână pe Azi, după „Sari peste” (AziSarit).
  ///
  /// In ro, this message translates to:
  /// **'Ai sărit peste ziua asta'**
  String get todaySkippedTitle;

  /// No description provided for @todaySkippedDetail.
  ///
  /// In ro, this message translates to:
  /// **'Poți anula până la miezul nopții.'**
  String get todaySkippedDetail;

  /// Butonul care anulează „Sari peste” de azi.
  ///
  /// In ro, this message translates to:
  /// **'Anulează'**
  String get todaySkippedUndo;

  /// Mesajul scurt (3 s) după „Anulează”.
  ///
  /// In ro, this message translates to:
  /// **'Antrenamentul de azi e din nou în plan.'**
  String get todaySkippedUndone;

  /// No description provided for @todayRestEyebrow.
  ///
  /// In ro, this message translates to:
  /// **'Azi · zi liberă'**
  String get todayRestEyebrow;

  /// Titlul cardului luminos după „Sari peste”; {day} = ziua săptămânii a sesiunii următoare, cu literă mică (ro).
  ///
  /// In ro, this message translates to:
  /// **'Odihnește-te,\nreluăm {day}'**
  String todayRestTitle(String day);

  /// No description provided for @todayRestSession.
  ///
  /// In ro, this message translates to:
  /// **'{session} · {length}'**
  String todayRestSession(String session, String length);

  /// No description provided for @todayRestNote.
  ///
  /// In ro, this message translates to:
  /// **'Seria și progresia rămân neschimbate.'**
  String get todayRestNote;

  /// No description provided for @todayPauseUsed.
  ///
  /// In ro, this message translates to:
  /// **'Pauză folosită · următoarea disponibilă din {date}'**
  String todayPauseUsed(String date);

  /// No description provided for @todayDaySkipped.
  ///
  /// In ro, this message translates to:
  /// **'{day}, sărit'**
  String todayDaySkipped(String day);

  /// No description provided for @planWeekMoved.
  ///
  /// In ro, this message translates to:
  /// **'Săptămâna asta: mutat pe {day}'**
  String planWeekMoved(String day);

  /// No description provided for @planWeekSkipped.
  ///
  /// In ro, this message translates to:
  /// **'Săptămâna asta: sărit'**
  String get planWeekSkipped;

  /// No description provided for @moveHeader.
  ///
  /// In ro, this message translates to:
  /// **'Mută antrenamentul'**
  String get moveHeader;

  /// No description provided for @moveTitle.
  ///
  /// In ro, this message translates to:
  /// **'Când îl faci?'**
  String get moveTitle;

  /// No description provided for @moveSubtitleToday.
  ///
  /// In ro, this message translates to:
  /// **'{session}, {length}. Poți alege azi sau o zi liberă de până duminică.'**
  String moveSubtitleToday(String session, String length);

  /// No description provided for @moveSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'{session}, {length}. Poți alege o zi liberă de azi până duminică.'**
  String moveSubtitle(String session, String length);

  /// No description provided for @moveDaysLabel.
  ///
  /// In ro, this message translates to:
  /// **'Zile disponibile'**
  String get moveDaysLabel;

  /// No description provided for @moveRecommended.
  ///
  /// In ro, this message translates to:
  /// **'Recomandat'**
  String get moveRecommended;

  /// No description provided for @moveDayToday.
  ///
  /// In ro, this message translates to:
  /// **'Azi, {date}'**
  String moveDayToday(String date);

  /// No description provided for @movePlannedDay.
  ///
  /// In ro, this message translates to:
  /// **'Ziua planificată'**
  String get movePlannedDay;

  /// No description provided for @moveNoWorkoutDay.
  ///
  /// In ro, this message translates to:
  /// **'Zi fără antrenament'**
  String get moveNoWorkoutDay;

  /// No description provided for @moveFreeAt.
  ///
  /// In ro, this message translates to:
  /// **'liber la {time}'**
  String moveFreeAt(String time);

  /// No description provided for @moveFreeAllDay.
  ///
  /// In ro, this message translates to:
  /// **'liber toată ziua'**
  String get moveFreeAllDay;

  /// No description provided for @moveFreeWholeMorning.
  ///
  /// In ro, this message translates to:
  /// **'liber toată dimineața'**
  String get moveFreeWholeMorning;

  /// No description provided for @moveFreeWholeAfternoon.
  ///
  /// In ro, this message translates to:
  /// **'liber toată după-amiaza'**
  String get moveFreeWholeAfternoon;

  /// No description provided for @moveFreeWholeEvening.
  ///
  /// In ro, this message translates to:
  /// **'liber toată seara'**
  String get moveFreeWholeEvening;

  /// No description provided for @moveFreeMorning.
  ///
  /// In ro, this message translates to:
  /// **'liber dimineața'**
  String get moveFreeMorning;

  /// No description provided for @moveFreeAfternoon.
  ///
  /// In ro, this message translates to:
  /// **'liber după-amiaza'**
  String get moveFreeAfternoon;

  /// No description provided for @moveFreeEvening.
  ///
  /// In ro, this message translates to:
  /// **'liber seara'**
  String get moveFreeEvening;

  /// No description provided for @moveBusy.
  ///
  /// In ro, this message translates to:
  /// **'ocupat {range}'**
  String moveBusy(String range);

  /// No description provided for @moveStatusPair.
  ///
  /// In ro, this message translates to:
  /// **'{first} · {second}'**
  String moveStatusPair(String first, String second);

  /// No description provided for @moveCalendarNote.
  ///
  /// In ro, this message translates to:
  /// **'Din calendarul tău citim doar orele ocupate, fără titluri. Nimic nu pleacă de pe telefon.'**
  String get moveCalendarNote;

  /// No description provided for @moveStaysToday.
  ///
  /// In ro, this message translates to:
  /// **'Rămâne azi'**
  String get moveStaysToday;

  /// No description provided for @moveStaysOn.
  ///
  /// In ro, this message translates to:
  /// **'Rămâne {day}'**
  String moveStaysOn(String day);

  /// No description provided for @moveTo.
  ///
  /// In ro, this message translates to:
  /// **'Mută pe {day}'**
  String moveTo(String day);

  /// No description provided for @moveUnchanged.
  ///
  /// In ro, this message translates to:
  /// **'Programul rămâne neschimbat.'**
  String get moveUnchanged;

  /// No description provided for @movePreview.
  ///
  /// In ro, this message translates to:
  /// **'După mutare: {session} {day}, apoi {next} {nextDay}.'**
  String movePreview(String session, String day, String next, String nextDay);

  /// No description provided for @movePreviewLast.
  ///
  /// In ro, this message translates to:
  /// **'După mutare: {session} {day}.'**
  String movePreviewLast(String session, String day);

  /// No description provided for @moveCalendarUpdates.
  ///
  /// In ro, this message translates to:
  /// **'Evenimentul din calendar se actualizează.'**
  String get moveCalendarUpdates;

  /// No description provided for @extraMeta.
  ///
  /// In ro, this message translates to:
  /// **'{date} · {length} · {profile}'**
  String extraMeta(String date, String length, String profile);

  /// No description provided for @extraTitleFullBody.
  ///
  /// In ro, this message translates to:
  /// **'Corp întreg'**
  String get extraTitleFullBody;

  /// No description provided for @extraTitleRecovery.
  ///
  /// In ro, this message translates to:
  /// **'Mobilitate și cardio ușor'**
  String get extraTitleRecovery;

  /// No description provided for @listAnd.
  ///
  /// In ro, this message translates to:
  /// **'{first} și {second}'**
  String listAnd(String first, String second);

  /// No description provided for @extraWhyTitle.
  ///
  /// In ro, this message translates to:
  /// **'De ce acest antrenament'**
  String get extraWhyTitle;

  /// No description provided for @extraWhyFullBody.
  ///
  /// In ro, this message translates to:
  /// **'N-ai lucrat în ultimele 3 zile, așa că azi lucrezi tot corpul.'**
  String get extraWhyFullBody;

  /// No description provided for @extraWhyRecovery.
  ///
  /// In ro, this message translates to:
  /// **'Toate grupele mari au lucrat mult în ultimele zile. Azi te ajută mai mult mobilitatea și puțin cardio ușor.'**
  String get extraWhyRecovery;

  /// No description provided for @extraWhyRecent.
  ///
  /// In ro, this message translates to:
  /// **'Ai lucrat {worked}. Azi: {focus}.'**
  String extraWhyRecent(String worked, String focus);

  /// No description provided for @extraWhyRested.
  ///
  /// In ro, this message translates to:
  /// **'Azi lucrezi grupele cele mai odihnite: {focus}.'**
  String extraWhyRested(String focus);

  /// No description provided for @extraWorkedOn.
  ///
  /// In ro, this message translates to:
  /// **'{groups} {when}'**
  String extraWorkedOn(String groups, String when);

  /// No description provided for @extraWhenToday.
  ///
  /// In ro, this message translates to:
  /// **'azi'**
  String get extraWhenToday;

  /// No description provided for @extraWhenYesterday.
  ///
  /// In ro, this message translates to:
  /// **'ieri'**
  String get extraWhenYesterday;

  /// No description provided for @extraWhenTwoDaysAgo.
  ///
  /// In ro, this message translates to:
  /// **'alaltăieri'**
  String get extraWhenTwoDaysAgo;

  /// No description provided for @muscleGroupTheLegs.
  ///
  /// In ro, this message translates to:
  /// **'picioarele'**
  String get muscleGroupTheLegs;

  /// No description provided for @muscleGroupTheBack.
  ///
  /// In ro, this message translates to:
  /// **'spatele'**
  String get muscleGroupTheBack;

  /// No description provided for @muscleGroupTheChest.
  ///
  /// In ro, this message translates to:
  /// **'pieptul'**
  String get muscleGroupTheChest;

  /// No description provided for @muscleGroupTheShoulders.
  ///
  /// In ro, this message translates to:
  /// **'umerii'**
  String get muscleGroupTheShoulders;

  /// No description provided for @muscleGroupTheArms.
  ///
  /// In ro, this message translates to:
  /// **'brațele'**
  String get muscleGroupTheArms;

  /// No description provided for @muscleGroupTheAbs.
  ///
  /// In ro, this message translates to:
  /// **'abdomenul'**
  String get muscleGroupTheAbs;

  /// No description provided for @extraMusclesTitle.
  ///
  /// In ro, this message translates to:
  /// **'Mușchii tăi, din ultimele 3 zile'**
  String get extraMusclesTitle;

  /// No description provided for @extraRested.
  ///
  /// In ro, this message translates to:
  /// **'odihnit'**
  String get extraRested;

  /// No description provided for @extraPartial.
  ///
  /// In ro, this message translates to:
  /// **'parțial'**
  String get extraPartial;

  /// No description provided for @extraTired.
  ///
  /// In ro, this message translates to:
  /// **'obosit'**
  String get extraTired;

  /// No description provided for @extraTiredWhen.
  ///
  /// In ro, this message translates to:
  /// **'obosit · {when}'**
  String extraTiredWhen(String when);

  /// No description provided for @extraMuscleLabel.
  ///
  /// In ro, this message translates to:
  /// **'{group}: {state}'**
  String extraMuscleLabel(String group, String state);

  /// No description provided for @extraCardio.
  ///
  /// In ro, this message translates to:
  /// **'Cardio ușor · {minutes}'**
  String extraCardio(String minutes);

  /// No description provided for @extraCardioBike.
  ///
  /// In ro, this message translates to:
  /// **'Pe bicicletă, în ritm de conversație'**
  String get extraCardioBike;

  /// No description provided for @extraCardioWalk.
  ///
  /// In ro, this message translates to:
  /// **'Mers alert, afară sau pe loc, în ritm de conversație'**
  String get extraCardioWalk;

  /// No description provided for @extraSecondDay.
  ///
  /// In ro, this message translates to:
  /// **'E a doua zi la rând de antrenament. Dacă mâine vrei încă una, îți recomandăm o zi de pauză.'**
  String get extraSecondDay;

  /// No description provided for @extraThirdDay.
  ///
  /// In ro, this message translates to:
  /// **'E a treia zi la rând de antrenament. Îți recomandăm o zi de pauză; dacă totuși vrei, mergi mai ușor.'**
  String get extraThirdDay;

  /// No description provided for @extraOverWeekly.
  ///
  /// In ro, this message translates to:
  /// **'Ai deja {count} antrenamente săptămâna asta. Corpul se reface și crește în zilele de pauză.'**
  String extraOverWeekly(String count);

  /// No description provided for @extraScheduleUnchanged.
  ///
  /// In ro, this message translates to:
  /// **'Programul planificat nu se schimbă.'**
  String get extraScheduleUnchanged;

  /// No description provided for @extraOtherVariant.
  ///
  /// In ro, this message translates to:
  /// **'Altă variantă'**
  String get extraOtherVariant;

  /// No description provided for @extraStart.
  ///
  /// In ro, this message translates to:
  /// **'Începe'**
  String get extraStart;

  /// No description provided for @calendarSettingsTitle.
  ///
  /// In ro, this message translates to:
  /// **'Calendar'**
  String get calendarSettingsTitle;

  /// No description provided for @calendarSyncTitle.
  ///
  /// In ro, this message translates to:
  /// **'Antrenamentele în calendar'**
  String get calendarSyncTitle;

  /// No description provided for @calendarSyncSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Următoarele 4 săptămâni, actualizate automat'**
  String get calendarSyncSubtitle;

  /// No description provided for @calendarWhich.
  ///
  /// In ro, this message translates to:
  /// **'În ce calendar'**
  String get calendarWhich;

  /// No description provided for @calendarOnThisPhone.
  ///
  /// In ro, this message translates to:
  /// **'Pe acest telefon'**
  String get calendarOnThisPhone;

  /// No description provided for @calendarTime.
  ///
  /// In ro, this message translates to:
  /// **'Ora antrenamentului'**
  String get calendarTime;

  /// No description provided for @calendarEarlier.
  ///
  /// In ro, this message translates to:
  /// **'Mai devreme'**
  String get calendarEarlier;

  /// No description provided for @calendarLater.
  ///
  /// In ro, this message translates to:
  /// **'Mai târziu'**
  String get calendarLater;

  /// No description provided for @calendarDuration.
  ///
  /// In ro, this message translates to:
  /// **'Durata'**
  String get calendarDuration;

  /// No description provided for @calendarFromPlan.
  ///
  /// In ro, this message translates to:
  /// **'din planul tău'**
  String get calendarFromPlan;

  /// No description provided for @calendarSuggestTitle.
  ///
  /// In ro, this message translates to:
  /// **'Sugerează zile libere'**
  String get calendarSuggestTitle;

  /// No description provided for @calendarSuggestSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Citim doar orele ocupate, fără titluri, ca să-ți propunem zile la „Mută”.'**
  String get calendarSuggestSubtitle;

  /// No description provided for @calendarPreviewTitle.
  ///
  /// In ro, this message translates to:
  /// **'Așa apare în calendar'**
  String get calendarPreviewTitle;

  /// No description provided for @calendarPreviewWhen.
  ///
  /// In ro, this message translates to:
  /// **'{date} · {start}–{end}'**
  String calendarPreviewWhen(String date, String start, String end);

  /// No description provided for @calendarPreviewNote.
  ///
  /// In ro, this message translates to:
  /// **'Fără exerciții, greutăți sau alte detalii de sănătate în titlu. Nimic din calendar nu pleacă de pe telefon.'**
  String get calendarPreviewNote;

  /// No description provided for @calendarStop.
  ///
  /// In ro, this message translates to:
  /// **'Oprește și șterge evenimentele Forma'**
  String get calendarStop;

  /// No description provided for @calendarNoAccess.
  ///
  /// In ro, this message translates to:
  /// **'Forma nu are acces la calendar. Evenimentele puse deja rămân cum erau.'**
  String get calendarNoAccess;

  /// No description provided for @calendarWriteOnly.
  ///
  /// In ro, this message translates to:
  /// **'Forma poate doar să adauge evenimente. Ca să le poată muta și șterge, dă-i acces complet la calendar din Setări.'**
  String get calendarWriteOnly;

  /// No description provided for @calendarOpenSettings.
  ///
  /// In ro, this message translates to:
  /// **'Deschide Setările'**
  String get calendarOpenSettings;

  /// No description provided for @calendarMissing.
  ///
  /// In ro, this message translates to:
  /// **'Calendarul ales nu mai există pe telefon. Alege altul.'**
  String get calendarMissing;

  /// No description provided for @calendarReadOnly.
  ///
  /// In ro, this message translates to:
  /// **'În calendarul ales nu se poate scrie. Alege altul.'**
  String get calendarReadOnly;

  /// No description provided for @calendarFailed.
  ///
  /// In ro, this message translates to:
  /// **'Calendarul nu a putut fi actualizat. Încercăm din nou la următoarea schimbare.'**
  String get calendarFailed;

  /// No description provided for @calendarNoCalendars.
  ///
  /// In ro, this message translates to:
  /// **'Pe telefon nu e niciun calendar în care să putem adăuga evenimente.'**
  String get calendarNoCalendars;

  /// No description provided for @calendarPermissionWeek.
  ///
  /// In ro, this message translates to:
  /// **'Săpt. {week}'**
  String calendarPermissionWeek(String week);

  /// No description provided for @calendarPermissionTitle.
  ///
  /// In ro, this message translates to:
  /// **'Antrenamentele, în calendarul tău'**
  String get calendarPermissionTitle;

  /// No description provided for @calendarPermissionAdd.
  ///
  /// In ro, this message translates to:
  /// **'Adăugăm doar antrenamentele planificate, cu titlul {title}.'**
  String calendarPermissionAdd(String title);

  /// No description provided for @calendarPermissionUpdate.
  ///
  /// In ro, this message translates to:
  /// **'Le mutăm când muți o zi și le ștergem dacă oprești sincronizarea. Nu atingem alte evenimente.'**
  String get calendarPermissionUpdate;

  /// No description provided for @calendarPermissionRead.
  ///
  /// In ro, this message translates to:
  /// **'Nu citim titlurile altor evenimente. Doar dacă vrei, folosim orele ocupate ca să-ți sugerăm zile libere.'**
  String get calendarPermissionRead;

  /// No description provided for @calendarPermissionNote.
  ///
  /// In ro, this message translates to:
  /// **'Telefonul îți va cere acces la calendar. Îl poți retrage oricând din Setări.'**
  String get calendarPermissionNote;

  /// No description provided for @calendarPermissionLater.
  ///
  /// In ro, this message translates to:
  /// **'Nu acum'**
  String get calendarPermissionLater;

  /// No description provided for @profileHealthData.
  ///
  /// In ro, this message translates to:
  /// **'Datele de antrenament'**
  String get profileHealthData;

  /// No description provided for @profileHealthSynced.
  ///
  /// In ro, this message translates to:
  /// **'Copie în cont'**
  String get profileHealthSynced;

  /// No description provided for @profileHealthLocal.
  ///
  /// In ro, this message translates to:
  /// **'Doar pe telefon'**
  String get profileHealthLocal;

  /// No description provided for @profileHealthSyncing.
  ///
  /// In ro, this message translates to:
  /// **'Se sincronizează…'**
  String get profileHealthSyncing;

  /// No description provided for @profileHealthFailed.
  ///
  /// In ro, this message translates to:
  /// **'Nesincronizate încă'**
  String get profileHealthFailed;

  /// No description provided for @consentsHealthWithdrawNote.
  ///
  /// In ro, this message translates to:
  /// **'Când salvezi, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.'**
  String get consentsHealthWithdrawNote;

  /// No description provided for @profileHealthOtherAccount.
  ///
  /// In ro, this message translates to:
  /// **'Legate de alt cont'**
  String get profileHealthOtherAccount;

  /// No description provided for @localDataSignOutTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ștergi datele de antrenament de pe acest telefon?'**
  String get localDataSignOutTitle;

  /// No description provided for @localDataSignOutBody.
  ///
  /// In ro, this message translates to:
  /// **'Planul, programul, antrenamentele, datele de nutriție și pozele de progres. Dacă le păstrezi, le găsești aici când intri din nou.'**
  String get localDataSignOutBody;

  /// No description provided for @localDataSwitchTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ștergi datele de pe acest telefon?'**
  String get localDataSwitchTitle;

  /// No description provided for @localDataSwitchBody.
  ///
  /// In ro, this message translates to:
  /// **'Planul, programul, antrenamentele, datele de nutriție și pozele de progres ale contului vechi se șterg de pe acest telefon. Apoi aducem datele contului nou.'**
  String get localDataSwitchBody;

  /// No description provided for @localDataWorkouts.
  ///
  /// In ro, this message translates to:
  /// **'Antrenamente'**
  String get localDataWorkouts;

  /// No description provided for @localDataPhotos.
  ///
  /// In ro, this message translates to:
  /// **'Poze de progres'**
  String get localDataPhotos;

  /// No description provided for @localDataUnknownCount.
  ///
  /// In ro, this message translates to:
  /// **'—'**
  String get localDataUnknownCount;

  /// No description provided for @localDataPhotosNote.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de progres nu sunt în cont: după ștergere nu mai pot fi recuperate.'**
  String get localDataPhotosNote;

  /// No description provided for @localDataAccountCopyNote.
  ///
  /// In ro, this message translates to:
  /// **'Ce e sincronizat rămâne în cont și revine când intri din nou.'**
  String get localDataAccountCopyNote;

  /// No description provided for @localDataNoCopyNote.
  ///
  /// In ro, this message translates to:
  /// **'Fără acordul pentru datele de sănătate, nimic nu e în cont: ștergerea e definitivă.'**
  String get localDataNoCopyNote;

  /// No description provided for @localDataOldAccountNote.
  ///
  /// In ro, this message translates to:
  /// **'Ce era sincronizat rămâne în contul vechi.'**
  String get localDataOldAccountNote;

  /// No description provided for @localDataKeep.
  ///
  /// In ro, this message translates to:
  /// **'Păstrează'**
  String get localDataKeep;

  /// No description provided for @localDataDelete.
  ///
  /// In ro, this message translates to:
  /// **'Șterge de pe telefon'**
  String get localDataDelete;

  /// No description provided for @localDataSwitchConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Șterge și folosește contul nou'**
  String get localDataSwitchConfirm;

  /// No description provided for @localDataBack.
  ///
  /// In ro, this message translates to:
  /// **'Înapoi'**
  String get localDataBack;

  /// No description provided for @accountSwitchEyebrow.
  ///
  /// In ro, this message translates to:
  /// **'ALT CONT PE ACEST TELEFON'**
  String get accountSwitchEyebrow;

  /// No description provided for @accountSwitchTitle.
  ///
  /// In ro, this message translates to:
  /// **'Datele de aici sunt ale altui cont'**
  String get accountSwitchTitle;

  /// No description provided for @accountSwitchLead.
  ///
  /// In ro, this message translates to:
  /// **'Ai intrat ca {email}. Planul, antrenamentele și pozele de pe acest telefon sunt ale altui cont Forma, iar datele a două conturi nu se amestecă.'**
  String accountSwitchLead(String email);

  /// No description provided for @accountSwitchOnPhone.
  ///
  /// In ro, this message translates to:
  /// **'Pe acest telefon'**
  String get accountSwitchOnPhone;

  /// No description provided for @accountSwitchUseNew.
  ///
  /// In ro, this message translates to:
  /// **'Folosește contul nou'**
  String get accountSwitchUseNew;

  /// No description provided for @accountSwitchUseNewNote.
  ///
  /// In ro, this message translates to:
  /// **'Datele de pe telefon se șterg, apoi vin cele ale contului nou.'**
  String get accountSwitchUseNewNote;

  /// No description provided for @accountSwitchCancel.
  ///
  /// In ro, this message translates to:
  /// **'Renunță'**
  String get accountSwitchCancel;

  /// No description provided for @accountSwitchCancelNote.
  ///
  /// In ro, this message translates to:
  /// **'Ieși din contul nou. Datele de pe telefon rămân cum sunt.'**
  String get accountSwitchCancelNote;

  /// No description provided for @accountSwitchFailed.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut șterge toate datele. Încearcă din nou.'**
  String get accountSwitchFailed;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In ro, this message translates to:
  /// **'Creează cont'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeWithoutAccount.
  ///
  /// In ro, this message translates to:
  /// **'Continuă fără cont'**
  String get welcomeWithoutAccount;

  /// No description provided for @confirmContinuePlan.
  ///
  /// In ro, this message translates to:
  /// **'Continuă cu planul'**
  String get confirmContinuePlan;

  /// No description provided for @confirmEmailBanner.
  ///
  /// In ro, this message translates to:
  /// **'Confirmă-ți emailul'**
  String get confirmEmailBanner;

  /// No description provided for @confirmEmailBannerDetail.
  ///
  /// In ro, this message translates to:
  /// **'Sincronizarea pornește după confirmare.'**
  String get confirmEmailBannerDetail;

  /// No description provided for @communityAccountLead.
  ///
  /// In ro, this message translates to:
  /// **'Grupurile sunt doar pentru membrii cu cont, ca să știm cine scrie. Planul și antrenamentele merg la fel și fără cont.'**
  String get communityAccountLead;

  /// No description provided for @communityAccountPendingLead.
  ///
  /// In ro, this message translates to:
  /// **'Confirmă-ți emailul ca să intri în comunitate. Linkul e în emailul trimis la {email}.'**
  String communityAccountPendingLead(String email);

  /// No description provided for @confirmExpiredBanner.
  ///
  /// In ro, this message translates to:
  /// **'Linkul de confirmare a expirat'**
  String get confirmExpiredBanner;

  /// No description provided for @confirmExpiredBannerDetail.
  ///
  /// In ro, this message translates to:
  /// **'Creează contul din nou. Planul rămâne pe telefon.'**
  String get confirmExpiredBannerDetail;

  /// No description provided for @confirmExpiredTitle.
  ///
  /// In ro, this message translates to:
  /// **'Linkul a expirat'**
  String get confirmExpiredTitle;

  /// No description provided for @confirmExpiredBody.
  ///
  /// In ro, this message translates to:
  /// **'Contul pentru {email} nu a fost confirmat în 7 zile, așa că l-am șters. Planul și antrenamentele de pe acest telefon rămân.'**
  String confirmExpiredBody(String email);

  /// No description provided for @confirmExpiredNote.
  ///
  /// In ro, this message translates to:
  /// **'Creează contul din nou, cu aceeași adresă sau cu alta.'**
  String get confirmExpiredNote;

  /// No description provided for @confirmExpiredRecreate.
  ///
  /// In ro, this message translates to:
  /// **'Creează contul din nou'**
  String get confirmExpiredRecreate;

  /// No description provided for @confirmExpiredLater.
  ///
  /// In ro, this message translates to:
  /// **'Nu acum'**
  String get confirmExpiredLater;

  /// No description provided for @confirmLinkFailed.
  ///
  /// In ro, this message translates to:
  /// **'Linkul a expirat sau a fost deja folosit. Cere altul cu „Retrimite emailul”.'**
  String get confirmLinkFailed;

  /// No description provided for @communityAccountExpiredLead.
  ///
  /// In ro, this message translates to:
  /// **'Linkul de confirmare trimis la {email} a expirat, iar contul a fost șters. Creează-l din nou ca să intri în comunitate.'**
  String communityAccountExpiredLead(String email);

  /// No description provided for @deleteAccountScreenTitle.
  ///
  /// In ro, this message translates to:
  /// **'Șterge contul'**
  String get deleteAccountScreenTitle;

  /// No description provided for @deleteAccountLead.
  ///
  /// In ro, this message translates to:
  /// **'Ștergerea e definitivă: contul nu mai poate fi recuperat.'**
  String get deleteAccountLead;

  /// No description provided for @deleteAccountDeletedLabel.
  ///
  /// In ro, this message translates to:
  /// **'Se șterge'**
  String get deleteAccountDeletedLabel;

  /// No description provided for @deleteAccountDeletedAccount.
  ///
  /// In ro, this message translates to:
  /// **'Contul: emailul, parola și acordurile date'**
  String get deleteAccountDeletedAccount;

  /// No description provided for @deleteAccountDeletedProfile.
  ///
  /// In ro, this message translates to:
  /// **'Profilul: numele, telefonul, localitatea și avatarul'**
  String get deleteAccountDeletedProfile;

  /// No description provided for @deleteAccountDeletedHealth.
  ///
  /// In ro, this message translates to:
  /// **'Planul, programul, istoricul antrenamentelor și datele de nutriție din cont'**
  String get deleteAccountDeletedHealth;

  /// No description provided for @deleteAccountDeletedMessages.
  ///
  /// In ro, this message translates to:
  /// **'Mesajele tale din Comunitate'**
  String get deleteAccountDeletedMessages;

  /// No description provided for @deleteAccountKeptLabel.
  ///
  /// In ro, this message translates to:
  /// **'Ce rămâne'**
  String get deleteAccountKeptLabel;

  /// No description provided for @deleteAccountKeptReported.
  ///
  /// In ro, this message translates to:
  /// **'Mesajele raportate, aflate în moderare: le păstrăm cel mult 90 de zile, doar pentru moderare, apoi se șterg automat.'**
  String get deleteAccountKeptReported;

  /// No description provided for @deleteAccountKeptLog.
  ///
  /// In ro, this message translates to:
  /// **'În jurnalul de administrare rămâne doar faptul că un cont a fost șters și când, fără date despre tine.'**
  String get deleteAccountKeptLog;

  /// No description provided for @deleteAccountPhoneLabel.
  ///
  /// In ro, this message translates to:
  /// **'Pe acest telefon'**
  String get deleteAccountPhoneLabel;

  /// No description provided for @deleteAccountWipe.
  ///
  /// In ro, this message translates to:
  /// **'Șterge și datele de pe acest telefon'**
  String get deleteAccountWipe;

  /// No description provided for @deleteAccountWipeBody.
  ///
  /// In ro, this message translates to:
  /// **'Planul, programul, antrenamentele, datele de nutriție și pozele de progres.'**
  String get deleteAccountWipeBody;

  /// No description provided for @deleteAccountKeepNote.
  ///
  /// In ro, this message translates to:
  /// **'Dacă nu bifezi, datele rămân pe telefon: le poți folosi fără cont sau într-un cont nou.'**
  String get deleteAccountKeepNote;

  /// No description provided for @deleteAccountCalendarOn.
  ///
  /// In ro, this message translates to:
  /// **'Sincronizarea cu calendarul e pornită: ștergem și evenimentele Forma din calendar.'**
  String get deleteAccountCalendarOn;

  /// No description provided for @deleteAccountConfirmLabel.
  ///
  /// In ro, this message translates to:
  /// **'Confirmare'**
  String get deleteAccountConfirmLabel;

  /// No description provided for @deleteAccountWordField.
  ///
  /// In ro, this message translates to:
  /// **'Scrie ȘTERGE ca să confirmi'**
  String get deleteAccountWordField;

  /// No description provided for @deleteAccountWord.
  ///
  /// In ro, this message translates to:
  /// **'ȘTERGE'**
  String get deleteAccountWord;

  /// No description provided for @deleteAccountUsePassword.
  ///
  /// In ro, this message translates to:
  /// **'Confirm cu parola'**
  String get deleteAccountUsePassword;

  /// No description provided for @deleteAccountUseWord.
  ///
  /// In ro, this message translates to:
  /// **'Confirm cu ȘTERGE'**
  String get deleteAccountUseWord;

  /// No description provided for @deleteAccountPasswordField.
  ///
  /// In ro, this message translates to:
  /// **'Parola contului'**
  String get deleteAccountPasswordField;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In ro, this message translates to:
  /// **'Parola nu e corectă. Contul nu s-a șters.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountNotDeleted.
  ///
  /// In ro, this message translates to:
  /// **'Contul nu s-a șters, iar datele de pe telefon au rămas.'**
  String get deleteAccountNotDeleted;

  /// No description provided for @deleteAccountButton.
  ///
  /// In ro, this message translates to:
  /// **'Șterge contul definitiv'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountBusy.
  ///
  /// In ro, this message translates to:
  /// **'Se șterge contul…'**
  String get deleteAccountBusy;

  /// No description provided for @deleteAccountDoneTitle.
  ///
  /// In ro, this message translates to:
  /// **'Contul a fost șters'**
  String get deleteAccountDoneTitle;

  /// No description provided for @deleteAccountCalendarFailed.
  ///
  /// In ro, this message translates to:
  /// **'Evenimentele Forma nu s-au putut șterge din calendar. Șterge-le din aplicația Calendar.'**
  String get deleteAccountCalendarFailed;

  /// No description provided for @deleteAccountLocalFailed.
  ///
  /// In ro, this message translates to:
  /// **'Unele date de pe telefon nu s-au putut șterge. Ca să le ștergi, dezinstalează aplicația.'**
  String get deleteAccountLocalFailed;

  /// No description provided for @deleteAccountDoneOk.
  ///
  /// In ro, this message translates to:
  /// **'Am înțeles'**
  String get deleteAccountDoneOk;

  /// No description provided for @profileExportData.
  ///
  /// In ro, this message translates to:
  /// **'Exportă datele mele'**
  String get profileExportData;

  /// No description provided for @profileExportDataValue.
  ///
  /// In ro, this message translates to:
  /// **'Fișier JSON'**
  String get profileExportDataValue;

  /// No description provided for @exportTitle.
  ///
  /// In ro, this message translates to:
  /// **'Exportă datele mele'**
  String get exportTitle;

  /// No description provided for @exportLead.
  ///
  /// In ro, this message translates to:
  /// **'Un fișier JSON cu datele tale din cont și de pe acest telefon. Îl poți deschide cu orice editor de text.'**
  String get exportLead;

  /// No description provided for @exportAccountLabel.
  ///
  /// In ro, this message translates to:
  /// **'Din cont'**
  String get exportAccountLabel;

  /// No description provided for @exportAccountProfile.
  ///
  /// In ro, this message translates to:
  /// **'Profilul: numele, emailul, telefonul, localitatea, avatarul și data înscrierii'**
  String get exportAccountProfile;

  /// No description provided for @exportAccountConsents.
  ///
  /// In ro, this message translates to:
  /// **'Jurnalul acordurilor: ce ai acceptat sau retras, cu versiunea documentului și data'**
  String get exportAccountConsents;

  /// No description provided for @exportAccountHealth.
  ///
  /// In ro, this message translates to:
  /// **'Planul, programul, antrenamentele și datele de nutriție sincronizate, dacă ai dat acordul pentru datele de sănătate'**
  String get exportAccountHealth;

  /// No description provided for @exportPhoneLabel.
  ///
  /// In ro, this message translates to:
  /// **'De pe acest telefon'**
  String get exportPhoneLabel;

  /// No description provided for @exportPhoneData.
  ///
  /// In ro, this message translates to:
  /// **'Planul, programul, istoricul antrenamentelor și datele de nutriție'**
  String get exportPhoneData;

  /// No description provided for @exportPhotosNote.
  ///
  /// In ro, this message translates to:
  /// **'Pozele de progres nu sunt în cont, deci nu intră în fișier.'**
  String get exportPhotosNote;

  /// No description provided for @exportPersonalNote.
  ///
  /// In ro, this message translates to:
  /// **'Fișierul conține date personale: păstrează-l într-un loc sigur și trimite-l doar cui ai încredere.'**
  String get exportPersonalNote;

  /// No description provided for @exportDownload.
  ///
  /// In ro, this message translates to:
  /// **'Descarcă fișierul'**
  String get exportDownload;

  /// No description provided for @exportBusy.
  ///
  /// In ro, this message translates to:
  /// **'Se pregătește fișierul…'**
  String get exportBusy;

  /// No description provided for @exportSaved.
  ///
  /// In ro, this message translates to:
  /// **'Am salvat {fileName}.'**
  String exportSaved(String fileName);

  /// No description provided for @exportNotCreated.
  ///
  /// In ro, this message translates to:
  /// **'Fișierul nu s-a creat.'**
  String get exportNotCreated;

  /// No description provided for @exportSaveFailed.
  ///
  /// In ro, this message translates to:
  /// **'Fișierul nu s-a putut salva. Încearcă din nou.'**
  String get exportSaveFailed;

  /// No description provided for @deleteAccountExportFirst.
  ///
  /// In ro, this message translates to:
  /// **'Exportă-ți întâi datele'**
  String get deleteAccountExportFirst;

  /// No description provided for @adminWindowTitle.
  ///
  /// In ro, this message translates to:
  /// **'Forma · Administrare'**
  String get adminWindowTitle;

  /// No description provided for @adminTitle.
  ///
  /// In ro, this message translates to:
  /// **'Administrare'**
  String get adminTitle;

  /// No description provided for @adminNotConfigured.
  ///
  /// In ro, this message translates to:
  /// **'Panoul nu are configurarea serverului. Pornește-l cu --dart-define-from-file=env/dev.json (vezi README, „Panoul de administrare, local”).'**
  String get adminNotConfigured;

  /// No description provided for @adminLoading.
  ///
  /// In ro, this message translates to:
  /// **'Se încarcă…'**
  String get adminLoading;

  /// No description provided for @adminSignInTitle.
  ///
  /// In ro, this message translates to:
  /// **'Intră în panou'**
  String get adminSignInTitle;

  /// No description provided for @adminSignInLead.
  ///
  /// In ro, this message translates to:
  /// **'Doar pentru administratori. După parolă, panoul cere codul din aplicația de autentificare.'**
  String get adminSignInLead;

  /// No description provided for @adminEmail.
  ///
  /// In ro, this message translates to:
  /// **'Email'**
  String get adminEmail;

  /// No description provided for @adminPassword.
  ///
  /// In ro, this message translates to:
  /// **'Parola'**
  String get adminPassword;

  /// No description provided for @adminSignIn.
  ///
  /// In ro, this message translates to:
  /// **'Intră'**
  String get adminSignIn;

  /// No description provided for @adminSignInMissing.
  ///
  /// In ro, this message translates to:
  /// **'Scrie emailul și parola.'**
  String get adminSignInMissing;

  /// No description provided for @adminSignInFailed.
  ///
  /// In ro, this message translates to:
  /// **'Emailul sau parola nu sunt corecte.'**
  String get adminSignInFailed;

  /// No description provided for @adminSignInNote.
  ///
  /// In ro, this message translates to:
  /// **'Sesiunea nu se păstrează în browser: la reîncărcarea paginii intri din nou, cu codul. După 30 de minute fără activitate, panoul te deconectează.'**
  String get adminSignInNote;

  /// No description provided for @adminIdleWarning.
  ///
  /// In ro, this message translates to:
  /// **'Nicio activitate de aproape 30 de minute. Te deconectăm în {seconds} s.'**
  String adminIdleWarning(int seconds);

  /// No description provided for @adminIdleAnnounce.
  ///
  /// In ro, this message translates to:
  /// **'Nicio activitate de aproape 30 de minute. Te deconectăm într-un minut.'**
  String get adminIdleAnnounce;

  /// No description provided for @adminIdleStay.
  ///
  /// In ro, this message translates to:
  /// **'Rămân conectat'**
  String get adminIdleStay;

  /// No description provided for @adminIdleSignedOut.
  ///
  /// In ro, this message translates to:
  /// **'Te-am deconectat după 30 de minute fără activitate. Intră din nou, cu codul.'**
  String get adminIdleSignedOut;

  /// No description provided for @adminRateLimited.
  ///
  /// In ro, this message translates to:
  /// **'Prea multe încercări. Așteaptă câteva minute.'**
  String get adminRateLimited;

  /// No description provided for @adminVerifyTitle.
  ///
  /// In ro, this message translates to:
  /// **'Codul de verificare'**
  String get adminVerifyTitle;

  /// No description provided for @adminVerifyLead.
  ///
  /// In ro, this message translates to:
  /// **'Scrie codul de 6 cifre din aplicația de autentificare.'**
  String get adminVerifyLead;

  /// No description provided for @adminCodeLabel.
  ///
  /// In ro, this message translates to:
  /// **'Codul de 6 cifre'**
  String get adminCodeLabel;

  /// No description provided for @adminCodeInvalid.
  ///
  /// In ro, this message translates to:
  /// **'Codul are 6 cifre.'**
  String get adminCodeInvalid;

  /// No description provided for @adminCodeFailed.
  ///
  /// In ro, this message translates to:
  /// **'Codul nu e corect sau a expirat. Scrie codul nou din aplicație.'**
  String get adminCodeFailed;

  /// No description provided for @adminConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Confirmă'**
  String get adminConfirm;

  /// No description provided for @adminSignOut.
  ///
  /// In ro, this message translates to:
  /// **'Ieși'**
  String get adminSignOut;

  /// No description provided for @adminEnrollTitle.
  ///
  /// In ro, this message translates to:
  /// **'Autentificarea în doi pași'**
  String get adminEnrollTitle;

  /// No description provided for @adminEnrollLead.
  ///
  /// In ro, this message translates to:
  /// **'Panoul cere un cod dintr-o aplicație de autentificare (de exemplu Google Authenticator, Aegis sau 1Password). Fără el, panoul nu arată nimic.'**
  String get adminEnrollLead;

  /// No description provided for @adminEnrollStepScan.
  ///
  /// In ro, this message translates to:
  /// **'1. Scanează codul cu aplicația de autentificare:'**
  String get adminEnrollStepScan;

  /// No description provided for @adminEnrollQrLabel.
  ///
  /// In ro, this message translates to:
  /// **'Cod QR cu cheia, pentru aplicația de autentificare'**
  String get adminEnrollQrLabel;

  /// No description provided for @adminEnrollStepKey.
  ///
  /// In ro, this message translates to:
  /// **'Sau adaugă contul de mână, cu această cheie:'**
  String get adminEnrollStepKey;

  /// No description provided for @adminEnrollKeyLabel.
  ///
  /// In ro, this message translates to:
  /// **'Cheia: {key}'**
  String adminEnrollKeyLabel(String key);

  /// No description provided for @adminEnrollCopy.
  ///
  /// In ro, this message translates to:
  /// **'Copiază cheia'**
  String get adminEnrollCopy;

  /// No description provided for @adminEnrollCopied.
  ///
  /// In ro, this message translates to:
  /// **'Copiată'**
  String get adminEnrollCopied;

  /// No description provided for @adminEnrollCopyLink.
  ///
  /// In ro, this message translates to:
  /// **'Copiază linkul'**
  String get adminEnrollCopyLink;

  /// No description provided for @adminEnrollType.
  ///
  /// In ro, this message translates to:
  /// **'Tip: bazat pe timp (TOTP), 6 cifre.'**
  String get adminEnrollType;

  /// No description provided for @adminEnrollLink.
  ///
  /// In ro, this message translates to:
  /// **'Sau, dacă aplicația acceptă linkuri:'**
  String get adminEnrollLink;

  /// No description provided for @adminEnrollStepCode.
  ///
  /// In ro, this message translates to:
  /// **'2. Scrie primul cod afișat de aplicație:'**
  String get adminEnrollStepCode;

  /// No description provided for @adminNoAccessTitle.
  ///
  /// In ro, this message translates to:
  /// **'Contul nu are acces'**
  String get adminNoAccessTitle;

  /// No description provided for @adminNoAccessLead.
  ///
  /// In ro, this message translates to:
  /// **'Panoul e doar pentru administratori. Rolul se dă doar din consola serverului, nu din aplicație.'**
  String get adminNoAccessLead;

  /// No description provided for @adminSearchLabel.
  ///
  /// In ro, this message translates to:
  /// **'Caută utilizatori'**
  String get adminSearchLabel;

  /// No description provided for @adminSearchPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'Caută utilizatori (prenume sau email exact)'**
  String get adminSearchPlaceholder;

  /// No description provided for @adminUserChip.
  ///
  /// In ro, this message translates to:
  /// **'{name} · Admin'**
  String adminUserChip(String name);

  /// No description provided for @adminMfaActive.
  ///
  /// In ro, this message translates to:
  /// **'2FA ACTIV'**
  String get adminMfaActive;

  /// No description provided for @adminNavLabel.
  ///
  /// In ro, this message translates to:
  /// **'Secțiuni'**
  String get adminNavLabel;

  /// No description provided for @adminNavCount.
  ///
  /// In ro, this message translates to:
  /// **'{label}, {count}'**
  String adminNavCount(String label, int count);

  /// No description provided for @adminNavRequests.
  ///
  /// In ro, this message translates to:
  /// **'Cereri de grupuri'**
  String get adminNavRequests;

  /// No description provided for @adminNavReports.
  ///
  /// In ro, this message translates to:
  /// **'Raportări'**
  String get adminNavReports;

  /// No description provided for @adminNavUsers.
  ///
  /// In ro, this message translates to:
  /// **'Utilizatori și suspendări'**
  String get adminNavUsers;

  /// No description provided for @adminNavAnnouncements.
  ///
  /// In ro, this message translates to:
  /// **'Anunțuri pe zone'**
  String get adminNavAnnouncements;

  /// No description provided for @adminNavModerators.
  ///
  /// In ro, this message translates to:
  /// **'Moderatori locali'**
  String get adminNavModerators;

  /// No description provided for @adminNavAudit.
  ///
  /// In ro, this message translates to:
  /// **'Jurnalul acțiunilor'**
  String get adminNavAudit;

  /// No description provided for @adminNavVersion.
  ///
  /// In ro, this message translates to:
  /// **'Aplicație · versiune minimă'**
  String get adminNavVersion;

  /// No description provided for @adminAuditNote.
  ///
  /// In ro, this message translates to:
  /// **'Fiecare acțiune se scrie în jurnal, cu adminul, data și motivul. Jurnalul nu poate fi șters, nici de admini; intrările mai vechi de 2 ani se șterg automat.'**
  String get adminAuditNote;

  /// No description provided for @adminRequestsLead.
  ///
  /// In ro, this message translates to:
  /// **'O cerere pe localitate. La aprobare se creează automat General, Începători și Antrenament acasă.'**
  String get adminRequestsLead;

  /// No description provided for @adminStatPending.
  ///
  /// In ro, this message translates to:
  /// **'în așteptare'**
  String get adminStatPending;

  /// No description provided for @adminStatApproved.
  ///
  /// In ro, this message translates to:
  /// **'aprobate în {month}'**
  String adminStatApproved(String month);

  /// No description provided for @adminStatRejected.
  ///
  /// In ro, this message translates to:
  /// **'respinse'**
  String get adminStatRejected;

  /// No description provided for @adminRequestsEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Nicio cerere în așteptare.'**
  String get adminRequestsEmpty;

  /// No description provided for @adminColLocality.
  ///
  /// In ro, this message translates to:
  /// **'Localitate'**
  String get adminColLocality;

  /// No description provided for @adminColCounty.
  ///
  /// In ro, this message translates to:
  /// **'Județ'**
  String get adminColCounty;

  /// No description provided for @adminColRequestedBy.
  ///
  /// In ro, this message translates to:
  /// **'Cerut de'**
  String get adminColRequestedBy;

  /// No description provided for @adminColDate.
  ///
  /// In ro, this message translates to:
  /// **'Data'**
  String get adminColDate;

  /// No description provided for @adminColModerator.
  ///
  /// In ro, this message translates to:
  /// **'Moderator local'**
  String get adminColModerator;

  /// No description provided for @adminColActions.
  ///
  /// In ro, this message translates to:
  /// **'Acțiuni'**
  String get adminColActions;

  /// No description provided for @adminColMessage.
  ///
  /// In ro, this message translates to:
  /// **'Mesaj'**
  String get adminColMessage;

  /// No description provided for @adminColGroup.
  ///
  /// In ro, this message translates to:
  /// **'Grup'**
  String get adminColGroup;

  /// No description provided for @adminColReason.
  ///
  /// In ro, this message translates to:
  /// **'Motiv'**
  String get adminColReason;

  /// No description provided for @adminColReports.
  ///
  /// In ro, this message translates to:
  /// **'Raportări'**
  String get adminColReports;

  /// No description provided for @adminColStatus.
  ///
  /// In ro, this message translates to:
  /// **'Stare'**
  String get adminColStatus;

  /// No description provided for @adminAccountSince.
  ///
  /// In ro, this message translates to:
  /// **'cont din {month}'**
  String adminAccountSince(String month);

  /// No description provided for @adminYes.
  ///
  /// In ro, this message translates to:
  /// **'Da'**
  String get adminYes;

  /// No description provided for @adminNo.
  ///
  /// In ro, this message translates to:
  /// **'Nu'**
  String get adminNo;

  /// No description provided for @adminApprove.
  ///
  /// In ro, this message translates to:
  /// **'Aprobă'**
  String get adminApprove;

  /// No description provided for @adminReject.
  ///
  /// In ro, this message translates to:
  /// **'Respinge'**
  String get adminReject;

  /// No description provided for @adminRejectEllipsis.
  ///
  /// In ro, this message translates to:
  /// **'Respinge…'**
  String get adminRejectEllipsis;

  /// No description provided for @adminActionFor.
  ///
  /// In ro, this message translates to:
  /// **'{action}: {target}'**
  String adminActionFor(String action, String target);

  /// No description provided for @adminRejectTitle.
  ///
  /// In ro, this message translates to:
  /// **'Respinge cererea pentru {area}'**
  String adminRejectTitle(String area);

  /// No description provided for @adminRejectLead.
  ///
  /// In ro, this message translates to:
  /// **'Motivul îl vede cel care a cerut grupul, în aplicație.'**
  String get adminRejectLead;

  /// No description provided for @adminRejectReason.
  ///
  /// In ro, this message translates to:
  /// **'Motivul'**
  String get adminRejectReason;

  /// No description provided for @adminRecentReports.
  ///
  /// In ro, this message translates to:
  /// **'Raportări recente'**
  String get adminRecentReports;

  /// No description provided for @adminReportsNote.
  ///
  /// In ro, this message translates to:
  /// **'Mesajele cu 3 raportări se ascund automat până la verificare. Se păstrează maximum 90 de zile.'**
  String get adminReportsNote;

  /// No description provided for @adminAllReports.
  ///
  /// In ro, this message translates to:
  /// **'Vezi toate raportările ({count})'**
  String adminAllReports(int count);

  /// No description provided for @adminReportsOpen.
  ///
  /// In ro, this message translates to:
  /// **'De verificat'**
  String get adminReportsOpen;

  /// No description provided for @adminReportsHidden.
  ///
  /// In ro, this message translates to:
  /// **'Ascunse de moderare'**
  String get adminReportsHidden;

  /// No description provided for @adminReportsEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Nicio raportare.'**
  String get adminReportsEmpty;

  /// No description provided for @adminReportWorkout.
  ///
  /// In ro, this message translates to:
  /// **'Antrenament: {title}'**
  String adminReportWorkout(String title);

  /// No description provided for @adminReportGroup.
  ///
  /// In ro, this message translates to:
  /// **'{area} · {group}'**
  String adminReportGroup(String area, String group);

  /// No description provided for @adminGroupGeneral.
  ///
  /// In ro, this message translates to:
  /// **'General'**
  String get adminGroupGeneral;

  /// No description provided for @adminToday.
  ///
  /// In ro, this message translates to:
  /// **'azi, {time}'**
  String adminToday(String time);

  /// No description provided for @adminYesterday.
  ///
  /// In ro, this message translates to:
  /// **'ieri, {time}'**
  String adminYesterday(String time);

  /// No description provided for @adminStatusAutoHidden.
  ///
  /// In ro, this message translates to:
  /// **'Ascuns automat'**
  String get adminStatusAutoHidden;

  /// No description provided for @adminStatusInReview.
  ///
  /// In ro, this message translates to:
  /// **'În verificare'**
  String get adminStatusInReview;

  /// No description provided for @adminStatusHidden.
  ///
  /// In ro, this message translates to:
  /// **'Ascuns'**
  String get adminStatusHidden;

  /// No description provided for @adminHide.
  ///
  /// In ro, this message translates to:
  /// **'Ascunde'**
  String get adminHide;

  /// No description provided for @adminDismissReport.
  ///
  /// In ro, this message translates to:
  /// **'Respinge raportul'**
  String get adminDismissReport;

  /// No description provided for @adminSuspendAuthor.
  ///
  /// In ro, this message translates to:
  /// **'Suspendă autorul…'**
  String get adminSuspendAuthor;

  /// No description provided for @adminSuspendTitle.
  ///
  /// In ro, this message translates to:
  /// **'Suspendă pe {name}'**
  String adminSuspendTitle(String name);

  /// No description provided for @adminSuspendLead.
  ///
  /// In ro, this message translates to:
  /// **'Contul nu mai are acces la Comunitate (nu citește, nu scrie, nu raportează). Planul și antrenamentele merg mai departe.'**
  String get adminSuspendLead;

  /// No description provided for @adminSuspendLength.
  ///
  /// In ro, this message translates to:
  /// **'Durata'**
  String get adminSuspendLength;

  /// No description provided for @adminSuspendDay.
  ///
  /// In ro, this message translates to:
  /// **'O zi'**
  String get adminSuspendDay;

  /// No description provided for @adminSuspendWeek.
  ///
  /// In ro, this message translates to:
  /// **'7 zile'**
  String get adminSuspendWeek;

  /// No description provided for @adminSuspendMonth.
  ///
  /// In ro, this message translates to:
  /// **'30 de zile'**
  String get adminSuspendMonth;

  /// No description provided for @adminSuspendPermanent.
  ///
  /// In ro, this message translates to:
  /// **'Definitivă'**
  String get adminSuspendPermanent;

  /// No description provided for @adminSuspendReason.
  ///
  /// In ro, this message translates to:
  /// **'Motivul'**
  String get adminSuspendReason;

  /// No description provided for @adminSuspendReasonHint.
  ///
  /// In ro, this message translates to:
  /// **'Îl vede omul suspendat, în aplicație. Cel mult 300 de caractere.'**
  String get adminSuspendReasonHint;

  /// No description provided for @adminSuspend.
  ///
  /// In ro, this message translates to:
  /// **'Suspendă'**
  String get adminSuspend;

  /// No description provided for @adminFailureNotAdmin.
  ///
  /// In ro, this message translates to:
  /// **'Contul nu mai are rolul de admin.'**
  String get adminFailureNotAdmin;

  /// No description provided for @adminFailureMfa.
  ///
  /// In ro, this message translates to:
  /// **'Sesiunea cere din nou codul de verificare.'**
  String get adminFailureMfa;

  /// No description provided for @adminFailureStale.
  ///
  /// In ro, this message translates to:
  /// **'Între timp s-a schimbat ceva (poate a decis alt admin). Lista s-a actualizat.'**
  String get adminFailureStale;

  /// No description provided for @adminFailureReasonRequired.
  ///
  /// In ro, this message translates to:
  /// **'Scrie motivul.'**
  String get adminFailureReasonRequired;

  /// No description provided for @adminFailureReasonTooLong.
  ///
  /// In ro, this message translates to:
  /// **'Motivul are cel mult 300 de caractere.'**
  String get adminFailureReasonTooLong;

  /// No description provided for @adminFailureInvalidUntil.
  ///
  /// In ro, this message translates to:
  /// **'Data de final trebuie să fie în viitor.'**
  String get adminFailureInvalidUntil;

  /// No description provided for @adminFailureSuspendSelf.
  ///
  /// In ro, this message translates to:
  /// **'Nu te poți suspenda pe tine.'**
  String get adminFailureSuspendSelf;

  /// No description provided for @adminFailureSuspendAdmin.
  ///
  /// In ro, this message translates to:
  /// **'Un admin nu poate fi suspendat din panou.'**
  String get adminFailureSuspendAdmin;

  /// No description provided for @adminFailureAlreadySuspended.
  ///
  /// In ro, this message translates to:
  /// **'Contul are deja o suspendare activă.'**
  String get adminFailureAlreadySuspended;

  /// No description provided for @adminFailureNoSuspension.
  ///
  /// In ro, this message translates to:
  /// **'Contul nu are o suspendare activă.'**
  String get adminFailureNoSuspension;

  /// No description provided for @adminFailureUserNotFound.
  ///
  /// In ro, this message translates to:
  /// **'Contul nu mai există.'**
  String get adminFailureUserNotFound;

  /// No description provided for @adminFailureQueryTooShort.
  ///
  /// In ro, this message translates to:
  /// **'Scrie cel puțin 2 litere.'**
  String get adminFailureQueryTooShort;

  /// No description provided for @adminFailureTitleRequired.
  ///
  /// In ro, this message translates to:
  /// **'Scrie titlul.'**
  String get adminFailureTitleRequired;

  /// No description provided for @adminFailureTitleTooLong.
  ///
  /// In ro, this message translates to:
  /// **'Titlul are cel mult 80 de caractere.'**
  String get adminFailureTitleTooLong;

  /// No description provided for @adminFailureBodyRequired.
  ///
  /// In ro, this message translates to:
  /// **'Scrie textul anunțului.'**
  String get adminFailureBodyRequired;

  /// No description provided for @adminFailureBodyTooLong.
  ///
  /// In ro, this message translates to:
  /// **'Textul are cel mult 500 de caractere.'**
  String get adminFailureBodyTooLong;

  /// No description provided for @adminFailureAreaNotFound.
  ///
  /// In ro, this message translates to:
  /// **'Zona nu există.'**
  String get adminFailureAreaNotFound;

  /// No description provided for @adminFailureAnnouncementEnded.
  ///
  /// In ro, this message translates to:
  /// **'Anunțul e deja oprit.'**
  String get adminFailureAnnouncementEnded;

  /// No description provided for @adminFailureInvalidVersion.
  ///
  /// In ro, this message translates to:
  /// **'Versiunea are forma 1.3.0 (trei numere).'**
  String get adminFailureInvalidVersion;

  /// No description provided for @adminFailureModeratorAdult.
  ///
  /// In ro, this message translates to:
  /// **'Moderatorii locali au cel puțin 18 ani.'**
  String get adminFailureModeratorAdult;

  /// No description provided for @adminFailureModeratorArea.
  ///
  /// In ro, this message translates to:
  /// **'Moderatorul local trebuie să locuiască în zona lui.'**
  String get adminFailureModeratorArea;

  /// No description provided for @adminFailureGroupMissing.
  ///
  /// In ro, this message translates to:
  /// **'Zona nu are încă grupuri.'**
  String get adminFailureGroupMissing;

  /// No description provided for @adminFailureAlreadyModerator.
  ///
  /// In ro, this message translates to:
  /// **'E deja moderator local în această zonă.'**
  String get adminFailureAlreadyModerator;

  /// No description provided for @adminFailureNetwork.
  ///
  /// In ro, this message translates to:
  /// **'Serverul nu răspunde. Verifică internetul și încearcă din nou.'**
  String get adminFailureNetwork;

  /// No description provided for @adminNone.
  ///
  /// In ro, this message translates to:
  /// **'—'**
  String get adminNone;

  /// No description provided for @adminSearchAction.
  ///
  /// In ro, this message translates to:
  /// **'Caută'**
  String get adminSearchAction;

  /// No description provided for @adminSearchEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Niciun rezultat.'**
  String get adminSearchEmpty;

  /// No description provided for @adminChange.
  ///
  /// In ro, this message translates to:
  /// **'Schimbă'**
  String get adminChange;

  /// No description provided for @adminClose.
  ///
  /// In ro, this message translates to:
  /// **'Închide'**
  String get adminClose;

  /// No description provided for @adminColName.
  ///
  /// In ro, this message translates to:
  /// **'Nume'**
  String get adminColName;

  /// No description provided for @adminColArea.
  ///
  /// In ro, this message translates to:
  /// **'Zona'**
  String get adminColArea;

  /// No description provided for @adminColAge.
  ///
  /// In ro, this message translates to:
  /// **'Vârsta'**
  String get adminColAge;

  /// No description provided for @adminColStart.
  ///
  /// In ro, this message translates to:
  /// **'Început'**
  String get adminColStart;

  /// No description provided for @adminColEnd.
  ///
  /// In ro, this message translates to:
  /// **'Sfârșit'**
  String get adminColEnd;

  /// No description provided for @adminColBy.
  ///
  /// In ro, this message translates to:
  /// **'Dată de'**
  String get adminColBy;

  /// No description provided for @adminColAnnouncement.
  ///
  /// In ro, this message translates to:
  /// **'Anunț'**
  String get adminColAnnouncement;

  /// No description provided for @adminColPeriod.
  ///
  /// In ro, this message translates to:
  /// **'Perioada'**
  String get adminColPeriod;

  /// No description provided for @adminColSince.
  ///
  /// In ro, this message translates to:
  /// **'Din'**
  String get adminColSince;

  /// No description provided for @adminColWhen.
  ///
  /// In ro, this message translates to:
  /// **'Când'**
  String get adminColWhen;

  /// No description provided for @adminColWho.
  ///
  /// In ro, this message translates to:
  /// **'Cine'**
  String get adminColWho;

  /// No description provided for @adminColAction.
  ///
  /// In ro, this message translates to:
  /// **'Acțiunea'**
  String get adminColAction;

  /// No description provided for @adminColTarget.
  ///
  /// In ro, this message translates to:
  /// **'Cui'**
  String get adminColTarget;

  /// No description provided for @adminColDetails.
  ///
  /// In ro, this message translates to:
  /// **'Detalii'**
  String get adminColDetails;

  /// No description provided for @adminPlace.
  ///
  /// In ro, this message translates to:
  /// **'{locality}, {county}'**
  String adminPlace(String locality, String county);

  /// No description provided for @adminUsersLead.
  ///
  /// In ro, this message translates to:
  /// **'Caută după prenume („Andrei”, „Andrei P”) sau după emailul scris exact. Rezultatele nu arată emailul sau telefonul.'**
  String get adminUsersLead;

  /// No description provided for @adminUsersPrompt.
  ///
  /// In ro, this message translates to:
  /// **'Scrie un prenume sau un email și apasă „Caută”.'**
  String get adminUsersPrompt;

  /// No description provided for @adminUsersEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Niciun cont găsit.'**
  String get adminUsersEmpty;

  /// No description provided for @adminAgeUnder16.
  ///
  /// In ro, this message translates to:
  /// **'sub 16'**
  String get adminAgeUnder16;

  /// No description provided for @adminAgeTeen.
  ///
  /// In ro, this message translates to:
  /// **'16–17'**
  String get adminAgeTeen;

  /// No description provided for @adminAgeAdult.
  ///
  /// In ro, this message translates to:
  /// **'18+'**
  String get adminAgeAdult;

  /// No description provided for @adminTagAdmin.
  ///
  /// In ro, this message translates to:
  /// **'Admin'**
  String get adminTagAdmin;

  /// No description provided for @adminTagModerator.
  ///
  /// In ro, this message translates to:
  /// **'Moderator local'**
  String get adminTagModerator;

  /// No description provided for @adminTagSuspended.
  ///
  /// In ro, this message translates to:
  /// **'Suspendat'**
  String get adminTagSuspended;

  /// No description provided for @adminTagActive.
  ///
  /// In ro, this message translates to:
  /// **'Activ'**
  String get adminTagActive;

  /// No description provided for @adminSuspendedUntil.
  ///
  /// In ro, this message translates to:
  /// **'până la {date}'**
  String adminSuspendedUntil(String date);

  /// No description provided for @adminSuspendedPermanent.
  ///
  /// In ro, this message translates to:
  /// **'suspendare definitivă'**
  String get adminSuspendedPermanent;

  /// No description provided for @adminModeratorIn.
  ///
  /// In ro, this message translates to:
  /// **'moderator în {areas}'**
  String adminModeratorIn(String areas);

  /// No description provided for @adminHistory.
  ///
  /// In ro, this message translates to:
  /// **'Istoric'**
  String get adminHistory;

  /// No description provided for @adminSuspendEllipsis.
  ///
  /// In ro, this message translates to:
  /// **'Suspendă…'**
  String get adminSuspendEllipsis;

  /// No description provided for @adminLiftEllipsis.
  ///
  /// In ro, this message translates to:
  /// **'Ridică suspendarea…'**
  String get adminLiftEllipsis;

  /// No description provided for @adminLift.
  ///
  /// In ro, this message translates to:
  /// **'Ridică suspendarea'**
  String get adminLift;

  /// No description provided for @adminLiftTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ridică suspendarea pentru {name}'**
  String adminLiftTitle(String name);

  /// No description provided for @adminLiftLead.
  ///
  /// In ro, this message translates to:
  /// **'Contul primește înapoi accesul la Comunitate. Motivul rămâne în jurnal.'**
  String get adminLiftLead;

  /// No description provided for @adminGrantEllipsis.
  ///
  /// In ro, this message translates to:
  /// **'Moderator local…'**
  String get adminGrantEllipsis;

  /// No description provided for @adminHistoryTitle.
  ///
  /// In ro, this message translates to:
  /// **'Suspendările lui {name}'**
  String adminHistoryTitle(String name);

  /// No description provided for @adminHistoryEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Nicio suspendare.'**
  String get adminHistoryEmpty;

  /// No description provided for @adminSuspensionPermanent.
  ///
  /// In ro, this message translates to:
  /// **'definitivă'**
  String get adminSuspensionPermanent;

  /// No description provided for @adminSuspensionActive.
  ///
  /// In ro, this message translates to:
  /// **'Activă'**
  String get adminSuspensionActive;

  /// No description provided for @adminSuspensionLifted.
  ///
  /// In ro, this message translates to:
  /// **'Ridicată'**
  String get adminSuspensionLifted;

  /// No description provided for @adminSuspensionEnded.
  ///
  /// In ro, this message translates to:
  /// **'Încheiată'**
  String get adminSuspensionEnded;

  /// No description provided for @adminSuspensionLiftedDetail.
  ///
  /// In ro, this message translates to:
  /// **'pe {date}: {reason}'**
  String adminSuspensionLiftedDetail(String date, String reason);

  /// No description provided for @adminAnnouncementsLead.
  ///
  /// In ro, this message translates to:
  /// **'Apar sus în chatul Comunității, pentru membrii zonei, până la final sau până le oprești. Fiecare om poate închide anunțul la el.'**
  String get adminAnnouncementsLead;

  /// No description provided for @adminNewAnnouncement.
  ///
  /// In ro, this message translates to:
  /// **'Anunț nou…'**
  String get adminNewAnnouncement;

  /// No description provided for @adminAnnouncementsEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Niciun anunț.'**
  String get adminAnnouncementsEmpty;

  /// No description provided for @adminAllAreas.
  ///
  /// In ro, this message translates to:
  /// **'Toate zonele'**
  String get adminAllAreas;

  /// No description provided for @adminPeriodRange.
  ///
  /// In ro, this message translates to:
  /// **'{start} – {end}'**
  String adminPeriodRange(String start, String end);

  /// No description provided for @adminPeriodOpen.
  ///
  /// In ro, this message translates to:
  /// **'din {start}, până la oprire'**
  String adminPeriodOpen(String start);

  /// No description provided for @adminStatusActive.
  ///
  /// In ro, this message translates to:
  /// **'Activ'**
  String get adminStatusActive;

  /// No description provided for @adminStatusEnded.
  ///
  /// In ro, this message translates to:
  /// **'Oprit'**
  String get adminStatusEnded;

  /// No description provided for @adminEnd.
  ///
  /// In ro, this message translates to:
  /// **'Oprește'**
  String get adminEnd;

  /// No description provided for @adminEndTitle.
  ///
  /// In ro, this message translates to:
  /// **'Oprești anunțul „{title}”?'**
  String adminEndTitle(String title);

  /// No description provided for @adminEndLead.
  ///
  /// In ro, this message translates to:
  /// **'Dispare din chat pentru toți membrii zonei. Rămâne în listă și în jurnal.'**
  String get adminEndLead;

  /// No description provided for @adminAnnouncementDialogTitle.
  ///
  /// In ro, this message translates to:
  /// **'Anunț nou'**
  String get adminAnnouncementDialogTitle;

  /// No description provided for @adminAnnouncementArea.
  ///
  /// In ro, this message translates to:
  /// **'Zona'**
  String get adminAnnouncementArea;

  /// No description provided for @adminAnnouncementOneArea.
  ///
  /// In ro, this message translates to:
  /// **'O zonă'**
  String get adminAnnouncementOneArea;

  /// No description provided for @adminAnnouncementTitleLabel.
  ///
  /// In ro, this message translates to:
  /// **'Titlul'**
  String get adminAnnouncementTitleLabel;

  /// No description provided for @adminAnnouncementBodyLabel.
  ///
  /// In ro, this message translates to:
  /// **'Textul'**
  String get adminAnnouncementBodyLabel;

  /// No description provided for @adminAnnouncementBodyHint.
  ///
  /// In ro, this message translates to:
  /// **'Cel mult 500 de caractere. Apare întreg când omul apasă pe anunț.'**
  String get adminAnnouncementBodyHint;

  /// No description provided for @adminAnnouncementLength.
  ///
  /// In ro, this message translates to:
  /// **'Cât timp'**
  String get adminAnnouncementLength;

  /// No description provided for @adminAnnouncementOpen.
  ///
  /// In ro, this message translates to:
  /// **'Până la oprire'**
  String get adminAnnouncementOpen;

  /// No description provided for @adminPublish.
  ///
  /// In ro, this message translates to:
  /// **'Publică'**
  String get adminPublish;

  /// No description provided for @adminAreaSearchLabel.
  ///
  /// In ro, this message translates to:
  /// **'Caută localitatea sau sectorul'**
  String get adminAreaSearchLabel;

  /// No description provided for @adminAreaRequired.
  ///
  /// In ro, this message translates to:
  /// **'Alege zona.'**
  String get adminAreaRequired;

  /// No description provided for @adminAreaNoGroups.
  ///
  /// In ro, this message translates to:
  /// **'fără grupuri încă'**
  String get adminAreaNoGroups;

  /// No description provided for @adminAreaOption.
  ///
  /// In ro, this message translates to:
  /// **'{name}, {county}'**
  String adminAreaOption(String name, String county);

  /// No description provided for @adminModeratorsLead.
  ///
  /// In ro, this message translates to:
  /// **'Moderează doar grupurile din zona lor: ascund și restabilesc mesajele raportate. Sunt adulți și locuiesc în zonă; dacă nu mai e așa, rolul nu se mai aplică.'**
  String get adminModeratorsLead;

  /// No description provided for @adminAddModerator.
  ///
  /// In ro, this message translates to:
  /// **'Adaugă moderator…'**
  String get adminAddModerator;

  /// No description provided for @adminModeratorsEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Niciun moderator local.'**
  String get adminModeratorsEmpty;

  /// No description provided for @adminModeratorInactive.
  ///
  /// In ro, this message translates to:
  /// **'Inactiv'**
  String get adminModeratorInactive;

  /// No description provided for @adminModeratorInactiveNote.
  ///
  /// In ro, this message translates to:
  /// **'nu mai îndeplinește condițiile'**
  String get adminModeratorInactiveNote;

  /// No description provided for @adminRevoke.
  ///
  /// In ro, this message translates to:
  /// **'Retrage rolul'**
  String get adminRevoke;

  /// No description provided for @adminRevokeTitle.
  ///
  /// In ro, this message translates to:
  /// **'Retragi rolul lui {name} în {area}?'**
  String adminRevokeTitle(String name, String area);

  /// No description provided for @adminRevokeLead.
  ///
  /// In ro, this message translates to:
  /// **'Nu mai poate ascunde sau restabili mesaje în zona aceasta. Rămâne membru al grupurilor.'**
  String get adminRevokeLead;

  /// No description provided for @adminGrantTitle.
  ///
  /// In ro, this message translates to:
  /// **'Moderator local nou'**
  String get adminGrantTitle;

  /// No description provided for @adminGrantTitleFor.
  ///
  /// In ro, this message translates to:
  /// **'{name}: moderator local'**
  String adminGrantTitleFor(String name);

  /// No description provided for @adminGrantLead.
  ///
  /// In ro, this message translates to:
  /// **'Trebuie să aibă cel puțin 18 ani și să locuiască în zonă; zona trebuie să aibă deja grupuri.'**
  String get adminGrantLead;

  /// No description provided for @adminUserSearchLabel.
  ///
  /// In ro, this message translates to:
  /// **'Caută contul (prenume sau email exact)'**
  String get adminUserSearchLabel;

  /// No description provided for @adminUserRequired.
  ///
  /// In ro, this message translates to:
  /// **'Alege contul.'**
  String get adminUserRequired;

  /// No description provided for @adminGrant.
  ///
  /// In ro, this message translates to:
  /// **'Dă rolul'**
  String get adminGrant;

  /// No description provided for @adminAuditLead.
  ///
  /// In ro, this message translates to:
  /// **'Doar de citit: cine, ce, cui și când. Jurnalul nu poate fi șters, nici de admini; intrările mai vechi de 2 ani se șterg automat.'**
  String get adminAuditLead;

  /// No description provided for @adminAuditEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Jurnalul e gol.'**
  String get adminAuditEmpty;

  /// No description provided for @adminAuditSystem.
  ///
  /// In ro, this message translates to:
  /// **'Sistemul'**
  String get adminAuditSystem;

  /// No description provided for @adminAuditOlder.
  ///
  /// In ro, this message translates to:
  /// **'Mai vechi'**
  String get adminAuditOlder;

  /// No description provided for @adminAuditReload.
  ///
  /// In ro, this message translates to:
  /// **'Reîncarcă'**
  String get adminAuditReload;

  /// No description provided for @adminAuditStart.
  ///
  /// In ro, this message translates to:
  /// **'Începutul jurnalului.'**
  String get adminAuditStart;

  /// No description provided for @adminAuditRoleSet.
  ///
  /// In ro, this message translates to:
  /// **'Rol schimbat'**
  String get adminAuditRoleSet;

  /// No description provided for @adminAuditAccountDeleted.
  ///
  /// In ro, this message translates to:
  /// **'Cont șters'**
  String get adminAuditAccountDeleted;

  /// No description provided for @adminAuditGroupsCreated.
  ///
  /// In ro, this message translates to:
  /// **'Grupuri create'**
  String get adminAuditGroupsCreated;

  /// No description provided for @adminAuditTermAdded.
  ///
  /// In ro, this message translates to:
  /// **'Cuvânt adăugat în filtru'**
  String get adminAuditTermAdded;

  /// No description provided for @adminAuditTermRemoved.
  ///
  /// In ro, this message translates to:
  /// **'Cuvânt scos din filtru'**
  String get adminAuditTermRemoved;

  /// No description provided for @adminAuditRequestApproved.
  ///
  /// In ro, this message translates to:
  /// **'Cerere de grup aprobată'**
  String get adminAuditRequestApproved;

  /// No description provided for @adminAuditRequestRejected.
  ///
  /// In ro, this message translates to:
  /// **'Cerere de grup respinsă'**
  String get adminAuditRequestRejected;

  /// No description provided for @adminAuditModeratorGranted.
  ///
  /// In ro, this message translates to:
  /// **'Moderator local numit'**
  String get adminAuditModeratorGranted;

  /// No description provided for @adminAuditModeratorRevoked.
  ///
  /// In ro, this message translates to:
  /// **'Rol de moderator retras'**
  String get adminAuditModeratorRevoked;

  /// No description provided for @adminAuditMessageHidden.
  ///
  /// In ro, this message translates to:
  /// **'Mesaj ascuns'**
  String get adminAuditMessageHidden;

  /// No description provided for @adminAuditMessageRestored.
  ///
  /// In ro, this message translates to:
  /// **'Mesaj restabilit'**
  String get adminAuditMessageRestored;

  /// No description provided for @adminAuditUserSuspended.
  ///
  /// In ro, this message translates to:
  /// **'Cont suspendat'**
  String get adminAuditUserSuspended;

  /// No description provided for @adminAuditUserUnsuspended.
  ///
  /// In ro, this message translates to:
  /// **'Suspendare ridicată'**
  String get adminAuditUserUnsuspended;

  /// No description provided for @adminAuditAnnouncementCreated.
  ///
  /// In ro, this message translates to:
  /// **'Anunț publicat'**
  String get adminAuditAnnouncementCreated;

  /// No description provided for @adminAuditAnnouncementEnded.
  ///
  /// In ro, this message translates to:
  /// **'Anunț oprit'**
  String get adminAuditAnnouncementEnded;

  /// No description provided for @adminAuditMinVersion.
  ///
  /// In ro, this message translates to:
  /// **'Versiune minimă schimbată'**
  String get adminAuditMinVersion;

  /// No description provided for @adminAuditRetentionPurged.
  ///
  /// In ro, this message translates to:
  /// **'Curățare automată'**
  String get adminAuditRetentionPurged;

  /// No description provided for @adminDetailReason.
  ///
  /// In ro, this message translates to:
  /// **'motiv: {reason}'**
  String adminDetailReason(String reason);

  /// No description provided for @adminDetailUntil.
  ///
  /// In ro, this message translates to:
  /// **'până la {date}'**
  String adminDetailUntil(String date);

  /// No description provided for @adminDetailQuoted.
  ///
  /// In ro, this message translates to:
  /// **'„{text}”'**
  String adminDetailQuoted(String text);

  /// No description provided for @adminDetailRole.
  ///
  /// In ro, this message translates to:
  /// **'rol: {role}'**
  String adminDetailRole(String role);

  /// No description provided for @adminDetailVersion.
  ///
  /// In ro, this message translates to:
  /// **'{platform}: {version}'**
  String adminDetailVersion(String platform, String version);

  /// No description provided for @adminDetailRetention.
  ///
  /// In ro, this message translates to:
  /// **'Jurnal: {log} · suspendări: {suspensions} · conturi neconfirmate: {accounts}'**
  String adminDetailRetention(int log, int suspensions, int accounts);

  /// No description provided for @adminVersionLead.
  ///
  /// In ro, this message translates to:
  /// **'Telefoanele cu o versiune mai veche văd „Actualizează aplicația” și nu pot folosi aplicația până la actualizare. Fără minim, nu se cere nimic.'**
  String get adminVersionLead;

  /// No description provided for @adminVersionAndroid.
  ///
  /// In ro, this message translates to:
  /// **'Android'**
  String get adminVersionAndroid;

  /// No description provided for @adminVersionIos.
  ///
  /// In ro, this message translates to:
  /// **'iOS'**
  String get adminVersionIos;

  /// No description provided for @adminVersionCurrent.
  ///
  /// In ro, this message translates to:
  /// **'Acum: {version}'**
  String adminVersionCurrent(String version);

  /// No description provided for @adminVersionNone.
  ///
  /// In ro, this message translates to:
  /// **'fără minim'**
  String get adminVersionNone;

  /// No description provided for @adminVersionLabel.
  ///
  /// In ro, this message translates to:
  /// **'Versiunea minimă {platform}'**
  String adminVersionLabel(String platform);

  /// No description provided for @adminVersionSave.
  ///
  /// In ro, this message translates to:
  /// **'Salvează…'**
  String get adminVersionSave;

  /// No description provided for @adminVersionClear.
  ///
  /// In ro, this message translates to:
  /// **'Fără minim…'**
  String get adminVersionClear;

  /// No description provided for @adminVersionConfirmTitle.
  ///
  /// In ro, this message translates to:
  /// **'{platform}: minim {version}'**
  String adminVersionConfirmTitle(String platform, String version);

  /// No description provided for @adminVersionConfirmLead.
  ///
  /// In ro, this message translates to:
  /// **'Cine are o versiune mai veche pe {platform} nu mai poate folosi aplicația până actualizează. Verifică întâi că versiunea {version} e publicată în magazin.'**
  String adminVersionConfirmLead(String platform, String version);

  /// No description provided for @adminVersionSet.
  ///
  /// In ro, this message translates to:
  /// **'Setează'**
  String get adminVersionSet;

  /// No description provided for @adminVersionClearTitle.
  ///
  /// In ro, this message translates to:
  /// **'{platform}: fără minim?'**
  String adminVersionClearTitle(String platform);

  /// No description provided for @adminVersionClearLead.
  ///
  /// In ro, this message translates to:
  /// **'Nicio versiune nu mai e blocată pe {platform}.'**
  String adminVersionClearLead(String platform);

  /// No description provided for @adminVersionRemove.
  ///
  /// In ro, this message translates to:
  /// **'Scoate minimul'**
  String get adminVersionRemove;

  /// No description provided for @adminVersionSaved.
  ///
  /// In ro, this message translates to:
  /// **'Salvat.'**
  String get adminVersionSaved;

  /// No description provided for @communityHomeRole.
  ///
  /// In ro, this message translates to:
  /// **'Acasă'**
  String get communityHomeRole;

  /// No description provided for @communitySecondRole.
  ///
  /// In ro, this message translates to:
  /// **'Unde studiezi'**
  String get communitySecondRole;

  /// No description provided for @communitySwitcherLabel.
  ///
  /// In ro, this message translates to:
  /// **'Comunitățile tale'**
  String get communitySwitcherLabel;

  /// No description provided for @communityZoneMeta.
  ///
  /// In ro, this message translates to:
  /// **'{county} · {members} · zonă aproximativă'**
  String communityZoneMeta(String county, String members);

  /// No description provided for @communityZoneMetaNoCounty.
  ///
  /// In ro, this message translates to:
  /// **'{members} · zonă aproximativă'**
  String communityZoneMetaNoCounty(String members);

  /// No description provided for @communityGroupsOf.
  ///
  /// In ro, this message translates to:
  /// **'Grupuri din {name}'**
  String communityGroupsOf(String name);

  /// No description provided for @communityInfoTwo.
  ///
  /// In ro, this message translates to:
  /// **'Comunitățile tale și detaliile grupului'**
  String get communityInfoTwo;

  /// No description provided for @communityCountOfTwo.
  ///
  /// In ro, this message translates to:
  /// **'{count} din 2'**
  String communityCountOfTwo(int count);

  /// No description provided for @communitiesTitle.
  ///
  /// In ro, this message translates to:
  /// **'Comunitățile tale'**
  String get communitiesTitle;

  /// No description provided for @communitiesLead.
  ///
  /// In ro, this message translates to:
  /// **'Poți fi în cel mult două localități. Ceilalți membri nu văd în ce altă comunitate mai ești.'**
  String get communitiesLead;

  /// No description provided for @communitiesBack.
  ///
  /// In ro, this message translates to:
  /// **'Înapoi la Comunitate'**
  String get communitiesBack;

  /// No description provided for @communitiesHomeLabel.
  ///
  /// In ro, this message translates to:
  /// **'Acasă · localitatea contului'**
  String get communitiesHomeLabel;

  /// No description provided for @communitiesSecondLabel.
  ///
  /// In ro, this message translates to:
  /// **'Unde studiezi sau lucrezi'**
  String get communitiesSecondLabel;

  /// No description provided for @communitiesGroups.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, =0{fără grup încă} one{1 grup} few{{count} grupuri} other{{count} de grupuri}}'**
  String communitiesGroups(int count);

  /// No description provided for @communitiesSince.
  ///
  /// In ro, this message translates to:
  /// **'din {date}'**
  String communitiesSince(String date);

  /// No description provided for @communitiesLeave.
  ///
  /// In ro, this message translates to:
  /// **'Ieși'**
  String get communitiesLeave;

  /// No description provided for @communitiesLeaveName.
  ///
  /// In ro, this message translates to:
  /// **'Ieși din {name}'**
  String communitiesLeaveName(String name);

  /// No description provided for @communitiesAdd.
  ///
  /// In ro, this message translates to:
  /// **'Adaugă a doua comunitate'**
  String get communitiesAdd;

  /// No description provided for @communitiesAddLead.
  ///
  /// In ro, this message translates to:
  /// **'Pentru orașul în care studiezi sau lucrezi.'**
  String get communitiesAddLead;

  /// No description provided for @communitiesRejoin.
  ///
  /// In ro, this message translates to:
  /// **'Intră din nou în {name}'**
  String communitiesRejoin(String name);

  /// No description provided for @communitiesRejoinLead.
  ///
  /// In ro, this message translates to:
  /// **'Comunitatea localității contului.'**
  String get communitiesRejoinLead;

  /// No description provided for @communitiesWaitingTitle.
  ///
  /// In ro, this message translates to:
  /// **'A doua comunitate, de pe {date}'**
  String communitiesWaitingTitle(String date);

  /// No description provided for @communitiesWaitingLeft.
  ///
  /// In ro, this message translates to:
  /// **'Ai ieșit din {name} pe {date}. {days, plural, one{Mai e o zi.} few{Mai sunt {days} zile.} other{Mai sunt {days} de zile.}}'**
  String communitiesWaitingLeft(String name, String date, int days);

  /// No description provided for @communitiesWaitingChanged.
  ///
  /// In ro, this message translates to:
  /// **'Ultima schimbare: {date}. {days, plural, one{Mai e o zi.} few{Mai sunt {days} zile.} other{Mai sunt {days} de zile.}}'**
  String communitiesWaitingChanged(String date, int days);

  /// No description provided for @communitiesWaitingProgress.
  ///
  /// In ro, this message translates to:
  /// **'Au trecut {percent} la sută din cele 30 de zile'**
  String communitiesWaitingProgress(int percent);

  /// No description provided for @communitiesHow.
  ///
  /// In ro, this message translates to:
  /// **'Cum funcționează'**
  String get communitiesHow;

  /// No description provided for @communitiesRule1.
  ///
  /// In ro, this message translates to:
  /// **'Ieși oricând dintr-o comunitate, fără nicio așteptare.'**
  String get communitiesRule1;

  /// No description provided for @communitiesRule2.
  ///
  /// In ro, this message translates to:
  /// **'În primele 7 zile schimbi liber. După aceea, intri într-o comunitate nouă cel mult o dată la 30 de zile.'**
  String get communitiesRule2;

  /// No description provided for @communitiesRule3.
  ///
  /// In ro, this message translates to:
  /// **'Regula de 30 de zile se aplică și când schimbi localitatea contului.'**
  String get communitiesRule3;

  /// No description provided for @communitiesRule4.
  ///
  /// In ro, this message translates to:
  /// **'O suspendare se aplică în ambele comunități.'**
  String get communitiesRule4;

  /// No description provided for @communitiesLeaveTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ieși din {name}?'**
  String communitiesLeaveTitle(String name);

  /// No description provided for @communitiesLeaveNext.
  ///
  /// In ro, this message translates to:
  /// **'Vei putea intra într-o comunitate nouă de pe {date}.'**
  String communitiesLeaveNext(String date);

  /// No description provided for @communitiesLeaveFree.
  ///
  /// In ro, this message translates to:
  /// **'Ești în primele 7 zile: poți intra în alta oricând.'**
  String get communitiesLeaveFree;

  /// No description provided for @communitiesNoneLead.
  ///
  /// In ro, this message translates to:
  /// **'Nu mai ești în nicio comunitate. Poți intra din nou din Comunitățile tale.'**
  String get communitiesNoneLead;

  /// No description provided for @communityChangeTooSoon.
  ///
  /// In ro, this message translates to:
  /// **'Poți intra într-o comunitate nouă de pe {date}.'**
  String communityChangeTooSoon(String date);

  /// No description provided for @communityChangeLimit.
  ///
  /// In ro, this message translates to:
  /// **'Ești deja în două comunități. Ieși din una ca să intri în alta.'**
  String get communityChangeLimit;

  /// No description provided for @communityChangeAlready.
  ///
  /// In ro, this message translates to:
  /// **'Ești deja în comunitatea asta.'**
  String get communityChangeAlready;

  /// No description provided for @communityChangeNoGroups.
  ///
  /// In ro, this message translates to:
  /// **'Comunitatea nu are încă grupuri. Cere grupul mai întâi.'**
  String get communityChangeNoGroups;

  /// No description provided for @communityChangeSuspended.
  ///
  /// In ro, this message translates to:
  /// **'Contul tău e suspendat în Comunitate.'**
  String get communityChangeSuspended;

  /// No description provided for @communityChangeNetwork.
  ///
  /// In ro, this message translates to:
  /// **'Fără internet. Încearcă din nou.'**
  String get communityChangeNetwork;

  /// No description provided for @communityChangeRejected.
  ///
  /// In ro, this message translates to:
  /// **'Nu a mers. Încearcă din nou.'**
  String get communityChangeRejected;

  /// No description provided for @secondTitle.
  ///
  /// In ro, this message translates to:
  /// **'A doua comunitate'**
  String get secondTitle;

  /// No description provided for @secondLead.
  ///
  /// In ro, this message translates to:
  /// **'Pentru orașul în care studiezi sau lucrezi. O alegi din listă; nu folosim locația telefonului.'**
  String get secondLead;

  /// No description provided for @secondBack.
  ///
  /// In ro, this message translates to:
  /// **'Înapoi la Comunitățile tale'**
  String get secondBack;

  /// No description provided for @secondField.
  ///
  /// In ro, this message translates to:
  /// **'Localitatea'**
  String get secondField;

  /// No description provided for @secondPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'ex. Cluj-Napoca, Iași, Timișoara'**
  String get secondPlaceholder;

  /// No description provided for @secondResults.
  ///
  /// In ro, this message translates to:
  /// **'Rezultate'**
  String get secondResults;

  /// No description provided for @secondResultMeta.
  ///
  /// In ro, this message translates to:
  /// **'jud. {county} · {groups} · {members}'**
  String secondResultMeta(String county, String groups, String members);

  /// No description provided for @secondResultNoGroup.
  ///
  /// In ro, this message translates to:
  /// **'jud. {county} · fără grup încă, îl poți cere'**
  String secondResultNoGroup(String county);

  /// No description provided for @secondNoResults.
  ///
  /// In ro, this message translates to:
  /// **'Nu am găsit nicio localitate.'**
  String get secondNoResults;

  /// No description provided for @secondNoticeFree.
  ///
  /// In ro, this message translates to:
  /// **'Ești în primele 7 zile: până pe {date} poți schimba liber. După aceea, o schimbare la 30 de zile.'**
  String secondNoticeFree(String date);

  /// No description provided for @secondNoticeNormal.
  ///
  /// In ro, this message translates to:
  /// **'După ce intri, următoarea comunitate nouă o poți alege de pe {date}. Poți ieși oricând.'**
  String secondNoticeNormal(String date);

  /// No description provided for @secondNoticeLocked.
  ///
  /// In ro, this message translates to:
  /// **'Poți intra într-o comunitate nouă de pe {date}. Poți ieși oricând.'**
  String secondNoticeLocked(String date);

  /// No description provided for @secondJoin.
  ///
  /// In ro, this message translates to:
  /// **'Intră în comunitatea din {name}'**
  String secondJoin(String name);

  /// No description provided for @secondRequest.
  ///
  /// In ro, this message translates to:
  /// **'Cere un grup pentru {name}'**
  String secondRequest(String name);

  /// No description provided for @secondRequestBack.
  ///
  /// In ro, this message translates to:
  /// **'Înapoi la A doua comunitate'**
  String get secondRequestBack;

  /// No description provided for @nutritionDataTitle.
  ///
  /// In ro, this message translates to:
  /// **'Datele tale'**
  String get nutritionDataTitle;

  /// No description provided for @nutritionDataLead.
  ///
  /// In ro, this message translates to:
  /// **'Din ele calculăm câte calorii îți trebuie pe zi. Le poți schimba oricând.'**
  String get nutritionDataLead;

  /// No description provided for @nutritionWeight.
  ///
  /// In ro, this message translates to:
  /// **'Greutate'**
  String get nutritionWeight;

  /// No description provided for @nutritionHeight.
  ///
  /// In ro, this message translates to:
  /// **'Înălțime'**
  String get nutritionHeight;

  /// No description provided for @nutritionAge.
  ///
  /// In ro, this message translates to:
  /// **'Vârsta'**
  String get nutritionAge;

  /// No description provided for @nutritionUnitKg.
  ///
  /// In ro, this message translates to:
  /// **'kg'**
  String get nutritionUnitKg;

  /// No description provided for @nutritionUnitCm.
  ///
  /// In ro, this message translates to:
  /// **'cm'**
  String get nutritionUnitCm;

  /// No description provided for @nutritionUnitYears.
  ///
  /// In ro, this message translates to:
  /// **'ani'**
  String get nutritionUnitYears;

  /// No description provided for @nutritionWeightError.
  ///
  /// In ro, this message translates to:
  /// **'Între 30 și 300 kg.'**
  String get nutritionWeightError;

  /// No description provided for @nutritionHeightError.
  ///
  /// In ro, this message translates to:
  /// **'Între 120 și 230 cm.'**
  String get nutritionHeightError;

  /// No description provided for @nutritionAgeError.
  ///
  /// In ro, this message translates to:
  /// **'Între 16 și 100 de ani.'**
  String get nutritionAgeError;

  /// No description provided for @nutritionSexLabel.
  ///
  /// In ro, this message translates to:
  /// **'Sexul, pentru formulă'**
  String get nutritionSexLabel;

  /// No description provided for @nutritionSexUnspecified.
  ///
  /// In ro, this message translates to:
  /// **'Nu specific'**
  String get nutritionSexUnspecified;

  /// No description provided for @nutritionSexUnspecifiedNote.
  ///
  /// In ro, this message translates to:
  /// **'Folosim media celor două formule: rezultatul e mai puțin exact.'**
  String get nutritionSexUnspecifiedNote;

  /// No description provided for @nutritionActivityLabel.
  ///
  /// In ro, this message translates to:
  /// **'Cât te miști în afara sălii'**
  String get nutritionActivityLabel;

  /// No description provided for @nutritionActivitySitting.
  ///
  /// In ro, this message translates to:
  /// **'Mai mult stau jos'**
  String get nutritionActivitySitting;

  /// No description provided for @nutritionActivitySittingHint.
  ///
  /// In ro, this message translates to:
  /// **'Birou, cursuri, acasă'**
  String get nutritionActivitySittingHint;

  /// No description provided for @nutritionActivityStanding.
  ///
  /// In ro, this message translates to:
  /// **'Pe picioare o parte din zi'**
  String get nutritionActivityStanding;

  /// No description provided for @nutritionActivityStandingHint.
  ///
  /// In ro, this message translates to:
  /// **'Vânzări, predare, mers mult'**
  String get nutritionActivityStandingHint;

  /// No description provided for @nutritionActivityPhysical.
  ///
  /// In ro, this message translates to:
  /// **'Muncă fizică'**
  String get nutritionActivityPhysical;

  /// No description provided for @nutritionActivityPhysicalHint.
  ///
  /// In ro, this message translates to:
  /// **'Construcții, livrări, depozit'**
  String get nutritionActivityPhysicalHint;

  /// No description provided for @nutritionActivityError.
  ///
  /// In ro, this message translates to:
  /// **'Alege varianta care ți se potrivește.'**
  String get nutritionActivityError;

  /// No description provided for @nutritionWorkoutsFromPlan.
  ///
  /// In ro, this message translates to:
  /// **'Antrenamentele le luăm din planul tău: {count} pe săptămână.'**
  String nutritionWorkoutsFromPlan(int count);

  /// No description provided for @nutritionLocalNote.
  ///
  /// In ro, this message translates to:
  /// **'Rămân pe telefon. În cont ajung doar cu acordul pentru datele de sănătate.'**
  String get nutritionLocalNote;

  /// No description provided for @nutritionGoalTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ce vrei să obții?'**
  String get nutritionGoalTitle;

  /// No description provided for @nutritionGoalGroup.
  ///
  /// In ro, this message translates to:
  /// **'Scopul'**
  String get nutritionGoalGroup;

  /// No description provided for @nutritionGoalMaintain.
  ///
  /// In ro, this message translates to:
  /// **'Menținere'**
  String get nutritionGoalMaintain;

  /// No description provided for @nutritionGoalLose.
  ///
  /// In ro, this message translates to:
  /// **'Slăbire'**
  String get nutritionGoalLose;

  /// No description provided for @nutritionGoalGain.
  ///
  /// In ro, this message translates to:
  /// **'Masă musculară'**
  String get nutritionGoalGain;

  /// No description provided for @nutritionRestrictionUnder18.
  ///
  /// In ro, this message translates to:
  /// **'Sub 18 ani calculăm doar menținerea: corpul încă crește și are nevoie de toată energia.'**
  String get nutritionRestrictionUnder18;

  /// No description provided for @nutritionRestrictionAgeCategory.
  ///
  /// In ro, this message translates to:
  /// **'La Comunitate ai spus că ai sub 18 ani, așa că aici calculăm doar menținerea.'**
  String get nutritionRestrictionAgeCategory;

  /// No description provided for @nutritionRestrictionLowBmi.
  ///
  /// In ro, this message translates to:
  /// **'Pentru greutatea ta nu propunem slăbire. Dacă vrei să slăbești, vorbește întâi cu un medic.'**
  String get nutritionRestrictionLowBmi;

  /// No description provided for @nutritionMovedToMaintenance.
  ///
  /// In ro, this message translates to:
  /// **'Scopul ales nu mai e disponibil pentru datele tale, așa că ținta e acum pe Menținere.'**
  String get nutritionMovedToMaintenance;

  /// No description provided for @nutritionTargetLabel.
  ///
  /// In ro, this message translates to:
  /// **'Ținta ta pe zi'**
  String get nutritionTargetLabel;

  /// No description provided for @nutritionKcal.
  ///
  /// In ro, this message translates to:
  /// **'kcal'**
  String get nutritionKcal;

  /// No description provided for @nutritionMaintainLine.
  ///
  /// In ro, this message translates to:
  /// **'Păstrezi greutatea de acum.'**
  String get nutritionMaintainLine;

  /// No description provided for @nutritionPaceLine.
  ///
  /// In ro, this message translates to:
  /// **'Menținere: {maintenance} kcal · ritm estimat: {pace} kg pe săptămână'**
  String nutritionPaceLine(String maintenance, String pace);

  /// No description provided for @nutritionMaintenanceLine.
  ///
  /// In ro, this message translates to:
  /// **'Menținere: {maintenance} kcal'**
  String nutritionMaintenanceLine(String maintenance);

  /// No description provided for @nutritionProtein.
  ///
  /// In ro, this message translates to:
  /// **'Proteine'**
  String get nutritionProtein;

  /// No description provided for @nutritionFat.
  ///
  /// In ro, this message translates to:
  /// **'Grăsimi'**
  String get nutritionFat;

  /// No description provided for @nutritionCarbs.
  ///
  /// In ro, this message translates to:
  /// **'Carbohidrați'**
  String get nutritionCarbs;

  /// No description provided for @nutritionGrams.
  ///
  /// In ro, this message translates to:
  /// **'{grams} g'**
  String nutritionGrams(String grams);

  /// No description provided for @nutritionHow.
  ///
  /// In ro, this message translates to:
  /// **'Cum am calculat'**
  String get nutritionHow;

  /// No description provided for @nutritionEstimateNote.
  ///
  /// In ro, this message translates to:
  /// **'Sunt estimări, nu sfat medical. Dacă ești însărcinată, ai diabet sau altă afecțiune, vorbește întâi cu un medic sau cu un nutriționist.'**
  String get nutritionEstimateNote;

  /// No description provided for @nutritionSaveTarget.
  ///
  /// In ro, this message translates to:
  /// **'Salvează ținta'**
  String get nutritionSaveTarget;

  /// No description provided for @nutritionHowResting.
  ///
  /// In ro, this message translates to:
  /// **'Metabolismul de repaus'**
  String get nutritionHowResting;

  /// No description provided for @nutritionHowRestingMale.
  ///
  /// In ro, this message translates to:
  /// **'Formula Mifflin-St Jeor: 10 × {kg} kg + 6,25 × {cm} cm − 5 × {years} ani + 5.'**
  String nutritionHowRestingMale(String kg, int cm, int years);

  /// No description provided for @nutritionHowRestingFemale.
  ///
  /// In ro, this message translates to:
  /// **'Formula Mifflin-St Jeor: 10 × {kg} kg + 6,25 × {cm} cm − 5 × {years} ani − 161.'**
  String nutritionHowRestingFemale(String kg, int cm, int years);

  /// No description provided for @nutritionHowRestingAverage.
  ///
  /// In ro, this message translates to:
  /// **'Formula Mifflin-St Jeor: 10 × {kg} kg + 6,25 × {cm} cm − 5 × {years} ani − 78, media dintre femei și bărbați. Rezultatul e mai puțin exact.'**
  String nutritionHowRestingAverage(String kg, int cm, int years);

  /// No description provided for @nutritionHowMaintenance.
  ///
  /// In ro, this message translates to:
  /// **'Menținerea'**
  String get nutritionHowMaintenance;

  /// No description provided for @nutritionHowMaintenanceDetail.
  ///
  /// In ro, this message translates to:
  /// **'Metabolismul de repaus × {factor}, factorul pentru „{activity}” și {count} antrenamente pe săptămână.'**
  String nutritionHowMaintenanceDetail(
    String factor,
    String activity,
    int count,
  );

  /// No description provided for @nutritionHowGoal.
  ///
  /// In ro, this message translates to:
  /// **'Ținta: {goal}'**
  String nutritionHowGoal(String goal);

  /// No description provided for @nutritionHowMaintainDetail.
  ///
  /// In ro, this message translates to:
  /// **'Cât menținerea.'**
  String get nutritionHowMaintainDetail;

  /// No description provided for @nutritionHowLoseDetail.
  ///
  /// In ro, this message translates to:
  /// **'Menținerea − 15%, cel mult − 500 kcal și niciodată sub metabolismul de repaus.'**
  String get nutritionHowLoseDetail;

  /// No description provided for @nutritionHowGainDetail.
  ///
  /// In ro, this message translates to:
  /// **'Menținerea + 250 kcal.'**
  String get nutritionHowGainDetail;

  /// No description provided for @nutritionHowMacros.
  ///
  /// In ro, this message translates to:
  /// **'Macronutrienți'**
  String get nutritionHowMacros;

  /// No description provided for @nutritionHowMacrosDetail.
  ///
  /// In ro, this message translates to:
  /// **'Proteine: 1,6 g pe kg. Grăsimi: 27% din calorii, cel puțin 0,6 g pe kg. Carbohidrați: restul caloriilor.'**
  String get nutritionHowMacrosDetail;

  /// No description provided for @nutritionHowPace.
  ///
  /// In ro, this message translates to:
  /// **'Ritmul estimat'**
  String get nutritionHowPace;

  /// No description provided for @nutritionHowPaceDetail.
  ///
  /// In ro, this message translates to:
  /// **'Diferența zilnică față de menținere × 7 zile, împărțită la 7 700 kcal pe kg.'**
  String get nutritionHowPaceDetail;

  /// No description provided for @nutritionHowRounding.
  ///
  /// In ro, this message translates to:
  /// **'Caloriile sunt rotunjite la 10 kcal, iar macronutrienții la 1 g.'**
  String get nutritionHowRounding;

  /// No description provided for @nutritionKcalValue.
  ///
  /// In ro, this message translates to:
  /// **'{kcal} kcal'**
  String nutritionKcalValue(String kcal);

  /// No description provided for @nutritionPaceValue.
  ///
  /// In ro, this message translates to:
  /// **'{pace} kg/săpt.'**
  String nutritionPaceValue(String pace);

  /// No description provided for @nutritionToday.
  ///
  /// In ro, this message translates to:
  /// **'Nutriție azi'**
  String get nutritionToday;

  /// No description provided for @nutritionAddMeal.
  ///
  /// In ro, this message translates to:
  /// **'Adaugă masa'**
  String get nutritionAddMeal;

  /// No description provided for @nutritionJournalLink.
  ///
  /// In ro, this message translates to:
  /// **'Jurnal'**
  String get nutritionJournalLink;

  /// No description provided for @nutritionOfTarget.
  ///
  /// In ro, this message translates to:
  /// **'din {kcal} kcal'**
  String nutritionOfTarget(String kcal);

  /// No description provided for @nutritionCaloriesToday.
  ///
  /// In ro, this message translates to:
  /// **'Calorii azi'**
  String get nutritionCaloriesToday;

  /// No description provided for @nutritionCaloriesDay.
  ///
  /// In ro, this message translates to:
  /// **'Caloriile zilei'**
  String get nutritionCaloriesDay;

  /// No description provided for @nutritionMacroOf.
  ///
  /// In ro, this message translates to:
  /// **'{eaten} / {target} g'**
  String nutritionMacroOf(String eaten, String target);

  /// No description provided for @nutritionMacroSemantics.
  ///
  /// In ro, this message translates to:
  /// **'{name}: {eaten} din {target} g'**
  String nutritionMacroSemantics(String name, String eaten, String target);

  /// No description provided for @nutritionJournalTitle.
  ///
  /// In ro, this message translates to:
  /// **'Jurnalul zilei'**
  String get nutritionJournalTitle;

  /// No description provided for @nutritionDayToday.
  ///
  /// In ro, this message translates to:
  /// **'Azi, {date}'**
  String nutritionDayToday(String date);

  /// No description provided for @nutritionDayYesterday.
  ///
  /// In ro, this message translates to:
  /// **'Ieri, {date}'**
  String nutritionDayYesterday(String date);

  /// No description provided for @nutritionPreviousDay.
  ///
  /// In ro, this message translates to:
  /// **'Ziua dinainte'**
  String get nutritionPreviousDay;

  /// No description provided for @nutritionNextDay.
  ///
  /// In ro, this message translates to:
  /// **'Ziua următoare'**
  String get nutritionNextDay;

  /// No description provided for @nutritionLeft.
  ///
  /// In ro, this message translates to:
  /// **'mai ai {kcal}'**
  String nutritionLeft(String kcal);

  /// No description provided for @nutritionOver.
  ///
  /// In ro, this message translates to:
  /// **'ai trecut de țintă cu {kcal} kcal'**
  String nutritionOver(String kcal);

  /// No description provided for @nutritionSummaryProtein.
  ///
  /// In ro, this message translates to:
  /// **'/ {target} g proteine'**
  String nutritionSummaryProtein(String target);

  /// No description provided for @nutritionSummaryFat.
  ///
  /// In ro, this message translates to:
  /// **'/ {target} g grăsimi'**
  String nutritionSummaryFat(String target);

  /// No description provided for @nutritionSummaryCarbs.
  ///
  /// In ro, this message translates to:
  /// **'/ {target} g carb.'**
  String nutritionSummaryCarbs(String target);

  /// No description provided for @nutritionMealBreakfast.
  ///
  /// In ro, this message translates to:
  /// **'Mic dejun'**
  String get nutritionMealBreakfast;

  /// No description provided for @nutritionMealLunch.
  ///
  /// In ro, this message translates to:
  /// **'Prânz'**
  String get nutritionMealLunch;

  /// No description provided for @nutritionMealDinner.
  ///
  /// In ro, this message translates to:
  /// **'Cină'**
  String get nutritionMealDinner;

  /// No description provided for @nutritionMealSnacks.
  ///
  /// In ro, this message translates to:
  /// **'Gustări'**
  String get nutritionMealSnacks;

  /// No description provided for @nutritionAddTo.
  ///
  /// In ro, this message translates to:
  /// **'Adaugă la {meal}'**
  String nutritionAddTo(String meal);

  /// No description provided for @nutritionMealEmpty.
  ///
  /// In ro, this message translates to:
  /// **'Nimic încă. Adaugă ce ai mâncat.'**
  String get nutritionMealEmpty;

  /// No description provided for @nutritionSearchFood.
  ///
  /// In ro, this message translates to:
  /// **'Caută aliment'**
  String get nutritionSearchFood;

  /// No description provided for @nutritionSearchLabel.
  ///
  /// In ro, this message translates to:
  /// **'Caută un aliment'**
  String get nutritionSearchLabel;

  /// No description provided for @nutritionSearchPlaceholder.
  ///
  /// In ro, this message translates to:
  /// **'ex. ou fiert, orez, banană'**
  String get nutritionSearchPlaceholder;

  /// No description provided for @nutritionNoResults.
  ///
  /// In ro, this message translates to:
  /// **'Nu am găsit „{query}”. Încearcă un nume mai scurt sau un aliment asemănător.'**
  String nutritionNoResults(String query);

  /// No description provided for @nutritionFoodsFailed.
  ///
  /// In ro, this message translates to:
  /// **'Lista de alimente nu s-a putut încărca.'**
  String get nutritionFoodsFailed;

  /// No description provided for @nutritionRetry.
  ///
  /// In ro, this message translates to:
  /// **'Încearcă din nou'**
  String get nutritionRetry;

  /// No description provided for @nutritionUnknownFood.
  ///
  /// In ro, this message translates to:
  /// **'Aliment necunoscut'**
  String get nutritionUnknownFood;

  /// No description provided for @nutritionUnknownFoodNote.
  ///
  /// In ro, this message translates to:
  /// **'Alimentul nu e în lista acestei versiuni a aplicației. Îl poți muta la altă masă sau șterge.'**
  String get nutritionUnknownFoodNote;

  /// No description provided for @nutritionPer100g.
  ///
  /// In ro, this message translates to:
  /// **'{kcal} kcal la 100 g'**
  String nutritionPer100g(String kcal);

  /// No description provided for @nutritionPerPiece.
  ///
  /// In ro, this message translates to:
  /// **'{kcal} kcal bucata'**
  String nutritionPerPiece(String kcal);

  /// No description provided for @nutritionPerSlice.
  ///
  /// In ro, this message translates to:
  /// **'{kcal} kcal felia'**
  String nutritionPerSlice(String kcal);

  /// No description provided for @nutritionPerTablespoon.
  ///
  /// In ro, this message translates to:
  /// **'{kcal} kcal la o lingură'**
  String nutritionPerTablespoon(String kcal);

  /// No description provided for @nutritionPerTeaspoon.
  ///
  /// In ro, this message translates to:
  /// **'{kcal} kcal la o linguriță'**
  String nutritionPerTeaspoon(String kcal);

  /// No description provided for @nutritionPerCup.
  ///
  /// In ro, this message translates to:
  /// **'{kcal} kcal la o cană'**
  String nutritionPerCup(String kcal);

  /// No description provided for @nutritionFoodLine.
  ///
  /// In ro, this message translates to:
  /// **'{detail} · {energy}'**
  String nutritionFoodLine(String detail, String energy);

  /// No description provided for @nutritionSource.
  ///
  /// In ro, this message translates to:
  /// **'Sursa: USDA FoodData Central'**
  String get nutritionSource;

  /// No description provided for @nutritionUnitGroup.
  ///
  /// In ro, this message translates to:
  /// **'Unitatea'**
  String get nutritionUnitGroup;

  /// No description provided for @nutritionUnitPiece.
  ///
  /// In ro, this message translates to:
  /// **'bucată'**
  String get nutritionUnitPiece;

  /// No description provided for @nutritionAmountPiece.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{{amount} bucată} few{{amount} bucăți} other{{amount} de bucăți}}'**
  String nutritionAmountPiece(int count, String amount);

  /// No description provided for @nutritionUnitSlice.
  ///
  /// In ro, this message translates to:
  /// **'felie'**
  String get nutritionUnitSlice;

  /// No description provided for @nutritionAmountSlice.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{{amount} felie} few{{amount} felii} other{{amount} de felii}}'**
  String nutritionAmountSlice(int count, String amount);

  /// No description provided for @nutritionUnitTablespoon.
  ///
  /// In ro, this message translates to:
  /// **'lingură'**
  String get nutritionUnitTablespoon;

  /// No description provided for @nutritionAmountTablespoon.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{{amount} lingură} few{{amount} linguri} other{{amount} de linguri}}'**
  String nutritionAmountTablespoon(int count, String amount);

  /// No description provided for @nutritionUnitTeaspoon.
  ///
  /// In ro, this message translates to:
  /// **'linguriță'**
  String get nutritionUnitTeaspoon;

  /// No description provided for @nutritionAmountTeaspoon.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{{amount} linguriță} few{{amount} lingurițe} other{{amount} de lingurițe}}'**
  String nutritionAmountTeaspoon(int count, String amount);

  /// No description provided for @nutritionUnitCup.
  ///
  /// In ro, this message translates to:
  /// **'cană'**
  String get nutritionUnitCup;

  /// No description provided for @nutritionAmountCup.
  ///
  /// In ro, this message translates to:
  /// **'{count, plural, one{{amount} cană} few{{amount} căni} other{{amount} de căni}}'**
  String nutritionAmountCup(int count, String amount);

  /// No description provided for @nutritionUnitGram.
  ///
  /// In ro, this message translates to:
  /// **'grame'**
  String get nutritionUnitGram;

  /// No description provided for @nutritionLess.
  ///
  /// In ro, this message translates to:
  /// **'Mai puțin'**
  String get nutritionLess;

  /// No description provided for @nutritionMore.
  ///
  /// In ro, this message translates to:
  /// **'Mai mult'**
  String get nutritionMore;

  /// No description provided for @nutritionApprox.
  ///
  /// In ro, this message translates to:
  /// **'≈ {grams} g'**
  String nutritionApprox(String grams);

  /// No description provided for @nutritionApproxNote.
  ///
  /// In ro, this message translates to:
  /// **'≈ {grams} g, {note}'**
  String nutritionApproxNote(String grams, String note);

  /// No description provided for @nutritionWeighed.
  ///
  /// In ro, this message translates to:
  /// **'cântărit'**
  String get nutritionWeighed;

  /// No description provided for @nutritionAmountField.
  ///
  /// In ro, this message translates to:
  /// **'Cantitatea'**
  String get nutritionAmountField;

  /// No description provided for @nutritionUnitG.
  ///
  /// In ro, this message translates to:
  /// **'g'**
  String get nutritionUnitG;

  /// No description provided for @nutritionGramsError.
  ///
  /// In ro, this message translates to:
  /// **'Între 1 și 2000 g.'**
  String get nutritionGramsError;

  /// No description provided for @nutritionProteinLower.
  ///
  /// In ro, this message translates to:
  /// **'proteine'**
  String get nutritionProteinLower;

  /// No description provided for @nutritionFatLower.
  ///
  /// In ro, this message translates to:
  /// **'grăsimi'**
  String get nutritionFatLower;

  /// No description provided for @nutritionCarbsLower.
  ///
  /// In ro, this message translates to:
  /// **'carbohidrați'**
  String get nutritionCarbsLower;

  /// No description provided for @nutritionMealGroup.
  ///
  /// In ro, this message translates to:
  /// **'Masa'**
  String get nutritionMealGroup;

  /// No description provided for @nutritionSaveEntry.
  ///
  /// In ro, this message translates to:
  /// **'Salvează'**
  String get nutritionSaveEntry;

  /// No description provided for @nutritionDeleteEntry.
  ///
  /// In ro, this message translates to:
  /// **'Șterge din jurnal'**
  String get nutritionDeleteEntry;

  /// No description provided for @profileNutrition.
  ///
  /// In ro, this message translates to:
  /// **'Nutriție'**
  String get profileNutrition;

  /// No description provided for @profileNutritionOff.
  ///
  /// In ro, this message translates to:
  /// **'Oprită'**
  String get profileNutritionOff;

  /// No description provided for @profileNutritionTarget.
  ///
  /// In ro, this message translates to:
  /// **'Ținta: {kcal} kcal'**
  String profileNutritionTarget(String kcal);

  /// No description provided for @nutritionSwitchTitle.
  ///
  /// In ro, this message translates to:
  /// **'Nutriția pornită'**
  String get nutritionSwitchTitle;

  /// No description provided for @nutritionSwitchSubtitle.
  ///
  /// In ro, this message translates to:
  /// **'Oprită, cardul de pe Azi și jurnalul dispar. Datele rămân pentru când o repornești.'**
  String get nutritionSwitchSubtitle;

  /// No description provided for @nutritionSettingsData.
  ///
  /// In ro, this message translates to:
  /// **'Datele și ținta'**
  String get nutritionSettingsData;

  /// No description provided for @nutritionDelete.
  ///
  /// In ro, this message translates to:
  /// **'Șterge datele de nutriție'**
  String get nutritionDelete;

  /// No description provided for @nutritionDeleteTitle.
  ///
  /// In ro, this message translates to:
  /// **'Ștergi datele de nutriție?'**
  String get nutritionDeleteTitle;

  /// No description provided for @nutritionDeleteBody.
  ///
  /// In ro, this message translates to:
  /// **'Se șterg jurnalul alimentar, ținta și datele din care e calculată: greutatea, înălțimea, vârsta, sexul și cât te miști. Nu se mai pot recupera.'**
  String get nutritionDeleteBody;

  /// No description provided for @nutritionDeleteAccountNote.
  ///
  /// In ro, this message translates to:
  /// **'Se șterg de pe telefon și din cont. Dispar și de pe celelalte telefoane cu același cont, la următoarea sincronizare.'**
  String get nutritionDeleteAccountNote;

  /// No description provided for @nutritionDeletePhoneOnlyNote.
  ///
  /// In ro, this message translates to:
  /// **'Acum se șterg doar de pe acest telefon. Copia din contul cu care au fost sincronizate rămâne: intră în acel cont ca s-o ștergi și pe ea.'**
  String get nutritionDeletePhoneOnlyNote;

  /// No description provided for @nutritionDeleteKeptNote.
  ///
  /// In ro, this message translates to:
  /// **'Planul, antrenamentele și pozele rămân.'**
  String get nutritionDeleteKeptNote;

  /// No description provided for @nutritionDeleteConfirm.
  ///
  /// In ro, this message translates to:
  /// **'Șterge'**
  String get nutritionDeleteConfirm;

  /// No description provided for @nutritionDeleteBusy.
  ///
  /// In ro, this message translates to:
  /// **'Se șterg…'**
  String get nutritionDeleteBusy;

  /// No description provided for @nutritionDeleteCancel.
  ///
  /// In ro, this message translates to:
  /// **'Păstrează datele'**
  String get nutritionDeleteCancel;

  /// No description provided for @nutritionDeleteAccountFailed.
  ///
  /// In ro, this message translates to:
  /// **'Nu am putut șterge datele din cont, așa că nu am șters nimic. Verifică internetul și încearcă din nou.'**
  String get nutritionDeleteAccountFailed;

  /// No description provided for @nutritionDeletePhoneFailed.
  ///
  /// In ro, this message translates to:
  /// **'Datele nu s-au șters toate de pe telefon. Încearcă din nou.'**
  String get nutritionDeletePhoneFailed;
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
