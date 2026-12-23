import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/exercise/data/clip_cache.dart';
import 'package:forma/features/exercise/domain/clip_eviction.dart';
import 'package:forma/features/plan/domain/exercise.dart';

/// Un server HTTP local, doar pentru test: întoarce [body] cu tipul și starea date.
class _ClipServer {
  late final HttpServer _server;
  final List<String> paths = [];
  int status = HttpStatus.ok;
  String type = 'video/mp4';
  bool chunked = false;
  Uint8List body = Uint8List.fromList(List.filled(1000, 7));

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      paths.add(request.uri.toString());
      final response = request.response
        ..statusCode = status
        ..headers.contentType = ContentType.parse(type);
      if (!chunked) response.contentLength = body.length;
      response.add(body);
      await response.close();
    });
  }

  Uri url(String file, int revision) => Uri.parse('http://127.0.0.1:${_server.port}/clips/$file?v=$revision');

  Future<void> stop() => _server.close(force: true);
}

void main() {
  group('ClipEviction', () {
    final t0 = DateTime(2026, 12, 23, 10);
    ClipCacheEntry entry(String name, int mb, int minutes) =>
        ClipCacheEntry(name, mb * 1024 * 1024, t0.add(Duration(minutes: minutes)));

    test('sub limită nu se șterge nimic', () {
      expect(ClipEviction.toDelete([entry('a', 60, 0), entry('b', 40, 1)]), isEmpty);
    });

    test('peste 100 MB pleacă întâi cele folosite cel mai demult, până intră sub limită', () {
      final entries = [entry('nou', 50, 30), entry('vechi', 40, 0), entry('mijloc', 30, 10)];
      expect(ClipEviction.toDelete(entries), ['vechi']);
      expect(ClipEviction.toDelete(entries, maxBytes: 60 * 1024 * 1024), ['vechi', 'mijloc']);
    });

    test('clipul tocmai descărcat nu se șterge, chiar dacă e cel mai vechi', () {
      final entries = [entry('acum', 60, 0), entry('altul', 60, 5)];
      expect(ClipEviction.toDelete(entries, keep: 'acum'), ['altul']);
    });
  });

  group('ClipCache', () {
    late Directory dir;
    late _ClipServer server;
    late ClipCache cache;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('forma_clips');
      server = _ClipServer();
      await server.start();
      cache = ClipCache(directory: Directory('${dir.path}/exercise_clips'), urlFor: server.url, maxClipBytes: 4000);
    });

    tearDown(() async {
      await server.stop();
      await dir.delete(recursive: true);
    });

    List<String> files() =>
        [for (final f in Directory('${dir.path}/exercise_clips').listSync()) f.uri.pathSegments.last]..sort();

    test('se descarcă o dată, cu numele exercițiului și revizia; a doua oară vine din cache', () async {
      final file = await cache.clip(ExerciseId.dumbbellShoulderPress, 2);
      expect(file!.readAsBytesSync(), server.body);
      expect(server.paths, ['/clips/dumbbell_shoulder_press.mp4?v=2']);
      expect(files(), ['dumbbell_shoulder_press_r2.mp4']);
      expect(await cache.clip(ExerciseId.dumbbellShoulderPress, 2), isNotNull);
      expect(server.paths, hasLength(1));
    });

    test('două cereri deodată fac o singură descărcare', () async {
      final both = await Future.wait([cache.clip(ExerciseId.plank, 1), cache.clip(ExerciseId.plank, 1)]);
      expect(both.every((f) => f != null), isTrue);
      expect(server.paths, hasLength(1));
    });

    test('o revizie nouă se descarcă din nou, iar cea veche se șterge', () async {
      await cache.clip(ExerciseId.plank, 1);
      await cache.clip(ExerciseId.legPress, 1);
      await cache.clip(ExerciseId.plank, 2);
      expect(files(), ['leg_press_r1.mp4', 'plank_r2.mp4']);
    });

    test('refuzat: altă stare decât 200, alt tip decât MP4, mai mare decât limita', () async {
      server.status = HttpStatus.notFound;
      expect(await cache.clip(ExerciseId.plank, 1), isNull);
      server
        ..status = HttpStatus.ok
        ..type = 'text/html';
      expect(await cache.clip(ExerciseId.plank, 1), isNull);
      server
        ..type = 'video/mp4'
        ..body = Uint8List(5000);
      expect(await cache.clip(ExerciseId.plank, 1), isNull, reason: 'lungimea anunțată e peste limită');
      server.chunked = true;
      expect(await cache.clip(ExerciseId.plank, 1), isNull, reason: 'fără lungime anunțată, oprit la limită');
      expect(files(), isEmpty, reason: 'nimic pe jumătate în cache');
    });

    test('fără internet: null, fără fișiere rămase', () async {
      final offline = ClipCache(
        directory: Directory('${dir.path}/exercise_clips'),
        // Un port pe care nu ascultă nimeni.
        urlFor: (file, revision) => Uri.parse('http://127.0.0.1:9/$file'),
      );
      expect(await offline.clip(ExerciseId.plank, 1), isNull);
      expect(files(), isEmpty);
    });

    test('peste limita cache-ului se șterge clipul folosit cel mai demult', () async {
      var minute = 0;
      final small = ClipCache(
        directory: Directory('${dir.path}/exercise_clips'),
        urlFor: server.url,
        maxCacheBytes: 2500,
        now: () => DateTime(2026, 12, 23, 10, minute++),
      );
      await small.clip(ExerciseId.plank, 1);
      await small.clip(ExerciseId.legPress, 1);
      // Folosit din nou: devine cel mai recent.
      await small.clip(ExerciseId.plank, 1);
      await small.clip(ExerciseId.gobletSquat, 1);
      expect(files(), ['goblet_squat_r1.mp4', 'plank_r1.mp4']);
    });
  });
}
