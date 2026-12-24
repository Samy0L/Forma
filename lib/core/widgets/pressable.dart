import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Construiește conținutul unui [Pressable] în funcție de starea apăsată.
typedef PressableWidgetBuilder = Widget Function(BuildContext context, bool pressed);

/// Efectul pe care îl aplică [Pressable] singur cât timp elementul e apăsat.
enum PressFeedback {
  /// Niciunul: elementul își schimbă singur fundalul prin [Pressable.builder]
  /// (rânduri, carduri, butoane deschise → `palette.pressedFill`) sau nu are nevoie (switch).
  none,

  /// Opacitate [AppOpacity.pressed]: butoane cu fundal plin, chip-uri selectate, linkuri.
  fade,

  /// Opacitate [AppOpacity.pressed] și scalare [AppMotion.pressScale]: butonul primar.
  /// Cu animații reduse, scalarea nu se aplică.
  fadeScale,
}

/// Vibrațiile aplicației (`HapticFeedback` din Flutter, fără pachete în plus).
abstract final class AppHaptics {
  /// Vibrație ușoară: „Am terminat seria”, bifarea unei serii.
  static Future<void> light() => HapticFeedback.lightImpact();
}

/// Zonă apăsabilă fără efecte Material (fără ripple, umbre sau hover).
///
/// - Dezactivată când nu are nici [onTap], nici [onLongPress]: opacitate [AppOpacity.disabled]
///   și anunțată ca dezactivată de cititorul de ecran.
/// - Apăsată: efectul din [feedback] sau, cu [Pressable.builder], cel ales de element.
///   Starea apăsată rămâne vizibilă cel puțin [AppMotion.press].
/// - Ocupă în layout cel puțin 44×44, iar zona de atingere și dreptunghiul citit de TalkBack /
///   VoiceOver au cel puțin 48×48 ([MinTouchTarget], [TouchZoneScope]).
/// - Expune rolul de buton și starea (selectat / bifat / comutat) în `Semantics`.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required Widget this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.selected,
    this.checked,
    this.toggled,
    this.inMutuallyExclusiveGroup = false,
    this.isButton = true,
    this.excludeChildSemantics = false,
    this.dimWhenDisabled = true,
    this.feedback = PressFeedback.fade,
    this.haptic = false,
    this.touchZone = const Size.square(AppSizes.touchZone),
    this.touchZoneAlignment = Alignment.center,
  }) : builder = null;

  /// Pentru elementele care își schimbă fundalul când sunt apăsate.
  const Pressable.builder({
    super.key,
    required PressableWidgetBuilder this.builder,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.selected,
    this.checked,
    this.toggled,
    this.inMutuallyExclusiveGroup = false,
    this.isButton = true,
    this.excludeChildSemantics = false,
    this.dimWhenDisabled = true,
    this.feedback = PressFeedback.none,
    this.haptic = false,
    this.touchZone = const Size.square(AppSizes.touchZone),
    this.touchZoneAlignment = Alignment.center,
  }) : child = null;

  final Widget? child;
  final PressableWidgetBuilder? builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Etichetă accesibilă; obligatorie pentru butoanele doar cu iconiță.
  final String? semanticLabel;

  /// Pentru taburi, segmente, chip-uri.
  final bool? selected;

  /// Pentru opțiuni radio (`role="radio"`).
  final bool? checked;

  /// Pentru butoane comutatoare (`aria-pressed`, switch).
  final bool? toggled;

  final bool inMutuallyExclusiveGroup;
  final bool isButton;

  /// Când [semanticLabel] descrie complet butonul (ex. butoane cu iconiță).
  final bool excludeChildSemantics;

  final bool dimWhenDisabled;
  final PressFeedback feedback;

  /// Vibrație ușoară la atingere ([AppHaptics.light]).
  final bool haptic;

  /// Zona de atingere și dreptunghiul de accesibilitate (vezi [MinTouchTarget.zone]).
  final Size touchZone;

  /// Unde crește zona față de element (vezi [MinTouchTarget.zoneAlignment]).
  final Alignment touchZoneAlignment;

  bool get enabled => onTap != null || onLongPress != null;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  /// Degetul e pe element.
  bool _down = false;

  /// Starea apăsată e afișată.
  bool _shown = false;

  /// Ține starea apăsată vizibilă cel puțin [AppMotion.press].
  Timer? _hold;

  void _handleTapDown(TapDownDetails _) {
    _down = true;
    _hold?.cancel();
    _hold = Timer(AppMotion.press, () {
      _hold = null;
      if (!_down) _setShown(false);
    });
    _setShown(true);
  }

  void _handleTapEnd() {
    _down = false;
    if (_hold == null) _setShown(false);
  }

  void _handleTap() {
    if (widget.haptic) AppHaptics.light();
    widget.onTap?.call();
  }

  void _setShown(bool value) {
    if (mounted && _shown != value) setState(() => _shown = value);
  }

  @override
  void didUpdateWidget(Pressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null && _shown) {
      _hold?.cancel();
      _hold = null;
      _down = false;
      _shown = false;
    }
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final tappable = widget.onTap != null;
    final pressed = tappable && (_shown || PressablePreview.isPressed(context));

    // Arborele rămâne același oricare ar fi [feedback] (un chip își schimbă efectul
    // când e selectat), ca să nu se recreeze copiii.
    final feedback = widget.feedback;
    final duration = AppMotion.of(context, AppMotion.press);
    final scale = feedback == PressFeedback.fadeScale &&
            pressed &&
            !MediaQuery.disableAnimationsOf(context)
        ? AppMotion.pressScale
        : 1.0;
    Widget content = AnimatedScale(
      scale: scale,
      duration: duration,
      child: AnimatedOpacity(
        opacity: feedback != PressFeedback.none && pressed ? AppOpacity.pressed : 1,
        duration: duration,
        child: widget.builder?.call(context, pressed) ?? widget.child!,
      ),
    );
    content = Opacity(
      opacity: !enabled && widget.dimWhenDisabled ? AppOpacity.disabled : 1,
      child: content,
    );
    // MinTouchTarget e cel mai din afară: orice render box de deasupra lui cu aceeași
    // mărime ar respinge atingerile din zona extinsă înainte să ajungă la el.
    return MinTouchTarget(
      zone: widget.touchZone,
      zoneAlignment: widget.touchZoneAlignment,
      child: _ZoneSemantics(
        zone: widget.touchZone,
        container: true,
        button: widget.isButton,
        enabled: enabled,
        selected: widget.selected,
        checked: widget.checked,
        toggled: widget.toggled,
        inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup ? true : null,
        label: widget.semanticLabel,
        excludeSemantics: widget.excludeChildSemantics,
        // Fără copii în arborele de accesibilitate, acțiunile GestureDetector-ului dispar odată cu ei:
        // le dăm direct, ca dublul tap din TalkBack / VoiceOver să le găsească.
        onTap: widget.excludeChildSemantics && tappable ? _handleTap : null,
        onLongPress: widget.excludeChildSemantics ? widget.onLongPress : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: tappable ? _handleTapDown : null,
          onTapUp: tappable ? (_) => _handleTapEnd() : null,
          onTapCancel: tappable ? _handleTapEnd : null,
          onTap: tappable ? _handleTap : null,
          onLongPress: widget.onLongPress,
          child: content,
        ),
      ),
    );
  }
}

