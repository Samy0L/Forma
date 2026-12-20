import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/domain/zone_code.dart';

void main() {
  test('algoritmul standard: exemplul de referință al geohash-ului', () {
    expect(ZoneCode.encode(57.64911, 10.40744, 11), 'u4pruydqqvj');
    expect(ZoneCode.encode(0, 0, 5), 's0000');
    expect(ZoneCode.encode(-90, -180, 5), '00000');
    expect(ZoneCode.encode(90, 180, 5), 'zzzzz');
  });

  test('o poziție din Mărăști devine codul zonei, cu 5 caractere', () {
    final code = ZoneCode.fromPosition(46.7784, 23.6175);
    expect(code.value, 'u82f1');
    expect(code.value.length, ZoneCode.precision);
  });

  test('pozițiile apropiate din aceeași celulă dau același cod (nu se poate afla strada)', () {
    expect(ZoneCode.fromPosition(46.760, 23.600), ZoneCode.fromPosition(46.800, 23.640));
    expect(ZoneCode.fromPosition(46.7784, 23.6175).toString(), 'ZoneCode(u82f1)');
  });

  test('celula are cam 5 km: ~3,4 km est-vest și ~4,9 km nord-sud la latitudinea Clujului', () {
    final b = ZoneCode.parse('u82f1').bounds;
    expect(b.north - b.south, closeTo(0.0439, 0.0001));
    expect(b.east - b.west, closeTo(0.0439, 0.0001));
    final north = ZoneCode.encode(b.north + 0.001, (b.west + b.east) / 2, 5);
    final east = ZoneCode.encode((b.south + b.north) / 2, b.east + 0.001, 5);
    final km = ZoneCode.parse('u82f1');
    expect(km.distanceKmTo(ZoneCode.parse(north)), closeTo(4.9, 0.1));
    expect(km.distanceKmTo(ZoneCode.parse(east)), closeTo(3.35, 0.1));
  });

  test('poziția e în celula codului ei, iar centrul celulei nu e poziția', () {
    const lat = 46.7784, lon = 23.6175;
    final code = ZoneCode.fromPosition(lat, lon);
    final b = code.bounds;
    expect(lat, inInclusiveRange(b.south, b.north));
    expect(lon, inInclusiveRange(b.west, b.east));
    expect(code.center.latitude, isNot(lat));
    expect(ZoneCode.encode(code.center.latitude, code.center.longitude, 5), code.value);
  });

  test('distanța dintre zone: Cluj–București ~325 km, aceeași zonă 0', () {
    final cluj = ZoneCode.parse('u82f1');
    expect(cluj.distanceKmTo(cluj), 0);
    expect(cluj.distanceKmTo(ZoneCode.parse('sxfsc')), closeTo(325, 10));
  });

  test('coordonate nevalide sunt refuzate', () {
    expect(() => ZoneCode.fromPosition(91, 0), throwsArgumentError);
    expect(() => ZoneCode.fromPosition(0, -180.5), throwsArgumentError);
    expect(() => ZoneCode.fromPosition(double.nan, 0), throwsArgumentError);
  });

  test('parse acceptă doar 5 caractere din alfabetul geohash', () {
    expect(ZoneCode.parse('u82f1').value, 'u82f1');
    for (final bad in ['u82f', 'u82f10', 'u82fa', 'U82F1', 'u82fi', '']) {
      expect(() => ZoneCode.parse(bad), throwsFormatException, reason: bad);
    }
  });

  test('egalitatea după valoare', () {
    expect(ZoneCode.parse('u82f1'), ZoneCode.fromPosition(46.7784, 23.6175));
    expect(ZoneCode.parse('u82f1').hashCode, ZoneCode.parse('u82f1').hashCode);
    expect(ZoneCode.parse('u82f1'), isNot(ZoneCode.parse('u82f0')));
  });
}
