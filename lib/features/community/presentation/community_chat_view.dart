import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/locality_change.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../domain/community.dart';
import '../domain/community_notices.dart';
import '../domain/workout_share.dart';
import 'community_l10n.dart';
import 'community_providers.dart';
import 'community_screen.dart';
import 'community_sheets.dart';

/// Chatul grupului (Comunitate.dc.html): antetul cu zona și ⓘ, pastilele grupurilor, nota
/// „Grup moderat.”, mesajele și bara de scriere.
class CommunityChatView extends ConsumerStatefulWidget {
  const CommunityChatView({super.key, required this.zone});

  final CommunityZone zone;

  @override
  ConsumerState<CommunityChatView> createState() => _CommunityChatViewState();
}

class _CommunityChatViewState extends ConsumerState<CommunityChatView> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  String? _groupId;

  /// De ce n-a plecat ultimul mesaj; dispare când se schimbă textul.
  ChatSendException? _sendFailure;

  CommunityGroup get _group {
    final groups = widget.zone.groups;
    return groups.firstWhere((g) => g.id == _groupId, orElse: () => groups.first);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Regulile se acceptă înainte de primul mesaj sau de prima partajare.
  Future<bool> _ensureRules() async {
    if (ref.read(communitySettingsProvider).canPost) return true;
    final accepted = await showRulesSheet(context, accept: true);
    if (accepted) await ref.read(communitySettingsProvider.notifier).acceptRules();
    return accepted;
  }

  Future<void> _send() async {
    final text = _text.text;
    if (ChatText.normalize(text) == null || !await _ensureRules()) return;
    try {
      await ref.read(chatRepositoryProvider).send(_group.id, text);
    } on ChatSendException catch (e) {
      // Textul rămâne în câmp, cu motivul dedesubt.
      if (mounted) setState(() => _sendFailure = e);
      return;
    }
    // Fără textul mesajului și fără grup: doar că a plecat un mesaj.
    ref.read(telemetryProvider).track(TelemetryEvent.communityMessageSent());
    _text.clear();
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final share = WorkoutShare.latest(ref.read(workoutHistoryProvider));
    final title = share?.log.session.label(l10n);
    final ok = await showShareWorkoutSheet(
      context,
      groupName: groupName(l10n, widget.zone, _group),
      title: title == null ? null : l10n.communityYouFinished(title),
      subtitle: share == null ? null : activitySubtitle(l10n, exercises: share.exercises, records: share.records),
    );
    if (!ok || share == null || title == null || !mounted || !await _ensureRules()) return;
    try {
      await ref
          .read(chatRepositoryProvider)
          .shareWorkout(_group.id, title: title, exerciseCount: share.exercises, newRecords: share.records);
    } on ChatSendException catch (e) {
      if (mounted) setState(() => _sendFailure = e);
    }
  }

  Future<void> _report(ChatItem item) async {
    final l10n = AppLocalizations.of(context);
    unawaited(HapticFeedback.mediumImpact());
    final choice = await showReportSheet(context, author: item.author);
    if (!mounted) return;
    final settings = ref.read(communitySettingsProvider.notifier);
    switch (choice) {
      case ReportMessage(:final reason):
        await settings.report(item, reason);
        if (mounted) announce(context, l10n.communityReportedAnnounce);
      case BlockAuthor():
        if (!await showBlockConfirm(context, member: item.author)) return;
        await settings.block(item.author, messageId: item.id);
        if (mounted) announce(context, l10n.communityBlockedAnnounce(item.author.name));
      case null:
        return;
    }
  }

  Future<void> _info() async {
    final settings = ref.read(communitySettingsProvider);
    final moderationOpen = ref.read(moderationSummaryProvider).value?.open;
    // Data viitoare, numărul e proaspăt (alt moderator poate să fi decis între timp).
    ref.invalidate(moderationSummaryProvider);
    final mine = ref.read(myCommunitiesProvider).value;
    final action = await showCommunityInfo(
      context,
      zone: mine?.home ?? widget.zone,
      communityCount: mine?.communities.length,
      settings: settings,
      canChangeLocality: ref.read(accountsAvailableProvider),
      moderationOpen: moderationOpen,
    );
    if (!mounted) return;
    final controller = ref.read(communitySettingsProvider.notifier);
    switch (action) {
      case CommunityInfoAction.communities:
        await context.push(AppRoutes.communityCommunities);
      case CommunityInfoAction.changeLocality:
        await changeProfileLocality(context, ref);
      case CommunityInfoAction.rules:
        await showRulesSheet(context);
      case CommunityInfoAction.blocked:
        await showBlockedPeople(
          context,
          blocked: () => ref.read(communitySettingsProvider).blocked,
          onUnblock: (member) => controller.unblock(member.id),
        );
      case CommunityInfoAction.moderation:
        await context.push<void>(AppRoutes.communityModeration);
      case null:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final group = _group;
    // Pentru moderatorii locali, rândul „Moderare” din ⓘ: numărul se încarcă odată cu chatul.
    ref.listen(moderationSummaryProvider, (_, _) {});
    final items = ref.watch(visibleChatProvider(group.id));
    final announcement = ref.watch(visibleAnnouncementProvider);
    final text = _text.text;
    final normalized = ChatText.normalize(text);
    final tooLong = normalized == null && text.trim().isNotEmpty;
    final failure = _sendFailure;
    final note = tooLong
        ? l10n.communityTooLong(ChatText.maxLength)
        : failure == null
        ? null
        : sendFailureText(l10n, failure);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: p.background,
        child: SafeArea(
          bottom: false,
          // Cu tastatura deschisă pe un ecran mic, titlul și nota de moderare se ascund, ca să
          // rămână loc pentru conversație.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < _compactHeight;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (compact)
                    const SizedBox(height: AppSpacing.s8 - _pillsExtra)
                  else ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.pageTabs, AppSpacing.s8, AppSpacing.pageTabs, 0),
                      child: _Header(
                        zone: widget.zone,
                        communities: ref.watch(myCommunitiesProvider).value?.communities ?? const [],
                        onSelect: (id) => unawaited(ref.read(communitySettingsProvider.notifier).selectArea(id)),
                        onInfo: () => unawaited(_info()),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12 - _pillsExtra),
                  ],
                  _GroupPills(zone: widget.zone, selected: group.id, onSelected: (id) => setState(() => _groupId = id)),
                  if (!compact)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageTabs,
                        AppSpacing.s10 - _pillsExtra,
                        AppSpacing.pageTabs,
                        0,
                      ),
                      child: const _ModeratedNote(),
                    ),
                  if (!compact && announcement != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.pageTabs, AppSpacing.s8, AppSpacing.pageTabs, 0),
                      child: _AnnouncementBanner(announcement: announcement),
                    ),
                  Expanded(
                    child: switch (items) {
                      AsyncData(value: final list) when list.isEmpty => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.pageTabs),
                          child: Text(
                            l10n.communityEmptyGroup,
                            textAlign: TextAlign.center,
                            style: AppTypography.small.withColor(p.text2),
                          ),
                        ),
                      ),
                      AsyncData(value: final list) => _ChatList(groupId: group.id, items: list, onReport: _report),
                      // Pe ecranul mic cu text mare, locul dintre bara de sus și cea de scris e mic: derulează.
                      AsyncError() => Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.pageTabs),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.communityLoadFailed,
                                textAlign: TextAlign.center,
                                style: AppTypography.small.withColor(p.text2),
                              ),
                              GhostLink(
                                label: l10n.accountRetry,
                                onPressed: () => ref.invalidate(chatItemsProvider(group.id)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _ => const SizedBox.shrink(),
                    },
                  ),
                  if (note != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.s16, 0, AppSpacing.s16, AppSpacing.s8),
                      child: Semantics(
                        liveRegion: true,
                        child: InlineNote(icon: AppIcons.alert, text: note),
                      ),
                    ),
                  ChatComposer(
                    controller: _text,
                    focusNode: _focus,
                    placeholder: l10n.communityMessagePlaceholder,
                    fieldLabel: l10n.communityMessageLabel,
                    attachLabel: l10n.actionAttach,
                    sendLabel: l10n.actionSend,
                    maxLength: ChatText.maxLength,
                    onAttach: () => unawaited(_share()),
                    onSend: normalized == null ? null : () => unawaited(_send()),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Sub această înălțime (practic doar cu tastatura deschisă), chatul trece în forma compactă.
  static const double _compactHeight = 480;

  String _lastText = '';

  @override
  void initState() {
    super.initState();
    // „Trimite” se activează / dezactivează după text; un text nou șterge motivul refuzului.
    _text.addListener(() {
      setState(() {
        if (_text.text != _lastText) _sendFailure = null;
        _lastText = _text.text;
      });
    });
    // Blocările făcute pe alt telefon (doar cu server).
    unawaited(ref.read(communitySettingsProvider.notifier).syncWithServer());
  }
}

