import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/community.dart';
import '../domain/moderation.dart';
import 'community_l10n.dart';
import 'community_providers.dart';

/// „Moderare”, doar pentru moderatorii locali: mesajele raportate din grupurile zonei lor și cele
/// ascunse de moderare. Fără design propriu: compus din componentele existente.
class ModerationScreen extends ConsumerWidget {
  const ModerationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final summary = ref.watch(moderationSummaryProvider);
    final areas = summary.value?.areas ?? const [];
    // Rolul luat între timp (de admin, după o mutare): doar explicația.
    final lost = summary.hasValue && summary.value == null;
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        ScreenHeader(title: l10n.moderationTitle),
        const SizedBox(height: AppSpacing.s18),
        if (lost)
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.lock, style: InlineNoteStyle.body, text: l10n.moderationFailureNotAllowed),
          )
        else ...[
          if (areas.isNotEmpty) ...[
            Text(
              l10n.moderationLead(areas.map((a) => a.name).join(', ')),
              style: AppTypography.small.withColor(p.text2),
            ),
            const SizedBox(height: AppSpacing.s20),
          ],
          SectionLabel(l10n.moderationOpen),
          const _CaseList(view: ModerationView.open),
          const SizedBox(height: AppSpacing.s20),
          SectionLabel(l10n.moderationHidden),
          const _CaseList(view: ModerationView.hidden),
          const SizedBox(height: AppSpacing.s16),
          InlineNote(icon: AppIcons.shield, text: l10n.moderationNote),
        ],
      ],
    );
  }
}

class _CaseList extends ConsumerWidget {
  const _CaseList({required this.view});

  final ModerationView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cases = ref.watch(moderationCasesProvider(view));
    if (cases.hasValue) {
      final items = cases.value!;
      if (items.isEmpty) {
        return InlineNote(
          icon: AppIcons.check,
          text: view == ModerationView.open ? l10n.moderationEmpty : l10n.moderationHiddenEmpty,
        );
      }
      return ListCard(children: [for (final item in items) _CaseRow(item: item)]);
    }
    if (cases.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InlineNote(icon: AppIcons.alert, text: l10n.communityLoadFailed),
          GhostLink(label: l10n.accountRetry, onPressed: () => ref.invalidate(moderationCasesProvider(view))),
        ],
      );
    }
    return const SizedBox(height: AppSizes.minTouchTarget);
  }
}

/// Textul mesajului (sau cardul de antrenament, pe un rând).
String _caseText(AppLocalizations l10n, ModerationCase item) => switch (item.workoutTitle) {
  final title? => [
    title,
    activitySubtitle(l10n, exercises: item.exerciseCount ?? 0, records: item.newRecords ?? 0),
  ].join(' · '),
  null => item.text ?? '',
};

/// „Ana P. · 09:30 · Începători”; în altă zi, cu data.
String _caseMeta(AppLocalizations l10n, ModerationCase item, DateTime now) {
  final at = item.createdAt;
  final sameDay = at.year == now.year && at.month == now.month && at.day == now.day;
  final time = sameDay ? chatTime(l10n, at) : DateFormat('d MMM, HH:mm', l10n.localeName).format(at);
  final group = switch (item.groupKind) {
    GroupKind.general => item.areaName,
    GroupKind.beginners => l10n.communityGroupBeginners,
    GroupKind.home => l10n.communityGroupHome,
  };
  return l10n.moderationMeta(item.authorName ?? l10n.moderationAuthorDeleted, time, group);
}

/// „2 raportări · Spam sau reclamă, Hărțuire sau insulte”.
String _caseReasons(AppLocalizations l10n, ModerationCase item) => [
  if (item.openReports > 0) l10n.moderationReports(item.openReports),
  [
    for (final reason in item.reasons) reportReasonLabel(l10n, reason),
    if (item.filtered) l10n.moderationFiltered,
    if (item.blocked) l10n.moderationBlocked,
  ].join(', '),
].where((part) => part.isNotEmpty).join(' · ');

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.status});

  final ModerationStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, variant) = switch (status) {
      ModerationStatus.inReview => (l10n.moderationStatusInReview, AppTagVariant.volt),
      ModerationStatus.autoHidden => (l10n.moderationStatusAutoHidden, AppTagVariant.ink),
      ModerationStatus.hiddenByModerator => (l10n.moderationStatusHidden, AppTagVariant.outlined),
    };
    return AppTag(label: label.toUpperCase(), variant: variant, size: AppTagSize.sm);
  }
}