/// Afișează descendenții [Pressable] ca apăsați. Doar pentru galerie și teste.
class PressablePreview extends InheritedWidget {
  const PressablePreview({super.key, this.pressed = true, required super.child});

  final bool pressed;

  static bool isPressed(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PressablePreview>()?.pressed ?? false;

  @override
  bool updateShouldNotify(PressablePreview oldWidget) => pressed != oldWidget.pressed;
}

/// Zona de atingere de cel puțin [minSize] (44×44) în jurul copilului.
///
/// Când constrângerile o permit, zona ocupă loc în layout: copilul păstrează mărimea
/// vizuală și e centrat într-o cutie invizibilă de minim 44 (ca `MaterialTapTargetSize.padded`).
/// Astfel nicio zonă nu e tăiată de părinte și zonele vecine nu se suprapun.
/// Când părintele impune o mărime mai mică (ex. 7 zile într-un rând îngust), zona se
/// extinde peste margini, centrată pe copil.
///
/// Zona de atingere are cel puțin [zone] (48×48), centrată pe copil. Partea care trece de locul din
/// layout ajunge la element prin [TouchZoneScope], de la rădăcina aplicației, ca să nu fie respinsă
/// de părinți; spațiul din jur rămâne neschimbat pe ecran.
class MinTouchTarget extends SingleChildRenderObjectWidget {
  const MinTouchTarget({
    super.key,
    this.minSize = const Size.square(AppSizes.minTouchTarget),
    this.zone = const Size.square(AppSizes.touchZone),
    this.zoneAlignment = Alignment.center,
    required super.child,
  });

  final Size minSize;

  /// Unde stă elementul în zona lui, când zona e mai mare: implicit la mijloc (zona crește la fel
  /// în toate părțile). Ex. `Alignment.centerRight`: zona crește doar spre stânga, ca lângă un
  /// vecin apăsabil din dreapta.
  final Alignment zoneAlignment;

  /// Zona de atingere minimă. O latură de 0 înseamnă „cât locul din layout” (ex. coloanele
  /// calendarului pe ecranele înguste, care nu au loc de 48).
  final Size zone;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderMinTouchTarget(minSize, zone)..zoneAlignment = zoneAlignment;

