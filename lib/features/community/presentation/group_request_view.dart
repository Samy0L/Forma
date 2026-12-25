import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/account_widgets.dart';
import '../../account/presentation/locality_change.dart';
import '../domain/community.dart';
import '../domain/community_settings.dart';
import '../domain/group_request.dart';
import 'community_l10n.dart';
import 'community_providers.dart';

/// Zona din profil n-are grupuri: `CerereGrup` (se poate cere), „În curs de aprobare” (altcineva a
/// cerut deja) sau `CerereTrimisa` (cererea mea așteaptă răspunsul).
class GroupRequestView extends ConsumerStatefulWidget {
  const GroupRequestView({super.key, required this.zone, this.localitySiruta});

  final CommunityZone zone;

  /// Cererea pentru o localitate găsită pe „A doua comunitate” (nu cea a contului): fără bifa de
  /// moderator (moderatorii locali sunt doar ai comunității „Acasă”) și fără schimbarea localității,
  /// cu „Înapoi” și pastila zonei. Cererea nu consumă schimbarea; intrarea, după aprobare, da.
  final int? localitySiruta;

  @override
  ConsumerState<GroupRequestView> createState() => _GroupRequestViewState();
}

class _GroupRequestViewState extends ConsumerState<GroupRequestView> {
  /// Serverul spune că zona are grupuri, dar zona încărcată nu le are încă: se reîncarcă o dată.
  bool _zoneRefreshed = false;

  @override
  Widget build(BuildContext context) {
    final siruta = widget.localitySiruta;
    final state = siruta == null ? ref.watch(groupRequestProvider) : ref.watch(areaGroupRequestProvider(siruta));
    if (state.hasValue) {
      final value = state.value;
      if (value == null) return GroupRequestLoadFailed(localitySiruta: siruta);
      if (siruta == null && value.hasGroups && !_zoneRefreshed) {
        _zoneRefreshed = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) ref.invalidate(myCommunitiesProvider);
        });
      }
      return switch (value.step) {
        GroupRequestStep.canRequest => _RequestScreen(
          zone: widget.zone,
          state: value,
          canRequest: true,
          localitySiruta: siruta,
        ),
        GroupRequestStep.someoneElse => _RequestScreen(
          zone: widget.zone,
          state: value,
          canRequest: false,
          localitySiruta: siruta,
        ),
        GroupRequestStep.mine => _SentScreen(zone: widget.zone, request: value.mine!, localitySiruta: siruta),
      };
    }
    if (state.hasError) return GroupRequestLoadFailed(localitySiruta: siruta);
    return ColoredBox(color: context.palette.background);
  }
}

/// Starea cererii nu s-a putut afla: mesajul și „Încearcă din nou”.
class GroupRequestLoadFailed extends ConsumerWidget {
  const GroupRequestLoadFailed({super.key, this.localitySiruta});

  final int? localitySiruta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: PrimaryButton.centered(
        label: l10n.accountRetry,
        onPressed: () => ref
          ..invalidate(groupRequestProvider)
          ..invalidate(areaGroupRequestProvider)
          ..invalidate(myCommunitiesProvider),
      ),
      children: [
        if (localitySiruta != null) ...[
          Align(alignment: Alignment.centerLeft, child: AppBackButton(semanticLabel: l10n.secondRequestBack)),
          const SizedBox(height: AppSpacing.s18),
        ],
        ScreenTitle(title: l10n.tabCommunity, lead: l10n.communityLoadFailed),
      ],
    );
  }
}

/// Titlul „COMUNITATE” (36, ca în design) și, opțional, pastila cu localitatea din profil. Pentru o
/// localitate de pe „A doua comunitate” ([secondArea]): „Înapoi” deasupra și pastila cu zona ei.
class _Header extends ConsumerWidget {
  const _Header({this.showLocality = false, this.secondArea});

  final bool showLocality;
  final CommunityZone? secondArea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final second = secondArea;
    if (second != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerLeft, child: AppBackButton(semanticLabel: l10n.secondRequestBack)),
          const SizedBox(height: AppSpacing.s18),
          _title(
            context,
            l10n,
            showLocality ? AppPill(icon: AppIcons.mapPin, label: _secondLabel(l10n, second)) : null,
          ),
        ],
      );
    }
    final locality = showLocality ? ref.watch(accountProfileProvider).value?.locality : null;
    return _title(
      context,
      l10n,
      locality == null
          ? null
          : AppPill(icon: AppIcons.mapPin, label: l10n.groupRequestLocality(locality.name, locality.countyName)),
    );
  }

  String _secondLabel(AppLocalizations l10n, CommunityZone zone) => switch (zone.county) {
    final county? when county.isNotEmpty => l10n.groupRequestLocality(zoneName(l10n, zone), county),
    _ => zoneName(l10n, zone),
  };

  Widget _title(BuildContext context, AppLocalizations l10n, Widget? pill) {
    final p = context.palette;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s10,
      runSpacing: AppSpacing.s8,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.tabCommunity.toUpperCase(), style: AppTypography.displayTab.withColor(p.text)),
        ),
        ?pill,
      ],
    );
  }
}

