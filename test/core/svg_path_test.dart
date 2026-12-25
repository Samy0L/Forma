import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/widgets/icons/app_icons.dart';
import 'package:forma/core/widgets/icons/svg_path.dart';

void main() {
  group('parseSvgPath', () {
    test('comenzi absolute și relative (M, h, l)', () {
      final bounds = parseSvgPath('M5 12h14M13 6l6 6-6 6').getBounds();
      expect(bounds.left, 5);
      expect(bounds.right, 19);
      expect(bounds.top, 6);
      expect(bounds.bottom, 18);
    });

    test('H și V absolute, cu Z care închide subpath-ul', () {
      final bounds = parseSvgPath('M4 11l8-7 8 7v9H4z').getBounds();
      expect(bounds, const Rect.fromLTRB(4, 4, 20, 20));
    });

    test('arc relativ cu flag-uri lipite („a4 4 0 0 1 8 0”)', () {
      // Partea de sus a lacătului: arc de jumătate de cerc, raza 4, între x=8 și x=16.
      final bounds = parseSvgPath('M8 11V8a4 4 0 0 1 8 0v3').getBounds();
      expect(bounds.left, closeTo(8, 0.01));
      expect(bounds.right, closeTo(16, 0.01));
      expect(bounds.top, closeTo(4, 0.05));
      expect(bounds.bottom, closeTo(11, 0.01));
    });

    test('flag-uri urmate direct de minus („a5 5 0 0 1-10 0”)', () {
      expect(
        () => parseSvgPath('M12 3c2 3 5 5 5 9a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-5 1-8z'),
        returnsNormally,
      );
    });

    test('Q și S folosesc punctele de control corecte', () {
      // Vârful curbei pătratice simetrice e la jumătatea distanței până la punctul de control.
      final q = parseSvgPath('M0 0Q10 20 20 0').computeMetrics().single;
      final apex = q.getTangentForOffset(q.length / 2)!.position;
      expect(apex.dx, closeTo(10, 0.05));
      expect(apex.dy, closeTo(10, 0.05));
      final s = parseSvgPath('M4 18c4 0 6-3 8-6s4-6 8-6').getBounds();
      expect(s, const Rect.fromLTRB(4, 6, 20, 18));
    });

    test('date invalide aruncă FormatException', () {
      expect(() => parseSvgPath('12 12'), throwsFormatException);
      expect(() => parseSvgPath('M0 0A1 1 0 2 1 4 4'), throwsFormatException);
    });
  });

  test('IconRotated rotește ca transform="rotate(deg cx cy)" din SVG', () {
    // Un pătrat 2×2 centrat în (5, 5), rotit cu 45° în jurul centrului: un romb cu diagonala 2√2.
    final p = Path();
    const IconRotated(45, 5, 5, IconRect(4, 4, 2, 2)).addTo(p);
    final b = p.getBounds();
    const half = 1.41421356;
    expect(b.left, closeTo(5 - half, 1e-6));
    expect(b.right, closeTo(5 + half, 1e-6));
    expect(b.top, closeTo(5 - half, 1e-6));
    expect(b.bottom, closeTo(5 + half, 1e-6));
    // -45° în jurul altui punct mută centrul formei ca în SVG: (6, 4) în jurul (4, 4) ajunge la (4+√2, 4-√2).
    final q = Path();
    const IconRotated(-45, 4, 4, IconCircle(6, 4, 0.5)).addTo(q);
    final c = q.getBounds().center;
    expect(c.dx, closeTo(4 + half, 1e-6));
    expect(c.dy, closeTo(4 - half, 1e-6));
  });

  test('toate iconițele din AppIcons se pot desena', () {
    const icons = [
      AppIcons.arrowRight, AppIcons.chevronLeft, AppIcons.chevronRight, AppIcons.chevronDown,
      AppIcons.chevronsHorizontal, AppIcons.close, AppIcons.check, AppIcons.plus, AppIcons.refresh,
      AppIcons.bookmark, AppIcons.swap, AppIcons.play, AppIcons.pause, AppIcons.loop, AppIcons.more,
      AppIcons.info, AppIcons.alert, AppIcons.lock, AppIcons.shield, AppIcons.bell, AppIcons.mapPin,
      AppIcons.flame, AppIcons.cooldown, AppIcons.trendingUp, AppIcons.volume, AppIcons.camera,
      AppIcons.flash, AppIcons.image, AppIcons.compare, AppIcons.home, AppIcons.calendar, AppIcons.calendarMove, AppIcons.skip, AppIcons.star,
      AppIcons.message, AppIcons.user,
      // Aparatele: test/core/equipment_icons_test.dart (față de design/iconita/aparate/*.svg).
    ];
    for (final icon in icons) {
      final b = icon.path.getBounds();
      expect(b.isEmpty, isFalse);
      expect(b.left, greaterThanOrEqualTo(-0.5));
      expect(b.top, greaterThanOrEqualTo(-0.5));
      expect(b.right, lessThanOrEqualTo(icon.viewBox + 0.5));
      expect(b.bottom, lessThanOrEqualTo(icon.viewBox + 0.5));
    }
  });
}