  @override
  void updateRenderObject(BuildContext context, RenderMinTouchTarget renderObject) {
    renderObject
      ..minSize = minSize
      ..zone = zone
      ..zoneAlignment = zoneAlignment;
  }
}

/// Render object pentru [MinTouchTarget].
class RenderMinTouchTarget extends RenderShiftedBox {
  RenderMinTouchTarget(this._minSize, [this._zone = const Size.square(AppSizes.touchZone), RenderBox? child])
    : super(child);

  /// Zonele atașate acum, pentru [RenderTouchZoneScope].
  static final Set<RenderMinTouchTarget> _attached = {};

  Size get zone => _zone;
  Size _zone;
  set zone(Size value) {
    if (_zone == value) return;
    _zone = value;
    markNeedsSemanticsUpdate();
  }

  Alignment get zoneAlignment => _zoneAlignment;
  Alignment _zoneAlignment = Alignment.center;
  set zoneAlignment(Alignment value) {
    if (_zoneAlignment == value) return;
    _zoneAlignment = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _attached.add(this);
  }

  @override
  void detach() {
    _attached.remove(this);
    super.detach();
  }

  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    if (_minSize == value) return;
    _minSize = value;
    markNeedsLayout();
  }

  /// Zona de atingere, în coordonatele acestui box.
  Rect get touchRect {
    final child = this.child;
    final center = child == null
        ? size.center(Offset.zero)
        : (child.parentData! as BoxParentData).offset + child.size.center(Offset.zero);
    // O latură de 0 în [zone]: exact locul din layout, chiar sub 44 (elemente puse unul lângă altul
    // de părinte, ca zilele dintr-un rând îngust), ca zonele să nu se suprapună.
    final width = zone.width == 0 ? size.width : math.max(size.width, math.max(minSize.width, zone.width));
    final height = zone.height == 0 ? size.height : math.max(size.height, math.max(minSize.height, zone.height));
    return Rect.fromCenter(
      center: center.translate(
        -zoneAlignment.x * math.max(0, width - size.width) / 2,
        -zoneAlignment.y * math.max(0, height - size.height) / 2,
      ),
      width: width,
      height: height,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(super.computeMinIntrinsicWidth(height), minSize.width);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(super.computeMaxIntrinsicWidth(height), minSize.width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), minSize.height);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), minSize.height);

  Size _sizeFor(Size childSize, BoxConstraints constraints) => constraints.constrain(
    Size(math.max(childSize.width, minSize.width), math.max(childSize.height, minSize.height)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(minSize);
    return _sizeFor(child.getDryLayout(constraints), constraints);
  }

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) {
    final child = this.child;
    if (child == null) return null;
    final childBaseline = child.getDryBaseline(constraints, baseline);
    if (childBaseline == null) return null;
    final childSize = child.getDryLayout(constraints);
    final size = _sizeFor(childSize, constraints);
    return childBaseline + (size.height - childSize.height) / 2;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(minSize);
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = _sizeFor(child.size, constraints);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    final childOffset = (child.parentData! as BoxParentData).offset;
    final onChild = (childOffset & child.size).contains(position);
    if (onChild) return super.hitTest(result, position: position);
    if (!touchRect.contains(position)) return false;
    // În afara copilului, dar în zona de atingere: atingerea ajunge în centrul lui.
    final center = child.size.center(Offset.zero);
    final hit = result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (BoxHitTestResult result, Offset position) => child.hitTest(result, position: center),
    );
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}

/// Nodul de accesibilitate al unui [Pressable], cu dreptunghiul cel puțin cât zona de atingere
/// (48×48, centrat), chiar dacă partea vizibilă e mai mică.
class _ZoneSemantics extends Semantics {
  _ZoneSemantics({
    required this.zone,
    super.container,
    super.button,
    super.enabled,
    super.selected,
    super.checked,
    super.toggled,
    super.inMutuallyExclusiveGroup,
    super.label,
    super.excludeSemantics,
    super.onTap,
    super.onLongPress,
    super.child,
  });

  final Size zone;

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) => _RenderZoneSemantics(
    zone,
    container: container,
    explicitChildNodes: explicitChildNodes,
    excludeSemantics: excludeSemantics,
    blockUserActions: blockUserActions,
    properties: properties,
    localeForSubtree: localeForSubtree,
    textDirection: properties.textDirection ?? Directionality.maybeOf(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderSemanticsAnnotations renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderZoneSemantics).zone = zone;
  }
}

class _RenderZoneSemantics extends RenderSemanticsAnnotations {
  _RenderZoneSemantics(
    this._zone, {
    super.container,
    super.explicitChildNodes,
    super.excludeSemantics,
    super.blockUserActions,
    required super.properties,
    super.localeForSubtree,
    super.textDirection,
  });

  Size _zone;
  set zone(Size value) {
    if (_zone == value) return;
    _zone = value;
    markNeedsSemanticsUpdate();
  }

