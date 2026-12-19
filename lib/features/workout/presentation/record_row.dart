import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../today/presentation/today_l10n.dart';
import '../domain/personal_records.dart';

/// Rândul de record din Progres (Progres.dc.html): numele, o linie sub el (data sau recordul
/// de dinainte), valoarea (Archivo 20/800) și „+5 kg” pe `volt`.
///
/// Îl folosesc Progres, lista „Toate” și ecranul de final al antrenamentului.
class RecordRow extends StatelessWidget {
  const RecordRow({super.key, required this.record, required this.title, required this.subtitle});

  final PersonalRecord record;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = record;
    return ListRow(
      title: title,
      subtitle: subtitle,
      subtitleSize: 12,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            recordValue(l10n, r.exercise, r.weightKg, r.amount),
            style: AppTypography.numberM.withColor(context.palette.text),
          ),
          const SizedBox(width: AppSpacing.s12),
          AppTag(label: recordDeltaLabel(l10n, r)),
        ],
      ),
    );
  }
}

/// „+2,5 kg”; la greutatea corpului „+2 rep.” sau „+5 s”.
String recordDeltaLabel(AppLocalizations l10n, PersonalRecord record) {
  final kg = record.weightDeltaKg;
  if (kg != null) return l10n.recordDelta(kg);
  final hold = ExerciseCatalog.byId(record.exercise).prescription.dose is HoldDose;
  return hold ? l10n.recordDeltaSeconds(record.amountDelta) : l10n.recordDeltaReps(record.amountDelta);
}
