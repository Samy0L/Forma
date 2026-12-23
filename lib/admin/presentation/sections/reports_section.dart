import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../features/community/domain/community.dart';
import '../../../features/community/domain/moderation.dart';
import '../../../features/community/presentation/community_l10n.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';
import 'suspend_dialog.dart';

/// „Raportări”: mesajele raportate din toate zonele (sau cele ascunse de moderare), cu deciziile.
class AdminReportsSection extends ConsumerStatefulWidget {
  const AdminReportsSection({super.key});

  @override
  ConsumerState<AdminReportsSection> createState() => _AdminReportsSectionState();
}

class _AdminReportsSectionState extends ConsumerState<AdminReportsSection> {
  ModerationView _view = ModerationView.open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cases = ref.watch(adminReportsProvider(_view));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminPageHeader(title: l10n.adminNavReports, subtitle: l10n.adminReportsNote),
        const SizedBox(height: AppSpacing.s20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SegmentedControl<ModerationView>(
              value: _view,
              onChanged: (view) => setState(() => _view = view),
              options: [
                SegmentedOption(value: ModerationView.open, label: l10n.adminReportsOpen),
                SegmentedOption(value: ModerationView.hidden, label: l10n.adminReportsHidden),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        AdminAsync(
          value: cases,
          onRetry: () => ref.invalidate(adminReportsProvider(_view)),
          builder: (list) => AdminReportsTable(cases: list),
        ),
        const SizedBox(height: AppSpacing.s20),
        AdminShieldNote(l10n.adminAuditNote),
      ],
    );
  }
}

/// Tabelul raportărilor (Admin.dc.html, „Raportări recente”): mesajul cu autorul și ora, grupul,
/// motivul, câte raportări, starea și acțiunile.
class AdminReportsTable extends ConsumerStatefulWidget {
  const AdminReportsTable({super.key, required this.cases});

  final List<ModerationCase> cases;

  @override
  ConsumerState<AdminReportsTable> createState() => _AdminReportsTableState();
}

class _AdminReportsTableState extends ConsumerState<AdminReportsTable> {
  final Set<String> _busy = {};
  String? _error;

  Future<void> _run(String messageId, Future<void> Function() action) async {
    setState(() {
      _busy.add(messageId);
      _error = null;
    });
    try {
      await action();
    } on AdminException catch (e) {
      if (mounted) setState(() => _error = adminFailureText(AppLocalizations.of(context), e.failure));
    } finally {
      if (mounted) setState(() => _busy.remove(messageId));
    }
  }

  void _hide(ModerationCase item) =>
      unawaited(_run(item.messageId, () => runAdminAction(ref, (r) => r.hideMessage(item.messageId))));

  void _restore(ModerationCase item) =>
      unawaited(_run(item.messageId, () => runAdminAction(ref, (r) => r.restoreMessage(item.messageId))));

  Future<void> _suspend(ModerationCase item) async {
    final authorId = item.authorId;
    final name = item.authorName;
    if (authorId == null || name == null) return;
    await showSuspendDialog(context, ref, userId: authorId, name: name);
  }

  String _text(AppLocalizations l10n, ModerationCase item) => switch (item.workoutTitle) {
    final title? => l10n.adminReportWorkout(title),
    null => '„${item.text ?? ''}”',
  };

  String _group(AppLocalizations l10n, ModerationCase item) =>
      l10n.adminReportGroup(item.areaName, switch (item.groupKind) {
        GroupKind.general => l10n.adminGroupGeneral,
        GroupKind.beginners => l10n.communityGroupBeginners,
        GroupKind.home => l10n.communityGroupHome,
      });

  String _when(AppLocalizations l10n, DateTime at) {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(at.year, at.month, at.day);
    final time = chatTime(l10n, at);
    if (day == today) return l10n.adminToday(time);
    if (day == today.subtract(const Duration(days: 1))) return l10n.adminYesterday(time);
    return AdminDates.dayTime(l10n, at);
  }

  String _reasons(AppLocalizations l10n, ModerationCase item) => [
    for (final reason in item.reasons) reportReasonLabel(l10n, reason),
    if (item.filtered) l10n.moderationFiltered,
    if (item.blocked) l10n.moderationBlocked,
  ].join(', ');

  (String, AdminTagVariant) _status(AppLocalizations l10n, ModerationCase item) => switch (item.status) {
    ModerationStatus.autoHidden => (l10n.adminStatusAutoHidden, AdminTagVariant.ink),
    ModerationStatus.inReview => (l10n.adminStatusInReview, AdminTagVariant.outlined),
    ModerationStatus.hiddenByModerator => (l10n.adminStatusHidden, AdminTagVariant.muted),
  };

  List<Widget> _actions(AppLocalizations l10n, ModerationCase item) {
    final busy = _busy.contains(item.messageId);
    final suspend =
        item.authorId != null && item.authorName != null && item.status != ModerationStatus.hiddenByModerator;
    final what = _text(l10n, item);
    return [
      if (item.status == ModerationStatus.inReview)
        AdminButton(
          label: l10n.adminHide,
          semanticLabel: l10n.adminActionFor(l10n.adminHide, what),
          variant: AdminButtonVariant.primary,
          onPressed: busy ? null : () => _hide(item),
        ),
      if (item.status != ModerationStatus.inReview && !item.authorDeleted)
        AdminButton(
          label: l10n.moderationRestore,
          semanticLabel: l10n.adminActionFor(l10n.moderationRestore, what),
          onPressed: busy ? null : () => _restore(item),
        ),
      if (item.status == ModerationStatus.inReview)
        AdminButton(
          label: l10n.adminDismissReport,
          semanticLabel: l10n.adminActionFor(l10n.adminDismissReport, what),
          onPressed: busy ? null : () => _restore(item),
        ),
      if (suspend)
        AdminButton(
          label: l10n.adminSuspendAuthor,
          semanticLabel: l10n.adminActionFor(l10n.adminSuspendAuthor, item.authorName!),
          variant: AdminButtonVariant.danger,
          onPressed: busy ? null : () => unawaited(_suspend(item)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[AdminError(error), const SizedBox(height: AppSpacing.s12)],
        AdminTable(
          emptyText: l10n.adminReportsEmpty,
          columns: [
            // Ca în design, cu loc pentru „RAPORTĂRI” și „ASCUNS AUTOMAT” pe un rând.
            AdminColumn(l10n.adminColMessage, flex: 26),
            AdminColumn(l10n.adminColGroup, flex: 16),
            AdminColumn(l10n.adminColReason, flex: 11),
            AdminColumn(l10n.adminColReports, flex: 10, end: true),
            AdminColumn(l10n.adminColStatus, flex: 15),
            AdminColumn(l10n.adminColActions, flex: 22, end: true),
          ],
          rows: [
            for (final item in widget.cases)
              [
                AdminCellLines(
                  title: _text(l10n, item),
                  detail: '${item.authorName ?? l10n.moderationAuthorDeleted} · ${_when(l10n, item.createdAt)}',
                  strong: false,
                ),
                Text(_group(l10n, item)),
                Text(_reasons(l10n, item)),
                Text('${item.openReports}', style: AdminText.count.withColor(AppColors.ink)),
                AdminTag(_status(l10n, item).$1, variant: _status(l10n, item).$2),
                AdminActions(children: _actions(l10n, item)),
              ],
          ],
        ),
      ],
    );
  }
}
