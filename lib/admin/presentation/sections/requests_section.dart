import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../features/community/domain/moderation.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';
import 'reports_section.dart';

/// „Cereri de grupuri” (Admin.dc.html): cifrele, cererile în așteptare și raportările recente.
class AdminRequestsSection extends ConsumerStatefulWidget {
  const AdminRequestsSection({super.key});

  /// Câte raportări apar sub cereri; restul, în „Raportări”.
  static const int recentReports = 5;

  @override
  ConsumerState<AdminRequestsSection> createState() => _AdminRequestsSectionState();
}

class _AdminRequestsSectionState extends ConsumerState<AdminRequestsSection> {
  final Set<String> _busy = {};
  String? _error;

  Future<void> _run(String id, Future<void> Function() action) async {
    setState(() {
      _busy.add(id);
      _error = null;
    });
    try {
      await action();
    } on AdminException catch (e) {
      if (mounted) setState(() => _error = adminFailureText(AppLocalizations.of(context), e.failure));
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  Future<void> _reject(AdminGroupRequest request) async {
    final l10n = AppLocalizations.of(context);
    await showReasonDialog(
      context,
      title: l10n.adminRejectTitle(request.areaName),
      subtitle: l10n.adminRejectLead,
      fieldLabel: l10n.adminRejectReason,
      confirmLabel: l10n.adminReject,
      action: (reason) => runAdminAction(ref, (r) => r.rejectRequest(request.id, reason)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = ref.watch(adminRequestCountsProvider).value;
    final requests = ref.watch(adminRequestsProvider);
    final reports = ref.watch(adminReportsProvider(ModerationView.open));
    final month = DateFormat.MMMM(l10n.localeName).format(ref.watch(clockProvider)());
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminPageHeader(
          title: l10n.adminNavRequests,
          subtitle: l10n.adminRequestsLead,
          stats: [
            if (counts != null) ...[
              AdminStat(value: '${counts.pending}', label: l10n.adminStatPending),
              AdminStat(value: '${counts.approvedThisMonth}', label: l10n.adminStatApproved(month)),
              AdminStat(value: '${counts.rejectedThisMonth}', label: l10n.adminStatRejected),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.s20),
        if (error != null) ...[AdminError(error), const SizedBox(height: AppSpacing.s12)],
        AdminAsync(
          value: requests,
          onRetry: () => ref.invalidate(adminRequestsProvider),
          builder: (list) => AdminTable(
            emptyText: l10n.adminRequestsEmpty,
            columns: [
              AdminColumn(l10n.adminColLocality, flex: 20),
              AdminColumn(l10n.adminColCounty, flex: 11),
              AdminColumn(l10n.adminColRequestedBy, flex: 19),
              AdminColumn(l10n.adminColDate, flex: 12),
              AdminColumn(l10n.adminColModerator, flex: 12),
              AdminColumn(l10n.adminColActions, flex: 26, end: true),
            ],
            rows: [
              for (final request in list)
                [
                  Text(request.areaName, style: AdminText.bodyStrong.withColor(AppColors.ink)),
                  Text(request.county),
                  AdminCellLines(
                    title: request.requesterName ?? l10n.moderationAuthorDeleted,
                    detail: switch (request.requesterSince) {
                      final since? => l10n.adminAccountSince(AdminDates.month(l10n, since)),
                      null => null,
                    },
                  ),
                  Text(AdminDates.day(l10n, request.createdAt)),
                  request.wantsModerator
                      ? AdminTag(l10n.adminYes, variant: AdminTagVariant.volt)
                      : AdminTag(l10n.adminNo),
                  AdminActions(
                    children: [
                      AdminButton(
                        label: l10n.adminApprove,
                        semanticLabel: l10n.adminActionFor(l10n.adminApprove, request.areaName),
                        variant: AdminButtonVariant.primary,
                        onPressed: _busy.contains(request.id)
                            ? null
                            : () => unawaited(
                                _run(request.id, () => runAdminAction(ref, (r) => r.approveRequest(request.id))),
                              ),
                      ),
                      AdminButton(
                        label: l10n.adminRejectEllipsis,
                        semanticLabel: l10n.adminActionFor(l10n.adminReject, request.areaName),
                        onPressed: _busy.contains(request.id) ? null : () => unawaited(_reject(request)),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s24 + AppSpacing.s4),
        AdminSubheader(title: l10n.adminRecentReports, note: l10n.adminReportsNote),
        const SizedBox(height: AppSpacing.s20),
        AdminAsync(
          value: reports,
          onRetry: () => ref.invalidate(adminReportsProvider(ModerationView.open)),
          builder: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminReportsTable(cases: list.take(AdminRequestsSection.recentReports).toList()),
              if (list.length > AdminRequestsSection.recentReports) ...[
                const SizedBox(height: AppSpacing.s12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AdminButton(
                    label: l10n.adminAllReports(list.length),
                    onPressed: () => ref.read(adminNavigationProvider.notifier).open(AdminSection.reports),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        AdminShieldNote(l10n.adminAuditNote),
      ],
    );
  }
}