/// Cât e rândul pastilelor mai înalt decât pastilele (36): lista e cât zona de atingere (48),
/// ca zona să nu fie tăiată de marginile listei; spațiile de deasupra și de dedesubt scad cu tot atât.
const double _pillsExtra = (AppSizes.touchZone - AppSizes.chipMedium) / 2;

/// „COMUNITATE” + ⓘ; „Cluj-Napoca · 128 membri”; „Grupul localității din profilul tău.”. Cu două
/// comunități (ComunitateDoua.dc.html): comutatorul („Acasă” / „Unde studiezi”) și, sub el, județul,
/// membrii și „zonă aproximativă”.
class _Header extends StatelessWidget {
  const _Header({required this.zone, required this.communities, required this.onSelect, required this.onInfo});

  final CommunityZone zone;
  final List<CommunityMembership> communities;
  final ValueChanged<String> onSelect;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final two = communities.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.tabCommunity.toUpperCase(),
                  style: AppTypography.archivo(size: 36, weight: 850, width: 68, height: 1).withColor(p.text),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            AppIconButton(
              icon: AppIcons.info,
              semanticLabel: two ? l10n.communityInfoTwo : l10n.communityInfo,
              onPressed: onInfo,
            ),
          ],
        ),
        if (two) ...[
          const SizedBox(height: AppSpacing.s12),
          CommunitySwitcher(communities: communities, selected: zone.id, onSelected: onSelect),
          const SizedBox(height: AppSpacing.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: AppIcon(AppIcons.mapPin, size: 14, color: p.text2),
              ),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(
                  zoneMeta(l10n, zone),
                  style: AppTypography.interNormal(size: 13).withColor(p.text2),
                ),
              ),
            ],
          ),
        ] else
          ..._singleZone(context, l10n, p),
      ],
    );
  }

  List<Widget> _singleZone(BuildContext context, AppLocalizations l10n, AppPalette p) => [
        const SizedBox(height: AppSpacing.s8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AppIcon(AppIcons.mapPin, size: 16, color: p.text),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: zoneName(l10n, zone),
                      style: AppTypography.inter(size: 14, weight: 600).withColor(p.text),
                    ),
                    TextSpan(text: '  ${l10n.communityMembers(memberCount(l10n, zone.members))}'),
                  ],
                ),
                style: AppTypography.inter(size: 14).withColor(p.text2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Text(l10n.communityApproximateNote, style: AppTypography.micro.withColor(p.text2)),
        ),
      ];
}

