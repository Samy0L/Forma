import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';

import '../core/storage/json_document_store.dart';
import '../features/account/data/pending_confirmation_repository.dart';
import '../features/calendar/data/calendar_store_codec.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../features/catalog/presentation/catalog_providers.dart';
import '../features/calendar/data/calendar_store_repository.dart';
import '../features/calendar/presentation/calendar_controller.dart';
import '../features/community/data/community_settings_codec.dart';
import '../features/community/data/community_settings_repository.dart';
import '../features/community/domain/community_settings.dart';
import '../features/community/presentation/community_providers.dart';
import '../features/exercise/presentation/clip_providers.dart';
import '../features/nutrition/data/nutrition_codecs.dart';
import '../features/nutrition/data/nutrition_repository.dart';
import '../features/nutrition/presentation/nutrition_controller.dart';
import '../features/photos/data/photo_key_store.dart';
import '../features/photos/data/photo_repository.dart';
import '../features/photos/presentation/photo_providers.dart';
import '../features/plan/data/plan_repository.dart';
import '../features/plan/data/saved_plan_codec.dart';
import '../features/plan/data/schedule_changes_codec.dart';
import '../features/plan/data/schedule_changes_repository.dart';
import '../features/plan/domain/exercise_catalog.dart';
import '../features/plan/presentation/saved_plan_controller.dart';
import '../features/plan/presentation/schedule_controller.dart';
import '../features/sync/data/health_sync_owner_repository.dart';
import '../features/workout/data/workout_history_codec.dart';
import '../features/workout/data/workout_history_repository.dart';
import '../features/workout/domain/workout_log.dart';
import '../features/workout/presentation/workout_history_controller.dart';
import 'data_loss_notice.dart';

/// Datele salvate local: câte un document JSON în `<Application Support>/data/` și pozele
/// criptate în `<Application Support>/photos/` (excluse din backup-ul Android, vezi
/// `android/app/src/main/res/xml/`).
class AppStorage {
  AppStorage(this.directory, {required this.photosDirectory, this.clipsDirectory, PhotoKeyStore? photoKeys})
    : _photoKeys = photoKeys ?? SecurePhotoKeyStore();

  final Directory directory;
  final Directory photosDirectory;

  /// Clipurile exercițiilor descărcate (în cache: sistemul le poate șterge oricând).
  final Directory? clipsDirectory;
  final PhotoKeyStore _photoKeys;

  /// Documentele care n-au putut fi citite de la pornire (copiile lor sunt păstrate).
  final List<StoreReadIssue> issues = [];

  static Future<AppStorage> open() async {
    final base = await getApplicationSupportDirectory();
    final cache = await getApplicationCacheDirectory();
    String folder(String name) => '${base.path}${Platform.pathSeparator}$name';
    return AppStorage(
      Directory(folder('data')),
      photosDirectory: Directory(folder('photos')),
      clipsDirectory: Directory('${cache.path}${Platform.pathSeparator}exercise_clips'),
    );
  }

  late final JsonDocumentStore plan = _store('plan', SavedPlanCodec.schemaVersion, SavedPlanCodec.migrations);
  late final JsonDocumentStore history = _store('history', WorkoutHistoryCodec.schemaVersion);

  /// Emailul unui cont creat aici și încă neconfirmat. Un `account.json` stricat înseamnă doar
  /// că bannerul „Confirmă-ți emailul” nu mai apare.
  late final JsonDocumentStore account = JsonDocumentStore(
    directory: directory,
    name: 'account',
    schemaVersion: JsonPendingConfirmationRepository.schemaVersion,
    onIssue: (issue) => debugPrint('Forma: $issue'),
  );

  /// Contul cu care s-au sincronizat datele. Un `sync.json` stricat se citește ca „niciun cont”
  /// abia după ce copia stricată e pusă deoparte; nu e anunțat ca „date pierdute”.
  late final JsonDocumentStore syncOwner = JsonDocumentStore(
    directory: directory,
    name: 'sync',
    schemaVersion: JsonHealthSyncOwnerRepository.schemaVersion,
    onIssue: (issue) => debugPrint('Forma: $issue'),
  );

  /// Un `community.json` stricat nu e anunțat ca „date pierdute” (planul și antrenamentele sunt
  /// întregi): Comunitatea anunță singură resetarea, la prima deschidere. Copia stricată rămâne.
  late final JsonDocumentStore community = JsonDocumentStore(
    directory: directory,
    name: 'community',
    schemaVersion: CommunitySettingsCodec.schemaVersion,
    migrations: CommunitySettingsCodec.migrations,
    onIssue: (issue) {
      _communityReset = true;
      debugPrint('Forma: $issue');
    },
  );
  bool _communityReset = false;

  /// Mutările și săriturile din săptămâna curentă. Un `schedule.json` stricat nu e anunțat
  /// ca „date pierdute”: săptămâna revine la plan (copia stricată rămâne).
  late final JsonDocumentStore schedule = JsonDocumentStore(
    directory: directory,
    name: 'schedule',
    schemaVersion: ScheduleChangesCodec.schemaVersion,
    onIssue: (issue) => debugPrint('Forma: $issue'),
  );

  JsonDocumentStore _store(String name, int schemaVersion, [Map<int, JsonMigration> migrations = const {}]) =>
      JsonDocumentStore(
        directory: directory,
        name: name,
        schemaVersion: schemaVersion,
        migrations: migrations,
        onIssue: _report,
      );

  void _report(StoreReadIssue issue) {
    issues.add(issue);
    debugPrint('Forma: $issue');
  }

