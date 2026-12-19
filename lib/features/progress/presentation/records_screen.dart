import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'progress_providers.dart';
import 'progress_screen.dart';

/// „Toate” din Progres: recordul actual al fiecărui exercițiu, cel mai recent primul.
///
/// Nu are design: e compus din antetul ecranelor fără tab bar și rândurile de record din Progres.
class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(progressSummaryProvider);
    if (summary == null) return const SizedBox.shrink();
    final records = summary.records;
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        ScreenHeader(title: l10n.progressRecordsTitle),
        const SizedBox(height: AppSpacing.s16),
        ListCard(
          children: records.isEmpty
              ? [ListMessageRow(l10n.progressNoRecords)]
              : [for (final r in records) progressRecordRow(l10n, r)],
        ),
      ],
    );
  }
}
