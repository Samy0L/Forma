import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';
import 'moderator_dialog.dart';
import 'suspend_dialog.dart';

/// „Localitate, județ” sau „—”.
String adminPlaceText(AppLocalizations l10n, String? locality, String? county) => switch ((locality, county)) {
  (final locality?, final county?) => l10n.adminPlace(locality, county),
  (final locality?, null) => locality,
  (null, final county?) => county,
  (null, null) => l10n.adminNone,
};

String _ageText(AppLocalizations l10n, String? group) => switch (group) {
  'under_16' => l10n.adminAgeUnder16,
  '16_17' => l10n.adminAgeTeen,
  '18_plus' => l10n.adminAgeAdult,
  _ => l10n.adminNone,
};

/// „Utilizatori și suspendări”: căutarea (prenume sau email exact, fără email în rezultate), starea
/// fiecărui cont, suspendarea și ridicarea ei (cu motiv), moderatorul local și istoricul suspendărilor.
class AdminUsersSection extends ConsumerStatefulWidget {
  const AdminUsersSection({super.key, this.initialQuery = ''});

  /// Căutarea din bara de sus.
  final String initialQuery;

  @override
  ConsumerState<AdminUsersSection> createState() => _AdminUsersSectionState();
}

class _AdminUsersSectionState extends ConsumerState<AdminUsersSection> {
  late final TextEditingController _query = TextEditingController(text: widget.initialQuery);
  String? _submitted;
  String? _queryError;
  AdminUser? _historyFor;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.trim().runes.length >= 2) _submitted = widget.initialQuery.trim();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search() {
    final query = _query.text.trim();
    setState(() {
      if (query.runes.length < 2) {
        _queryError = AppLocalizations.of(context).adminFailureQueryTooShort;
      } else {
        _queryError = null;
        _submitted = query;
      }
    });
  }

  Future<void> _lift(AdminUser user) async {
    final l10n = AppLocalizations.of(context);
    await showReasonDialog(
      context,
      title: l10n.adminLiftTitle(user.displayName),
      subtitle: l10n.adminLiftLead,
      fieldLabel: l10n.adminSuspendReason,
      confirmLabel: l10n.adminLift,
      action: (reason) => runAdminAction(ref, (r) => r.liftSuspension(user.userId, reason: reason)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submitted = _submitted;
    final queryError = _queryError;
    final historyFor = _historyFor;
    final me = switch (ref.watch(adminSessionProvider)) {
      AdminReady(:final identity) => identity.userId,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminPageHeader(title: l10n.adminNavUsers, subtitle: l10n.adminUsersLead),
        const SizedBox(height: AppSpacing.s20),
        Row(
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: AppTextField(
                  label: l10n.adminSearchLabel,
                  labelVisible: false,
                  compact: true,
                  placeholder: l10n.adminSearchPlaceholder,
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            AdminButton(label: l10n.adminSearchAction, variant: AdminButtonVariant.primary, onPressed: _search),
          ],
        ),
        if (queryError != null) ...[const SizedBox(height: AppSpacing.s8), AdminError(queryError)],
        const SizedBox(height: AppSpacing.s20),
        if (submitted == null)
          Text(l10n.adminUsersPrompt, style: AdminText.body.withColor(AppColors.ink2))
        else
          AdminAsync(
            value: ref.watch(adminUserSearchProvider(submitted)),
            onRetry: () => ref.invalidate(adminUserSearchProvider(submitted)),
            builder: (users) => AdminTable(
              emptyText: l10n.adminUsersEmpty,
              columns: [
                AdminColumn(l10n.adminColName, flex: 18),
                AdminColumn(l10n.adminColArea, flex: 18),
                AdminColumn(l10n.adminColAge, flex: 8),
                AdminColumn(l10n.adminColStatus, flex: 20),
                AdminColumn(l10n.adminColActions, flex: 32, end: true),
              ],
              rows: [
                for (final user in users)
                  [
                    AdminCellLines(
                      title: user.displayName,
                      detail: l10n.adminAccountSince(AdminDates.month(l10n, user.memberSince)),
                    ),
                    Text(adminPlaceText(l10n, user.locality, user.county)),
                    Text(_ageText(l10n, user.ageGroup)),
                    _UserStatus(user: user),
                    AdminActions(
                      children: [
                        AdminButton(
                          label: l10n.adminHistory,
                          semanticLabel: l10n.adminActionFor(l10n.adminHistory, user.displayName),
                          onPressed: () => setState(() => _historyFor = user),
                        ),
                        if (user.suspended)
                          AdminButton(
                            label: l10n.adminLiftEllipsis,
                            semanticLabel: l10n.adminActionFor(l10n.adminLift, user.displayName),
                            onPressed: () => unawaited(_lift(user)),
                          )
                        else if (!user.isAdmin && user.userId != me)
                          AdminButton(
                            label: l10n.adminSuspendEllipsis,
                            semanticLabel: l10n.adminActionFor(l10n.adminSuspend, user.displayName),
                            variant: AdminButtonVariant.danger,
                            onPressed: () =>
                                unawaited(showSuspendDialog(context, ref, userId: user.userId, name: user.displayName)),
                          ),
                        AdminButton(
                          label: l10n.adminGrantEllipsis,
                          semanticLabel: l10n.adminActionFor(l10n.adminTagModerator, user.displayName),
                          onPressed: () => unawaited(showGrantModeratorDialog(context, user: user)),
                        ),
                      ],
                    ),
                  ],
              ],
            ),
          ),
        if (historyFor != null) ...[
          const SizedBox(height: AppSpacing.s24 + AppSpacing.s4),
          AdminSubheader(
            title: l10n.adminHistoryTitle(historyFor.displayName),
            trailing: AdminButton(label: l10n.adminClose, onPressed: () => setState(() => _historyFor = null)),
          ),
          const SizedBox(height: AppSpacing.s20),
          AdminAsync(
            value: ref.watch(adminSuspensionsProvider(historyFor.userId)),
            onRetry: () => ref.invalidate(adminSuspensionsProvider(historyFor.userId)),
            builder: (list) => _SuspensionHistory(suspensions: list),
          ),
        ],
        const SizedBox(height: AppSpacing.s20),
        AdminShieldNote(l10n.adminAuditNote),
      ],
    );
  }
}

