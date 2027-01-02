import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/device/approximate_location.dart';
import 'package:forma/core/widgets/exercise_player/exercise_animation.dart';
import 'package:forma/core/device/installed_version.dart';
import 'package:forma/core/domain/app_version.dart';
import 'package:forma/features/app_update/data/app_requirements_repository.dart';
import 'package:forma/features/app_update/presentation/app_update_gate.dart';
import 'package:forma/core/device/email_app.dart';
import 'package:forma/core/device/file_saver.dart';
import 'package:forma/features/account/data/account_repository.dart';
import 'package:forma/features/account/data/locality_atlas_source.dart';
import 'package:forma/features/account/data/pending_confirmation_repository.dart';
import 'package:forma/features/account/domain/pending_confirmation.dart';
import 'package:forma/features/community/data/chat_repository.dart';
import 'package:forma/features/community/data/group_request_repository.dart';
import 'package:forma/features/community/data/moderation_repository.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_settings_repository.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:forma/app/app.dart';
import 'package:forma/app/data_loss_notice.dart';
import 'package:forma/app/debug_tools.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/notification_navigation.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/local_notifications.dart';
import 'package:forma/features/calendar/data/calendar_gateway.dart';
import 'package:forma/core/device/keep_screen_on.dart';
import 'package:forma/core/device/notification_permission.dart';
import 'package:forma/core/device/secure_screen.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/onboarding/data/cloud_equipment_recognizer.dart';
import 'package:forma/features/onboarding/data/device_access.dart';
import 'package:forma/features/onboarding/data/mock_equipment_recognizer.dart';
import 'package:forma/features/onboarding/data/scan_camera.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';
import 'package:forma/features/onboarding/presentation/onboarding_services.dart';
import 'package:forma/features/nutrition/data/food_catalog_source.dart';
import 'package:forma/features/nutrition/data/nutrition_repository.dart';
import 'package:forma/features/nutrition/domain/nutrition_journal.dart';
import 'package:forma/features/nutrition/domain/nutrition_settings.dart';
import 'package:forma/features/nutrition/presentation/nutrition_controller.dart';
import 'package:forma/features/photos/data/photo_authenticator.dart';
import 'package:forma/features/photos/data/photo_processing.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/data/reminder_notifications.dart';
import 'package:forma/features/profile/domain/support_contact.dart';
import 'package:forma/features/profile/presentation/profile_screen.dart' show supportContactProvider;
import 'package:forma/features/sync/data/health_sync_owner_repository.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/domain/nutrition_sync.dart';
import 'package:forma/features/telemetry/data/telemetry_clients.dart';
import 'package:forma/features/telemetry/domain/telemetry_setup.dart';
import 'package:forma/features/telemetry/presentation/telemetry_providers.dart';
import 'package:forma/features/workout/data/rest_notifications.dart';
import 'package:forma/features/photos/presentation/photo_reminder_sync.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/photos/presentation/photo_unlock.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/workout/data/workout_history_repository.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';
import 'package:forma/features/workout/presentation/workout_screen.dart' show restNotificationsProvider;
import 'package:forma/features/catalog/domain/catalog_corrections.dart';
import 'package:forma/features/catalog/presentation/catalog_providers.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/exercise/data/clip_cache.dart';
import 'package:forma/features/exercise/presentation/clip_providers.dart';

import 'fake_file_saver.dart';
import 'fake_locality_atlas.dart';
import 'nutrition_fixtures.dart';

/// Ecranul din design (iPhone 14/15) și unul mic (iPhone SE de prima generație).
const Size designScreen = Size(390, 844);
const Size smallScreen = Size(320, 568);

/// „Vineri, 18 decembrie” din Azi.dc.html.
final DateTime designNow = DateTime(2026, 12, 18, 9, 30);

/// Permisiune de cameră controlată din test.
class FakeCameraPermission implements CameraPermission {
  FakeCameraPermission({this.status = CameraAccess.granted, this.afterRequest = CameraAccess.granted});

  CameraAccess status;
  final CameraAccess afterRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<CameraAccess> check() async => status;

