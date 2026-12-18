import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'toggle_switch.dart';

/// Rând cu titlu, subtitlu și [ToggleSwitch] (Poze: „Păstrează doar pe acest telefon”).
/// 56 înălțime; [divider] adaugă linia `line` de jos.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.divider = false,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: divider ? BoxDecoration(border: Border(bottom: BorderSide(color: p.line))) : null,
      child: Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong.withColor(p.text)),
                  Text(subtitle, style: AppTypography.inter(size: 13).withColor(p.text3)),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          ToggleSwitch(value: value, onChanged: onChanged, semanticLabel: '$title. $subtitle'),
        ],
      ),
    );
  }
}