/// Comutatorul dintre cele două comunități (`role="tablist"`): fundal `track`, rază 16, padding 4; fila
/// aleasă albă, cu umbra segmentului; eticheta („ACASĂ” / „UNDE STUDIEZI”) și numele.
class CommunitySwitcher extends StatelessWidget {
  const CommunitySwitcher({super.key, required this.communities, required this.selected, required this.onSelected});

  final List<CommunityMembership> communities;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Semantics(
      container: true,
      label: l10n.communitySwitcherLabel,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.card)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < communities.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: _SwitcherTab(
                    community: communities[i],
                    selected: communities[i].zone.id == selected,
                    onSelected: onSelected,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitcherTab extends StatelessWidget {
  const _SwitcherTab({required this.community, required this.selected, required this.onSelected});

  final CommunityMembership community;
  final bool selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final role = community.home ? l10n.communityHomeRole : l10n.communitySecondRole;
    final name = zoneName(l10n, community.zone);
    return Pressable(
      onTap: selected ? null : () => onSelected(community.zone.id),
      dimWhenDisabled: false,
      selected: selected,
      semanticLabel: '$role, $name',
      excludeChildSemantics: true,
      touchZone: const Size(0, AppSizes.touchZone),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10, vertical: AppSpacing.s6),
        decoration: BoxDecoration(
          color: selected ? p.segmentActive : AppColors.transparent,
          borderRadius: AppRadii.circular(AppRadii.control),
          boxShadow: selected && !p.isDark
              ? const [BoxShadow(color: AppColors.segmentShadow, offset: Offset(0, 1), blurRadius: 2)]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.interNormal(size: 11, weight: 700, letterSpacingEm: 0.05).withColor(p.text2),
            ),
            const SizedBox(height: 1),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.inter(size: 15, weight: 600, lineHeight: 19).withColor(p.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastilele grupurilor, derulabile pe orizontală (`role="tablist"`).
class _GroupPills extends StatelessWidget {
  const _GroupPills({required this.zone, required this.selected, required this.onSelected});

  final CommunityZone zone;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final groups = zone.groups;
    return Semantics(
      label: l10n.communityGroupsOf(zoneName(l10n, zone)),
      container: true,
      child: SizedBox(
        height: AppSizes.touchZone,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageTabs),
          itemCount: groups.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s8),
          itemBuilder: (context, i) => Center(
            child: AppChip(
              label: groupName(l10n, zone, groups[i]),
              selected: groups[i].id == selected,
              role: AppChipRole.tab,
              onTap: () => onSelected(groups[i].id),
            ),
          ),
        ),
      ),
    );
  }
}

