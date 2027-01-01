import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show showModalBottomSheet;

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'icon_button.dart';
import 'icons/app_icon.dart';

/// Bottom sheet (Înlocuire): rază 28 sus, fundal `bg`, mâner 40×5 `chipLine`,
/// titlu Archivo 32 + subtitlu, buton „Închide” rotund `track`.
///
/// [compact] (AlegereManuala320): margini 16, titlu 26, subtitlu 13/17 și [leading] lângă titlu.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.eyebrow,
    this.onClose,
    this.footer,
    this.leading,
    this.compact = false,
    this.header,
    this.color,
  });

  final String title;

  /// Rândul mic de deasupra titlului (OptiuniSesiune: „Vineri · 45 min”).
  final String? eyebrow;
  final String? subtitle;

  /// Implicit: `Navigator.maybePop`.
  final VoidCallback? onClose;
  final Widget child;

  /// Acțiunea de jos (ex. PrimaryButton), lipită de marginea de jos.
  final Widget? footer;

  /// Lângă titlu, la stânga (miniatura pozei în alegerea manuală compactă).
  final Widget? leading;

  /// Varianta pentru ecrane joase: margini 16, titlu 26, subtitlu 13/17.
  final bool compact;

  /// În locul rândului cu titlu și „Închide” (AdaugaAliment: numele alimentului și sursa); [title]
  /// rămâne numele foii pentru cititorul de ecran.
  final Widget? header;

  /// Fundalul foii; implicit `bg`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Foaia e mereu deschisă, chiar dacă stă peste un ecran închis.
    return AppPaletteScope.light(
      child: Builder(
        builder: (context) {
          final p = context.palette;
          return Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: Container(
              decoration: BoxDecoration(
                color: color ?? p.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
              ),
              padding: compact
                  ? const EdgeInsets.fromLTRB(AppSpacing.s16, AppSpacing.s8, AppSpacing.s16, 0)
                  : const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s10, AppSpacing.s20, 0),
              child: SafeArea(
                top: false,
                minimum: EdgeInsets.only(bottom: compact ? AppSpacing.s16 : AppSpacing.s20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: p.chipLine,
                          borderRadius: AppRadii.circular(3),
                        ),
                      ),
                    ),
                    SizedBox(height: compact ? AppSpacing.s10 : AppSpacing.s14),
                    header ?? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.s12)],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (eyebrow != null) ...[
                                Text(eyebrow!.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
                                const SizedBox(height: AppSpacing.s4),
                              ],
                              Semantics(
                                header: true,
                                child: Text(
                                  title.toUpperCase(),
                                  style: (compact ? AppTypography.displaySheetCompact : AppTypography.displaySheet)
                                      .withColor(p.text),
                                ),
                              ),
                              if (subtitle != null) ...[
                                SizedBox(height: compact ? 3 : AppSpacing.s6),
                                Text(
                                  subtitle!,
                                  style: (compact ? AppTypography.inter(size: 13, lineHeight: 17) : AppTypography.small)
                                      .withColor(p.text2),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        AppIconButton(
                          icon: AppIcons.close,
                          semanticLabel: l10n.actionClose,
                          variant: AppIconButtonVariant.soft,
                          shape: AppIconButtonShape.circle,
                          iconSize: 16,
                          iconStrokeWidth: 2.2,
                          onPressed: onClose ?? () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ),
                    child,
                    if (footer != null) ...[const SizedBox(height: AppSpacing.s16), footer!],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Deschide un [AppBottomSheet] fără stilurile Material (fără umbră, fără mâner Material).
/// Respectă „Reduce Motion”. Foaia acoperă tot ecranul, inclusiv bara de taburi (navigatorul
/// principal, nu cel al tabului).
Future<T?> showAppBottomSheet<T>({required BuildContext context, required WidgetBuilder builder}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showModalBottomSheet<T>(
    context: context,
    builder: builder,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.transparent,
    elevation: 0,
    showDragHandle: false,
    barrierColor: AppColors.darkGlass,
    sheetAnimationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
  );
}
