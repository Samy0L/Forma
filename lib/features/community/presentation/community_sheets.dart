import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/email_app.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../domain/community.dart';
import '../domain/community_notices.dart';
import '../domain/community_settings.dart';
import 'community_l10n.dart';

const double _pickerRowHeight = 52;

Widget _check(BuildContext context) => AppIcon(AppIcons.check, size: 18, color: context.palette.text, strokeWidth: 2.2);

Widget _chevron(BuildContext context) => AppIcon(AppIcons.chevronRight, size: 18, color: context.palette.text3);

/// Lista anilor de naștere, de la anul curent înapoi. Fără prag afișat.
Future<int?> showBirthYearPicker(BuildContext context, {required List<int> years, int? current}) =>
    showAppBottomSheet<int>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        // Deschisă la anul ales sau, prima dată, pe la mijlocul listei (anii ~25 de ani în urmă).
        final focus = current == null ? 25 : years.indexOf(current).clamp(0, years.length - 1);
        final controller = ScrollController(initialScrollOffset: (focus - 2).clamp(0, years.length) * _pickerRowHeight);
        return AppBottomSheet(
          title: l10n.communityBirthYear,
          // O sută de ani: foaia nu urcă până sub bara de stare.
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.6,
            child: SingleChildScrollView(
              controller: controller,
              padding: const EdgeInsets.only(top: AppSpacing.s16),
              child: ListCard(
                children: [
                  for (final year in years)
                    ListRow(
                      title: '$year',
                      height: _pickerRowHeight,
                      selected: year == current,
                      trailing: year == current ? _check(context) : null,
                      onTap: () => Navigator.of(context).pop(year),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

/// „Deschide Termenii” sub reguli: regula „Fii respectuos” trimite la secțiunea „Conținut interzis și
/// urmări”. Doar cu server (Termenii în vigoare vin de acolo); altfel nu apare.
class CommunityTermsLink extends ConsumerWidget {
  const CommunityTermsLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(legalDocumentsProvider).value ?? const <LegalDocument>[];
    final terms = documents.where((d) => d.kind == ConsentKind.terms).firstOrNull;
    if (terms == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: GhostLink(
          label: AppLocalizations.of(context).communityRulesTerms,
          onPressed: () => ref.read(linkOpenerProvider).open(terms.url),
        ),
      ),
    );
  }
}

/// Regulile grupului. Cu [accept], foaia cere acceptarea (înainte de primul mesaj): `true` =
/// „Accept regulile”.
Future<bool> showRulesSheet(BuildContext context, {bool accept = false}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppBottomSheet(
          title: l10n.communityRulesTitle,
          subtitle: accept ? l10n.communityRulesAcceptLead : null,
          footer: accept
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton.centered(
                      label: l10n.communityRulesAccept,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    GhostLink(label: l10n.actionCancel, onPressed: () => Navigator.of(context).pop(false)),
                  ],
                )
              : null,
          child: Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: AppSpacing.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StepList(steps: communityRules(l10n)),
                  const CommunityTermsLink(),
                ],
              ),
            ),
          ),
        );
      },
    ) ??
    false;

/// Ce s-a ales în foaia ⓘ.
enum CommunityInfoAction { communities, changeLocality, rules, blocked, moderation }