/// „Grup moderat. Ține apăsat un mesaj ca să-l raportezi.” pe `track`, rază 12, min. 44.
class _ModeratedNote extends StatelessWidget {
  const _ModeratedNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.control),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s6),
      decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.control)),
      child: Row(
        children: [
          AppIcon(AppIcons.shield, size: 16, color: p.text),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.communityModeratedStrong, style: const TextStyle().withWeight(600)),
                  TextSpan(text: ' ${l10n.communityModeratedText}'),
                ],
              ),
              style: AppTypography.inter(size: 13).withColor(p.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Anunțul echipei pentru zonă: titlul și începutul textului; atins, anunțul întreg; „×” îl
/// ascunde pe acest telefon.
class _AnnouncementBanner extends ConsumerWidget {
  const _AnnouncementBanner({required this.announcement});

  final CommunityAnnouncement announcement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.communityAnnouncementLabel,
      child: Callout(
        icon: AppIcons.bell,
        // Titlul și textul stau pe același rând: titlul se termină cu punct.
        strong: RegExp(r'[.!?:…]$').hasMatch(announcement.title) ? announcement.title : '${announcement.title}.',
        text: announcement.body,
        maxLines: 3,
        onTap: () => unawaited(showAnnouncement(context, announcement)),
        onClose: () => unawaited(ref.read(communitySettingsProvider.notifier).dismissAnnouncement(announcement.id)),
        closeLabel: l10n.communityAnnouncementClose,
      ),
    );
  }
}

/// Mesajele, de jos în sus: lista pornește de la cel mai nou. Aproape de capătul de sus se cer
/// mesajele mai vechi (o pagină odată, până nu mai sunt), fără element vizual nou.
class _ChatList extends ConsumerStatefulWidget {
  const _ChatList({required this.groupId, required this.items, required this.onReport});

  final String groupId;
  final List<ChatItem> items;
  final void Function(ChatItem item) onReport;