class _RequestScreen extends ConsumerStatefulWidget {
  const _RequestScreen({required this.zone, required this.state, required this.canRequest, this.localitySiruta});

  final CommunityZone zone;
  final int? localitySiruta;
  final GroupRequestState state;

  /// `false`: altcineva a cerut deja grupul („În curs de aprobare”, fără bifă și fără buton).
  final bool canRequest;

  @override
  ConsumerState<_RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends ConsumerState<_RequestScreen> {
  bool _moderator = false;
  bool _sending = false;
  String? _failure;

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      final adult = ref.read(communitySettingsProvider).age == AgeAnswer.atLeast18;
      final siruta = widget.localitySiruta;
      await ref
          .read(groupRequestActionsProvider)
          .request(wantsModerator: siruta == null && _moderator && adult, localitySiruta: siruta);
    } on GroupRequestException catch (e) {
      if (mounted) setState(() => _failure = groupRequestFailureText(l10n, e, locale));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final area = zoneName(l10n, widget.zone);
    final rejection = widget.state.recentRejection(DateTime.now());
    final failure = _failure;
    // Localitatea se schimbă doar în profilul de pe server (în locul legăturii spre cel mai apropiat
    // grup din design, care cere reguli noi de acces: întrebare în DECIZII-AUTONOM.md).
    final second = widget.localitySiruta != null;
    final canChange = !second && ref.watch(accountsAvailableProvider);
    final adult = !second && ref.watch(communitySettingsProvider.select((s) => s.age == AgeAnswer.atLeast18));
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: widget.canRequest || canChange
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (failure != null) ...[
                  Semantics(
                    liveRegion: true,
                    child: InlineNote(icon: AppIcons.alert, style: InlineNoteStyle.body, text: failure),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                ],
                if (widget.canRequest)
                  PrimaryButton.centered(label: l10n.groupRequestSend(area), onPressed: _sending ? null : _send),
                if (canChange) ...[
                  if (widget.canRequest) const SizedBox(height: AppSpacing.s4),
                  GhostLink(
                    label: l10n.communityChangeLocality,
                    onPressed: () => unawaited(changeProfileLocality(context, ref)),
                  ),
                ],
              ],
            )
          : null,
      children: [
        _Header(showLocality: true, secondArea: second ? widget.zone : null),
        const SizedBox(height: AppSpacing.s18),
        if (rejection != null) ...[
          GroupAnswerCard(
            approved: false,
            title: l10n.groupRequestRejected,
            body: l10n.groupRequestRejectedReason(rejection.reason ?? ''),
          ),
          const SizedBox(height: AppSpacing.s14),
        ],
        _DarkGroupCard(
          title: widget.canRequest ? l10n.groupRequestNoGroup(area) : l10n.groupRequestOtherTitle(area),
          lead: widget.canRequest ? l10n.groupRequestLead : l10n.groupRequestOtherLead,
        ),
        // Moderatorii locali au 18+ (serverul refuză bifa sub 18 ani).
        if (widget.canRequest && adult) ...[
          const SizedBox(height: AppSpacing.s14),
          _ModeratorCard(value: _moderator, onChanged: (value) => setState(() => _moderator = value)),
        ],
        const SizedBox(height: AppSpacing.s12),
        InlineNote(icon: AppIcons.shield, text: l10n.groupRequestReview),
        const SizedBox(height: AppSpacing.s10),
        InlineNote(icon: AppIcons.info, text: l10n.groupRequestOnePending),
      ],
    );
  }
}

/// Cardul închis: titlul și cele trei subgrupuri care apar după aprobare.
class _DarkGroupCard extends StatelessWidget {
  const _DarkGroupCard({required this.title, required this.lead});

  final String title;
  final String lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s18),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.hero)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title.toUpperCase(), style: AppTypography.displayCard.withColor(AppColors.onDark)),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(lead, style: AppTypography.small.withColor(AppColors.onDark2)),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s6,
            runSpacing: AppSpacing.s6,
            children: [
              _KindPill(label: l10n.groupRequestGeneral, highlighted: true),
              _KindPill(label: l10n.communityGroupBeginners),
              _KindPill(label: l10n.communityGroupHome),
            ],
          ),
        ],
      ),
    );
  }
}