/// ⓘ: „Comunitățile tale” („1 din 2”), localitatea contului (cu „Schimbă”, doar cu cont), regulile,
/// persoanele blocate și, doar pentru moderatorii locali, „Moderare” cu numărul mesajelor de verificat.
/// [zone] e comunitatea „Acasă” (a localității contului), chiar dacă pe ecran e cea de-a doua.
Future<CommunityInfoAction?> showCommunityInfo(
  BuildContext context, {
  required CommunityZone zone,
  int? communityCount,
  required CommunitySettings settings,
  required bool canChangeLocality,
  int? moderationOpen,
}) => showAppBottomSheet<CommunityInfoAction>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final blocked = settings.blocked;
    void pick(CommunityInfoAction action) => Navigator.of(context).pop(action);
    return AppBottomSheet(
      title: l10n.communityInfoTitle,
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s16),
          child: ListCard(
            children: [
              if (communityCount != null)
                ListRow(
                  title: l10n.communitiesTitle,
                  subtitle: l10n.communityCountOfTwo(communityCount),
                  trailing: _chevron(context),
                  onTap: () => pick(CommunityInfoAction.communities),
                ),
              ListRow(
                leading: const ListRowIcon(AppIcons.mapPin),
                title: l10n.communityLocalityRow(zoneName(l10n, zone)),
                subtitle: l10n.communityMemberCount(zone.members),
                trailing: canChangeLocality
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.communityChange, style: AppTypography.small.withColor(p.text2)),
                          const SizedBox(width: AppSpacing.s4),
                          _chevron(context),
                        ],
                      )
                    : null,
                onTap: canChangeLocality ? () => pick(CommunityInfoAction.changeLocality) : null,
              ),
              ListRow(
                title: l10n.communityRulesTitle,
                trailing: _chevron(context),
                onTap: () => pick(CommunityInfoAction.rules),
              ),
              ListRow(
                title: l10n.communityBlockedPeople,
                subtitle: blocked.isEmpty ? l10n.communityBlockedNone : blocked.map((b) => b.name).join(', '),
                trailing: _chevron(context),
                onTap: () => pick(CommunityInfoAction.blocked),
              ),
              if (moderationOpen != null)
                ListRow(
                  title: l10n.moderationRow,
                  subtitle: l10n.moderationRowCount(moderationOpen),
                  trailing: _chevron(context),
                  onTap: () => pick(CommunityInfoAction.moderation),
                ),
            ],
          ),
        ),
      ),
    );
  },
);

/// Persoanele blocate, fiecare cu „Deblochează”. Foaia rămâne deschisă după deblocare.
Future<void> showBlockedPeople(
  BuildContext context, {
  required List<BlockedMember> Function() blocked,
  required Future<void> Function(BlockedMember member) onUnblock,
}) => showAppBottomSheet<void>(
  context: context,
  builder: (context) => StatefulBuilder(
    builder: (context, setState) {
      final l10n = AppLocalizations.of(context);
      final people = blocked();
      return AppBottomSheet(
        title: l10n.communityBlockedPeople,
        child: Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: AppSpacing.s16),
            child: ListCard(
              children: people.isEmpty
                  ? [ListMessageRow(l10n.communityBlockedEmpty)]
                  : [
                      for (final member in people)
                        ListRow(
                          title: member.name,
                          trailing: Semantics(
                            label: l10n.communityUnblockName(member.name),
                            excludeSemantics: true,
                            button: true,
                            child: CompactButton(
                              label: l10n.communityUnblock,
                              onPressed: () async {
                                await onUnblock(member);
                                setState(() {});
                              },
                            ),
                          ),
                        ),
                    ],
            ),
          ),
        ),
      );
    },
  ),
);

/// Rezultatul foii de raportare.
sealed class ReportChoice {
  const ReportChoice();
}

class ReportMessage extends ReportChoice {
  const ReportMessage(this.reason);

  final ReportReason reason;
}

class BlockAuthor extends ReportChoice {
  const BlockAuthor();
}

