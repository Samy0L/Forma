import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';

/// Cât durează o suspendare; `null` zile = definitivă.
enum SuspensionLength {
  day(1),
  week(7),
  month(30),
  permanent(null);

  const SuspensionLength(this.days);

  final int? days;

  /// Finalul suspendării, de la [now]; `null` pentru definitivă.
  DateTime? until(DateTime now) => switch (days) {
    final days? => now.add(Duration(days: days)),
    null => null,
  };
}

/// „Suspendă …”: durata (o zi, 7 zile, 30 de zile sau definitivă) și motivul (obligatoriu, îl vede
/// omul suspendat). `true` dacă suspendarea s-a făcut.
Future<bool> showSuspendDialog(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
  required String name,
}) async =>
    await showAdminDialog<bool>(
      context,
      builder: (context) => _SuspendDialog(userId: userId, name: name),
    ) ??
    false;

class _SuspendDialog extends ConsumerStatefulWidget {
  const _SuspendDialog({required this.userId, required this.name});

  final String userId;
  final String name;

  @override
  ConsumerState<_SuspendDialog> createState() => _SuspendDialogState();
}

class _SuspendDialogState extends ConsumerState<_SuspendDialog> {
  final _reason = TextEditingController();
  SuspensionLength _length = SuspensionLength.week;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = l10n.adminFailureReasonRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final until = _length.until(ref.read(clockProvider)());
      await runAdminAction(ref, (r) => r.suspend(widget.userId, reason: reason, until: until));
      if (mounted) Navigator.of(context).pop(true);
    } on AdminException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = adminFailureText(l10n, e.failure);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminDialog(
      title: l10n.adminSuspendTitle(widget.name),
      subtitle: l10n.adminSuspendLead,
      confirmLabel: l10n.adminSuspend,
      danger: true,
      error: _error,
      onConfirm: _busy ? null : () => unawaited(_confirm()),
      children: [
        Text(l10n.adminSuspendLength, style: AdminText.bodyStrong.withColor(AppColors.ink)),
        const SizedBox(height: AppSpacing.s8),
        SegmentedControl<SuspensionLength>(
          value: _length,
          onChanged: (length) => setState(() => _length = length),
          options: [
            SegmentedOption(value: SuspensionLength.day, label: l10n.adminSuspendDay),
            SegmentedOption(value: SuspensionLength.week, label: l10n.adminSuspendWeek),
            SegmentedOption(value: SuspensionLength.month, label: l10n.adminSuspendMonth),
            SegmentedOption(value: SuspensionLength.permanent, label: l10n.adminSuspendPermanent),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        AppTextField(
          label: l10n.adminSuspendReason,
          controller: _reason,
          maxLength: 300,
          hint: l10n.adminSuspendReasonHint,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => unawaited(_confirm()),
        ),
      ],
    );
  }
}
