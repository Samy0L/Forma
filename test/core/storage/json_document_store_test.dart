import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/core/storage/json_read.dart';

void main() {
  late Directory dir;
  final issues = <StoreReadIssue>[];

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('forma_store_');
    issues.clear();
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  JsonDocumentStore store({int version = 1, Map<int, JsonMigration> migrations = const {}}) => JsonDocumentStore(
    directory: dir,
    name: 'doc',
    schemaVersion: version,
    migrations: migrations,
    onIssue: issues.add,
    now: () => DateTime(2026, 12, 18, 14, 5, 9),
  );

  JsonMap identity(JsonMap data) => data;

  List<String> files() => dir.listSync().map((e) => e.uri.pathSegments.last).toList()..sort();

  test('un document inexistent se citește ca null, fără probleme raportate', () async {
    expect(await store().read(identity), isNull);
    expect(issues, isEmpty);
  });

  test('ce se scrie se citește înapoi, într-un plic cu versiunea schemei', () async {
    final s = store(version: 3);
    await s.write({'a': 1, 'b': 'ă ș ț', 'c': [true, null]});
    expect(await s.read(identity), {'a': 1, 'b': 'ă ș ț', 'c': [true, null]});

    final raw = jsonDecode(await s.file.readAsString()) as Map<String, Object?>;
    expect(raw['schemaVersion'], 3);
    expect(raw['data'], {'a': 1, 'b': 'ă ș ț', 'c': [true, null]});
    expect(files(), ['doc.json'], reason: 'fișierul temporar a fost redenumit');
  });

  test('scrierea înlocuiește documentul vechi', () async {
    final s = store();
    await s.write({'n': 1});
    await s.write({'n': 2});
    expect(await s.read(identity), {'n': 2});
    expect(files(), ['doc.json']);
  });

  test('dacă datele nu se pot codifica, documentul vechi rămâne neatins', () async {
    final s = store();
    await s.write({'n': 1});
    await expectLater(s.write({'n': DateTime(2026)}), throwsA(isA<JsonUnsupportedObjectError>()));
    expect(await s.read(identity), {'n': 1});
    expect(files(), ['doc.json']);
  });

  test('un fișier temporar rămas de la o scriere întreruptă nu încurcă', () async {
    final s = store();
    await s.write({'n': 1});
    await File('${s.file.path}.tmp').writeAsString('{"schemaVersion": 1, "da');
    expect(await s.read(identity), {'n': 1});
    await s.write({'n': 2});
    expect(await s.read(identity), {'n': 2});
    expect(files(), ['doc.json']);
  });

  test('scrierile pornite una după alta se aplică în ordine', () async {
    final s = store();
    await Future.wait([for (var i = 0; i < 20; i++) s.write({'n': i})]);
    expect(await s.read(identity), {'n': 19});
  });

  group('fișier stricat', () {
    Future<void> expectQuarantined(String content, {JsonDocumentStore? using}) async {
      final s = using ?? store();
      await dir.create(recursive: true);
      await s.file.writeAsString(content);

      expect(await s.read(identity), isNull);
      expect(issues, hasLength(1));
      expect(files(), ['doc.corrupt-20261218-140509.json']);
      expect(await issues.single.backup!.readAsString(), content, reason: 'copia păstrează conținutul exact');

      // Aplicația pornește curat și poate scrie din nou.
      await s.write({'n': 1});
      expect(await s.read(identity), {'n': 1});
    }

    test('JSON invalid', () => expectQuarantined('{"schemaVersion": 1, "data": {'));

    test('JSON valid, dar fără plic', () => expectQuarantined('[1, 2, 3]'));

    test('fără schemaVersion', () => expectQuarantined('{"data": {}}'));

    test('date care nu sunt un obiect', () => expectQuarantined('{"schemaVersion": 1, "data": "x"}'));

    test('versiune mai nouă decât aplicația', () => expectQuarantined('{"schemaVersion": 2, "data": {}}'));

    test('date respinse la decodare', () async {
      final s = store();
      await s.write({'name': 7});
      expect(await s.read((data) => data.string('name')), isNull);
      expect(issues.single.error, isA<StoreFormatException>());
      expect(files(), ['doc.corrupt-20261218-140509.json']);
    });

    test('a doua copie în aceeași secundă primește alt nume', () async {
      final s = store();
      for (final content in ['x', 'y']) {
        await s.file.writeAsString(content);
        expect(await s.read(identity), isNull);
      }
      expect(files(), ['doc.corrupt-20261218-140509-2.json', 'doc.corrupt-20261218-140509.json']);
    });
  });

  group('migrări', () {
    test('datele vechi trec prin migrări, în ordine, până la versiunea curentă', () async {
      await store().write({'kg': 20});
      final s = store(
        version: 3,
        migrations: {
          1: (data) => {...data, 'unit': 'kg'},
          2: (data) => {'weight': '${data['kg']} ${data['unit']}'},
        },
      );
      expect(await s.read(identity), {'weight': '20 kg'});
      expect(issues, isEmpty);
    });

    test('fără migrarea necesară, documentul e tratat ca stricat', () async {
      await store().write({'kg': 20});
      final s = store(version: 3, migrations: {1: (data) => data});
      expect(await s.read(identity), isNull);
      expect(issues.single.error.toString(), contains('2 → 3'));
      expect(files(), ['doc.corrupt-20261218-140509.json']);
    });
  });

  test('delete șterge documentul și fișierul temporar', () async {
    final s = store();
    await s.write({'n': 1});
    await File('${s.file.path}.tmp').writeAsString('x');
    await s.delete();
    expect(files(), isEmpty);
    expect(await s.read(identity), isNull);
  });

  group('citire strictă', () {
    test('tipuri, enum-uri și date', () {
      final json = <String, Object?>{'s': 'a', 'i': 2, 'd': 2, 'b': true, 'day': '2026-02-28', 'e': 'b'};
      expect(json.string('s'), 'a');
      expect(json.number('d'), 2.0);
      expect(json.date('day'), DateTime(2026, 2, 28));
      expect(json.enumValue('e', _Letter.values), _Letter.b);
      expect(() => json.integer('s'), throwsA(isA<StoreFormatException>()));
      expect(() => json.string('lipsă'), throwsA(isA<StoreFormatException>()));
      expect(() => parseEnum(_Letter.values, 'z'), throwsA(isA<StoreFormatException>()));
      expect(() => parseDate('2026-02-30'), throwsA(isA<StoreFormatException>()));
      expect(formatDate(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('numele enum-urilor se scriu în ordinea din enum', () {
      expect(enumNames({_Letter.c, _Letter.a}), ['a', 'c']);
    });
  });
}

enum _Letter { a, b, c }
