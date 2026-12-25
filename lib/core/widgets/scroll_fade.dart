import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Umbra de la marginea de jos a unei zone care se derulează (foile de acord, DESIGN-ajustari-2.md):
/// un gradient de [height] din fundal transparent în fundal opac, cât timp mai e text dedesubt.
/// Când textul încape sau s-a ajuns la capăt, umbra dispare. Nu primește atingeri și nu se citește.
class BottomScrollFade extends StatefulWidget {
  const BottomScrollFade({super.key, required this.child, this.height = 16});

  /// Zona care se derulează (ex. `SingleChildScrollView`).
  final Widget child;
  final double height;

  @override
  State<BottomScrollFade> createState() => _BottomScrollFadeState();
}

class _BottomScrollFadeState extends State<BottomScrollFade> {
  bool _more = false;

  bool _update(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return false;
    final more = metrics.extentAfter > 0.5;
    if (more != _more) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bg = context.palette.background;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => n.depth == 0 && _update(n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => n.depth == 0 && _update(n.metrics),
        child: Stack(
          children: [
            widget.child,
            if (_more)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                height: widget.height,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      key: const Key('bottom-scroll-fade'),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [bg.withValues(alpha: 0), bg],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
