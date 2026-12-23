import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';
import 'version_section.dart';

String _actionText(AppLocalizations l10n, AuditEntry entry) => switch (AuditAction.fromServer(entry.action)) {
  AuditAction.roleSet => l10n.adminAuditRoleSet,
  AuditAction.accountDeleted => l10n.adminAuditAccountDeleted,
  AuditAction.groupsCreated => l10n.adminAuditGroupsCreated,
  AuditAction.termAdded => l10n.adminAuditTermAdded,
  AuditAction.termRemoved => l10n.adminAuditTermRemoved,
  AuditAction.requestApproved => l10n.adminAuditRequestApproved,
  AuditAction.requestRejected => l10n.adminAuditRequestRejected,
  AuditAction.moderatorGranted => l10n.adminAuditModeratorGranted,
  AuditAction.moderatorRevoked => l10n.adminAuditModeratorRevoked,
  AuditAction.messageHidden => l10n.adminAuditMessageHidden,
  AuditAction.messageRestored => l10n.adminAuditMessageRestored,
  AuditAction.userSuspended => l10n.adminAuditUserSuspended,
  AuditAction.userUnsuspended => l10n.adminAuditUserUnsuspended,
  AuditAction.announcementCreated => l10n.adminAuditAnnouncementCreated,
  AuditAction.announcementEnded => l10n.adminAuditAnnouncementEnded,
  AuditAction.minVersion => l10n.adminAuditMinVersion,
  AuditAction.retentionPurged => l10n.adminAuditRetentionPurged,
  AuditAction.other => entry.action,
};

/// Detaliile care spun ceva unui om: motivul, termenul, titlul, rolul, cuvântul, versiunea. Fără
/// id-uri interne.
String _detailsText(AppLocalizations l10n, AuditEntry entry) {
  final d = entry.details;
  final action = AuditAction.fromServer(entry.action);
  final until = d['until'] is String ? DateTime.tryParse(d['until']! as String)?.toLocal() : null;
  return [
    if (d['title'] case final String title) l10n.adminDetailQuoted(title),
    if (d['term'] case final String term) l10n.adminDetailQuoted(term),
    if (d['role'] case final String role) l10n.adminDetailRole(role),
    if (d['reason'] case final String reason) l10n.adminDetailReason(reason),
    if (until != null)
      l10n.adminDetailUntil(AdminDates.dayTime(l10n, until))
    else if (action == AuditAction.userSuspended)
      l10n.adminSuspendedPermanent,
    if (action == AuditAction.minVersion)
      l10n.adminDetailVersion(
        adminPlatformName(l10n, '${d['platform']}'),
        d['version'] is String ? d['version']! as String : l10n.adminVersionNone,
      ),
    if (action == AuditAction.retentionPurged)
      l10n.adminDetailRetention(_count(d['audit_log']), _count(d['suspensions']), _count(d['unconfirmed_accounts'])),
  ].join(' · ');
}

int _count(Object? value) => value is num ? value.toInt() : 0;

/// „Jurnalul acțiunilor”, doar de citit: cele mai noi întâi, câte [pageSize], cu „Mai vechi”.
class AdminAuditSection extends ConsumerStatefulWidget {
  const AdminAuditSection({super.key});

  static const int pageSize = 50;

  @override
  ConsumerState<AdminAuditSection> createState() => _AdminAuditSectionState();
}

class _AdminAuditSectionState extends ConsumerState<AdminAuditSection> {
  final List<AuditEntry> _entries = [];
  bool _loading = false;
  bool _reachedStart = false;
  AdminFailure? _failure;

  @override
  void initState() {
    super.initState();
    unawaited(_load(reset: true));
  }

  Future<void> _load({required bool reset}) async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final page = await ref
          .read(adminRepositoryProvider)
          .auditLog(beforeId: reset || _entries.isEmpty ? null : _entries.last.id, limit: AdminAuditSection.pageSize);
      if (!mounted) return;
      setState(() {
        if (reset) _entries.clear();
        _entries.addAll(page);
        _reachedStart = page.length < AdminAuditSection.pageSize;
      });
    } on AdminException catch (e) {
      if (e.failure == AdminFailure.notAdmin || e.failure == AdminFailure.mfaRequired) {
        unawaited(ref.read(adminSessionProvider.notifier).recheck());
      }
      if (mounted) setState(() => _failure = e.failure);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    final firstLoad = _entries.isEmpty && (_loading || failure != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminPageHeader(title: l10n.adminNavAudit, subtitle: l10n.adminAuditLead),
        const SizedBox(height: AppSpacing.s20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AdminButton(
            label: l10n.adminAuditReload,
            onPressed: _loading ? null : () => unawaited(_load(reset: true)),
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        if (!firstLoad)
          AdminTable(
            emptyText: l10n.adminAuditEmpty,
            columns: [
              AdminColumn(l10n.adminColWhen, flex: 16),
              AdminColumn(l10n.adminColWho, flex: 13),
              AdminColumn(l10n.adminColAction, flex: 20),
              AdminColumn(l10n.adminColTarget, flex: 13),
              AdminColumn(l10n.adminColDetails, flex: 38),
            ],
            rows: [
              for (final entry in _entries)
                [
                  Text(AdminDates.dayTime(l10n, entry.at)),
                  Text(entry.actorName ?? l10n.adminAuditSystem),
                  Text(_actionText(l10n, entry), style: AdminText.bodyStrong.withColor(AppColors.ink)),
                  Text(entry.targetName ?? l10n.adminNone),
                  Text(_detailsText(l10n, entry), style: AdminText.small.withColor(AppColors.ink2)),
                ],
            ],
          ),
        if (failure != null) ...[const SizedBox(height: AppSpacing.s12), AdminError(adminFailureText(l10n, failure))],
        const SizedBox(height: AppSpacing.s12),
        if (_loading)
          Text(l10n.adminLoading, style: AdminText.body.withColor(AppColors.ink2))
        else if (_reachedStart && _entries.isNotEmpty)
          Text(l10n.adminAuditStart, style: AdminText.small.withColor(AppColors.ink2))
        else if (!_reachedStart && _entries.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AdminButton(label: l10n.adminAuditOlder, onPressed: () => unawaited(_load(reset: false))),
          ),
      ],
    );
  }
}
