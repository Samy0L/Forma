import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_picker.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';
import 'moderator_dialog.dart';

/// „Anunțuri pe zone”: anunțurile (active și oprite), „Anunț nou…” și „Oprește”.
class AdminAnnouncementsSection extends ConsumerWidget {
  const AdminAnnouncementsSection({super.key});

  Future<void> _end(BuildContext context, WidgetRef ref, AdminAnnouncement announcement) async {
    final l10n = AppLocalizations.of(context);
    await showActionDialog(
      context,
      title: l10n.adminEndTitle(announcement.title),
      subtitle: l10n.adminEndLead,
      confirmLabel: l10n.adminEnd,
      danger: true,
      action: () => runAdminAction(ref, (r) => r.endAnnouncement(announcement.id)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminPageHeader(title: l10n.adminNavAnnouncements, subtitle: l10n.adminAnnouncementsLead),
        const SizedBox(height: AppSpacing.s20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AdminButton(
            label: l10n.adminNewAnnouncement,
            variant: AdminButtonVariant.primary,
            onPressed: () => unawaited(showAnnouncementDialog(context)),
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        AdminAsync(
          value: ref.watch(adminAnnouncementsProvider),
          onRetry: () => ref.invalidate(adminAnnouncementsProvider),
          builder: (list) => AdminTable(
            emptyText: l10n.adminAnnouncementsEmpty,
            columns: [
              AdminColumn(l10n.adminColAnnouncement, flex: 30),
              AdminColumn(l10n.adminColArea, flex: 16),
              AdminColumn(l10n.adminColPeriod, flex: 20),
              AdminColumn(l10n.adminColBy, flex: 11),
              AdminColumn(l10n.adminColStatus, flex: 10),
              AdminColumn(l10n.adminColActions, flex: 13, end: true),
            ],
            rows: [
              for (final a in list)
                [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(a.title, style: AdminText.bodyStrong.withColor(AppColors.ink)),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        a.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AdminText.micro.withColor(AppColors.ink2),
                      ),
                    ],
                  ),
                  Text(switch ((a.areaName, a.county)) {
                    (final name?, final county?) => l10n.adminAreaOption(name, county),
                    (final name?, null) => name,
                    _ => l10n.adminAllAreas,
                  }),
                  Text(switch (a.endsAt) {
                    final end? => l10n.adminPeriodRange(
                      AdminDates.dayTime(l10n, a.startsAt),
                      AdminDates.dayTime(l10n, end),
                    ),
                    null => l10n.adminPeriodOpen(AdminDates.dayTime(l10n, a.startsAt)),
                  }),
                  Text(a.createdByName ?? l10n.adminNone),
                  a.active
                      ? AdminTag(l10n.adminStatusActive, variant: AdminTagVariant.volt)
                      : AdminTag(l10n.adminStatusEnded),
                  AdminActions(
                    children: [
                      if (a.active)
                        AdminButton(
                          label: l10n.adminEnd,
                          semanticLabel: l10n.adminActionFor(l10n.adminEnd, a.title),
                          variant: AdminButtonVariant.danger,
                          onPressed: () => unawaited(_end(context, ref, a)),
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

/// „Anunț nou”: toate zonele sau una, titlul, textul și cât stă. `true` dacă s-a publicat.
Future<bool> showAnnouncementDialog(BuildContext context) async =>
    await showAdminDialog<bool>(context, builder: (context) => const _AnnouncementDialog()) ?? false;

class _AnnouncementDialog extends ConsumerStatefulWidget {
  const _AnnouncementDialog();

  @override
  ConsumerState<_AnnouncementDialog> createState() => _AnnouncementDialogState();
}

class _AnnouncementDialogState extends ConsumerState<_AnnouncementDialog> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _allAreas = true;
  AdminArea? _area;
  AnnouncementLength _length = AnnouncementLength.week;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final area = _area;
    if (!_allAreas && area == null) {
      setState(() => _error = l10n.adminAreaRequired);
      return;
    }
    if (AnnouncementInput.check(title: _title.text, body: _body.text) case final failure?) {
      setState(() => _error = adminFailureText(l10n, failure));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final until = _length.until(ref.read(clockProvider)());
      await runAdminAction(
        ref,
        (r) => r.createAnnouncement(
          areaId: _allAreas ? null : area!.id,
          title: _title.text.trim(),
          body: _body.text.trim(),
          until: until,
        ),
      );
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
      title: l10n.adminAnnouncementDialogTitle,
      confirmLabel: l10n.adminPublish,
      error: _error,
      onConfirm: _busy ? null : () => unawaited(_confirm()),
      children: [
        AdminFieldLabel(l10n.adminAnnouncementArea),
        SegmentedControl<bool>(
          value: _allAreas,
          onChanged: (all) => setState(() => _allAreas = all),
          options: [
            SegmentedOption(value: true, label: l10n.adminAllAreas),
            SegmentedOption(value: false, label: l10n.adminAnnouncementOneArea),
          ],
        ),
        if (!_allAreas) ...[
          const SizedBox(height: AppSpacing.s12),
          AdminSearchPicker<AdminArea>(
            label: l10n.adminAreaSearchLabel,
            search: ref.read(adminRepositoryProvider).searchAreas,
            titleOf: (area) => area.name,
            detailOf: (area) => adminAreaDetail(l10n, area),
            selected: _area,
            onSelected: (area) => setState(() => _area = area),
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        AppTextField(
          label: l10n.adminAnnouncementTitleLabel,
          controller: _title,
          maxLength: AnnouncementInput.titleMax,
        ),
        const SizedBox(height: AppSpacing.s16),
        AppTextField(
          label: l10n.adminAnnouncementBodyLabel,
          controller: _body,
          maxLength: AnnouncementInput.bodyMax,
          lines: 4,
          hint: l10n.adminAnnouncementBodyHint,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppSpacing.s16),
        AdminFieldLabel(l10n.adminAnnouncementLength),
        SegmentedControl<AnnouncementLength>(
          value: _length,
          onChanged: (length) => setState(() => _length = length),
          options: [
            SegmentedOption(value: AnnouncementLength.week, label: l10n.adminSuspendWeek),
            SegmentedOption(value: AnnouncementLength.month, label: l10n.adminSuspendMonth),
            SegmentedOption(value: AnnouncementLength.open, label: l10n.adminAnnouncementOpen),
          ],
        ),
      ],
    );
  }
}