/// Subgrupurile de pe cardul închis: neinteractive, 30 de înălțime.
class _KindPill extends StatelessWidget {
  const _KindPill({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.volt : null,
        border: highlighted ? null : Border.all(color: AppColors.darkChipLine),
        borderRadius: AppRadii.circular(AppRadii.pill),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: AppTypography.inter(
            size: 13,
            weight: highlighted ? 700 : 600,
          ).withColor(highlighted ? AppColors.ink : AppColors.onDark),
        ),
      ),
    );
  }
}

/// „Vreau să fiu moderator local”: bifa (zona de 44 iese cu 10 px în afara pătratului de 24, ca în
/// design) și explicația.
class _ModeratorCard extends StatelessWidget {
  const _ModeratorCard({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.s4, AppSpacing.s2, AppSpacing.s14, AppSpacing.s12),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.line),
        borderRadius: AppRadii.circular(AppRadii.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccountCheckbox(value: value, onChanged: onChanged, semanticLabel: l10n.groupRequestModerator),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bifa are deja acest text pentru cititorul de ecran.
                  ExcludeSemantics(
                    child: Text(
                      l10n.groupRequestModerator,
                      style: AppTypography.small.withWeight(600).withColor(p.text),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(l10n.groupRequestModeratorBody, style: AppTypography.small.withColor(p.text2)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `CerereTrimisa`: pașii cererii, „Retrage cererea” și cum arată cele două răspunsuri.
class _SentScreen extends ConsumerStatefulWidget {
  const _SentScreen({required this.zone, required this.request, this.localitySiruta});

  final CommunityZone zone;
  final int? localitySiruta;
  final GroupRequest request;

  @override
  ConsumerState<_SentScreen> createState() => _SentScreenState();
}

class _SentScreenState extends ConsumerState<_SentScreen> {
  bool _withdrawing = false;
  bool _failed = false;

  Future<void> _withdraw(String area) async {
    final confirmed = await showWithdrawConfirm(context, area: area);
    if (!confirmed || !mounted) return;
    setState(() {
      _withdrawing = true;
      _failed = false;
    });
    try {
      await ref.read(groupRequestActionsProvider).withdraw();
    } on GroupRequestException {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _withdrawing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final area = zoneName(l10n, widget.zone);
    final request = widget.request;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = DateFormat('EEEE, d MMM', locale).format(request.createdAt);
    final sentOn = day.isEmpty ? day : '${day[0].toUpperCase()}${day.substring(1)}';
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        _Header(secondArea: widget.localitySiruta == null ? null : widget.zone),
        const SizedBox(height: AppSpacing.s18),
        Container(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s18, AppSpacing.s18, AppSpacing.s18, AppSpacing.s8),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border.all(color: p.line),
            borderRadius: AppRadii.circular(AppRadii.hero),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.groupRequestSentTitle(area).toUpperCase(),
                        style: AppTypography.displayCardSmall.withColor(p.text),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  AppTag(label: l10n.groupRequestInReview.toUpperCase(), variant: AppTagVariant.ink),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              _RequestSteps(
                steps: [
                  (
                    l10n.groupRequestStepSent,
                    request.wantsModerator ? l10n.groupRequestStepSentModerator(sentOn) : sentOn,
                  ),
                  (l10n.groupRequestStepReview, l10n.groupRequestStepReviewTime),
                  (
                    l10n.groupRequestStepGroup,
                    [l10n.groupRequestGeneral, l10n.communityGroupBeginners, l10n.communityGroupHome].join(', '),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              _UnderlinedLink(
                label: l10n.groupRequestWithdraw,
                onPressed: _withdrawing ? null : () => unawaited(_withdraw(area)),
              ),
              if (_failed) ...[
                Semantics(
                  liveRegion: true,
                  child: InlineNote(icon: AppIcons.alert, text: l10n.groupRequestWithdrawFailed),
                ),
                const SizedBox(height: AppSpacing.s10),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s18),
        SectionLabel(l10n.groupRequestAnswerLabel),
        GroupAnswerCard(
          approved: true,
          title: l10n.groupRequestApproved(area),
          body: request.wantsModerator ? l10n.groupRequestApprovedModerator : l10n.groupRequestApprovedBody,
        ),
        const SizedBox(height: AppSpacing.s8),
        GroupAnswerCard(approved: false, title: l10n.groupRequestRejected, body: l10n.groupRequestRejectedExample),
      ],
    );
  }
}

/// Pașii cererii: trimisă (bifă), în verificare (cercul `volt`), grupul apare (cerc gol).
class _RequestSteps extends StatelessWidget {
  const _RequestSteps({required this.steps});

  /// Titlul și rândul de sub el; primul e făcut, al doilea e cel curent.
  final List<(String, String)> steps;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 22,
                  child: Column(
                    children: [
                      _StepDot(done: i == 0, current: i == 1),
                      if (i < steps.length - 1) Expanded(child: Container(width: 2, color: i == 0 ? p.text : p.line)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < steps.length - 1 ? AppSpacing.s14 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].$1, style: AppTypography.bodyStrong.withColor(i < 2 ? p.text : p.text2)),
                        Text(steps[i].$2, style: AppTypography.caption.withColor(p.text2)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.done, required this.current});

  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (done) {
      return Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: p.text, shape: BoxShape.circle),
        child: const AppIcon(AppIcons.check, size: 11, color: AppColors.volt, strokeWidth: 4),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: current ? AppColors.volt : null,
        shape: BoxShape.circle,
        border: Border.all(color: current ? p.text : AppColors.radioRing, width: current ? 2 : 1.5),
      ),
    );
  }
}

/// „Retrage cererea”: text 14/600 subliniat, aliniat la stânga, cu zona de atingere de 44.
class _UnderlinedLink extends StatelessWidget {
  const _UnderlinedLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.text;
    return Align(
      alignment: Alignment.centerLeft,
      child: Pressable(
        onTap: onPressed,
        child: SizedBox(
          height: AppSizes.minTouchTarget,
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: AppTypography.label
                  .withColor(color)
                  .copyWith(decoration: TextDecoration.underline, decorationColor: color),
            ),
          ),
        ),
      ),
    );
  }
}

/// Răspunsul la cerere (CerereTrimisa): iconița pe pătrat `volt` (aprobat) sau gri (respins),
/// titlul și rândul de sub el.
class GroupAnswerCard extends StatelessWidget {
  const GroupAnswerCard({super.key, required this.approved, required this.title, required this.body});

