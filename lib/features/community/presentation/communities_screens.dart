import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/community.dart';
import '../domain/community_change_rule.dart';
import '../domain/community_settings.dart';
import 'community_l10n.dart';
import 'community_providers.dart';

/// „24 ianuarie” / „January 24”: în note și în confirmarea de ieșire.
String communityLongDate(AppLocalizations l10n, DateTime date) =>
    DateFormat.MMMMd(l10n.localeName).format(date.toLocal());

/// „24 ian.” / „24 Jan”: pe carduri.
String communityShortDate(AppLocalizations l10n, DateTime date) =>
    DateFormat('d MMM', l10n.localeName).format(date.toLocal());

/// Textul unui refuz la intrare sau la ieșire.
String communityChangeFailureText(AppLocalizations l10n, CommunityChangeException e) => switch (e.failure) {
  CommunityChangeFailure.tooSoon => switch (e.until) {
    final until? => l10n.communityChangeTooSoon(communityLongDate(l10n, until)),
    null => l10n.communityChangeRejected,
  },
  CommunityChangeFailure.limitReached => l10n.communityChangeLimit,
  CommunityChangeFailure.alreadyMember => l10n.communityChangeAlready,
  CommunityChangeFailure.withoutGroups => l10n.communityChangeNoGroups,
  CommunityChangeFailure.suspended => l10n.communityChangeSuspended,
  CommunityChangeFailure.network => l10n.communityChangeNetwork,
  CommunityChangeFailure.rejected => l10n.communityChangeRejected,
};

/// Nota de dinaintea unei intrări: blocat până la o dată, perioada liberă sau data următoarei schimbări.
/// `null` înainte de prima intrare (nimic nu se consumă).
String? communityJoinNotice(AppLocalizations l10n, MyCommunities mine, DateTime now) {
  final locked = CommunityChangeRule.nextChangeAt(startedAt: mine.startedAt, changedAt: mine.changedAt, now: now);
  if (locked != null) return l10n.secondNoticeLocked(communityLongDate(l10n, locked));
  if (CommunityChangeRule.inFreePeriod(startedAt: mine.startedAt, now: now)) {
    return l10n.secondNoticeFree(communityLongDate(l10n, CommunityChangeRule.freeUntil(mine.startedAt)!));
  }
  final next = CommunityChangeRule.nextAfterChangeNow(startedAt: mine.startedAt, now: now);
  return next == null ? null : l10n.secondNoticeNormal(communityLongDate(l10n, next));
}

/// Titlul ecranelor noi: Archivo 34, MAJUSCULE (ComunitatileTale, ADouaComunitate).
class _Title extends StatelessWidget {
  const _Title({required this.title, required this.lead});

  final String title;
  final String lead;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title.toUpperCase(), style: AppTypography.displayHero.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s6),
        Text(lead, style: AppTypography.body.withColor(p.text2)),
      ],
    );
  }
}

