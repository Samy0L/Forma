import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/widgets/icons/app_icons.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/presentation/onboarding_l10n.dart';

/// Rândurile din tabelul din design/iconita/aparate/README.md: (fișier, id din catalog).
List<(String, String)> _readmeRows() {
  final readme = File('design/iconita/aparate/README.md').readAsStringSync();
  final row = RegExp(r'^\| `([a-z0-9_]+\.svg)` \| `([A-Za-z]+)` \|', multiLine: true);
  return [for (final m in row.allMatches(readme)) (m[1]!, m[2]!)];
}

double _n(String v) => double.parse(v);

/// Formele dintr-un SVG din design, cu aceleași clase ca în AppIcons.
List<IconShape> _shapes(String svg) {
  final shapes = <IconShape>[];
  for (final m in RegExp(r'<(path|circle|rect)([^>]*)/>').allMatches(svg)) {
    final a = {for (final x in RegExp(r'([a-z-]+)="([^"]*)"').allMatches(m[2]!)) x[1]!: x[2]!};
    IconShape s = switch (m[1]) {
      'path' => IconPath(a['d']!),
      'circle' => IconCircle(_n(a['cx']!), _n(a['cy']!), _n(a['r']!)),
      _ => IconRect(_n(a['x']!), _n(a['y']!), _n(a['width']!), _n(a['height']!), _n(a['rx'] ?? '0')),
    };
    final t = a['transform'];
    if (t != null) {
      final r = RegExp(r'^rotate\(([-\d.]+) ([-\d.]+) ([-\d.]+)\)$').firstMatch(t);
      expect(r, isNotNull, reason: 'transform necunoscut: $t');
      s = IconRotated(_n(r![1]!), _n(r[2]!), _n(r[3]!), s);
    }
    final width = a['stroke-width'];
    if (width != null) s = IconStroke(_n(width), s);
    shapes.add(s);
  }
  return shapes;
}

/// Amprenta unui path: chenarul și lungimea fiecărui contur, în ordine.
List<double> _fingerprint(Path p) {
  final b = p.getBounds();
  return [b.left, b.top, b.right, b.bottom, for (final m in p.computeMetrics()) m.length];
}

void main() {
  final dir = Directory('design/iconita/aparate');
  final table = _readmeRows();
  final rows = {for (final (file, id) in table) file: id};

  test('README-ul leagă fiecare SVG de un singur id din catalog, și invers', () {
    final files = dir.listSync().map((f) => f.uri.pathSegments.last).where((f) => f.endsWith('.svg')).toSet();
    expect(files, hasLength(24));
    expect(rows.keys.toSet(), files);
    expect(rows.values.toSet(), {for (final t in EquipmentType.values) EnumName(t).name});
    expect(table, hasLength(24), reason: 'un fișier apare de două ori în tabel');
    expect(rows.values.toSet(), hasLength(rows.length), reason: 'un id apare la două fișiere');
  });

  test('id-urile din README sunt cele din equipment_recognition.json', () {
    final json = File('supabase/functions/_shared/equipment_recognition.json').readAsStringSync();
    final ids = RegExp(r'"id": "([A-Za-z]+)"').allMatches(json).map((m) => m[1]).toSet();
    expect(rows.values.toSet(), ids);
  });

  for (final MapEntry(key: file, value: id) in rows.entries) {
    test('$id desenează exact $file', () {
      final type = EquipmentType.values.byName(id);
      final svg = File('${dir.path}/$file').readAsStringSync();
      expect(svg, contains('viewBox="0 0 32 32"'));
      expect(svg, contains('stroke-width="1.8"'));
      final icon = type.icon;
      expect(icon.viewBox, 32);
      expect(icon.strokeWidth, 1.8);
      expect(icon.filled, isFalse);
      expect(icon.shapes, hasLength(_shapes(svg).length));
      final expected = Path();
      for (final s in _shapes(svg)) {
        s.addTo(expected);
      }
      // Grosimile puse pe o singură formă (perna băncii pentru abdomene).
      List<double> widths(List<IconShape> shapes) => [for (final s in shapes) s is IconStroke ? s.width : 1.8];
      expect(widths(icon.shapes), widths(_shapes(svg)));
      final got = _fingerprint(icon.path), want = _fingerprint(expected);
      expect(got, hasLength(want.length));
      for (var i = 0; i < want.length; i++) {
        expect(got[i], closeTo(want[i], 1e-3), reason: '$file, valoarea $i');
      }
      final b = icon.path.getBounds();
      expect(b.left >= 0 && b.top >= 0 && b.right <= 32 && b.bottom <= 32, isTrue, reason: '$b');
    });
  }

  test('o formă cu grosimea ei se desenează separat, restul împreună', () {
    expect([for (final (_, w) in AppIcons.sitUpBench.strokes) w], [1.8, 3.6]);
    expect(AppIcons.treadmill.strokes.single.$2, 1.8);
  });

  test('fiecare tip are iconița lui (niciuna nu se repetă)', () {
    final icons = [for (final t in EquipmentType.values) t.icon];
    expect(icons.toSet(), hasLength(EquipmentType.values.length));
    final prints = {for (final i in icons) _fingerprint(i.path).map((v) => v.toStringAsFixed(2)).join(',')};
    expect(prints, hasLength(EquipmentType.values.length));
  });

  test('familiile pentru „Nu sunt sigur” rămân cele de dinainte de iconițele pe tip', () {
    expect(EquipmentType.chestPressMachine.similar, [EquipmentType.chestPressMachine, EquipmentType.shoulderPressMachine]);
    expect(EquipmentType.seatedRowMachine.similar, [
      EquipmentType.latPulldownMachine,
      EquipmentType.seatedRowMachine,
      EquipmentType.cableStation,
    ]);
    expect(EquipmentType.legCurlMachine.similar, [
      EquipmentType.legPressMachine,
      EquipmentType.legExtensionMachine,
      EquipmentType.legCurlMachine,
    ]);
    expect(EquipmentType.flatBench.similar, [
      EquipmentType.adjustableBench,
      EquipmentType.flatBench,
      EquipmentType.benchPressStation,
    ]);
    expect(EquipmentType.dumbbells.similar, [EquipmentType.dumbbells, EquipmentType.adjustableDumbbells]);
    expect(EquipmentType.ezBar.similar, [EquipmentType.barbell, EquipmentType.ezBar]);
    for (final t in [
      EquipmentType.powerRack,
      EquipmentType.wallCable,
      EquipmentType.romanChair,
      EquipmentType.benchLegAttachment,
      EquipmentType.abWheel,
      EquipmentType.resistanceBands,
      EquipmentType.exerciseBike,
      EquipmentType.treadmill,
      EquipmentType.sitUpBench,
    ]) {
      expect(t.similar, [t]);
    }
    // Fiecare tip e în familia lui.
    for (final t in EquipmentType.values) {
      expect(t.similar, contains(t));
    }
  });
}
