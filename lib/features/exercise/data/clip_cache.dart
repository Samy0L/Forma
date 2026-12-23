import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../catalog/domain/exercise_key.dart';
import '../../plan/domain/exercise.dart';
import '../domain/clip_eviction.dart';

/// Clipul unui exercițiu, pe telefon.
abstract interface class ClipRepository {
  /// Fișierul clipului cu [revision]: din cache sau descărcat acum. `null` fără internet, dacă
  /// clipul nu există pe server sau nu respectă limitele.
  Future<File?> clip(ExerciseId id, int revision);
}

/// Clipurile descărcate la nevoie (când se deschide exercițiul), pe orice rețea, ținute în
/// `<cache>/exercise_clips/`. Revizia face parte din nume (`plank_r2.mp4`), deci un clip înlocuit pe
/// server se descarcă din nou, iar revizia veche se șterge. Peste [maxCacheBytes] se șterg clipurile
/// folosite cel mai demult.
class ClipCache implements ClipRepository {
  ClipCache({
    required this.directory,
    required this.urlFor,
    HttpClient Function()? httpClient,
    this.maxClipBytes = defaultMaxClipBytes,
    this.maxCacheBytes = ClipEviction.maxCacheBytes,
    this.timeout = const Duration(seconds: 30),
    DateTime Function()? now,
  }) : _httpClient = httpClient ?? HttpClient.new,
       _now = now ?? DateTime.now;

  /// 2 MB, ca limita bucket-ului.
  static const int defaultMaxClipBytes = 2 * 1024 * 1024;

  final Directory directory;

  /// Adresa publică a clipului (cu revizia, ca să nu vină o copie veche din CDN).
  final Uri Function(String file, int revision) urlFor;
  final int maxClipBytes;
  final int maxCacheBytes;
  final Duration timeout;
  final HttpClient Function() _httpClient;
  final DateTime Function() _now;

  final Map<String, Future<File?>> _inFlight = {};

  static String fileName(ExerciseId id, int revision) => '${ExerciseKey.of(id)}_r$revision.mp4';

  @override
  Future<File?> clip(ExerciseId id, int revision) {
    final name = fileName(id, revision);
    // Callback-ul nu întoarce viitorul scos: `whenComplete` l-ar aștepta și nu s-ar mai termina.
    return _inFlight[name] ??= _load(id, revision, name).whenComplete(() {
      _inFlight.remove(name);
    });
  }

  Future<File?> _load(ExerciseId id, int revision, String name) async {
    final file = File(_path(name));
    try {
      if (await file.exists()) {
        await file.setLastModified(_now());
        return file;
      }
      await directory.create(recursive: true);
      if (!await _download(urlFor(ExerciseKey.clipFile(id), revision), file)) return null;
      await file.setLastModified(_now());
      await _forgetOtherRevisions(id, keep: name);
      await _evict(keep: name);
      return file;
    } on Object catch (error) {
      debugPrint('Forma: clipul $name nu s-a putut descărca ($error)');
      return null;
    }
  }

  /// Scrie în `<nume>.part`, apoi redenumește: în cache e fie clipul întreg, fie nimic.
  Future<bool> _download(Uri url, File target) async {
    final part = File('${target.path}.part');
    final client = _httpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(url).timeout(timeout);
      final response = await request.close().timeout(timeout);
      final type = response.headers.contentType?.mimeType;
      if (response.statusCode != HttpStatus.ok || type != 'video/mp4' || response.contentLength > maxClipBytes) {
        await response.drain<void>();
        debugPrint('Forma: clipul ${target.path} refuzat (${response.statusCode}, $type, ${response.contentLength} B)');
        return false;
      }
      final sink = part.openWrite();
      var bytes = 0;
      var tooLarge = false;
      try {
        await for (final chunk in response.timeout(timeout)) {
          bytes += chunk.length;
          if (bytes > maxClipBytes) {
            tooLarge = true;
            break;
          }
          sink.add(chunk);
        }
      } finally {
        await sink.close();
      }
      if (tooLarge || bytes == 0) {
        await part.delete();
        return false;
      }
      await part.rename(target.path);
      return true;
    } finally {
      client.close(force: true);
      if (await part.exists()) await part.delete();
    }
  }

  Future<void> _forgetOtherRevisions(ExerciseId id, {required String keep}) async {
    final prefix = '${ExerciseKey.of(id)}_r';
    await for (final entity in directory.list()) {
      final name = entity.uri.pathSegments.last;
      if (entity is File && name.startsWith(prefix) && name.endsWith('.mp4') && name != keep) {
        await entity.delete();
      }
    }
  }

  Future<void> _evict({required String keep}) async {
    final entries = <ClipCacheEntry>[];
    await for (final entity in directory.list()) {
      if (entity is! File || !entity.path.endsWith('.mp4')) continue;
      final stat = await entity.stat();
      entries.add(ClipCacheEntry(entity.uri.pathSegments.last, stat.size, stat.modified));
    }
    for (final name in ClipEviction.toDelete(entries, maxBytes: maxCacheBytes, keep: keep)) {
      await File(_path(name)).delete();
    }
  }

  String _path(String name) => '${directory.path}${Platform.pathSeparator}$name';
}

/// În memorie (teste): clipurile date, pe exercițiu; [requests] arată ce s-a cerut.
class InMemoryClipRepository implements ClipRepository {
  InMemoryClipRepository([Map<ExerciseId, File>? clips]) : clips = clips ?? {};

  final Map<ExerciseId, File> clips;
  final List<(ExerciseId, int)> requests = [];

  @override
  Future<File?> clip(ExerciseId id, int revision) async {
    requests.add((id, revision));
    return clips[id];
  }
}
