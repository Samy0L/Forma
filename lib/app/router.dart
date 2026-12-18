import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/gallery/presentation/component_gallery_screen.dart';

/// Rutele aplicației (DESIGN.md §3). Deocamdată există doar galeria temporară.
abstract final class AppRoutes {
  /// Temporar: galeria de componente.
  static const String gallery = '/gallery';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.gallery,
    routes: [
      GoRoute(
        path: AppRoutes.gallery,
        builder: (context, state) => const ComponentGalleryScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
