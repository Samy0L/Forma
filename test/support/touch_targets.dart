import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/widgets/widgets.dart';

bool _isAncestor(RenderObject ancestor, RenderObject node) {
  for (RenderObject? r = node.parent; r != null; r = r.parent) {
    if (identical(r, ancestor)) return true;
  }
  return false;
}

/// Verifică zonele de atingere vizibile acum (în [list], derulabilă, și în restul ecranului):
/// minim 44×44, atingerea ajunge la element la
/// marginile zonei și în centru, iar două zone care nu sunt una în alta nu se suprapun.
/// [within] limitează verificarea la un strat (ex. o foaie modală, care acoperă ecranul de sub ea).
void checkTouchTargets(WidgetTester tester, Finder list, Set<RenderMinTouchTarget> seen, {Finder? within}) {
  final listBox = tester.renderObject<RenderBox>(list);
  final root = within == null ? null : tester.renderObject(within);
  final listRect = listBox.localToGlobal(Offset.zero) & listBox.size;
  final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  final zones = <(RenderMinTouchTarget, Rect)>[];
  // `allRenderObjects` întoarce același obiect pentru fiecare element care îl conține.
  for (final box in tester.allRenderObjects.whereType<RenderMinTouchTarget>().toSet()) {
    if (!box.attached || !box.hasSize) continue;
    if (root != null && !_isAncestor(root, box)) continue;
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