class _CaseRow extends ConsumerWidget {
  const _CaseRow({required this.item});

  final ModerationCase item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final reasons = _caseReasons(l10n, item);
    return Pressable(
      onTap: () => unawaited(showModerationCase(context, ref, item)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusTag(status: item.status),
              const SizedBox(height: AppSpacing.s6),
              Text(
                _caseText(l10n, item),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyStrong.withColor(p.text),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(_caseMeta(l10n, item, ref.watch(clockProvider)()), style: AppTypography.caption.withColor(p.text2)),
              if (reasons.isNotEmpty) Text(reasons, style: AppTypography.caption.withColor(p.text2)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Foaia unui caz: mesajul, motivele și deciziile posibile. Refuzurile se arată în foaie.
Future<void> showModerationCase(BuildContext context, WidgetRef ref, ModerationCase item) => showAppBottomSheet<void>(
  context: context,
  builder: (context) => _CaseSheet(item: item),
);

class _CaseSheet extends ConsumerStatefulWidget {
  const _CaseSheet({required this.item});

  final ModerationCase item;

  @override
  ConsumerState<_CaseSheet> createState() => _CaseSheetState();
}

class _CaseSheetState extends ConsumerState<_CaseSheet> {
  bool _busy = false;
  String? _failure;

  Future<void> _apply(ModerationAction action) async {
    final l10n = AppLocalizations.of(context);
    final view = View.of(context);
    final direction = Directionality.of(context);
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(moderationActionsProvider).apply(widget.item, action);
      if (!mounted) return;
      unawaited(
        SemanticsService.sendAnnouncement(
          view,
          action == ModerationAction.hide ? l10n.moderationHiddenDone : l10n.moderationRestoredDone,
          direction,
        ),
      );
      Navigator.of(context).pop();
    } on ModerationException catch (e) {
      if (!mounted) return;
      setState(
        () => _failure = switch (e.failure) {
          ModerationFailure.stale => l10n.moderationFailureStale,
          ModerationFailure.notAllowed => l10n.moderationFailureNotAllowed,
          ModerationFailure.network => l10n.moderationFailureNetwork,
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _label(AppLocalizations l10n, ModerationAction action) => switch ((action, widget.item.status)) {
    (ModerationAction.hide, ModerationStatus.autoHidden) => l10n.moderationKeepHidden,
    (ModerationAction.hide, _) => l10n.moderationHide,
    (ModerationAction.restore, ModerationStatus.inReview) => l10n.moderationDismiss,
    (ModerationAction.restore, _) => l10n.moderationRestore,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final item = widget.item;
    final actions = item.actions;
    final reasons = _caseReasons(l10n, item);
    final failure = _failure;
    return AppBottomSheet(
      title: item.status == ModerationStatus.inReview ? l10n.moderationCaseTitle : l10n.moderationCaseHiddenTitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null) ...[
            Semantics(
              liveRegion: true,
              child: InlineNote(icon: AppIcons.alert, style: InlineNoteStyle.body, text: failure),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          for (final (index, action) in actions.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s8),
            if (index == 0)
              PrimaryButton.centered(label: _label(l10n, action), onPressed: _busy ? null : () => _apply(action))
            else
              SecondaryButton(label: _label(l10n, action), onPressed: _busy ? null : () => _apply(action)),
          ],
        ],
      ),
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
                decoration: BoxDecoration(
                  color: p.surface,
                  border: Border.all(color: p.line),
                  borderRadius: AppRadii.circular(AppRadii.button),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatusTag(status: item.status),
                    const SizedBox(height: AppSpacing.s8),
                    Text(_caseText(l10n, item), style: AppTypography.body.withColor(p.text)),
                    const SizedBox(height: AppSpacing.s6),
                    Text(_caseMeta(l10n, item, ref.watch(clockProvider)()), style: AppTypography.caption.withColor(p.text2)),
                    if (reasons.isNotEmpty) Text(reasons, style: AppTypography.caption.withColor(p.text2)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s14),
              InlineNote(
                icon: AppIcons.info,
                text: item.authorDeleted ? l10n.moderationCaseAuthorDeleted : l10n.moderationCaseExplain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