/// Butonul „Înapoi” din colțul ecranelor noi, aliniat la stânga.
class _Back extends StatelessWidget {
  const _Back({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) =>
      Align(alignment: Alignment.centerLeft, child: AppBackButton(semanticLabel: label));
}

// ── Comunitățile tale ─────────────────────────────────────────────────────────

/// `ComunitatileTale`: cele două locuri (sau unul și „Adaugă a doua comunitate”, sau cardul de
/// așteptare), fiecare cu „Ieși”, și „Cum funcționează” cu cele 4 reguli.
class CommunitiesScreen extends ConsumerStatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  ConsumerState<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends ConsumerState<CommunitiesScreen> {
  bool _busy = false;
  String? _failure;

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await action();
    } on CommunityChangeException catch (e) {
      if (mounted) setState(() => _failure = communityChangeFailureText(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leave(MyCommunities mine, CommunityMembership community) async {
    final l10n = AppLocalizations.of(context);
    final name = zoneName(l10n, community.zone);
    final now = ref.read(clockProvider)();
    final next = CommunityChangeRule.nextAfterChangeNow(startedAt: mine.startedAt, now: now);
    final confirmed = await showLeaveCommunityConfirm(context, name: name, next: next);
    if (!confirmed || !mounted) return;
    await _run(() => ref.read(communityActionsProvider).leave(community, name: name));
  }

  Future<void> _rejoinHome(MyCommunities mine) async {
    final l10n = AppLocalizations.of(context);
    final name = zoneName(l10n, mine.home);
    final notice = communityJoinNotice(l10n, mine, ref.read(clockProvider)());
    final confirmed = await showJoinCommunityConfirm(context, name: name, notice: notice);
    if (!confirmed || !mounted) return;
    await _run(() => ref.read(communityActionsProvider).join(mine.homeSiruta, areaId: mine.home.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(myCommunitiesProvider);
    final mine = state.value;
    if (!state.hasValue && !state.hasError) return ColoredBox(color: context.palette.background);
    if (mine == null) {
      return ScreenLayout(
        horizontalPadding: AppSpacing.pageTabs,
        footer: PrimaryButton(label: l10n.accountRetry, onPressed: () => ref.invalidate(myCommunitiesProvider)),
        children: [
          _Back(label: l10n.communitiesBack),
          const SizedBox(height: AppSpacing.s18),
          _Title(title: l10n.communitiesTitle, lead: l10n.communityLoadFailed),
        ],
      );
    }
    final now = ref.watch(clockProvider)();
    final locked = CommunityChangeRule.nextChangeAt(startedAt: mine.startedAt, changedAt: mine.changedAt, now: now);
    final lastLeft = ref.watch(communitySettingsProvider.select((s) => s.lastLeft));
    final failure = _failure;
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        _Back(label: l10n.communitiesBack),
        const SizedBox(height: AppSpacing.s18),
        _Title(title: l10n.communitiesTitle, lead: l10n.communitiesLead),
        const SizedBox(height: AppSpacing.s18),
        for (final community in mine.communities) ...[
          _MembershipCard(
            community: community,
            onLeave: _busy ? null : () => unawaited(_leave(mine, community)),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
        if (mine.hasRoom)
          if (locked != null) ...[
            _WaitingCard(until: locked, now: now, lastLeft: lastLeft, changedAt: mine.changedAt),
            const SizedBox(height: AppSpacing.s10),
          ] else ...[
            if (!mine.inHome) ...[
              _SlotCard(
                title: l10n.communitiesRejoin(zoneName(l10n, mine.home)),
                lead: l10n.communitiesRejoinLead,
                onTap: _busy ? null : () => unawaited(_rejoinHome(mine)),
              ),
              const SizedBox(height: AppSpacing.s10),
            ],
            if (mine.inHome || mine.communities.isEmpty) ...[
              _SlotCard(
                title: l10n.communitiesAdd,
                lead: l10n.communitiesAddLead,
                onTap: _busy ? null : () => unawaited(context.push(AppRoutes.communitySecond)),
              ),
              const SizedBox(height: AppSpacing.s10),
            ],
          ],
        if (failure != null) ...[
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.alert, style: InlineNoteStyle.body, text: failure),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
        const SizedBox(height: AppSpacing.s12),
        const _HowItWorks(),
      ],
    );
  }
}

/// Cardul unei comunități: iconița (casa pe `ink` / toca pe `volt`), eticheta, numele, județul cu
/// grupurile (și „din 25 dec.” la a doua) și „Ieși”.
class _MembershipCard extends StatelessWidget {
  const _MembershipCard({required this.community, required this.onLeave});

  final CommunityMembership community;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final zone = community.zone;
    final name = zoneName(l10n, zone);
    final joinedAt = community.joinedAt;
    final meta = [
      if (zone.county case final county? when county.isNotEmpty) county,
      l10n.communitiesGroups(zone.groups.length),
      if (!community.home && joinedAt != null) l10n.communitiesSince(communityShortDate(l10n, joinedAt)),
    ].join(' · ');
    final label = community.home ? l10n.communitiesHomeLabel : l10n.communitiesSecondLabel;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.line),
        borderRadius: AppRadii.circular(AppRadii.cardLarge),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: community.home ? AppColors.ink : AppColors.volt,
              borderRadius: AppRadii.circular(AppRadii.innerLarge),
            ),
            child: AppIcon(
              community.home ? AppIcons.communityHome : AppIcons.studyCap,
              size: 20,
              color: community.home ? AppColors.volt : AppColors.ink,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Semantics(
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: AppTypography.interNormal(size: 11, weight: 700, letterSpacingEm: 0.05).withColor(p.text2),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(name, style: AppTypography.interNormal(size: 16, weight: 600).withColor(p.text)),
                  const SizedBox(height: AppSpacing.s2),
                  Text(meta, style: AppTypography.interNormal(size: 13).withColor(p.text2)),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          _OutlineSmallButton(
            label: l10n.communitiesLeave,
            semanticLabel: l10n.communitiesLeaveName(name),
            onPressed: onLeave,
          ),
        ],
      ),
    );
  }
}

/// „Ieși”: 44 înălțime, contur 1.5 `chipLine`, rază 12, text 14/700.
class _OutlineSmallButton extends StatelessWidget {
  const _OutlineSmallButton({required this.label, required this.semanticLabel, required this.onPressed});

  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: p.chipLine, width: 1.5),
          borderRadius: AppRadii.circular(AppRadii.control),
        ),
        child: Text(label, style: AppTypography.interNormal(size: 14, weight: 700).withColor(p.text)),
      ),
    );
  }
}

