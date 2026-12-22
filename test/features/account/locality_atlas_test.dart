import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/domain/locality_atlas.dart';

import '../../support/fake_locality_atlas.dart';

void main() {
  group('LocalityAtlasFormat', () {
    test('citește județele, comunele și localitățile', () {
      const text =
          '# comentariu\n'
          'C\t12\tCluj\n'
          'U\t57706\t12\tc\tFlorești\n'
          'L\t57715\t57706\t46.7475\t23.4908\tFlorești\n'
          'L\t57724\t57706\t46.7500\t23.4500\tLuna de Sus\n';
      final points = LocalityAtlasFormat.parse(text);
      expect(points, hasLength(2));
      final village = points[1].locality;
      expect(village.siruta, 57724);
      expect(village.name, 'Luna de Sus');
      expect(village.uatName, 'Florești');
      expect(village.uatKind, UatKind.commune);
      expect(village.countyName, 'Cluj');
      expect(village.isSeat, isFalse);
      expect(points[0].locality.isSeat, isTrue);
      expect(points[1].latitude, 46.75);
      expect(points[1].longitude, 23.45);
    });

    test('un rând pe care nu-l înțelege oprește citirea', () {
      expect(() => LocalityAtlasFormat.parse('X\tceva\n'), throwsFormatException);
      expect(
        () => LocalityAtlasFormat.parse('C\t12\tCluj\nU\t1\t12\tz\tX\n'),
        throwsFormatException,
        reason: 'felul comunei e m, o sau c',
      );
      expect(
        () => LocalityAtlasFormat.parse('C\t12\tCluj\nL\t1\t999\t46\t23\tX\n'),
        throwsFormatException,
        reason: 'localitatea trimite la o comună care nu există',
      );
      expect(
        () => LocalityAtlasFormat.parse('C\t12\tCluj\nU\t1\t12\tc\tX\nL\t2\t1\tnord\t23\tY\n'),
        throwsFormatException,
        reason: 'coordonatele sunt numere',
      );
    });

    test('fișierul din aplicație: 13 753 de localități, toate în România', () {
      final points = LocalityAtlasFormat.parse(File('assets/data/localities.tsv').readAsStringSync());
      expect(points, hasLength(13753));
      expect(points.map((p) => p.locality.siruta).toSet(), hasLength(13753), reason: 'fiecare cod o dată');
      for (final p in points) {
        expect(p.latitude, inInclusiveRange(43.5, 48.4), reason: '${p.locality.siruta}');
        expect(p.longitude, inInclusiveRange(20.2, 29.8), reason: '${p.locality.siruta}');
      }
      final cluj = points.firstWhere((p) => p.locality.siruta == 54984).locality;
      expect((cluj.name, cluj.uatKind, cluj.countyName), ('Cluj-Napoca', UatKind.municipality, 'Cluj'));
      // Pielești (Argeș) are în Wikidata două puncte (și al unui sat din Dolj): se ia cel de lângă Cotmeana.
      final pielesti = points.firstWhere((p) => p.locality.siruta == 16070);
      final cotmeana = points.firstWhere((p) => p.locality.siruta == 15992);
      expect(NearestLocalities.distanceKm(cotmeana.latitude, cotmeana.longitude, pielesti), lessThan(10));
      // Cele două sate fără coordonate în Wikidata se aleg doar prin căutare.
      expect(points.where((p) => p.locality.siruta == 29840 || p.locality.siruta == 67210), isEmpty);
    });
  });

  group('NearestLocalities', () {
    test('cele mai apropiate, în ordine, cel mult câte sunt cerute', () {
      final nearby = NearestLocalities.find(FakeLocalityAtlas.cluj, 46.7712, 23.6236);
      expect(nearby, hasLength(NearestLocalities.count));
      expect(nearby.first.name, 'Cluj-Napoca');
      expect(nearby.map((l) => l.name), isNot(contains('Turda')), reason: 'Turda e la peste 20 km');
      expect(NearestLocalities.find(FakeLocalityAtlas.cluj, 46.7712, 23.6236, count: 2), hasLength(2));
      expect(NearestLocalities.find(const [], 46.7712, 23.6236), isEmpty);
    });

    test('distanța: Cluj-Napoca – Florești, vreo 6 km', () {
      final floresti = FakeLocalityAtlas.cluj.firstWhere((p) => p.locality.name == 'Florești');
      expect(NearestLocalities.distanceKm(46.7800, 23.5594, floresti), closeTo(6.35, 0.1));
    });

    test('în fișierul întreg: lângă Florești, primul e Florești', () {
      final points = LocalityAtlasFormat.parse(File('assets/data/localities.tsv').readAsStringSync());
      expect(NearestLocalities.find(points, 46.7470, 23.4900).first.siruta, 57715);
    });

    test('în București se propun toate cele 6 sectoare, în ordine (Wikidata nu le deosebește)', () {
      final points = LocalityAtlasFormat.parse(File('assets/data/localities.tsv').readAsStringSync());
      final nearby = NearestLocalities.find(points, 44.4200, 26.1500);
      expect(nearby.map((l) => l.name), [
        'Sectorul 1',
        'Sectorul 2',
        'Sectorul 3',
        'Sectorul 4',
        'Sectorul 5',
        'Sectorul 6',
      ]);
    });
  });
}
