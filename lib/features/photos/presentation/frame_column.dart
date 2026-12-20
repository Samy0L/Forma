import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Coloană în care cadrul pozelor (copilul [frameIndex]) primește înălțimea care rămâne din
/// [height] după ceilalți copii, între [minFrame] și [maxFrame]. Așa butonul de jos rămâne pe
/// ecran și când un text trece pe două rânduri (ecran îngust, text mărit). Dacă nici cu
/// [minFrame] nu încape, coloana e mai înaltă decât [height] și ecranul se derulează.
///
/// Toți copiii primesc lățimea coloanei; cadrul își află înălțimea cu `LayoutBuilder`.
class FrameColumn extends MultiChildRenderObjectWidget {
  const FrameColumn({
    super.key,
    required this.height,
    required this.frameIndex,
    required this.minFrame,
    required this.maxFrame,
    required super.children,
  }) : assert(minFrame <= maxFrame, 'minFrame > maxFrame');

  final double height;
  final int frameIndex;
  final double minFrame;
  final double maxFrame;

  @override
  RenderFrameColumn createRenderObject(BuildContext context) => RenderFrameColumn(
    height: height,
    frameIndex: frameIndex,
    minFrame: minFrame,
    maxFrame: maxFrame,
  );

  @override
  void updateRenderObject(BuildContext context, RenderFrameColumn renderObject) {
    renderObject
      ..height = height
      ..frameIndex = frameIndex
      ..minFrame = minFrame
      ..maxFrame = maxFrame;
  }
}

class FrameColumnParentData extends ContainerBoxParentData<RenderBox> {}

class RenderFrameColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, FrameColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, FrameColumnParentData> {
  RenderFrameColumn({
    required this._height,
    required this._frameIndex,
    required this._minFrame,
    required this._maxFrame,
  });

  double _height;
  double get height => _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  int _frameIndex;
  int get frameIndex => _frameIndex;
  set frameIndex(int value) {
    if (value == _frameIndex) return;
    _frameIndex = value;
    markNeedsLayout();
  }

  double _minFrame;
  double get minFrame => _minFrame;
  set minFrame(double value) {
    if (value == _minFrame) return;
    _minFrame = value;
    markNeedsLayout();
  }

  double _maxFrame;
  double get maxFrame => _maxFrame;
  set maxFrame(double value) {
    if (value == _maxFrame) return;
    _maxFrame = value;
    markNeedsLayout();
  }

  /// Înălțimea dată cadrului la ultimul layout (pentru teste).
  double frameHeight = 0;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! FrameColumnParentData) child.parentData = FrameColumnParentData();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final rows = BoxConstraints.tightFor(width: width);
    RenderBox? frame;
    var others = 0.0;
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child), index++) {
      if (index == frameIndex) {
        frame = child;
        continue;
      }
      child.layout(rows, parentUsesSize: true);
      others += child.size.height;
    }
    frameHeight = frame == null ? 0 : (height - others).clamp(minFrame, maxFrame).toDouble();
    frame?.layout(BoxConstraints.tightFor(width: width, height: frameHeight), parentUsesSize: true);

    var y = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      (child.parentData! as FrameColumnParentData).offset = Offset(0, y);
      y += child.size.height;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    // Fiecare copil are nodul lui, ca într-o listă: textele nu se lipesc de eticheta pozei.
    config.explicitChildNodes = true;
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