/// Locul gol, punctat: „Adaugă a doua comunitate” sau „Intră din nou în …”.
class _SlotCard extends StatelessWidget {
  const _SlotCard({required this.title, required this.lead, required this.onTap});

  final String title;
  final String lead;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      semanticLabel: '$title. $lead',
      excludeChildSemantics: true,
      child: DashedBox(
        color: AppColors.slotDash,
        radius: AppRadii.cardLarge,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.innerLarge)),
                child: AppIcon(AppIcons.plus, size: 18, color: p.text),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.interNormal(size: 16, weight: 600).withColor(p.text)),
                    const SizedBox(height: AppSpacing.s2),
                    Text(lead, style: AppTypography.interNormal(size: 13).withColor(p.text2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// În așteptare (`role="status"`): de când se poate intra într-o comunitate nouă, de ce (ieșirea de
/// pe telefon sau ultima schimbare), zilele rămase și bara cu cât a trecut din cele 30 de zile.
class _WaitingCard extends StatelessWidget {
  const _WaitingCard({required this.until, required this.now, required this.lastLeft, required this.changedAt});

  final DateTime until;
  final DateTime now;
  final LeftCommunity? lastLeft;
  final DateTime? changedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final days = CommunityChangeRule.daysLeft(until, now);
    final progress = CommunityChangeRule.progress(until, now);
    final changed = changedAt ?? until.subtract(CommunityChangeRule.interval);
    // Ieșirea ținută pe telefon e cea care a pornit cele 30 de zile doar dacă e chiar ultima schimbare.
    final left = lastLeft;
    final fromLeave = left != null && left.at.difference(changed).abs() < const Duration(minutes: 5);
    // Data e urmată de punct în text: „25 dec.” nu-l mai repetă („25 dec. Mai sunt…”).
    String beforeDot(DateTime date) {
      final text = communityShortDate(l10n, date);
      return text.endsWith('.') ? text.substring(0, text.length - 1) : text;
    }

    final detail = fromLeave
        ? l10n.communitiesWaitingLeft(left.name, beforeDot(left.at), days)
        : l10n.communitiesWaitingChanged(beforeDot(changed), days);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: p.line),
          borderRadius: AppRadii.circular(AppRadii.cardLarge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.innerLarge)),
                  child: AppIcon(AppIcons.waitClock, size: 20, color: p.text),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.communitiesWaitingTitle(communityShortDate(l10n, until)),
                        style: AppTypography.interNormal(size: 16, weight: 600).withColor(p.text),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(detail, style: AppTypography.caption.withColor(p.text2)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s10),
            Semantics(
              label: l10n.communitiesWaitingProgress((progress * 100).round()),
              excludeSemantics: true,
              child: ClipRRect(
                borderRadius: AppRadii.circular(3),
                child: SizedBox(
                  height: 6,
                  child: ColoredBox(
                    color: p.track,
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress.clamp(0.04, 1.0),
                      child: ColoredBox(color: p.text),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// „Cum funcționează” și cele 4 reguli, numerotate pe bulină `ink` cu cifra `volt`.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final rules = [l10n.communitiesRule1, l10n.communitiesRule2, l10n.communitiesRule3, l10n.communitiesRule4];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.communitiesHow.toUpperCase(),
            style: AppTypography.interNormal(size: 12, weight: 600, letterSpacingEm: 0.06).withColor(p.text2),
          ),
        ),
        for (var i = 0; i < rules.length; i++) ...[
          SizedBox(height: i == 0 ? AppSpacing.s8 : AppSpacing.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
                  child: Text(
                    '${i + 1}',
                    style: AppTypography.archivo(size: 12, weight: 800, width: 80).withColor(AppColors.volt),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s10),
              Expanded(child: Text(rules[i], style: AppTypography.small.withColor(p.text))),
            ],
          ),
        ],
      ],
    );
  }
}