  /// Setările calendarului și id-urile evenimentelor puse de Forma. Un `calendar.json` stricat
  /// nu e anunțat ca „date pierdute”: sincronizarea se oprește (copia stricată rămâne), iar
  /// evenimentele deja puse rămân în calendar.
  late final JsonDocumentStore calendar = JsonDocumentStore(
    directory: directory,
    name: 'calendar',
    schemaVersion: CalendarStoreCodec.schemaVersion,
    onIssue: (issue) => debugPrint('Forma: $issue'),
  );

  /// Datele și jurnalul de nutriție. Stricate, nu sunt anunțate ca „date pierdute” (mesajul vorbește
  /// de plan și antrenamente): nutriția apare oprită, iar jurnalul gol. Copiile stricate rămân.
  late final JsonDocumentStore nutrition = JsonDocumentStore(
    directory: directory,
    name: 'nutrition',
    schemaVersion: NutritionSettingsCodec.schemaVersion,
    onIssue: (issue) => debugPrint('Forma: $issue'),
  );
  late final JsonDocumentStore nutritionJournal = JsonDocumentStore(
    directory: directory,
    name: 'nutrition_journal',
    schemaVersion: NutritionJournalCodec.schemaVersion,
    onIssue: (issue) => debugPrint('Forma: $issue'),
  );

  /// Ultimul catalog primit de la server. Un `catalog.json` stricat nu e anunțat ca „date
  /// pierdute”: aplicația pornește cu catalogul din cod, iar serverul îl trimite din nou.
  late final JsonDocumentStore catalog = JsonDocumentStore(
    directory: directory,
    name: 'catalog',
    schemaVersion: JsonCatalogStore.schemaVersion,
    onIssue: (issue) => debugPrint('Forma: $issue'),
  );

  /// Pozele se citesc abia când e nevoie de ele (cheia din Keychain / Keystore nu întârzie pornirea).
  late final PhotoRepository photos = EncryptedPhotoRepository(
    directory: photosDirectory,
    keys: _photoKeys,
    onIssue: (file, error) => debugPrint('Forma: poza $file nu poate fi citită: $error'),
  );

  /// Citește datele salvate și întoarce ce trebuie înlocuit în `ProviderScope`.
  Future<List<Override>> load() async {
    // Corecturile catalogului, înaintea oricărui ecran: planul se generează cu ele. Cele descărcate
    // acum se aplică abia la pornirea următoare.
    final catalogStore = JsonCatalogStore(catalog);
    final corrections = await loadCorrections(catalogStore);
    ExerciseCatalog.applyCorrections(corrections.exercises, retired: corrections.retired);
    final planRepository = JsonPlanRepository(plan);
    final historyRepository = JsonWorkoutHistoryRepository(history);
    final savedPlan = await planRepository.load();
    final savedHistory = await historyRepository.load();
    final scheduleRepository = JsonScheduleChangesRepository(schedule);
    final savedSchedule = await scheduleRepository.load();
    final nutritionRepository = JsonNutritionRepository(settingsStore: nutrition, journalStore: nutritionJournal);
    final savedNutrition = await nutritionRepository.loadSettings();
    final savedJournal = await nutritionRepository.loadJournal();
    final calendarRepository = JsonCalendarStoreRepository(calendar);
    final savedCalendar = await calendarRepository.load();
    final pendingRepository = JsonPendingConfirmationRepository(account);
    final pendingConfirmation = await pendingRepository.load(now: DateTime.now());
    final communityRepository = JsonCommunitySettingsRepository(community);
    var savedCommunity = await communityRepository.load();
    if (_communityReset) {
      // Salvat imediat: anunțul rămâne până când e văzut, chiar dacă tabul nu e deschis acum.
      savedCommunity = CommunitySettings.afterReset;
      try {
        await communityRepository.save(savedCommunity);
      } on Object catch (error) {
        debugPrint('Forma: community.json nu a putut fi rescris: $error');
      }
    }
    return [
      catalogStoreProvider.overrideWithValue(catalogStore),
      catalogCorrectionsProvider.overrideWithValue(corrections),
      clipDirectoryProvider.overrideWithValue(clipsDirectory),
      planRepositoryProvider.overrideWithValue(planRepository),
      initialSavedPlanProvider.overrideWithValue(savedPlan),
      workoutHistoryRepositoryProvider.overrideWithValue(historyRepository),
      initialWorkoutHistoryProvider.overrideWithValue(savedHistory ?? WorkoutHistory.empty),
      scheduleChangesRepositoryProvider.overrideWithValue(scheduleRepository),
      initialScheduleChangesProvider.overrideWithValue(savedSchedule),
      nutritionRepositoryProvider.overrideWithValue(nutritionRepository),
      initialNutritionSettingsProvider.overrideWithValue(savedNutrition),
      initialNutritionJournalProvider.overrideWithValue(savedJournal),
      calendarStoreRepositoryProvider.overrideWithValue(calendarRepository),
      initialCalendarStoreProvider.overrideWithValue(savedCalendar),
      photoRepositoryProvider.overrideWithValue(photos),
      healthSyncOwnerRepositoryProvider.overrideWithValue(JsonHealthSyncOwnerRepository(syncOwner)),
      pendingConfirmationRepositoryProvider.overrideWithValue(pendingRepository),
      initialPendingConfirmationProvider.overrideWithValue(pendingConfirmation),
      communitySettingsRepositoryProvider.overrideWithValue(communityRepository),
      initialCommunitySettingsProvider.overrideWithValue(savedCommunity ?? CommunitySettings.initial),
      // Un document era stricat: mesajul despre datele pierdute apare o dată (pe Bun venit
      // dacă s-a pierdut planul, altfel pe Azi).
      initialDataLossProvider.overrideWithValue(issues.isNotEmpty),
    ];
  }
}
