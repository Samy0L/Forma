import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'pressable.dart';

/// Comutator 52×32: pornit = track `ink`, oprit = `chipLine`; buton alb 26 cu umbră fină.
/// Zona de atingere e extinsă la 44 pe înălțime.
class ToggleSwitch extends StatelessWidget {
  const ToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;

  /// `null` = dezactivat.
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  static const Duration _duration = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    const inset = (AppSizes.switchHeight - AppSizes.switchKnob) / 2; // 3
    return Pressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      isButton: false,
      toggled: value,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : _duration,
        width: AppSizes.switchWidth,
        height: AppSizes.switchHeight,
        decoration: BoxDecoration(
          color: value ? p.selectedFill : p.chipLine,
          borderRadius: AppRadii.circular(AppRadii.pill),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: reduceMotion ? Duration.zero : _duration,
              curve: Curves.easeOut,
              top: inset,
              left: value ? AppSizes.switchWidth - AppSizes.switchKnob - inset : inset,
              child: Container(
                width: AppSizes.switchKnob,
                height: AppSizes.switchKnob,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(color: AppColors.switchKnobShadow, offset: Offset(0, 1), blurRadius: 2),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
