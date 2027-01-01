import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/time/clock.dart';
import '../core/widgets/widgets.dart' show AppTab;
import '../features/account/data/account_repository.dart';
import '../features/account/presentation/account_providers.dart';
import '../features/account/presentation/confirm_email_screen.dart';
import '../features/account/presentation/consents_screen.dart';
import '../features/account/presentation/new_password_screen.dart';
import '../features/account/presentation/pending_confirmation.dart';
import '../features/account/presentation/sign_in_screen.dart';
import '../features/account/presentation/sign_up_screen.dart';
import '../features/community/domain/community.dart';
import '../features/community/presentation/communities_screens.dart';
import '../features/community/presentation/community_providers.dart';
import '../features/community/presentation/community_screen.dart';
import '../features/community/presentation/group_request_view.dart';
import '../features/community/presentation/moderation_screen.dart';
import '../features/exercise/presentation/exercise_screen.dart';
import '../features/gallery/presentation/component_gallery_screen.dart';
import '../features/nutrition/domain/nutrition_journal.dart' show Meal;
import '../features/nutrition/presentation/add_food_screen.dart';
import '../features/nutrition/presentation/nutrition_controller.dart';
import '../features/nutrition/presentation/nutrition_data_screen.dart';
import '../features/nutrition/presentation/nutrition_goal_screen.dart';
import '../features/nutrition/presentation/nutrition_journal_screen.dart';
import '../features/onboarding/domain/onboarding_answers.dart';
import '../features/onboarding/presentation/body_photo_capture_screen.dart';
import '../features/onboarding/presentation/days_screen.dart';
import '../features/onboarding/presentation/equipment_screen.dart';
import '../features/onboarding/presentation/goal_screen.dart';
import '../features/onboarding/presentation/photos_screen.dart';
import '../features/onboarding/presentation/scan_screen.dart';
import '../features/onboarding/presentation/strength_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/photos/presentation/comparator_screen.dart';
import '../features/plan/presentation/plan_screen.dart';
import '../features/profile/presentation/avatar_screen.dart';
import '../features/profile/presentation/delete_account_screen.dart';
import '../features/profile/presentation/data_sources_screen.dart';
import '../features/profile/presentation/export_data_screen.dart';
import '../features/profile/presentation/personal_data_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/plan/presentation/saved_plan_controller.dart';
import '../features/plan/domain/exercise.dart';
import '../features/plan/domain/weekday.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/progress/presentation/records_screen.dart';
import '../features/sync/presentation/account_binding.dart';
import '../features/sync/presentation/account_switch_screen.dart';
import '../features/sync/presentation/two_plans_screen.dart';
import '../features/telemetry/domain/telemetry_event.dart';
import '../features/telemetry/presentation/track_when_visible.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/workout/domain/workout_launch.dart';
import '../features/workout/presentation/workout_history_controller.dart';
import '../features/workout/presentation/workout_screen.dart';
import '../features/workout/presentation/extra_workout_providers.dart';
import '../features/workout/presentation/extra_workout_screen.dart';
import '../features/plan/presentation/move_day_screen.dart';
import '../features/calendar/presentation/calendar_settings_screen.dart';
import '../features/calendar/presentation/calendar_permission_screen.dart';
import '../features/workout/presentation/workout_summary_screen.dart';
import 'tab_shell.dart';

/// Rutele aplicației (DESIGN.md §3).
abstract final class AppRoutes {
  static const String welcome = '/welcome';
  static const String goal = '/onboarding/goal';
  static const String photos = '/onboarding/photos';

  /// `?angle=front|side|back`: unghiul de la care pornește captura.
  static const String photosCapture = '/onboarding/photos/capture';
  static const String scan = '/onboarding/scan';
  static const String equipment = '/onboarding/equipment';
  static const String strength = '/onboarding/strength';
  static const String days = '/onboarding/days';

  /// Planul generat, ultimul pas din onboarding („Salvează și începe”).
  static const String onboardingPlan = '/onboarding/plan';

  // ── Taburile (au nevoie de un plan salvat) ────────────────────────────
  static const String today = '/today';
  static const String plan = '/plan';
  static const String progress = '/progress';
  static const String community = '/community';
  static const String profile = '/profile';

  /// În ordinea din [AppTab].
  static const List<String> tabs = [today, plan, progress, community, profile];

  // ── Din Progres (fără bara de taburi) ─────────────────────────────────
  /// „Toate” recordurile personale.
  static const String progressRecords = '/progress/records';