  @override
  ConsumerState<_ChatList> createState() => _ChatListState();
}

class _ChatListState extends ConsumerState<_ChatList> {
  /// Cât mai e până sus când se cere pagina următoare.
  static const double _olderThreshold = 600;

  bool _loadingOlder = false;
  bool _noMoreOlder = false;

  @override
  void didUpdateWidget(_ChatList old) {
    super.didUpdateWidget(old);
    if (old.groupId != widget.groupId) _noMoreOlder = false;
  }

  /// La derulare și când se schimbă lungimea listei (și o primă pagină care nu umple ecranul).
  bool _onScroll(Notification notification) {
    final metrics = switch (notification) {
      ScrollNotification(:final metrics) || ScrollMetricsNotification(:final metrics) => metrics,
      _ => null,
    };
    // Lista e întoarsă: „după” înseamnă spre mesajele mai vechi, sus.
    if (metrics != null && metrics.axis == Axis.vertical && metrics.extentAfter < _olderThreshold) {
      unawaited(_loadOlder());
    }
    return false;
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || _noMoreOlder) return;
    _loadingOlder = true;
    try {
      final more = await ref.read(chatRepositoryProvider).loadOlder(widget.groupId);
      if (!more) _noMoreOlder = true;
    } on Object {
      // Fără rețea: se reîncearcă la următoarea derulare.
    } finally {
      _loadingOlder = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = widget.items;
    final onReport = widget.onReport;
    return NotificationListener<Notification>(
      onNotification: _onScroll,
      child: ListView.separated(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageTabs, AppSpacing.s14, AppSpacing.pageTabs, AppSpacing.s14),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s12),
      itemBuilder: (context, i) {
        final item = items[items.length - 1 - i];
        final time = chatTime(l10n, item.sentAt);
        return KeyedSubtree(
          key: ValueKey(item.id),
          child: switch (item) {
            ChatMessage(mine: true) => Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ChatBubble.outgoing(text: item.text, time: time, author: l10n.communityYouInitials),
                if (item.hidden) const _HiddenNote(),
              ],
            ),
            ChatMessage() => ChatBubble.incoming(
              author: item.author.name,
              initials: item.author.initials,
              time: time,
              text: item.text,
              onLongPress: () => onReport(item),
            ),
            ActivityPost(mine: true, hidden: true) => Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [_activity(ref, l10n, item), const _HiddenNote()],
            ),
            ActivityPost() => _activity(ref, l10n, item),
          },
        );
      },
      ),
    );
  }

  Widget _activity(WidgetRef ref, AppLocalizations l10n, ActivityPost item) => ActivityCard(
    initials: item.mine ? l10n.communityYouInitials : item.author.initials,
    title: activityTitle(l10n, item),
    subtitle: activitySubtitle(l10n, exercises: item.exerciseCount, records: item.newRecords),
    actionLabel: l10n.communityCheer(item.bravoCount),
    actionSelected: item.bravoByMe,
    actionSemanticLabel: item.mine
        ? null
        : item.bravoByMe
        ? l10n.communityBravoTake(item.author.firstName, item.bravoCount)
        : l10n.communityBravoGive(item.author.firstName, item.bravoCount),
    onAction: item.mine ? null : () => unawaited(ref.read(chatRepositoryProvider).toggleBravo(item.id)),
    onLongPress: item.mine ? null : () => widget.onReport(item),
  );
}

/// Sub mesajul tău ascuns: „Ascuns până la verificare” și „Ce înseamnă?” (doar tu îl mai vezi).
class _HiddenNote extends StatelessWidget {
  const _HiddenNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(AppIcons.shield, size: 14, color: p.text2),
        const SizedBox(width: AppSpacing.s6),
        Flexible(child: Text(l10n.communityHiddenPending, style: AppTypography.micro.withColor(p.text2))),
        const SizedBox(width: AppSpacing.s8),
        GhostLink(
          label: l10n.communityHiddenWhat,
          compact: true,
          onPressed: () => unawaited(showHiddenExplained(context)),
        ),
      ],
    );
  }
}
