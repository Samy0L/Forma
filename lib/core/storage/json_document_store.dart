import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Un obiect JSON decodat.
typedef JsonMap = Map<String, Object?>;

/// Transformă datele unui document de la versiunea `n` la `n + 1`.
typedef JsonMigration = JsonMap Function(JsonMap data);

/// Un document nu a putut fi citit. Fișierul stricat a fost mutat în [backup] (dacă s-a putut),
/// iar aplicația pornește ca și cum documentul n-ar exista.
class StoreReadIssue {
  const StoreReadIssue({required this.document, required this.error, required this.backup});

  final String document;
  final Object error;
  final File? backup;

  @override
  String toString() => 'StoreReadIssue($document: $error; copie: ${backup?.path ?? '—'})';
}

/// Conținutul unui document nu are forma așteptată.
class StoreFormatException implements Exception {
  const StoreFormatException(this.message);

  final String message;

  @override
  String toString() => 'StoreFormatException: $message';
}

/// Un document JSON pe disc (`<name>.json`), cu:
///
/// - **versiune de schemă**: fișierul e `{"schemaVersion": n, "data": {...}}`; la citire, datele mai
///   vechi trec prin [migrations] până la [schemaVersion];
/// - **scriere atomică**: se scrie în `<name>.json.tmp`, apoi fișierul temporar se redenumește peste
///   cel vechi, deci pe disc e mereu fie versiunea veche întreagă, fie cea nouă întreagă;
/// - **recuperare**: dacă fișierul nu se poate citi (JSON stricat, formă greșită, versiune
///   necunoscută, date pe care `decode` le respinge), e păstrat ca `<name>.corrupt-<dată>.json`,
///   [onIssue] e anunțat și citirea întoarce `null`, ca la un document inexistent.
///
/// Operațiile pe același document se execută pe rând, în ordinea apelurilor.
class JsonDocumentStore {
  JsonDocumentStore({
    required this.directory,
    required this.name,
    required this.schemaVersion,
    this.migrations = const {},
    this.onIssue,
    DateTime Function()? now,
  }) : assert(schemaVersion >= 1),
       _now = now ?? DateTime.now;

  final Directory directory;
  final String name;

  /// Versiunea pe care o scrie aplicația acum.
  final int schemaVersion;

  /// `migrations[n]` aduce datele de la versiunea `n` la `n + 1`.
  final Map<int, JsonMigration> migrations;

  final void Function(StoreReadIssue issue)? onIssue;
  final DateTime Function() _now;

  Future<void> _tail = Future<void>.value();

  File get file => File('${directory.path}${Platform.pathSeparator}$name.json');

  File get _tempFile => File('${file.path}.tmp');

  /// Citește documentul și îl dă lui [decode]. `null` dacă nu există sau nu s-a putut citi.
  Future<T?> read<T>(T Function(JsonMap data) decode) => _enqueue(() async {
    final file = this.file;
    if (!await file.exists()) return null;
    try {
      final text = await file.readAsString();
      return decode(_unwrap(jsonDecode(text)));
    } on Object catch (error) {
      // JSON stricat, forme greșite (TypeError la conversii), date respinse de `decode`.
      final backup = await _quarantine(file);
      onIssue?.call(StoreReadIssue(document: name, error: error, backup: backup));
      return null;
    }
  });

  /// Scrie [data] atomic, cu versiunea curentă.
  Future<void> write(JsonMap data) => _enqueue(() async {
    // Codificăm înainte să atingem discul: dacă datele nu se pot scrie, fișierul vechi rămâne.
    final text = jsonEncode({'schemaVersion': schemaVersion, 'data': data});
    await directory.create(recursive: true);
    final temp = _tempFile;
    try {
      await temp.writeAsString(text, flush: true);
      await temp.rename(file.path);
    } on Object {
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
  });

  /// Șterge documentul (și un eventual fișier temporar rămas de la o scriere întreruptă).
  Future<void> delete() => _enqueue(() async {
    for (final f in [file, _tempFile]) {
      if (await f.exists()) await f.delete();
    }
  });

  JsonMap _unwrap(Object? decoded) {
    if (decoded is! Map<String, Object?>) {
      throw const StoreFormatException('documentul nu e un obiect JSON');
    }
    final version = decoded['schemaVersion'];
    final data = decoded['data'];
    if (version is! int || version < 1) {
      throw const StoreFormatException('lipsește schemaVersion');
    }
    if (data is! Map<String, Object?>) {
      throw const StoreFormatException('lipsește data');
    }
    if (version > schemaVersion) {
      throw StoreFormatException('versiunea $version e mai nouă decât $schemaVersion');
    }
    var migrated = data;
    for (var v = version; v < schemaVersion; v++) {
      final migration = migrations[v];
      if (migration == null) throw StoreFormatException('lipsește migrarea $v → ${v + 1}');
      migrated = migration(migrated);
    }
    return migrated;
  }

  /// Mută fișierul stricat deoparte, ca să nu fie suprascris la următoarea scriere.
  Future<File?> _quarantine(File file) async {
    final target = await _freeBackupName();
    try {
      return await file.rename(target.path);
    } on FileSystemException {
      try {
        final copy = await file.copy(target.path);
        await file.delete();
        return copy;
      } on FileSystemException {
        return null;
      }
    }
  }

  Future<File> _freeBackupName() async {
    final stamp = _stamp(_now());
    final base = '${directory.path}${Platform.pathSeparator}$name.corrupt-$stamp';
    var candidate = File('$base.json');
    for (var i = 2; await candidate.exists(); i++) {
      candidate = File('$base-$i.json');
    }
    return candidate;
  }

  static String _stamp(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}${two(t.month)}${two(t.day)}-${two(t.hour)}${two(t.minute)}${two(t.second)}';
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
