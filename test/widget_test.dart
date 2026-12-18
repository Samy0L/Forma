import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/app.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';

bool _isAncestor(RenderObject ancestor, RenderObject node) {
  for (RenderObject? r = node.parent; r != null; r = r.parent) {
    if (identical(r, ancestor)) return true;
  }
  return false;
}

/// Verifică zonele de atingere vizibile acum: minim 44×44, atingerea ajunge la element la
/// marginile zonei și în centru, iar două zone care nu sunt una în alta nu se suprapun.
void _checkTouchTargets(WidgetTester tester, Finder list, Set<RenderMinTouchTarget> seen) {
  final listBox = tester.renderObject<RenderBox>(list);
  final listRect = listBox.localToGlobal(Offset.zero) & listBox.size;
  final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  final zones = <(RenderMinTouchTarget, Rect)>[];
  // `allRenderObjects` întoarce același obiect pentru fiecare element care îl conține.
  for (final box in tester.allRenderObjects.whereType<RenderMinTouchTarget>().toSet()) {
    if (!box.attached || !box.hasSize) continue;
    final local = box.touchRect;
    final zone = Rect.fromPoints(
      box.localToGlobal(local.topLeft),
      box.localToGlobal(local.bottomRight),
    );
    final bounds = _isAncestor(listBox, box) ? listRect : screen;
    // Doar zonele vizibile întregi (restul se verifică după derulare).
    if (bounds.intersect(zone) != zone) continue;
    final name = box.debugCreator.toString().split('←').take(4).join('←');
    expect(zone.width, greaterThanOrEqualTo(44 - 0.01), reason: name);
    expect(zone.height, greaterThanOrEqualTo(44 - 0.01), reason: name);
    // Mijlocul fiecărei laturi (colțurile pot fi tăiate de un card rotunjit, ca în design).
    for (final point in [
      zone.topCenter + const Offset(0, 0.5),
      zone.bottomCenter - const Offset(0, 0.5),
      zone.centerLeft + const Offset(0.5, 0),
      zone.centerRight - const Offset(0.5, 0),
      zone.center,
    ]) {
      final result = HitTestResult();
      tester.binding.hitTestInView(result, point, tester.view.viewId);
      expect(
        result.path.any((entry) => identical(entry.target, box)),
        isTrue,
        reason:
            'atingerea la $point nu ajunge la $name (zona $zone, mărime ${box.size}); '
            'a ajuns la: ${result.path.take(3).map((e) => e.target.runtimeType).join(', ')}',
      );
    }
    zones.add((box, zone));
    seen.add(box);
  }
  for (var i = 0; i < zones.length; i++) {
    for (var j = i + 1; j < zones.length; j++) {
      final (a, za) = zones[i];
      final (b, zb) = zones[j];
      if (_isAncestor(a, b) || _isAncestor(b, a)) continue;
      final overlap = za.intersect(zb);
      final area = overlap.width > 0 && overlap.height > 0 ? overlap.width * overlap.height : 0.0;
      expect(
        area,
        lessThan(0.5),
        reason: 'zonele se suprapun: ${a.debugCreator} și ${b.debugCreator}',
      );
    }
  }
}

/// Aplicația pornită direct pe galeria de componente.
Widget _galleryApp() => ProviderScope(
  overrides: [initialLocationProvider.overrideWithValue(AppRoutes.gallery)],
  child: const FormaApp(),
);

void main() {
  testWidgets('aplicația pornește în română, pe ecranul de bun venit', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FormaApp()));
    await tester.pump();
    expect(find.text('ȘTII EXACT CE SĂ FACI ÎN SALĂ.'), findsOneWidget);
    expect(find.text('RO · EN'), findsOneWidget);
  });

  testWidgets('galeria de componente se deschide în română', (tester) async {
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    expect(find.text('GALERIE COMPONENTE'), findsOneWidget);
    expect(find.text('Fundal deschis'), findsOneWidget);
  });

  testWidgets('comutatorul RO · EN schimbă limba', (tester) async {
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Schimbă limba'));
    await tester.pump();
    expect(find.text('COMPONENT GALLERY'), findsOneWidget);
    final container = ProviderScope.containerOf(tester.element(find.byType(FormaApp)));
    expect(container.read(localeProvider), AppLocales.en);
  });

  testWidgets('galeria trece pe fundal închis', (tester) async {
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    await tester.tap(find.text('Fundal închis'));
    await tester.pump();
    expect(find.textContaining('derivate din tokenuri'), findsOneWidget);
  });

  testWidgets('galeria se poate derula până la capăt fără erori', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_galleryApp());
    await tester.pump();
    for (var i = 0; i < 40; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('BEFOREAFTERSLIDER'), findsOneWidget);
  });

  testWidgets(
    'în galerie, orice element apăsabil are o zonă de minim 44×44 care primește atingerea, '
    'fără suprapuneri, pe fundal deschis și închis',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_galleryApp());
      await tester.pump();

      final list = find.byType(Scrollable).first;
      for (final dark in [false, true]) {
        if (dark) {
          await tester.drag(list, const Offset(0, 100000));
          await tester.pump();
          await tester.tap(find.text('Fundal închis'));
          await tester.pump(AppMotion.press);
        }
        final seen = <RenderMinTouchTarget>{};
        for (var step = 0; step < 80; step++) {
          _checkTouchTargets(tester, list, seen);
          final position = tester.state<ScrollableState>(list).position;
          final before = position.pixels;
          await tester.drag(list, const Offset(0, -400), kind: PointerDeviceKind.touch);
          await tester.pump(const Duration(milliseconds: 50));
          if (position.pixels == before) break;
        }
        expect(seen.length, greaterThan(80), reason: 'zone verificate (închis: $dark)');
      }
    },
  );
}
