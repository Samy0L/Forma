import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'dashed_box.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Declanșatorul (Scanare): inel 76 de 4 px `onDark` cu disc de 60.
/// [busy]: discul se estompează cât timp poza e analizată.
class ShutterButton extends StatelessWidget {
  const ShutterButton({super.key, required this.semanticLabel, required this.onPressed, this.busy = false});

  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      dimWhenDisabled: false,
      child: Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.onDark, width: 4),
        ),
        child: AnimatedOpacity(
          opacity: busy ? AppOpacity.disabled : 1,
          duration: AppMotion.of(context, const Duration(milliseconds: 150)),
          child: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.onDark),
          ),
        ),
      ),
    );
  }
}

/// Cadrul de încadrare din Scanare: colțuri `volt` de 28 px (contur 3) și linia de scanare
/// care urcă și coboară în 2,6 s. Cu „Reduce Motion” linia stă pe mijloc.
class ScanFrame extends StatefulWidget {
  const ScanFrame({super.key});

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          // În design linia pornește de la mijloc și se mișcă ±140 din 356.
          final travel = h * 140 / 356;
          return Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: _CornersPainter()),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = Curves.easeInOut.transform(_controller.value) * 2 - 1;
                  return Positioned(
                    left: AppSpacing.s8,
                    right: AppSpacing.s8,
                    top: h / 2 - 1 + t * travel,
                    height: 2,
                    child: const Opacity(opacity: 0.7, child: ColoredBox(color: AppColors.volt)),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  static const double _arm = 28;
  static const double _inset = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.volt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final l = _inset, t = _inset, r = size.width - _inset, b = size.height - _inset;
    final path = Path()
      ..moveTo(l, t + _arm)
      ..lineTo(l, t)
      ..lineTo(l + _arm, t)
      ..moveTo(r - _arm, t)
      ..lineTo(r, t)
      ..lineTo(r, t + _arm)
      ..moveTo(l, b - _arm)
      ..lineTo(l, b)
      ..lineTo(l + _arm, b)
      ..moveTo(r - _arm, b)
      ..lineTo(r, b)
      ..lineTo(r, b - _arm);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => false;
}

/// Sugestie nesigură peste cameră: chenar punctat `onDark3` (rază 6) și eticheta dedesubt
/// („Gantere?”, 12/600 `onDark2`).
class DetectionHintBox extends StatelessWidget {
  const DetectionHintBox({super.key, required this.label, required this.size});

  final String label;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.fromSize(
          size: size,
          child: const DashedBox(color: AppColors.onDark3, radius: AppRadii.tag),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(label, style: AppTypography.microStrong.withColor(AppColors.onDark2)),
      ],
    );
  }
}

/// Miniatura unui aparat salvat (Scanare): 48, rază 10, iconiță `volt` de 26.
class EquipmentThumb extends StatelessWidget {
  const EquipmentThumb(this.icon, {super.key});

  final AppIconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.scanTile,
        borderRadius: AppRadii.circular(AppRadii.innerLarge),
        border: Border.all(color: AppColors.darkLineStrong),
      ),
      child: AppIcon(icon, size: 26, color: AppColors.volt),
    );
  }
}

/// Pastilă peste cameră (36, sticlă închisă, contur #2E3035), cu săgeată opțională în jos
/// („Profil: Sală ▾”).
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.label,
    this.onPressed,
    this.semanticLabel,
    this.dropdown = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  /// Arată săgeata în jos (deschide o listă de opțiuni).
  final bool dropdown;
  final AppIconData? icon;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.darkGlass,
        borderRadius: AppRadii.circular(AppRadii.pill),
        border: Border.all(color: AppColors.darkLineMid),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 16, color: AppColors.onDark),
            const SizedBox(width: AppSpacing.s6),
          ],
          Text(label, style: AppTypography.label.withColor(AppColors.onDark)),
          if (dropdown) ...[
            const SizedBox(width: AppSpacing.s6),
            const AppIcon(AppIcons.chevronDown, size: 14, color: AppColors.onDark),
          ],
        ],
      ),
    );
    if (onPressed == null) return Semantics(label: semanticLabel, child: content);
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      excludeChildSemantics: semanticLabel != null,
      child: content,
    );
  }
}

/// Buton mic `volt` din tava camerei („Gata (3)”): 48 înălțime, rază 12, 15/700 `ink`.
class CameraActionButton extends StatelessWidget {
  const CameraActionButton({super.key, required this.label, required this.onPressed, this.semanticLabel});

  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: semanticLabel != null,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(AppRadii.control)),
        child: Text(label, style: AppTypography.inter(size: 15, weight: 700).withColor(AppColors.ink)),
      ),
    );
  }
}

/// Numărătoarea temporizatorului peste cameră: cifră mare într-un cerc de sticlă.
class CountdownBadge extends StatelessWidget {
  const CountdownBadge({super.key, required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: 120,
        height: 120,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.darkGlass,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.darkLineMid),
        ),
        child: Text('$seconds', style: AppTypography.numberXL.withColor(AppColors.onDark)),
      ),
    );
  }
}
