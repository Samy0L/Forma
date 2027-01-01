import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/device/file_saver.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/data/account_repository.dart';
import '../../account/presentation/account_widgets.dart';
import '../../nutrition/presentation/nutrition_controller.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../sync/data/health_sync_repository.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../../sync/domain/data_export.dart';
import '../../workout/presentation/workout_history_controller.dart';

/// „Exportă datele mele” (Profil › Confidențialitate): ce intră în fișier, nota despre poze și
/// „Descarcă fișierul”, care deschide „Salvează ca” al sistemului. Fără datele din cont (de ex.
/// fără internet) fișierul nu se face: un export pe jumătate ar părea complet.
class ExportDataScreen extends ConsumerStatefulWidget {
  const ExportDataScreen({super.key});

  @override
  ConsumerState<ExportDataScreen> createState() => _ExportDataScreenState();
}

class _ExportDataScreenState extends ConsumerState<ExportDataScreen> {
  bool _busy = false;
  String? _error;
  String? _saved;

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.profile);

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(accountRepositoryProvider);
    if (repository == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _saved = null;
    });
    final Map<String, Object?> account;
    try {
      account = await repository.exportMyData();
    } on Object catch (error) {
      _finish(error: '${accountErrorText(l10n, error)} ${l10n.exportNotCreated}');
      return;
    }
    final now = ref.read(clockProvider)();
    final fileName = DataExport.fileName(now);
    final bytes = DataExport.encode(
      DataExport.build(
        exportedAt: now,
        account: account,
        plan: ref.read(savedPlanProvider),
        schedule: ref.read(scheduleChangesProvider),
        workouts: ref.read(workoutHistoryProvider).workouts,
        nutrition: ref.read(nutritionSettingsProvider),
        nutritionJournal: ref.read(nutritionJournalProvider),
        codecs: const AppHealthCodecs(),
      ),
    );
    try {
      final saved = await ref
          .read(fileSaverProvider)
          .save(fileName: fileName, bytes: bytes, mimeType: DataExport.mimeType);
      if (saved) ref.read(telemetryProvider).track(TelemetryEvent.dataExported());
      _finish(saved: saved ? fileName : null);
    } on Object catch (error) {
      debugPrint('Forma: exportul nu s-a salvat ($error)');
      _finish(error: l10n.exportSaveFailed);
    }
  }

  void _finish({String? error, String? saved}) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _saved = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;

    Widget list(List<String> lines) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, line) in lines.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s10),
          InlineNote(icon: AppIcons.check, text: line, style: InlineNoteStyle.body),
        ],
      ],
    );

    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          if (_saved case final saved?) ...[
            InlineNote(icon: AppIcons.check, text: l10n.exportSaved(saved)),
            const SizedBox(height: AppSpacing.s12),
          ],
          PrimaryButton.centered(
            label: _busy ? l10n.exportBusy : l10n.exportDownload,
            onPressed: _busy ? null : () => unawaited(_export()),
          ),
        ],
      ),
      children: [
        ScreenHeader(title: l10n.exportTitle, onBack: _close),
        const SizedBox(height: AppSpacing.s20),
        Text(l10n.exportLead, style: AppTypography.body.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.exportAccountLabel),
        const SizedBox(height: AppSpacing.s12),
        list([l10n.exportAccountProfile, l10n.exportAccountConsents, l10n.exportAccountHealth]),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.exportPhoneLabel),
        const SizedBox(height: AppSpacing.s12),
        list([l10n.exportPhoneData]),
        const SizedBox(height: AppSpacing.s24),
        InlineNote(icon: AppIcons.image, text: l10n.exportPhotosNote),
        const SizedBox(height: AppSpacing.s12),
        InlineNote(icon: AppIcons.lock, text: l10n.exportPersonalNote),
      ],
    );
  }
}