  /// Comparatorul de poze.
  static const String comparator = '/progress/photos';

  /// O sesiune foto din Comparator („Fă pozele acum”), cu `?angle=`: salvate criptat.
  static const String photoCapture = '/progress/photos/capture';

  // ── Antrenamentul (fără bara de taburi) ───────────────────────────────
  /// Ghidat: continuă antrenamentul deschis sau, cu `?day=`, pornește sesiunea din ziua respectivă.
  static const String workout = '/workout';

  /// Exercițiu: `/exercise/<id>`, cu `?day=` pentru sesiunea din care face parte.
  static const String exercise = '/exercise';

  /// Rezumatul de la finalul antrenamentului: `/workout-summary/<id>`; cu `?from=progress`,
  /// deschis din calendarul Progres (revine acolo).
  static const String workoutSummary = '/workout-summary';

  /// Ghidat pentru antrenamentul în plus ales în AntrenamentInPlus (`pendingExtraWorkoutProvider`).
  static const String extraWorkoutStart = '$workout?extra=1';

  // ── Programul flexibil (din Azi și Plan, fără bara de taburi) ─────────
  /// MutaZi: `?day=2026-12-18` e ziua din plan a sesiunii (cheia mutărilor).
  static const String moveDay = '/schedule/move';

  /// AntrenamentInPlus.
  static const String extraWorkout = '/schedule/extra';

  static String moveDayOf(DateTime plannedOn) => '$moveDay?day=${_isoDate(plannedOn)}';

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ── Nutriția (din Profil și Azi, fără bara de taburi) ─────────────────
  /// NutritieDate și NutritieScop (cere datele completate înainte).
  static const String nutritionData = '/nutrition/data';
  static const String nutritionGoal = '/nutrition/goal';

  /// JurnalZi, cu `?day=` pentru altă zi, și AdaugaAliment, cu `?day=`, `?meal=` și `?from=journal`.
  /// Amândouă doar cu nutriția pornită.
  static const String nutritionJournal = '/nutrition/journal';
  static const String nutritionAdd = '/nutrition/add';

  static String nutritionJournalOf(DateTime day) => '$nutritionJournal?day=${_isoDate(day)}';

  static String nutritionAddTo({required DateTime day, Meal? meal, bool fromJournal = false}) =>
      '$nutritionAdd?day=${_isoDate(day)}${meal == null ? '' : '&meal=${meal.name}'}${fromJournal ? '&from=journal' : ''}';

  /// [start]: exercițiul de la care pornește (index în sesiune), din „Începe seria”.
  static String startWorkout(Weekday day, {int? start}) =>
      '$workout?day=${day.name}${start == null ? '' : '&start=$start'}';

  static String exerciseOf(ExerciseId id, {Weekday? day}) =>
      '$exercise/${id.name}${day == null ? '' : '?day=${day.name}'}';

  static String workoutSummaryOf(String workoutId, {bool fromProgress = false}) =>
      '$workoutSummary/$workoutId${fromProgress ? '?from=progress' : ''}';

  /// Ecranele care au nevoie de un plan salvat.
  static bool needsPlan(String path) =>
      tabs.contains(path) ||
      path == progressRecords ||
      path == comparator ||
      path == photoCapture ||
      path == workout ||
      path == moveDay ||
      path == extraWorkout ||
      path == profileCalendar ||
      path == calendarAccess ||
      path.startsWith('/nutrition/') ||
      path.startsWith('$exercise/') ||
      path.startsWith('$workoutSummary/');

  // ── Contul (doar cu server) ───────────────────────────────────────────
  /// ContNou (1/3).
  static const String accountSignUp = '/account/sign-up';

  /// „Acordurile tale” (2/3).
  static const String accountConsents = '/account/consents';

  /// ConfirmaEmail (3/3); cu `?link=expired` după un link de confirmare expirat sau deja folosit.
  static const String accountConfirm = '/account/confirm-email';
  static const String accountConfirmLinkExpired = '$accountConfirm?link=expired';

  /// Autentificare; cu `?link=expired` după un link din email expirat.
  static const String accountSignIn = '/account/sign-in';
  static const String accountSignInLinkExpired = '$accountSignIn?link=expired';

  /// „Parolă nouă”, după linkul de resetare.
  static const String accountNewPassword = '/account/new-password';

