import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/backend.dart';
import '../../../core/widgets/widgets.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../plan/domain/exercise.dart';
import '../data/clip_cache.dart';

/// Bucket-ul Storage cu clipurile (citire publică).
const String exerciseClipsBucket = 'exercise-clips';

/// `<cache>/exercise_clips/`; îl dă `AppStorage`. Fără el (teste), nu se descarcă nimic.
final clipDirectoryProvider = Provider<Directory?>((ref) => null);

/// Cu server, clipurile de pe server; fără server, niciun clip (rămân silueta și manechinul).
final clipRepositoryProvider = Provider<ClipRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final directory = ref.watch(clipDirectoryProvider);
  if (client == null || directory == null) return null;
  final bucket = client.storage.from(exerciseClipsBucket);
  return ClipCache(
    directory: directory,
    urlFor: (file, revision) => Uri.parse(bucket.getPublicUrl(file)).replace(queryParameters: {'v': '$revision'}),
  );
});

/// Clipul exercițiului, dacă serverul are unul cu date valide și s-a putut aduce pe telefon.
/// Până atunci (sau fără internet), `null`: playerul arată media din cod.
final exerciseClipProvider = FutureProvider.family<File?, ExerciseId>((ref, id) async {
  final timing = ref.watch(catalogCorrectionsProvider).clips[id];
  final repository = ref.watch(clipRepositoryProvider);
  if (timing == null || repository == null) return null;
  return repository.clip(id, timing.revision);
});

/// Cum se redă un clip; testele îl înlocuiesc (fără redare video în testele de widget).
final clipAnimationFactoryProvider = Provider<ExerciseAnimation Function(File file, ExerciseAnimation fallback)>(
  (ref) =>
      (file, fallback) => VideoClipAnimation(file: file, fallback: fallback),
);
