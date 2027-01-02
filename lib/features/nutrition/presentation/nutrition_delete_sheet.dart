import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/presentation/account_widgets.dart';
import '../../sync/presentation/health_sync_controller.dart';

/// „Ștergi datele de nutriție?”: `true` dacă s-au șters. Spune de unde se șterg (telefon, cont) și ce
/// rămâne; la o eroare, foaia rămâne deschisă, cu motivul.
Future<bool> showNutritionDelete(BuildContext context) async =>
    await showAppBottomSheet<bool>(context: context, builder: (context) => const NutritionDeleteSheet()) ?? false;

class NutritionDeleteSheet extends ConsumerStatefulWidget {
  const NutritionDeleteSheet({super.key});

  @override
  ConsumerState<NutritionDeleteSheet> createState() => _NutritionDeleteSheetState();
}

class _NutritionDeleteSheetState extends ConsumerState<NutritionDeleteSheet> {
  NutritionCopy? _copy;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_findCopy());
  }

  Future<void> _findCopy() async {
    var copy = NutritionCopy.phoneOnly;
    try {
      copy = await ref.read(healthSyncProvider.notifier).nutritionCopy();
    } on Object catch (error) {
      debugPrint('Forma: nu se știe dacă nutriția e și în cont ($error)');
    }
    if (mounted) setState(() => _copy = copy);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    var result = NutritionDeletion.phoneFailed;
    try {
      result = await ref.read(healthSyncProvider.notifier).deleteNutrition();
    } on Object catch (error) {
      debugPrint('Forma: nutriția nu s-a șters ($error)');
    }
    if (!mounted) return;
    if (result == NutritionDeletion.done) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _error = result == NutritionDeletion.accountFailed
          ? l10n.nutritionDeleteAccountFailed
          : l10n.nutritionDeletePhoneFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = switch (_copy) {
      NutritionCopy.account => l10n.nutritionDeleteAccountNote,
      NutritionCopy.otherAccount => l10n.nutritionDeletePhoneOnlyNote,
      NutritionCopy.phoneOnly || null => null,
    };
    return PopScope(
      canPop: !_busy,
      child: AppBottomSheet(
        title: l10n.nutritionDeleteTitle,
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error case final error?) AccountErrorLine(error),
            SecondaryButton(
              label: _busy ? l10n.nutritionDeleteBusy : l10n.nutritionDeleteConfirm,
              destructive: true,
              // Întâi se află de unde se șterg, ca textul să fie cel bun la apăsare.
              onPressed: _busy || _copy == null ? null : () => unawaited(_delete()),
            ),
            const SizedBox(height: AppSpacing.s4),
            GhostLink(
              label: l10n.nutritionDeleteCancel,
              onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            ),
          ],
        ),
        child: Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: AppSpacing.s6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.nutritionDeleteBody, style: AppTypography.small.withColor(context.palette.text2)),
                const SizedBox(height: AppSpacing.s16),
                if (note != null) ...[
                  InlineNote(icon: AppIcons.lock, text: note),
                  const SizedBox(height: AppSpacing.s8),
                ],
                InlineNote(icon: AppIcons.info, text: l10n.nutritionDeleteKeptNote),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
