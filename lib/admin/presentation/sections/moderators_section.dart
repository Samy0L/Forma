import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';
import 'moderator_dialog.dart';

/// „Moderatori locali”: cine moderează ce zonă, de când, dacă rolul se aplică acum; adăugarea și
/// retragerea rolului.
class AdminModeratorsSection extends ConsumerWidget {
  const AdminModeratorsSection({super.key});

  Future<void> _revoke(BuildContext context, WidgetRef ref, AdminLocalModerator moderator) async {
    final l10n = AppLocalizations.of(context);
    await showActionDialog(
      context,
      title: l10n.adminRevokeTitle(moderator.displayName, moderator.areaName),
      subtitle: l10n.adminRevokeLead,
      confirmLabel: l10n.adminRevoke,
      danger: true,
      action: () => runAdminAction(ref, (r) => r.revokeModerator(moderator.userId, moderator.areaId)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminPageHeader(title: l10n.adminNavModerators, subtitle: l10n.adminModeratorsLead),
        const SizedBox(height: AppSpacing.s20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AdminButton(
            label: l10n.adminAddModerator,
            variant: AdminButtonVariant.primary,
            onPressed: () => unawaited(showGrantModeratorDialog(context)),
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        AdminAsync(
          value: ref.watch(adminModeratorsProvider),
          onRetry: () => ref.invalidate(adminModeratorsProvider),
          builder: (moderators) => AdminTable(
            emptyText: l10n.adminModeratorsEmpty,
            columns: [
              AdminColumn(l10n.adminColName, flex: 20),
              AdminColumn(l10n.adminColArea, flex: 22),
              AdminColumn(l10n.adminColSince, flex: 14),
              AdminColumn(l10n.adminColStatus, flex: 22),
              AdminColumn(l10n.adminColActions, flex: 18, end: true),
            ],
            rows: [
              for (final moderator in moderators)
                [
                  Text(moderator.displayName, style: AdminText.bodyStrong.withColor(AppColors.ink)),
                  Text(l10n.adminAreaOption(moderator.areaName, moderator.county)),
                  Text(AdminDates.day(l10n, moderator.grantedAt)),
                  moderator.active
                      ? AdminTag(l10n.adminStatusActive, variant: AdminTagVariant.volt)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AdminTag(l10n.adminModeratorInactive),
                            const SizedBox(height: AppSpacing.s4),
                            Text(l10n.adminModeratorInactiveNote, style: AdminText.micro.withColor(AppColors.ink2)),
                          ],
                        ),
                  AdminActions(
                    children: [
                      AdminButton(
                        label: l10n.adminRevoke,
                        semanticLabel: l10n.adminActionFor(
                          l10n.adminRevoke,
                          l10n.adminAreaOption(moderator.displayName, moderator.areaName),
                        ),
                        variant: AdminButtonVariant.danger,
                        onPressed: () => unawaited(_revoke(context, ref, moderator)),
                      ),
                    ],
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
