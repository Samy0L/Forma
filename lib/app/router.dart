import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/gallery/presentation/component_gallery_screen.dart';
import '../features/onboarding/domain/onboarding_answers.dart';
import '../features/onboarding/presentation/body_photo_capture_screen.dart';
import '../features/onboarding/presentation/days_screen.dart';
import '../features/onboarding/presentation/equipment_screen.dart';
import '../features/onboarding/presentation/goal_screen.dart';
import '../features/onboarding/presentation/photos_screen.dart';
import '../features/onboarding/presentation/scan_screen.dart';
import '../features/onboarding/presentation/strength_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/plan/presentation/plan_screen.dart';
import '../features/plan/presentation/today_placeholder_screen.dart';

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
  static const String plan = '/plan';

  /// Temporar până la Etapa 3.
  static const String today = '/today';

  /// Temporar: galeria de componente.
  static const String gallery = '/gallery';

  static String capture(PhotoAngle angle) => '$photosCapture?angle=${angle.name}';
}

/// Ruta de pornire. Testele o schimbă (ex. galeria).
final initialLocationProvider = Provider<String>((ref) => AppRoutes.welcome);

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.read(initialLocationProvider),
    routes: [
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.goal, builder: (context, state) => const GoalScreen()),
      GoRoute(path: AppRoutes.photos, builder: (context, state) => const PhotosScreen()),
      GoRoute(
        path: AppRoutes.photosCapture,
        builder: (context, state) => BodyPhotoCaptureScreen(
          startAngle: PhotoAngle.values.asNameMap()[state.uri.queryParameters['angle']] ?? PhotoAngle.front,
        ),
      ),
      GoRoute(path: AppRoutes.scan, builder: (context, state) => const ScanScreen()),
      GoRoute(path: AppRoutes.equipment, builder: (context, state) => const EquipmentScreen()),
      GoRoute(path: AppRoutes.strength, builder: (context, state) => const StrengthScreen()),
      GoRoute(path: AppRoutes.days, builder: (context, state) => const DaysScreen()),
      GoRoute(path: AppRoutes.plan, builder: (context, state) => const PlanScreen()),
      GoRoute(path: AppRoutes.today, builder: (context, state) => const TodayPlaceholderScreen()),
      GoRoute(path: AppRoutes.gallery, builder: (context, state) => const ComponentGalleryScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
