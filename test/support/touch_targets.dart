import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show DebugCreator, TickerMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';

/// Elementul e într-un strat ascuns: o pagină acoperită de alta (Overlay) sau o filă inactivă.
/// Amândouă au `TickerMode` oprit; zonele lor nu se văd și nu se pot atinge.
bool _hidden(RenderObject box) {
  final creator = box.debugCreator;
  if (creator is! DebugCreator) return false;
  var hidden = false;
  creator.element.visitAncestorElements((e) {
    final w = e.widget;
    if (w is TickerMode && !w.enabled) hidden = true;
    return !hidden;
  });
  return hidden;
}

bool _isAncestor(RenderObject ancestor, RenderObject node) {
  for (RenderObject? r = node.parent; r != null; r = r.parent) {
    if (identical(r, ancestor)) return true;
  }
  return false;
}

/// Verifică zonele de atingere vizibile acum (în [list], derulabilă, și în restul ecranului):
/// minim 48×48 (44 pe o latură pe care zona e cerută explicit „cât locul din layout”, ex. coloanele
/// calendarului pe ecranele înguste), atingerea ajunge la element la marginile zonei și în centru,
/// iar două zone care nu sunt una în alta nu se suprapun.
/// [within] limitează verificarea la un strat (ex. o foaie modală, care acoperă ecranul de sub ea).
///
/// [belowMinimum]: creatori (ex. `DayToggle`) care pot rămâne sub 44 pe o latură „cât locul din
/// layout”, pe ecranele unde nu au loc (excepții știute, în TODO).
void checkTouchTargets(
  WidgetTester tester,
  Finder list,
  Set<RenderMinTouchTarget> seen, {
  Finder? within,
  Set<String> belowMinimum = const {},
}) {
  final listBox = tester.renderObject<RenderBox>(list);
  final root = within == null ? null : tester.renderObject(within);
  final listRect = listBox.localToGlobal(Offset.zero) & listBox.size;
  final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  final zones = <(RenderMinTouchTarget, Rect)>[];
  // `allRenderObjects` întoarce același obiect pentru fiecare element care îl conține.
  for (final box in tester.allRenderObjects.whereType<RenderMinTouchTarget>().toSet()) {
    if (!box.attached || !box.hasSize) continue;
    if (root != null && !_isAncestor(root, box)) continue;
    if (_hidden(box)) continue;
    final local = box.touchRect;
    final zone = Rect.fromPoints(
      box.localToGlobal(local.topLeft),
      box.localToGlobal(local.bottomRight),
    );
    final bounds = _isAncestor(listBox, box) ? listRect : screen;
    // Doar zonele vizibile întregi (restul se verifică după derulare).
    if (bounds.intersect(zone) != zone) continue;
    final name = box.debugCreator.toString().split('←').take(4).join('←');
    final exempt = belowMinimum.any(name.contains);
    final minWidth = box.zone.width == 0 ? (exempt ? 0 : AppSizes.minTouchTarget) : AppSizes.touchZone;
    final minHeight = box.zone.height == 0 ? (exempt ? 0 : AppSizes.minTouchTarget) : AppSizes.touchZone;
    expect(zone.width, greaterThanOrEqualTo(minWidth - 0.01), reason: name);
    expect(zone.height, greaterThanOrEqualTo(minHeight - 0.01), reason: name);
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
