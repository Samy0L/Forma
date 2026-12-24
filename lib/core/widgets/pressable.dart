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
/// - Zona de atingere are cel puțin 44×44 ([MinTouchTarget]).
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
      child: Semantics(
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
class MinTouchTarget extends SingleChildRenderObjectWidget {
  const MinTouchTarget({
    super.key,
    this.minSize = const Size.square(AppSizes.minTouchTarget),
    required super.child,
  });

  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderMinTouchTarget(minSize);

  @override
  void updateRenderObject(BuildContext context, RenderMinTouchTarget renderObject) {
    renderObject.minSize = minSize;
  }
}

/// Render object pentru [MinTouchTarget].
class RenderMinTouchTarget extends RenderShiftedBox {
  RenderMinTouchTarget(this._minSize, [RenderBox? child]) : super(child);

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
    return Rect.fromCenter(
      center: center,
      width: math.max(size.width, minSize.width),
      height: math.max(size.height, minSize.height),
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