/// „Ieși din Cluj-Napoca?”; în afara perioadei libere, și de când se va putea intra într-una nouă.
Future<bool> showLeaveCommunityConfirm(BuildContext context, {required String name, DateTime? next}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppBottomSheet(
          title: l10n.communitiesLeaveTitle(name),
          subtitle: next == null ? null : l10n.communitiesLeaveNext(communityLongDate(l10n, next)),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButton.centered(
                label: l10n.communitiesLeaveName(name),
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

/// „Intră din nou în …”: nota cu regula (ca pe A doua comunitate) înainte de intrare.
Future<bool> showJoinCommunityConfirm(BuildContext context, {required String name, String? notice}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppBottomSheet(
          title: l10n.communitiesRejoin(name),
          subtitle: notice,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButton.centered(label: l10n.secondJoin(name), onPressed: () => Navigator.of(context).pop(true)),
              const SizedBox(height: AppSpacing.s4),
              GhostLink(label: l10n.actionCancel, onPressed: () => Navigator.of(context).pop(false)),
            ],
          ),
          child: const SizedBox.shrink(),
        );
      },
    ) ??
    false;

// ── A doua comunitate ─────────────────────────────────────────────────────────

/// `ADouaComunitate`: căutarea localității (lista SIRUTA de pe server, fără GPS), rezultatele ca radio,
/// nota cu regula și „Intră în comunitatea din …” / „Cere un grup pentru …”.
class SecondCommunityScreen extends ConsumerStatefulWidget {
  const SecondCommunityScreen({super.key});

  /// Pauza de după ultima literă, înainte de căutare.
  static const Duration debounce = Duration(milliseconds: 300);

  @override
  ConsumerState<SecondCommunityScreen> createState() => _SecondCommunityScreenState();
}

enum _SearchStatus { idle, loading, done, failed }

class _SecondCommunityScreenState extends ConsumerState<SecondCommunityScreen> {
  final _query = TextEditingController();
  Timer? _timer;
  int _generation = 0;
  _SearchStatus _status = _SearchStatus.idle;
  List<CommunityAreaResult> _results = const [];
  int? _selected;
  bool _joining = false;
  String? _failure;

  @override
  void dispose() {
    _timer?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _timer?.cancel();
    if (_query.text.trim().length < 2) {
      _generation++;
      setState(() {
        _status = _SearchStatus.idle;
        _results = const [];
        _selected = null;
      });
      return;
    }
    _timer = Timer(SecondCommunityScreen.debounce, _search);
  }