  @override
  Future<CameraAccess> request() async {
    requests++;
    return status = afterRequest;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// Cameră care nu pornește (telefon fără cameră sau cameră ocupată).
class UnavailableCamera extends SimulatedScanCamera {
  @override
  Future<void> open(CameraFacing facing) async => throw const CameraUnavailableException('test');
}

/// Galerie care întoarce o poză (sau `null` = utilizatorul a renunțat).
class FakePhotoPicker implements PhotoPicker {
  FakePhotoPicker({this.cancel = false});

  final bool cancel;
  int picks = 0;

  @override
  Future<CapturedPhoto?> pickFromGallery() async {
    picks++;
    return cancel ? null : CapturedPhoto(SimulatedScanCamera.photoBytes);
  }
}

/// Face ID / amprentă controlate din test.
class FakePhotoAuthenticator implements PhotoAuthenticator {
  FakePhotoAuthenticator({this.kind = PhotoLockKind.faceId, this.outcome = UnlockOutcome.unlocked});

  PhotoLockKind kind;

  /// Ce răspunde următoarea deblocare.
  UnlockOutcome outcome;

  /// Dacă e setat, deblocarea așteaptă până se completează (dialogul „deschis”).
  Completer<void>? gate;
  int requests = 0;
  UnlockTexts? lastTexts;

  @override
  Future<PhotoLockKind> lockKind() async => kind;

  @override
  Future<UnlockOutcome> unlock(UnlockTexts texts) async {
    requests++;
    lastTexts = texts;
    await gate?.future;
    return outcome;
  }
}

/// Adevărat când testele rulează pe telefon (`integration_test/`), nu cu `flutter test`.
/// Pe telefon, cât timp aplicația e „paused”, nu se desenează cadre: `tester.pump()` ar aștepta mereu.
final bool onDevice = !Platform.environment.containsKey('FLUTTER_TEST');

/// Încarcă Archivo și Inter Tight, ca măsurătorile textului să fie cele reale
/// (fontul implicit din teste are toate literele pătrate și mult mai late).
/// Pe telefon (`integration_test/`) fonturile sunt deja în aplicație, iar fișierele nu există.
Future<void> loadAppFonts() async {
  for (final (family, file) in [
    ('Archivo', 'assets/fonts/Archivo-Variable.ttf'),
    ('InterTight', 'assets/fonts/InterTight-Variable.ttf'),
  ]) {
    if (!File(file).existsSync()) continue;
    final bytes = File(file).readAsBytesSync();
    final loader = FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

/// Serviciile false folosite de un test, ca să le poată verifica după.
/// Ține minte dacă ecranul trebuie să rămână aprins (în loc de `wakelock_plus`).
class FakeKeepScreenOn implements KeepScreenOn {
  bool enabled = false;

  @override
  Future<void> enable() async => enabled = true;

  @override
  Future<void> disable() async => enabled = false;
}

/// `FLAG_SECURE` controlat din test: ține minte dacă ecranul e protejat.
class FakeSecureScreen implements SecureScreen {
  bool enabled = false;
  int enables = 0;

  @override
  Future<void> enable() async {
    enables++;
    enabled = true;
  }

  @override
  Future<void> disable() async => enabled = false;
}

/// Permisiunea de notificări controlată din test.
class FakeNotificationPermission implements NotificationPermission {
  FakeNotificationPermission({
    this.status = NotificationAccess.granted,
    this.afterRequest = NotificationAccess.granted,
  });

  NotificationAccess status;
  NotificationAccess afterRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<NotificationAccess> check() async => status;

  @override
  Future<NotificationAccess> request() async {
    requests++;
    return status = afterRequest;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// Atingerile notificărilor: [tap] (aplicația pornită) și [launch] (notificarea care a pornit-o).
class FakeNotificationTaps implements NotificationTaps {
  final StreamController<String> _taps = StreamController.broadcast();

  /// Destinația notificării care a pornit aplicația.
  String? launch;

  void tap(String target) => _taps.add(target);

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchTarget() async => launch;
}

/// Notificările reminderului lunar: ține minte ce e programat acum.
class FakeReminderNotifications implements ReminderNotifications {
  /// Momentele programate acum (gol = niciun reminder).
  List<DateTime> scheduled = const [];
  ReminderTexts? texts;
  int replaces = 0;
  int cancels = 0;

  /// Textele notificărilor arătate pe loc („Trimite notificarea pozelor acum”).
  final List<ReminderTexts> shownNow = [];

  @override
  Future<void> replace(List<DateTime> moments, ReminderTexts texts) async {
    replaces++;
    scheduled = List.unmodifiable(moments);
    this.texts = texts;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    scheduled = const [];
  }

  @override
  Future<void> showNow(ReminderTexts texts) async => shownNow.add(texts);
}

/// Notificarea de la finalul pauzei: ce e programat acum.
class FakeRestNotifications implements RestNotifications {
  /// `null` = nimic programat.
  DateTime? scheduledAt;
  RestNotificationTexts? texts;
  int schedules = 0;
  int cancels = 0;

  @override
  Future<void> schedule(DateTime at, RestNotificationTexts texts) async {
    schedules++;
    scheduledAt = at;
    this.texts = texts;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    scheduledAt = null;
  }
}

/// Locația aproximativă controlată din test: permisiunea și zona (sau eșecul).
class FakeApproximateLocation implements ApproximateLocation {
  FakeApproximateLocation({this.status = LocationAccess.askable, this.afterRequest = LocationAccess.granted});

  LocationAccess status;
  LocationAccess afterRequest;

  /// Poziția pentru localitățile din apropiere; `null`: telefonul nu dă o poziție.
  ApproximatePosition? position = const ApproximatePosition(46.7712, 23.6236);
  LocationFailure failure = LocationFailure.unavailable;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<LocationAccess> check() async => status;

  @override
  Future<LocationAccess> request() async {
    requests++;
    return status = afterRequest;
  }

  @override
  Future<ApproximatePosition> currentPosition() async => position ?? (throw LocationException(failure));

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// Telemetria într-un test: cheile (valide, din UE) și clienții care doar înregistrează apelurile.
class TestTelemetry {
  TestTelemetry({TelemetrySetup? setup, this.debugBuild = false, TelemetryMemory memory = const TelemetryMemory()})
    : setup = setup ?? validTelemetrySetup,
      memory = InMemoryTelemetryMemoryStore(memory);

  static final TelemetrySetup validTelemetrySetup = TelemetrySetup.parse(
    posthogKey: 'phc_abcdefghijklmnopqrstuvwxyz0123',
    posthogHost: '',
    sentryDsn: 'https://0123456789abcdef0123456789abcdef@o4508000000000000.ingest.de.sentry.io/4508000000000001',
  );

  final TelemetrySetup setup;
  final bool debugBuild;
  final analytics = RecordingAnalyticsClient();
  final crashes = RecordingCrashReporter();
  final files = RecordingTelemetryFiles();
  final InMemoryTelemetryMemoryStore memory;

  List<String> get eventNames => [for (final (name, _) in analytics.events) name];
}

class TestServices {
  TestServices({
    SimulatedScanCamera? camera,
    FakeCameraPermission? permission,
    FakePhotoPicker? picker,
    EquipmentRecognizer? recognizer,
    this.realRecognizer = false,
    this.recognitionGateway,
  }) : camera = camera ?? SimulatedScanCamera(),
       permission = permission ?? FakeCameraPermission(),
       picker = picker ?? FakePhotoPicker(),
       recognizer = recognizer ?? MockEquipmentRecognizer(latency: Duration.zero);

  final SimulatedScanCamera camera;
  final FakeCameraPermission permission;
  final FakePhotoPicker picker;
  final FakeKeepScreenOn screen = FakeKeepScreenOn();
  final FakePhotoAuthenticator authenticator = FakePhotoAuthenticator();
  final FakeSecureScreen secureScreen = FakeSecureScreen();
  final FakeNotificationPermission notifications = FakeNotificationPermission();
  final FakeReminderNotifications reminders = FakeReminderNotifications();
  final FakeRestNotifications rest = FakeRestNotifications();
  final FakeNotificationTaps notificationTaps = FakeNotificationTaps();
  final FakeApproximateLocation location = FakeApproximateLocation();
  final EquipmentRecognizer recognizer;

  /// `true`: alegerea recunoașterii din aplicație (după cont și acord), nu [recognizer].
  final bool realRecognizer;

  /// Funcția `recognize-equipment` (`null`: ca fără server). Doar cu [realRecognizer].
  final RecognitionGateway? recognitionGateway;
}

/// Pornește aplicația pe [route], pe un ecran de [size], cu animațiile reduse
/// (linia de scanare stă pe loc, deci `pumpAndSettle` se termină).
Future<ProviderContainer> pumpForma(
  WidgetTester tester, {

  /// `null`: ruta aleasă de aplicație (Azi cu plan salvat, altfel Bun venit).
  String? route,
  Size size = designScreen,
  Locale locale = AppLocales.ro,
  TestServices? services,
  bool reduceMotion = true,

  /// Mărimea textului din setările telefonului (1,3 = „text mare”).
  double textScale = 1,
  void Function(ProviderContainer container)? setup,
  double pixelRatio = 3,
  SavedPlan? savedPlan,
  PlanRepository? planRepository,
  WorkoutHistory? history,
  WorkoutHistoryRepository? historyRepository,
  PhotoRepository? photoRepository,
  Clock? clock,
  bool dataLoss = false,
  bool debugTools = true,
  CommunitySettings community = CommunitySettings.initial,
  CommunitySettingsRepository? communityRepository,

  /// `null`: fără server (ca în testele de până acum, fără ecrane de cont).
  AccountRepository? accountRepository,
  EmailApp? emailApp,
  LinkOpener? linkOpener,

  /// Un cont creat pe telefon, încă neconfirmat, salvat de la o pornire anterioară.
  PendingConfirmation? pendingConfirmation,

  /// `null`: calendarul din memorie implicit (acces necerut, un calendar „Personal”).
  CalendarGateway? calendarGateway,

  /// `null`: fără copie în cont.
  HealthSyncRepository? healthSyncRepository,

  /// Contul de care sunt legate datele de pe telefon (`null`: de niciunul).
  String? healthSyncOwner,
  NutritionSyncBase nutritionSyncBase = NutritionSyncBase.none,

  /// `null`: „Salvează ca” în memorie (niciodată dialogul adevărat).
  FileSaver? fileSaver,

  /// `null`: câteva localități din jurul Clujului (fără fișierul întreg).
  LocalityAtlas? localityAtlas,

  /// `null`: comunitatea din datele de test (Cluj-Napoca, cu cele 3 grupuri).
  CommunityDirectory? communityDirectory,

  /// `null`: chatul din memorie, cu conversația din design.
  ChatRepository? chatRepository,
  GroupRequestRepository? groupRequestRepository,
  ModerationRepository? moderationRepository,

  /// `null`: fără server, deci fără verificarea versiunii minime.
  AppRequirementsRepository? appRequirements,
  AppVersion? installedVersion,

  /// Corecturile de pe server aplicate „la pornire” (și în `ExerciseCatalog`, până la finalul testului).
  CatalogCorrections catalog = CatalogCorrections.none,

  /// `null`: fără server, deci fără clipuri.
  ClipRepository? clipRepository,

  /// Cum se „redă” un clip în test (fără video); `null`: animația adevărată.
  ExerciseAnimation Function(File file, ExerciseAnimation fallback)? clipAnimation,

  /// `null`: fără chei, deci telemetria nu pornește (ca într-un build fără `env`).
  TestTelemetry? telemetry,

  /// Adresa și pagina de suport („Ajutor și contact” din Profil); implicit niciuna.
  SupportContact support = SupportContact.none,

  /// `null`: nutriția n-a fost pornită niciodată.
  NutritionSettings? nutrition,
  NutritionJournal? nutritionJournal,
  NutritionRepository? nutritionRepository,
}) async {
  final s = services ?? TestServices();
  if (catalog != CatalogCorrections.none) {
    ExerciseCatalog.applyCorrections(catalog.exercises, retired: catalog.retired);
    addTearDown(ExerciseCatalog.resetCorrections);
  }
  tester.view.physicalSize = size * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  final container = ProviderContainer(
    overrides: [
      if (route != null) initialLocationProvider.overrideWithValue(route),
      scanCameraFactoryProvider.overrideWithValue(() => s.camera),
      cameraPermissionProvider.overrideWithValue(s.permission),
      photoPickerProvider.overrideWithValue(s.picker),
      if (!s.realRecognizer) equipmentRecognizerProvider.overrideWith((ref) async => s.recognizer),
      if (s.realRecognizer) recognitionGatewayProvider.overrideWithValue(s.recognitionGateway),
      // Un isolate nu se termină în timpul fals al testelor de widget.
      recognitionPhotoPreparerProvider.overrideWithValue(
        (bytes) async => preparePhotoSync(bytes, maxSide: CloudEquipmentRecognizer.maxSide),
      ),
      keepScreenOnProvider.overrideWithValue(s.screen),
      initialSavedPlanProvider.overrideWithValue(savedPlan),
      catalogCorrectionsProvider.overrideWithValue(catalog),
      clipRepositoryProvider.overrideWithValue(clipRepository),
      if (clipAnimation != null) clipAnimationFactoryProvider.overrideWithValue(clipAnimation),
      planRepositoryProvider.overrideWithValue(planRepository ?? InMemoryPlanRepository(savedPlan)),
      initialWorkoutHistoryProvider.overrideWithValue(history ?? WorkoutHistory.empty),
      workoutHistoryRepositoryProvider.overrideWithValue(
        historyRepository ?? InMemoryWorkoutHistoryRepository(history),
      ),
      photoRepositoryProvider.overrideWithValue(photoRepository ?? InMemoryPhotoRepository()),
      // Un isolate nu se termină în timpul fals al testelor de widget.
      photoPreparerProvider.overrideWithValue((bytes) async => preparePhotoSync(bytes)),
      photoAuthenticatorProvider.overrideWithValue(s.authenticator),
      secureScreenProvider.overrideWithValue(s.secureScreen),
      notificationPermissionProvider.overrideWithValue(s.notifications),
      reminderNotificationsProvider.overrideWithValue(s.reminders),
      restNotificationsProvider.overrideWithValue(s.rest),
      notificationTapsProvider.overrideWithValue(s.notificationTaps),
      clockProvider.overrideWithValue(clock ?? () => designNow),
      initialDataLossProvider.overrideWithValue(dataLoss),
      debugToolsEnabledProvider.overrideWithValue(debugTools),
      approximateLocationProvider.overrideWithValue(s.location),
      initialCommunitySettingsProvider.overrideWithValue(community),
      communitySettingsRepositoryProvider.overrideWithValue(
        communityRepository ?? InMemoryCommunitySettingsRepository(community),
      ),
      accountRepositoryProvider.overrideWithValue(accountRepository),
      initialPendingConfirmationProvider.overrideWithValue(pendingConfirmation),
      pendingConfirmationRepositoryProvider.overrideWithValue(
        InMemoryPendingConfirmationRepository(pendingConfirmation),
      ),
      if (emailApp != null) emailAppProvider.overrideWithValue(emailApp),
      if (linkOpener != null) linkOpenerProvider.overrideWithValue(linkOpener),
      supportContactProvider.overrideWithValue(support),
      if (calendarGateway != null) calendarGatewayProvider.overrideWithValue(calendarGateway),
      healthSyncRepositoryProvider.overrideWithValue(healthSyncRepository),
      healthSyncOwnerRepositoryProvider.overrideWithValue(InMemoryHealthSyncOwnerRepository(healthSyncOwner, SyncBase.none, nutritionSyncBase)),
      fileSaverProvider.overrideWithValue(fileSaver ?? FakeFileSaver()),
      initialNutritionSettingsProvider.overrideWithValue(nutrition),
      initialNutritionJournalProvider.overrideWithValue(nutritionJournal),
      nutritionRepositoryProvider.overrideWithValue(
        nutritionRepository ?? InMemoryNutritionRepository(settings: nutrition, journal: nutritionJournal),
      ),
      // Câteva alimente, fără fișierul întreg (citirea lui nu se termină în timpul fals al testelor).
      foodCatalogProvider.overrideWith((ref) async => designFoods),
      localityAtlasProvider.overrideWithValue(localityAtlas ?? FakeLocalityAtlas()),
      if (communityDirectory != null) communityDirectoryProvider.overrideWithValue(communityDirectory),
      if (chatRepository != null) chatRepositoryProvider.overrideWithValue(chatRepository),
      if (groupRequestRepository != null) groupRequestRepositoryProvider.overrideWithValue(groupRequestRepository),
      if (moderationRepository != null) moderationRepositoryProvider.overrideWithValue(moderationRepository),
      if (appRequirements != null) appRequirementsRepositoryProvider.overrideWithValue(appRequirements),
      if (installedVersion != null) installedVersionProvider.overrideWithValue(installedVersion),
      if (telemetry != null) ...[
        telemetrySetupProvider.overrideWithValue(telemetry.setup),
        telemetryDebugBuildProvider.overrideWithValue(telemetry.debugBuild),
        analyticsClientProvider.overrideWithValue(telemetry.analytics),
        crashReporterProvider.overrideWithValue(telemetry.crashes),
        telemetryFilesProvider.overrideWithValue(telemetry.files),
        telemetryMemoryStoreProvider.overrideWithValue(telemetry.memory),
      ],
    ],
  );
  addTearDown(container.dispose);
  container.read(localeProvider.notifier).set(locale);
  setup?.call(container);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const FormaApp()));
  await tester.pumpAndSettle();
  return container;
}

/// Aduce câmpul [finder] în ecran (derulând) și scrie [text] în el.
Future<void> enterVisible(WidgetTester tester, Finder finder, String text) async {
  await _bringIntoView(tester, finder);
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}

/// Aduce [finder] în ecran (derulând), îl atinge și așteaptă să se termine tot.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await _bringIntoView(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _bringIntoView(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // Ce e sub ecran nu e construit încă (slivere leneșe): derulăm până apare.
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}
