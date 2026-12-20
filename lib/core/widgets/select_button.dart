import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Buton care deschide o listă de opțiuni (Comparator: „Octombrie ⌄”): 44 înălțime, rază 12,
/// alb cu contur `lineStrong`, padding 0 14, text 14/600 și săgeată în jos de 14.
class SelectButton extends StatelessWidget {
  const SelectButton({super.key, required this.label, required this.onPressed, this.semanticLabel});

  final String label;
  final VoidCallback? onPressed;

  /// Ce citește cititorul de ecran (ex. „Înainte: Octombrie. Schimbă luna”). Implicit: [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      excludeChildSemantics: true,
      child: Container(
        height: AppSizes.control,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadii.circular(AppRadii.control),
          border: Border.all(color: p.lineStrong),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.inter(size: 14, weight: 600).withColor(p.text),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            AppIcon(AppIcons.chevronDown, size: 14, color: p.text, strokeWidth: 2.2),
          ],
        ),
      ),
    );
  }
}
