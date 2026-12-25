import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/account_models.dart';

/// Textul bannerului pentru acordurile cu text nou ([ConsentState.pendingRenewals], în ordinea
/// lor): „Am schimbat textul a 2 acorduri” / „Până alegi, datele de sănătate nu se sincronizează
/// și statisticile sunt oprite.”. [kinds] nu e gol.
(String title, String detail) consentRenewalBannerText(AppLocalizations l10n, List<ConsentKind> kinds) {
  final stops = [
    for (final kind in kinds)
      switch (kind) {
        ConsentKind.healthData => l10n.consentRenewalStopsHealth,
        ConsentKind.marketing => l10n.consentRenewalStopsMarketing,
        _ => l10n.consentRenewalStopsAnalytics,
      },
  ];
  final detail = switch (stops) {
    [final a] => l10n.consentRenewalUntil1(a),
    [final a, final b] => l10n.consentRenewalUntil2(a, b),
    [final a, final b, final c, ...] => l10n.consentRenewalUntil3(a, b, c),
    _ => '',
  };
  return (l10n.consentRenewalBannerTitle(kinds.length), detail);
}

/// Bannerul unic de pe Azi pentru acordurile cu text nou (AziBannerAcorduri): card alb, rază 16,
/// iconița document pe pătrat `volt` de 36, titlul 15/20 și textul 13/18 pe oricâte rânduri, „Vezi”
/// cu săgeată. Tot cardul e un link spre Acordurile tale.
class ConsentRenewalBanner extends StatelessWidget {
  const ConsentRenewalBanner({super.key, required this.kinds, required this.onTap});

  final List<ConsentKind> kinds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final (title, detail) = consentRenewalBannerText(l10n, kinds);
    return Pressable.builder(
      onTap: onTap,
      builder: (context, pressed) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.s14, AppSpacing.s12, AppSpacing.s12, AppSpacing.s12),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.surface,
          borderRadius: AppRadii.circular(AppRadii.card),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(AppRadii.innerLarge)),
              child: const AppIcon(AppIcons.document, size: 20, color: AppColors.ink),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.inter(size: 15, weight: 600, lineHeight: 20).withColor(p.text)),
                  const SizedBox(height: AppSpacing.s2),
                  Text(detail, style: AppTypography.caption.withColor(p.text2)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.consentRenewalSee, style: AppTypography.inter(size: 14, weight: 700).withColor(p.text)),
                  const SizedBox(width: AppSpacing.s2),
                  AppIcon(AppIcons.chevronRight, size: 16, strokeWidth: 2.2, color: p.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