  /// „Alt cont pe acest telefon”: datele de pe telefon sunt ale altui cont.
  static const String accountSwitch = '/account/switch';

  static bool isAccount(String path) => path.startsWith('/account/');

  // ── Din Profil (fără bara de taburi; au nevoie de cont) ───────────────
  static const String profileAvatar = '/profile/avatar';
  static const String profilePersonal = '/profile/personal';
  static const String profileConsents = '/profile/consents';

  /// SetariCalendar (doar pe telefon, fără cont).
  static const String profileCalendar = '/profile/calendar';

  /// PermisiuneCalendar, înaintea dialogului sistemului; întoarce `true` la „Continuă”.
  static const String calendarAccess = '/profile/calendar/access';

  /// „Moderare”, din foaia ⓘ a grupului; doar pentru moderatorii locali.
  static const String communityModeration = '/community/moderation';

  /// „Comunitățile tale”, din foaia ⓘ (ComunitatileTale).
  static const String communityCommunities = '/community/communities';

  /// „A doua comunitate”: căutarea localității (ADouaComunitate).
  static const String communitySecond = '/community/second';

  /// Cererea de grup pentru localitatea [siruta] găsită pe A doua comunitate (zona vine ca `extra`).
  static String communitySecondRequest(int siruta) => '$communitySecond/request?siruta=$siruta';

  /// „Șterge contul” din Profil.
  static const String profileDeleteAccount = '/profile/delete-account';

  /// „Exportă datele mele” din Profil › Confidențialitate.
  static const String profileExport = '/profile/export';

  /// „Surse de date” din Profil › Confidențialitate (și fără cont).
  static const String profileDataSources = '/profile/data-sources';

  /// „Ai două planuri” din Profil › Datele de antrenament (AduPlanul).
  static const String profileTwoPlans = '/profile/two-plans';

  static bool needsAccount(String path) =>
      path == profileAvatar ||
      path == profilePersonal ||
      path == profileConsents ||
      path == profileDeleteAccount ||
      path == profileExport ||
      path == profileTwoPlans;

  /// Temporar: galeria de componente.
  static const String gallery = '/gallery';

  static String capture(PhotoAngle angle) => '$photosCapture?angle=${angle.name}';

  static String sessionCapture(PhotoAngle angle) => '$photoCapture?angle=${angle.name}';
}