/// „Raportează mesajul”: motivul, apoi „Raportează”; dedesubt „Blochează pe {nume}”.
Future<ReportChoice?> showReportSheet(BuildContext context, {required CommunityMember author}) =>
    showAppBottomSheet<ReportChoice>(
      context: context,
      builder: (context) => _ReportSheet(author: author),
    );

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.author});

  final CommunityMember author;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  ReportReason? _reason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reason = _reason;
    return AppBottomSheet(
      title: l10n.communityReportTitle,
      subtitle: l10n.communityReportLead,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton.centered(
            label: l10n.communityReportConfirm,
            onPressed: reason == null ? null : () => Navigator.of(context).pop(ReportMessage(reason)),
          ),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(
            label: l10n.communityBlockName(widget.author.name),
            destructive: true,
            onPressed: () => Navigator.of(context).pop(const BlockAuthor()),
          ),
        ],
      ),
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s16),
          child: ListCard(
            children: [
              for (final r in ReportReason.values)
                ListRow(
                  title: reportReasonLabel(l10n, r),
                  height: _pickerRowHeight,
                  selected: r == reason,
                  trailing: r == reason ? _check(context) : null,
                  onTap: () => setState(() => _reason = r),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// „Blochezi pe {nume}?”. `true` = „Blochează”.
Future<bool> showBlockConfirm(BuildContext context, {required CommunityMember member}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppBottomSheet(
          title: l10n.communityBlockTitle(member.name),
          subtitle: l10n.communityBlockBody,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButton.centered(
                label: l10n.communityBlockConfirm,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: AppSpacing.s4),
              GhostLink(label: l10n.actionCancel, onPressed: () => Navigator.of(context).pop(false)),
            ],
          ),
          child: const SizedBox.shrink(),
        );
      },
    ) ??
    false;

/// „Partajează ultimul antrenament”: previzualizarea cardului, apoi „Partajează în {grup}”.
/// Fără antrenament terminat, doar explicația. `true` = „Partajează”.
Future<bool> showShareWorkoutSheet(
  BuildContext context, {
  required String groupName,
  required String? title,
  required String? subtitle,
}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final canShare = title != null && subtitle != null;
        return AppBottomSheet(
          title: l10n.communityShareTitle,
          subtitle: l10n.communityShareLead,
          footer: canShare
              ? PrimaryButton.centered(
                  label: l10n.communityShareConfirm(groupName),
                  onPressed: () => Navigator.of(context).pop(true),
                )
              : null,
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s16),
            child: canShare
                ? ActivityCard(
                    initials: l10n.communityYouInitials,
                    title: title,
                    subtitle: subtitle,
                    actionLabel: l10n.communityCheer(0),
                    onAction: null,
                  )
                : InlineNote(icon: AppIcons.info, style: InlineNoteStyle.body, text: l10n.communityShareNone),
          ),
        );
      },
    ) ??
    false;

/// „Ce înseamnă?”, sub mesajul tău ascuns: un moderator îl verifică; dacă respectă regulile,
/// devine vizibil pentru toți.
Future<void> showHiddenExplained(BuildContext context) => showAppBottomSheet<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet(
      title: l10n.communityHiddenTitle,
      subtitle: l10n.communityHiddenBody,
      footer: PrimaryButton.centered(label: l10n.communityResetOk, onPressed: () => Navigator.of(context).pop()),
      child: const SizedBox.shrink(),
    );
  },
);

/// O dată, după ce `community.json` s-a resetat.
Future<void> showCommunityResetNotice(BuildContext context) => showAppBottomSheet<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet(
      title: l10n.communityResetTitle,
      subtitle: l10n.communityResetBody,
      footer: PrimaryButton.centered(label: l10n.communityResetOk, onPressed: () => Navigator.of(context).pop()),
      child: const SizedBox.shrink(),
    );
  },
);

/// Anunțul întreg, de pe bannerul de deasupra chatului.
Future<void> showAnnouncement(BuildContext context, CommunityAnnouncement announcement) => showAppBottomSheet<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet(
      title: announcement.title,
      subtitle: announcement.body,
      footer: PrimaryButton.centered(label: l10n.communityAnnouncementOk, onPressed: () => Navigator.of(context).pop()),
      child: const SizedBox.shrink(),
    );
  },
);

/// Profil: „Am greșit anul nașterii”. `true` = „Corectează anul”.
Future<bool> showCorrectAgeConfirm(BuildContext context) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppBottomSheet(
          title: l10n.communityCorrectAgeTitle,
          subtitle: l10n.communityCorrectAgeBody,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButton.centered(
                label: l10n.communityCorrectAgeConfirm,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: AppSpacing.s4),
              GhostLink(label: l10n.actionCancel, onPressed: () => Navigator.of(context).pop(false)),
            ],
          ),
          child: const SizedBox.shrink(),
        );
      },
    ) ??
    false;