  Future<void> _search() async {
    final generation = ++_generation;
    setState(() => _status = _SearchStatus.loading);
    try {
      final results = await ref.read(communityDirectoryProvider).search(_query.text.trim());
      if (!mounted || generation != _generation) return;
      final mine = ref.read(myCommunitiesProvider).value;
      final shown = [for (final r in results) if (mine?.find(r.areaId) == null) r];
      setState(() {
        _status = _SearchStatus.done;
        _results = shown;
        _selected = shown.isEmpty ? null : 0;
        _failure = null;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() => _status = _SearchStatus.failed);
    }
  }

  Future<void> _continue(CommunityAreaResult result) async {
    if (!result.hasGroups) {
      final zone = CommunityZone(
        id: result.areaId,
        city: result.areaName,
        county: result.county,
        members: result.members,
        groups: const [],
      );
      unawaited(context.push(AppRoutes.communitySecondRequest(result.siruta), extra: zone));
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() {
      _joining = true;
      _failure = null;
    });
    try {
      await ref.read(communityActionsProvider).join(result.siruta, areaId: result.areaId);
      if (mounted) context.go(AppRoutes.community);
    } on CommunityChangeException catch (e) {
      if (mounted) setState(() => _failure = communityChangeFailureText(l10n, e));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final mine = ref.watch(myCommunitiesProvider).value;
    final now = ref.watch(clockProvider)();
    final notice = mine == null ? null : communityJoinNotice(l10n, mine, now);
    final selected = _selected == null ? null : _results[_selected!];
    final failure = _failure;
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: selected == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (failure != null) ...[
                  Semantics(
                    liveRegion: true,
                    child: InlineNote(icon: AppIcons.alert, style: InlineNoteStyle.body, text: failure),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                ],
                PrimaryButton(
                  label: selected.hasGroups
                      ? l10n.secondJoin(selected.areaName)
                      : l10n.secondRequest(selected.areaName),
                  onPressed: _joining ? null : () => unawaited(_continue(selected)),
                ),
              ],
            ),
      children: [
        _Back(label: l10n.secondBack),
        const SizedBox(height: AppSpacing.s18),
        _Title(title: l10n.secondTitle, lead: l10n.secondLead),
        const SizedBox(height: AppSpacing.s16),
        AppTextField(
          label: l10n.secondField,
          controller: _query,
          placeholder: l10n.secondPlaceholder,
          leadingIcon: AppIcons.search,
          textInputAction: TextInputAction.search,
          textCapitalization: TextCapitalization.words,
          onChanged: _changed,
          onSubmitted: (_) {
            _timer?.cancel();
            if (_query.text.trim().length >= 2) unawaited(_search());
          },
        ),
        if (_status == _SearchStatus.failed) ...[
          const SizedBox(height: AppSpacing.s10),
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.alert, style: InlineNoteStyle.body, text: l10n.communityChangeNetwork),
          ),
        ] else if (_status == _SearchStatus.done && _results.isEmpty) ...[
          const SizedBox(height: AppSpacing.s10),
          Semantics(
            liveRegion: true,
            child: Text(l10n.secondNoResults, style: AppTypography.small.withColor(p.text2)),
          ),
        ] else if (_results.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s10),
          _Results(
            results: _results,
            selected: _selected,
            onSelected: (i) => setState(() {
              _selected = i;
              _failure = null;
            }),
          ),
        ],
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.s14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
            decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.button)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: AppIcon(AppIcons.waitClock, size: 18, color: p.text),
                ),
                const SizedBox(width: AppSpacing.s10),
                Expanded(child: Text(notice, style: AppTypography.small.withColor(p.text))),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Rezultatele (`role="radiogroup"`): rânduri de min. 60 cu bulina, numele și „jud. Cluj · 3 grupuri ·
/// 128 de membri” / „jud. Cluj · fără grup încă, îl poți cere”.
class _Results extends StatelessWidget {
  const _Results({required this.results, required this.selected, required this.onSelected});

  final List<CommunityAreaResult> results;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Semantics(
      container: true,
      label: l10n.secondResults,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: p.surface, borderRadius: AppRadii.circular(AppRadii.card)),
        // Conturul deasupra rândurilor: fundalul rândului ales nu-l acoperă.
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: p.line),
          borderRadius: AppRadii.circular(AppRadii.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < results.length; i++)
              _ResultRow(
                result: results[i],
                selected: i == selected,
                last: i == results.length - 1,
                onTap: () => onSelected(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.result, required this.selected, required this.last, required this.onTap});

  final CommunityAreaResult result;
  final bool selected;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final meta = result.hasGroups
        ? l10n.secondResultMeta(
            result.county,
            l10n.communitiesGroups(result.groups),
            l10n.communityMemberCount(result.members),
          )
        : l10n.secondResultNoGroup(result.county);
    // Localitatea găsită poate fi un sat al comunei: numele comunității rămâne cel din buton.
    final name = result.locality == result.areaName ? result.areaName : '${result.locality} · ${result.areaName}';
    return Pressable(
      onTap: onTap,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      feedback: PressFeedback.none,
      dimWhenDisabled: false,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s10),
        decoration: BoxDecoration(
          color: selected ? p.surfaceSubtle : p.surface,
          border: last ? null : Border(bottom: BorderSide(color: p.lineSoft)),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.text, width: 2)),
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: p.text, shape: BoxShape.circle),
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTypography.interNormal(size: 15, weight: 600).withColor(p.text)),
                  const SizedBox(height: AppSpacing.s2),
                  Text(meta, style: AppTypography.interNormal(size: 13).withColor(p.text2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