  final bool approved;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.line),
        borderRadius: AppRadii.circular(AppRadii.button),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: approved ? AppColors.volt : AppColors.track,
              borderRadius: AppRadii.circular(AppRadii.innerLarge),
            ),
            child: AppIcon(
              approved ? AppIcons.check : AppIcons.close,
              size: 18,
              color: AppColors.ink,
              strokeWidth: approved ? 2.6 : 2.2,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: title, style: AppTypography.smallTight.withWeight(600).withColor(p.text)),
                  const TextSpan(text: '\n'),
                  TextSpan(text: body, style: AppTypography.smallTight.withColor(p.text2)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Textul unui refuz la trimiterea cererii.
String groupRequestFailureText(AppLocalizations l10n, GroupRequestException e, String locale) => switch (e.failure) {
  GroupRequestFailure.pending => l10n.groupRequestFailurePending,
  GroupRequestFailure.groupExists => l10n.groupRequestFailureExists,
  GroupRequestFailure.tooSoon => switch (e.retryAt) {
    final at? => l10n.groupRequestFailureTooSoon(DateFormat.yMMMMd(locale).format(at)),
    null => l10n.groupRequestFailureRejected,
  },
  GroupRequestFailure.limit => l10n.groupRequestFailureLimit,
  GroupRequestFailure.network => l10n.groupRequestFailureNetwork,
  GroupRequestFailure.rejected => l10n.groupRequestFailureRejected,
};

/// „Retragi cererea?”; `true` = „Retrage cererea”.
Future<bool> showWithdrawConfirm(BuildContext context, {required String area}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppBottomSheet(
          title: l10n.groupRequestWithdrawTitle,
          subtitle: l10n.groupRequestWithdrawBody(area),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButton.centered(
                label: l10n.groupRequestWithdraw,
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

/// Răspunsul la cerere, o dată, la deschiderea Comunității: aprobat (cu moderatorul local) sau
/// respins, cu motivul.
Future<void> showGroupAnswer(BuildContext context, {required String area, required GroupRequest answer}) {
  final approved = answer.status == GroupRequestStatus.approved;
  return showAppBottomSheet<void>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final title = approved ? l10n.groupRequestApproved(area) : l10n.groupRequestRejected;
      final body = approved
          ? (answer.wantsModerator ? l10n.groupRequestApprovedModerator : l10n.groupRequestApprovedBody)
          : l10n.groupRequestRejectedReason(answer.reason ?? '');
      return AppBottomSheet(
        title: title,
        subtitle: body,
        footer: PrimaryButton.centered(label: l10n.communityResetOk, onPressed: () => Navigator.of(context).pop()),
        child: const SizedBox.shrink(),
      );
    },
  );
}