/// „ACTIV” sau „SUSPENDAT” (cu „până la …” / „suspendare definitivă”), plus „ADMIN” și „MODERATOR LOCAL”.
class _UserStatus extends StatelessWidget {
  const _UserStatus({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = [
      if (user.suspended)
        switch (user.suspendedUntil) {
          final until? => l10n.adminSuspendedUntil(AdminDates.dayTime(l10n, until)),
          null => l10n.adminSuspendedPermanent,
        },
      if (user.moderatorAreas.isNotEmpty) l10n.adminModeratorIn(user.moderatorAreas.join(', ')),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.s6,
          runSpacing: AppSpacing.s6,
          children: [
            if (user.suspended)
              AdminTag(l10n.adminTagSuspended, variant: AdminTagVariant.ink)
            else
              AdminTag(l10n.adminTagActive),
            if (user.isAdmin) AdminTag(l10n.adminTagAdmin, variant: AdminTagVariant.volt),
            if (user.moderatorAreas.isNotEmpty) AdminTag(l10n.adminTagModerator, variant: AdminTagVariant.outlined),
          ],
        ),
        for (final detail in details) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(detail, style: AdminText.micro.withColor(AppColors.ink2)),
        ],
      ],
    );
  }
}

class _SuspensionHistory extends StatelessWidget {
  const _SuspensionHistory({required this.suspensions});

  final List<AdminSuspension> suspensions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminTable(
      emptyText: l10n.adminHistoryEmpty,
      columns: [
        AdminColumn(l10n.adminColStart, flex: 16),
        AdminColumn(l10n.adminColEnd, flex: 16),
        AdminColumn(l10n.adminColReason, flex: 30),
        AdminColumn(l10n.adminColBy, flex: 12),
        AdminColumn(l10n.adminColStatus, flex: 26),
      ],
      rows: [
        for (final s in suspensions)
          [
            Text(AdminDates.dayTime(l10n, s.startsAt)),
            Text(switch (s.endsAt) {
              final end? => AdminDates.dayTime(l10n, end),
              null => l10n.adminSuspensionPermanent,
            }),
            Text(s.reason),
            Text(s.createdByName ?? l10n.adminNone),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.active)
                  AdminTag(l10n.adminSuspensionActive, variant: AdminTagVariant.ink)
                else if (s.liftedAt != null)
                  AdminTag(l10n.adminSuspensionLifted, variant: AdminTagVariant.outlined)
                else
                  AdminTag(l10n.adminSuspensionEnded),
                if (s.liftedAt case final lifted?) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    l10n.adminSuspensionLiftedDetail(AdminDates.dayTime(l10n, lifted), s.liftReason ?? l10n.adminNone),
                    style: AdminText.micro.withColor(AppColors.ink2),
                  ),
                ],
              ],
            ),
          ],
      ],
    );
  }
}
