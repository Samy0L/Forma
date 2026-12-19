import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Comparator (Comparator.dc.html). Temporar: doar antetul; sliderul, unghiurile, lunile și
/// deblocarea cu Face ID / amprentă vin odată cu stocarea criptată a pozelor (Etapa 4, pașii 4–5).
class ComparatorScreen extends StatelessWidget {
  const ComparatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ScreenLayout(
      children: [
        ScreenHeader(title: l10n.comparatorTitle),
        const SizedBox(height: AppSpacing.s24),
        Text(l10n.tabPlaceholderBody, style: AppTypography.body.withColor(context.palette.text2)),
      ],
    );
  }
}
