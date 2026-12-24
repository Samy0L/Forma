import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Mărimile chip-urilor selectabile.
enum AppChipSize {
  /// Pastilă 32, padding 10, 12/600 — „Nu știu încă” (Forță).
  small,

  /// Pastilă 36, padding 14, 14/600 — motive (Înlocuire), grupuri (Comunitate).
  medium,

  /// Țiglă 44, rază 12, cifre Archivo 17/700 — timp pe antrenament (Chestionar).
  tile,
}

/// Rolul accesibil al chip-ului.
enum AppChipRole {
  /// Opțiune dintr-un grup (`role="radio"`).
  radio,

  /// Comutator independent (`aria-pressed`).
  toggle,

  /// Tab (`role="tab"`).
  tab,
}

/// Chip / Pill selectabil. Selectat: fundal `ink`, text `bg` (pe închis: `volt` cu `ink`).
///
/// Apăsat: neselectat → fundal `pressedFill`; selectat → opacitate 85%.
/// Pastilele de 32 și 36 ocupă 44 de înălțime în layout: într-un `Wrap`, `runSpacing` se socotește
/// între locurile de 44, nu între pastile. Zona de atingere are 48 (2 px peste locul de 44): între
/// rânduri trebuie `runSpacing` de cel puțin 4, altfel zonele se suprapun (vezi [touchZone]).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.size = AppChipSize.medium,
    this.role = AppChipRole.radio,
    this.icon,
    this.touchZone = const Size.square(AppSizes.touchZone),
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final AppChipSize size;
  final AppChipRole role;
  final AppIconData? icon;

  /// Zona de atingere (vezi [Pressable.touchZone]). Într-un `Wrap` fără spațiu între rânduri,
  /// `Size(AppSizes.touchZone, 0)` o ține la 44 de înălțime, ca să nu se suprapună.
  final Size touchZone;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tile = size == AppChipSize.tile;
    final fg = selected ? p.onSelectedFill : p.text;
    final Border border = selected
        ? Border.all(color: p.selectedFill, width: tile ? 2 : 1.5)
        : Border.all(color: tile ? p.lineStrong : p.chipLine);
    final Color idleBg = tile ? p.surface : AppColors.transparent;

    final (double height, double padding, TextStyle style) = switch (size) {
      AppChipSize.small => (AppSizes.chipSmall, 10.0, AppTypography.microStrong),
      AppChipSize.medium => (AppSizes.chipMedium, 14.0, AppTypography.label),
      AppChipSize.tile => (AppSizes.control, 8.0, AppTypography.numberChip),
    };

    return Pressable.builder(
      onTap: onTap,
      touchZone: touchZone,
      feedback: selected ? PressFeedback.fade : PressFeedback.none,
      checked: role == AppChipRole.radio ? selected : null,
      inMutuallyExclusiveGroup: role == AppChipRole.radio,
      toggled: role == AppChipRole.toggle ? selected : null,
      selected: role == AppChipRole.tab ? selected : null,
      builder: (context, pressed) => Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: padding),
        alignment: tile ? Alignment.center : null,
        decoration: BoxDecoration(
          color: selected ? p.selectedFill : (pressed ? p.pressedFill : idleBg),
          border: border,
          borderRadius: AppRadii.circular(tile ? AppRadii.control : AppRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              AppIcon(icon!, size: 14, color: fg),
              const SizedBox(width: AppSpacing.s6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: style.withColor(fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