/// Ruta de pornire: Azi dacă există un plan salvat, altfel Bun venit. Testele o pot schimba.
final initialLocationProvider = Provider<String>(
  (ref) => ref.read(savedPlanProvider) == null ? AppRoutes.welcome : AppRoutes.today,
);

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.read(initialLocationProvider),
    // Fără plan salvat, taburile n-au ce arăta: începe onboarding-ul.
    redirect: (context, state) {
      final path = state.uri.path;
      if (ref.read(savedPlanProvider) == null && AppRoutes.needsPlan(path)) return AppRoutes.welcome;
      // Fără server nu există conturi (ecranele lor n-ar avea ce face).
      if (AppRoutes.isAccount(path) && ref.read(accountRepositoryProvider) == null) return AppRoutes.welcome;
      // Ecranele contului din Profil, fără cont (ex. după deconectare): Profil.
      if (AppRoutes.needsAccount(path) && ref.read(accountUserProvider).value == null) return AppRoutes.profile;
      // Datele a două conturi nu se amestecă: până la o alegere, rămâne ecranul de alegere.
      final conflict = ref.read(accountBindingProvider) == AccountBinding.conflict;
      if (conflict && path != AppRoutes.accountSwitch) return AppRoutes.accountSwitch;
      if (!conflict && path == AppRoutes.accountSwitch) return AppRoutes.today;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.goal, builder: (context, state) => const GoalScreen()),
      GoRoute(path: AppRoutes.photos, builder: (context, state) => const PhotosScreen()),
      GoRoute(
        path: AppRoutes.photosCapture,
        builder: (context, state) => BodyPhotoCaptureScreen(startAngle: _angleParam(state)),
      ),
      GoRoute(path: AppRoutes.scan, builder: (context, state) => const ScanScreen()),
      GoRoute(path: AppRoutes.equipment, builder: (context, state) => const EquipmentScreen()),
      GoRoute(path: AppRoutes.strength, builder: (context, state) => const StrengthScreen()),
      GoRoute(path: AppRoutes.days, builder: (context, state) => const DaysScreen()),
      GoRoute(path: AppRoutes.onboardingPlan, builder: (context, state) => const PlanScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TabShell(shell: shell),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [GoRoute(path: AppRoutes.tabs[tab.index], builder: (context, state) => _tabScreen(tab))],
            ),
        ],
      ),
      GoRoute(
        path: AppRoutes.workout,
        // Fără sesiune în ziua cerută sau fără antrenament deschis: Azi.
        redirect: (context, state) {
          final plan = ref.read(savedWeeklyPlanProvider);
          if (plan == null) return null;
          final launch = WorkoutLaunch.resolve(
            plan: plan,
            history: ref.read(workoutHistoryProvider),
            now: ref.read(clockProvider)(),
            day: _dayParam(state),
            extra: _extraParam(state) ? ref.read(pendingExtraWorkoutProvider) : null,
          );
          return launch is NoWorkout ? AppRoutes.today : null;
        },
        builder: (context, state) => WorkoutScreen(
          day: _dayParam(state),
          extra: _extraParam(state),
          start: int.tryParse(state.uri.queryParameters['start'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.moveDay,
        // Fără zi validă (link vechi): Azi. Ecranul însuși revine la Azi dacă ziua nu se mai poate muta.
        redirect: (context, state) => _dateParam(state) == null ? AppRoutes.today : null,
        builder: (context, state) => MoveDayScreen(plannedOn: _dateParam(state)!),
      ),
      GoRoute(path: AppRoutes.nutritionData, builder: (context, state) => const NutritionDataScreen()),
      GoRoute(
        path: AppRoutes.nutritionGoal,
        redirect: (context, state) => ref.read(nutritionDraftProvider) == null ? AppRoutes.nutritionData : null,
        builder: (context, state) => const NutritionGoalScreen(),
      ),
      GoRoute(
        path: AppRoutes.nutritionJournal,
        // Nutriția oprită nu se vede nicăieri, nici printr-un link vechi.
        redirect: (context, state) => ref.read(nutritionEnabledProvider) ? null : AppRoutes.today,
        builder: (context, state) => NutritionJournalScreen(day: _dateParam(state)),
      ),
      GoRoute(
        path: AppRoutes.nutritionAdd,
        redirect: (context, state) => ref.read(nutritionEnabledProvider) ? null : AppRoutes.today,
        builder: (context, state) => AddFoodScreen(
          day: _dateParam(state),
          meal: Meal.values.asNameMap()[state.uri.queryParameters['meal']],
          fromJournal: state.uri.queryParameters['from'] == 'journal',
        ),
      ),
      GoRoute(path: AppRoutes.extraWorkout, builder: (context, state) => const ExtraWorkoutScreen()),
      GoRoute(path: AppRoutes.profileCalendar, builder: (context, state) => const CalendarSettingsScreen()),
      GoRoute(path: AppRoutes.calendarAccess, builder: (context, state) => const CalendarPermissionScreen()),
      GoRoute(path: AppRoutes.communityModeration, builder: (context, state) => const ModerationScreen()),
      GoRoute(path: AppRoutes.communityCommunities, builder: (context, state) => const CommunitiesScreen()),
      GoRoute(path: AppRoutes.communitySecond, builder: (context, state) => const SecondCommunityScreen()),
      GoRoute(
        path: '${AppRoutes.communitySecond}/request',
        // Fără zonă (link vechi, repornire): înapoi la căutare.
        redirect: (context, state) =>
            state.extra is CommunityZone && int.tryParse(state.uri.queryParameters['siruta'] ?? '') != null
            ? null
            : AppRoutes.communitySecond,
        builder: (context, state) => GroupRequestView(
          zone: state.extra! as CommunityZone,
          localitySiruta: int.parse(state.uri.queryParameters['siruta']!),
        ),
      ),
      GoRoute(
        path: '${AppRoutes.exercise}/:id',
        // Un exercițiu necunoscut (link vechi) duce la Azi.
        redirect: (context, state) => _exerciseId(state) == null ? AppRoutes.today : null,
        builder: (context, state) => ExerciseScreen(exercise: _exerciseId(state)!, day: _dayParam(state)),
      ),
      GoRoute(
        path: '${AppRoutes.workoutSummary}/:id',
        // Un antrenament necunoscut sau încă deschis n-are rezumat: Azi.
        redirect: (context, state) {
          final log = ref.read(workoutHistoryProvider).byId(state.pathParameters['id']!);
          return log == null || log.isOpen ? AppRoutes.today : null;
        },
        builder: (context, state) => WorkoutSummaryScreen(
          workoutId: state.pathParameters['id']!,
          fromProgress: state.uri.queryParameters['from'] == 'progress',
        ),
      ),
      GoRoute(
        path: AppRoutes.progressRecords,
        builder: (context, state) => TrackWhenVisible(
          event: (_) => TelemetryEvent.progressOpened(section: ProgressSection.records),
          child: const RecordsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.comparator,
        builder: (context, state) => TrackWhenVisible(
          event: (_) => TelemetryEvent.progressOpened(section: ProgressSection.comparator),
          child: const ComparatorScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.photoCapture,
        builder: (context, state) =>
            BodyPhotoCaptureScreen(startAngle: _angleParam(state), purpose: CapturePurpose.session),
      ),
      GoRoute(path: AppRoutes.accountSignUp, builder: (context, state) => const SignUpScreen()),
      GoRoute(
        path: AppRoutes.accountConsents,
        // Acordurile vin după un formular complet (ex. nu după repornirea aplicației).
        redirect: (context, state) => ref.read(signUpDraftProvider).isValid ? null : AppRoutes.accountSignUp,
        builder: (context, state) => const ConsentsScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountConfirm,
        redirect: (context, state) =>
            ref.read(signUpDraftProvider).email.trim().isEmpty && ref.read(pendingConfirmationProvider) == null
            ? AppRoutes.accountSignIn
            : null,
        builder: (context, state) => ConfirmEmailScreen(linkFailed: state.uri.queryParameters['link'] == 'expired'),
      ),
      GoRoute(
        path: AppRoutes.accountSignIn,
        builder: (context, state) => SignInScreen(linkExpired: state.uri.queryParameters['link'] == 'expired'),
      ),
      GoRoute(path: AppRoutes.accountNewPassword, builder: (context, state) => const NewPasswordScreen()),
      GoRoute(path: AppRoutes.accountSwitch, builder: (context, state) => const AccountSwitchScreen()),
      GoRoute(path: AppRoutes.profileAvatar, builder: (context, state) => const AvatarScreen()),
      GoRoute(path: AppRoutes.profilePersonal, builder: (context, state) => const PersonalDataScreen()),
      GoRoute(path: AppRoutes.profileConsents, builder: (context, state) => const ConsentsScreen(manage: true)),
      GoRoute(path: AppRoutes.profileDeleteAccount, builder: (context, state) => const DeleteAccountScreen()),
      GoRoute(path: AppRoutes.profileExport, builder: (context, state) => const ExportDataScreen()),
      GoRoute(path: AppRoutes.profileDataSources, builder: (context, state) => const DataSourcesScreen()),
      GoRoute(path: AppRoutes.profileTwoPlans, builder: (context, state) => const TwoPlansScreen()),
      GoRoute(path: AppRoutes.gallery, builder: (context, state) => const ComponentGalleryScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Weekday? _dayParam(GoRouterState state) => Weekday.values.asNameMap()[state.uri.queryParameters['day']];

bool _extraParam(GoRouterState state) => state.uri.queryParameters['extra'] == '1';

/// `?day=2026-12-18` din MutaZi.
DateTime? _dateParam(GoRouterState state) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(state.uri.queryParameters['day'] ?? '');
  if (match == null) return null;
  final date = DateTime(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
  return date.month == int.parse(match[2]!) ? date : null;
}

/// `?angle=` din captura pozelor; implicit față.
PhotoAngle _angleParam(GoRouterState state) =>
    PhotoAngle.values.asNameMap()[state.uri.queryParameters['angle']] ?? PhotoAngle.front;

ExerciseId? _exerciseId(GoRouterState state) => ExerciseId.values.asNameMap()[state.pathParameters['id']];

Widget _tabScreen(AppTab tab) => switch (tab) {
  AppTab.today => const TodayScreen(),
  AppTab.plan => const PlanScreen(mode: PlanScreenMode.tab),
  AppTab.progress => TrackWhenVisible(
    event: (_) => TelemetryEvent.progressOpened(section: ProgressSection.overview),
    child: const ProgressScreen(),
  ),
  AppTab.community => TrackWhenVisible(
    event: (ref) =>
        TelemetryEvent.communityOpened(hasGroup: ref.read(communityZoneProvider).value?.groups.isNotEmpty ?? false),
    child: const CommunityScreen(),
  ),
  AppTab.profile => const ProfileScreen(),
};
