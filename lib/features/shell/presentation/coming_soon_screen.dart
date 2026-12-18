import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Temporar: ecranele Exercițiu și Ghidat vin în pașii următori ai Etapei 3.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        ScreenHeader(title: title),
        const SizedBox(height: AppSpacing.s24),
        Text(l10n.tabPlaceholderBody, style: AppTypography.lead.withColor(context.palette.text2)),
      ],
    );
  }
}