  /// Exact zona de atingere a [MinTouchTarget]-ului din jur, în coordonatele acestui nod.
  @override
  Rect get semanticBounds {
    final parent = this.parent;
    if (parent is RenderMinTouchTarget && parentData is BoxParentData) {
      return parent.touchRect.shift(-(parentData! as BoxParentData).offset);
    }
    return Rect.fromCenter(
      center: size.center(Offset.zero),
      width: math.max(size.width, _zone.width),
      height: math.max(size.height, _zone.height),
    );
  }
}

/// Duce la elementul apăsabil atingerile din partea zonei lui care trece de locul din layout
/// (vezi [MinTouchTarget]), ca `TouchDelegate` pe Android. Se pune o dată, la rădăcina aplicației.
///
/// O atingere merge la o zonă extinsă doar dacă nu a nimerit direct alt element apăsabil (în afară
/// de unul care îl conține, ex. cardul din jurul unui buton), dacă elementul e vizibil (atingerea
/// în centrul lui ajunge la el) și dacă punctul nu e tăiat de o listă sau de o foaie care îl conține.
/// Restul atingerii (derularea, de exemplu) merge ca înainte.
class TouchZoneScope extends SingleChildRenderObjectWidget {
  const TouchZoneScope({super.key, required super.child});

  @override
  RenderTouchZoneScope createRenderObject(BuildContext context) => RenderTouchZoneScope();
}

/// Render object pentru [TouchZoneScope].
class RenderTouchZoneScope extends RenderProxyBox {
  RenderTouchZoneScope([super.child]);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final target = _extendedTargetAt(position);
    if (target != null) {
      result.addWithPaintTransform(
        transform: target.getTransformTo(this),
        position: position,
        hitTest: (BoxHitTestResult result, Offset local) => target.hitTest(result, position: local),
      );
    }
    return super.hitTest(result, position: position) || target != null;
  }

  bool _contains(RenderObject node) {
    for (RenderObject? r = node.parent; r != null; r = r.parent) {
      if (identical(r, this)) return true;
    }
    return false;
  }

  static bool _isAncestor(RenderObject ancestor, RenderObject node) {
    for (RenderObject? r = node.parent; r != null; r = r.parent) {
      if (identical(r, ancestor)) return true;
    }
    return false;
  }

  /// Punctul e în interiorul fiecărei liste / tăieturi care conține [target].
  bool _insideClips(RenderMinTouchTarget target, Offset position) {
    for (RenderObject? r = target.parent; r != null && !identical(r, this); r = r.parent) {
      final clips = r is RenderAbstractViewport ||
          r is RenderClipRect ||
          r is RenderClipRRect ||
          r is RenderClipRSuperellipse ||
          r is RenderClipPath ||
          r is RenderClipOval;
      if (!clips || r is! RenderBox || !r.hasSize) continue;
      final bounds = MatrixUtils.transformRect(r.getTransformTo(this), Offset.zero & r.size);
      if (!bounds.contains(position)) return false;
    }
    return true;
  }

  RenderMinTouchTarget? _extendedTargetAt(Offset position) {
    final candidates = <(RenderMinTouchTarget, double)>[];
    for (final target in RenderMinTouchTarget._attached) {
      final child = target.child;
      if (!target.hasSize || child == null || !child.hasSize || !_contains(target)) continue;
      final transform = target.getTransformTo(this);
      if (!MatrixUtils.transformRect(transform, target.touchRect).contains(position)) continue;
      final childOffset = (child.parentData! as BoxParentData).offset;
      final visible = MatrixUtils.transformRect(transform, childOffset & child.size);
      final dx = math.max(0.0, math.max(visible.left - position.dx, position.dx - visible.right));
      final dy = math.max(0.0, math.max(visible.top - position.dy, position.dy - visible.bottom));
      candidates.add((target, dx * dx + dy * dy));
    }
    if (candidates.isEmpty) return null;
    final direct = BoxHitTestResult();
    super.hitTest(direct, position: position);
    final hit = direct.path.map((e) => e.target).whereType<RenderMinTouchTarget>().firstOrNull;
    candidates.removeWhere((c) => identical(c.$1, hit) || (hit != null && !_isAncestor(hit, c.$1)));
    candidates.sort((a, b) => a.$2.compareTo(b.$2));
    for (final (target, _) in candidates) {
      if (!_insideClips(target, position)) continue;
      final child = target.child!;
      final center = MatrixUtils.transformPoint(
        target.getTransformTo(this),
        (child.parentData! as BoxParentData).offset + child.size.center(Offset.zero),
      );
      final probe = BoxHitTestResult();
      super.hitTest(probe, position: center);
      if (probe.path.any((e) => identical(e.target, target))) return target;
    }
    return null;
  }
}
