import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/device/email_app.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// „Surse de date” (Profil › Confidențialitate): de unde vin lista localităților (SIRUTA, CC BY 4.0,
/// care cere atribuirea), coordonatele lor (Wikidata, CC0) și alimentele (USDA, CC0). Fiecare sursă, cu licența și linkul.
class DataSourcesScreen extends ConsumerWidget {
  const DataSourcesScreen({super.key});

  static final Uri sirutaUrl = Uri.parse('https://data.gov.ro/dataset/siruta-2025');
  static final Uri ccByUrl = Uri.parse('https://creativecommons.org/licenses/by/4.0/');
  static final Uri wikidataUrl = Uri.parse('https://www.wikidata.org/');
  static final Uri usdaUrl = Uri.parse('https://fdc.nal.usda.gov/');
  static final Uri cc0Url = Uri.parse('https://creativecommons.org/publicdomain/zero/1.0/');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final chevron = AppIcon(AppIcons.chevronRight, size: 16, color: p.text3);

    Widget link(String title, String subtitle, Uri url) => ListRow(
      title: title,
      subtitle: subtitle,
      trailing: chevron,
      onTap: () => unawaited(ref.read(linkOpenerProvider).open(url)),
    );

    return ScreenLayout(
      children: [
        ScreenHeader(
          title: l10n.dataSourcesTitle,
          onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.profile),
        ),
        const SizedBox(height: AppSpacing.s20),
        Text(l10n.dataSourcesLead, style: AppTypography.body.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.dataSourcesLocalitiesLabel),
        const SizedBox(height: AppSpacing.s12),
        ListCard(
          children: [
            link(l10n.dataSourcesSiruta, 'data.gov.ro', sirutaUrl),
            link(l10n.dataSourcesCcBy, 'creativecommons.org', ccByUrl),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        InlineNote(icon: AppIcons.info, text: l10n.dataSourcesLocalitiesUse),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.dataSourcesCoordinatesLabel),
        const SizedBox(height: AppSpacing.s12),
        ListCard(
          children: [
            link(l10n.dataSourcesWikidata, 'wikidata.org', wikidataUrl),
            link(l10n.dataSourcesCc0, 'creativecommons.org', cc0Url),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        InlineNote(icon: AppIcons.lock, text: l10n.dataSourcesCoordinatesUse),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.dataSourcesFoodLabel),
        const SizedBox(height: AppSpacing.s12),
        ListCard(
          children: [
            link(l10n.dataSourcesUsda, 'fdc.nal.usda.gov', usdaUrl),
            link(l10n.dataSourcesCc0, 'creativecommons.org', cc0Url),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        InlineNote(icon: AppIcons.info, text: l10n.dataSourcesFoodUse),
      ],
    );
  }
}
