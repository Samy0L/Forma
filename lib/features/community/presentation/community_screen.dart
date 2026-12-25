import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/account_widgets.dart';
import '../../account/presentation/locality_change.dart';
import '../../account/presentation/pending_confirmation.dart';
import '../domain/community.dart';
import '../domain/community_notices.dart';
import '../domain/community_settings.dart';
import 'community_chat_view.dart';
import 'community_l10n.dart';
import 'community_providers.dart';
import 'community_sheets.dart';
import 'group_request_view.dart';

/// Tabul Comunitate: anul nașterii, apoi grupul localității din profil (cu explicația și regulile,
/// o singură dată), apoi chatul. Cu răspunsul „sub 16”, tabul rămâne închis; restul aplicației
/// merge normal.
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  /// O singură foaie deodată: anunțul resetării sau răspunsul la cererea de grup.
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    // Tabul se construiește prima dată când e deschis: anunțul resetării apare atunci, o dată.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_showResetNotice()));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `TickerMode` se schimbă când tabul devine vizibil: atunci se arată un răspuns nevăzut, iar o
    // suspendare (care se poate termina sau poate fi ridicată) se verifică din nou.
    if (TickerMode.valuesOf(context).enabled) {
      _scheduleGroupAnswer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(communitySuspensionProvider).value != null) ref.invalidate(communitySuspensionProvider);
      });
    }
  }

  Future<void> _showResetNotice() async {
    if (!mounted || _sheetOpen || !ref.read(communitySettingsProvider).resetNotice) return;
    _sheetOpen = true;
    try {
      await showCommunityResetNotice(context);
      await ref.read(communitySettingsProvider.notifier).dismissResetNotice();
    } finally {
      _sheetOpen = false;
    }
    _scheduleGroupAnswer();
  }

  void _scheduleGroupAnswer() => WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_showGroupAnswer()));

  /// Răspunsul adminului la cererea de grup, o dată, cât timp tabul e vizibil; după închidere,
  /// serverul îl ține minte ca văzut (și dispare punctul de pe tab). Întâi cel pentru localitatea
  /// contului, apoi cel pentru o localitate de pe „A doua comunitate” (serverul le marchează împreună).
  Future<void> _showGroupAnswer() async {
    if (!mounted || _sheetOpen || !TickerMode.valuesOf(context).enabled) return;
    final state = ref.read(groupRequestProvider).value;
    final own = state?.unseenAnswer;
    final other = state?.otherAnswer;
    if (own == null && other == null) return;
    _sheetOpen = true;
    var shown = false;
    try {
      if (own != null) {
        // Numele zonei (cu sectorul) vine cu zona; dacă ea nu se încarcă, numele localității din profil.
        CommunityZone? zone;
        try {
          zone = (await ref.read(myCommunitiesProvider.future))?.home;
        } on Object {
          zone = null;
        }
        if (!mounted || !TickerMode.valuesOf(context).enabled) return;
        final area = zone != null
            ? zoneName(AppLocalizations.of(context), zone)
            : ref.read(accountProfileProvider).value?.locality.name;
        if (area != null) {
          shown = true;
          await showGroupAnswer(context, area: area, answer: own);
        }
      }
      final otherArea = state?.otherArea;
      if (other != null && otherArea != null && mounted && TickerMode.valuesOf(context).enabled) {
        shown = true;
        await showGroupAnswer(context, area: zoneName(AppLocalizations.of(context), otherArea), answer: other);
      }
    } finally {
      _sheetOpen = false;
    }
    if (shown) await ref.read(groupRequestActionsProvider).markSeen();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(groupRequestProvider.select((state) => (state.value?.unseenAnswer, state.value?.otherAnswer)), (
      _,
      answers,
    ) {
      if (answers.$1 != null || answers.$2 != null) _scheduleGroupAnswer();
    });
    // După suspendare, zona (până atunci goală) se ia din nou de pe server.
    ref.listen(communitySuspensionProvider.select((state) => state.value != null), (was, suspended) {
      if (was == true && !suspended) ref.invalidate(myCommunitiesProvider);
    });
    // Cu server, comunitatea cere un cont confirmat (planul și antrenamentele merg și fără).
    final confirmed = ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed ?? false));
    if (ref.watch(accountsAvailableProvider) && !confirmed) return const CommunityAccountView();
    final step = ref.watch(communitySettingsProvider.select((s) => s.step));
    // Un cont suspendat de admin nu vede grupurile (serverul nu i le mai dă).
    if (step == CommunityStep.intro || step == CommunityStep.chat) {
      final suspension = ref.watch(communitySuspensionProvider).value;
      if (suspension != null) return CommunitySuspendedView(suspension: suspension);
    }
    return switch (step) {
      CommunityStep.age => const CommunityAgeView(),
      CommunityStep.closed => const CommunityClosedView(),
      CommunityStep.intro => const CommunityIntroView(),
      CommunityStep.chat => const _ChatOrIntro(),
    };
  }
}

/// Fără cont (sau cu emailul încă neconfirmat): de ce e nevoie de cont și drumul spre el.
class CommunityAccountView extends ConsumerWidget {
  const CommunityAccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pending = ref.watch(awaitingConfirmationProvider) ? ref.watch(pendingConfirmationProvider)?.email : null;
    final expired = pendingConfirmationExpired(ref);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pending != null && expired)
            PrimaryButton.centered(
              label: l10n.confirmExpiredRecreate,
              onPressed: () async {
                await forgetExpiredAccount(ref);
                if (context.mounted) unawaited(context.push(AppRoutes.accountSignUp));
              },
            )
          else if (pending != null)
            PrimaryButton.centered(
              label: l10n.confirmEmailBanner,
              onPressed: () => context.push(AppRoutes.accountConfirm),
            )
          else
            PrimaryButton.centered(
              label: l10n.welcomeCreateAccount,
              onPressed: () => context.push(AppRoutes.accountSignUp),
            ),
          const SizedBox(height: AppSpacing.s8),
          SecondaryButton(
            label: l10n.welcomeHaveAccount,
            variant: SecondaryButtonVariant.subtle,
            onPressed: () => context.push(AppRoutes.accountSignIn),
          ),
        ],
      ),
      children: [
        ScreenTitle(
          title: l10n.tabCommunity,
          lead: switch (pending) {
            final email? when expired => l10n.communityAccountExpiredLead(email),
            final email? => l10n.communityAccountPendingLead(email),
            null => l10n.communityAccountLead,
          },
        ),
      ],
    );
  }
}

/// Chatul grupurilor zonei; dacă zona nu (mai) are grupuri, cererea de grup.
class _ChatOrIntro extends ConsumerWidget {
  const _ChatOrIntro();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A ieșit din toate comunitățile: drumul înapoi e prin Comunitățile tale.
    final mine = ref.watch(myCommunitiesProvider);
    if (mine.value case final value? when value.started && value.communities.isEmpty) {
      return const CommunityNoneView();
    }
    return _zoneView(
      context,
      ref.watch(communityZoneProvider),
      (zone) => zone.groups.isEmpty ? const CommunityIntroView() : CommunityChatView(zone: zone),
    );
  }
}

/// Fără nicio comunitate (a ieșit și din „Acasă”): titlul, de ce și „Comunitățile tale”, unde e cardul
/// punctat „Intră din nou în …” (și „Adaugă a doua comunitate”). Fără design propriu: din componentele
/// existente (DECIZII-AUTONOM.md, Etapa 14).
class CommunityNoneView extends StatelessWidget {
  const CommunityNoneView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: PrimaryButton(
        label: l10n.communitiesTitle,
        onPressed: () => unawaited(context.push(AppRoutes.communityCommunities)),
      ),
      children: [ScreenTitle(title: l10n.tabCommunity, lead: l10n.communitiesNoneLead)],
    );
  }
}

/// Ce arată tabul după starea comunității: în timpul unei reîncărcări rămâne zona de dinainte; o
/// eroare (și cât timp Riverpod reîncearcă singur) sau lipsa accesului dau „Încearcă din nou”.
Widget _zoneView(BuildContext context, AsyncValue<CommunityZone?> zone, Widget Function(CommunityZone zone) view) {
  if (zone.hasValue) {
    final value = zone.value;
    return value == null ? const _NoAccessView() : view(value);
  }
  if (zone.hasError) return const CommunityLoadFailedView();
  return ColoredBox(color: context.palette.background);
}

/// Serverul nu dă zona: întâi se vede dacă e o suspendare, apoi „Încearcă din nou”.
class _NoAccessView extends ConsumerWidget {
  const _NoAccessView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suspension = ref.watch(communitySuspensionProvider);
    if (suspension.value case final value?) return CommunitySuspendedView(suspension: value);
    if (suspension.isLoading && !suspension.hasValue) return ColoredBox(color: context.palette.background);
    return const CommunityLoadFailedView();
  }
}

/// Grupul nu s-a putut încărca (fără internet sau fără acces): mesajul și „Încearcă din nou”.
class CommunityLoadFailedView extends ConsumerWidget {
  const CommunityLoadFailedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: PrimaryButton(
        label: l10n.accountRetry,
        onPressed: () => ref
          ..invalidate(myCommunitiesProvider)
          ..invalidate(communitySuspensionProvider),
      ),
      children: [ScreenTitle(title: l10n.tabCommunity, lead: l10n.communityLoadFailed)],
    );
  }
}

/// Contul e suspendat în Comunitate (din panoul de administrare): până când (sau definitiv) și de
/// ce. Fără design propriu: din componentele existente. Restul aplicației merge.
class CommunitySuspendedView extends StatelessWidget {
  const CommunitySuspendedView({super.key, required this.suspension});

  final CommunitySuspension suspension;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final endsAt = suspension.endsAt?.toLocal();
    final lead = endsAt == null
        ? l10n.communitySuspendedPermanentLead
        : l10n.communitySuspendedLead(
            '${DateFormat.yMMMMd(l10n.localeName).format(endsAt)}, ${DateFormat.Hm(l10n.localeName).format(endsAt)}',
          );
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        ScreenTitle(title: l10n.tabCommunity, lead: lead),
        const SizedBox(height: AppSpacing.s20),
        DarkInfoCard(icon: AppIcons.shield, title: l10n.communitySuspendedReason, lines: [suspension.reason]),
        const SizedBox(height: AppSpacing.s16),
        InlineNote(icon: AppIcons.info, style: InlineNoteStyle.body, text: l10n.communitySuspendedRest),
      ],
    );
  }
}

/// „Anul nașterii”: lista de ani, apoi „Continuă”. Se salvează doar rezultatul.
class CommunityAgeView extends ConsumerStatefulWidget {
  const CommunityAgeView({super.key});

  @override
  ConsumerState<CommunityAgeView> createState() => _CommunityAgeViewState();
}

class _CommunityAgeViewState extends ConsumerState<CommunityAgeView> {
  int? _year;
  bool _saving = false;
  AccountFailure? _failure;

  Future<void> _pick() async {
    final years = AgeCheck.birthYears(ref.read(clockProvider)());
    final picked = await showBirthYearPicker(context, years: years, current: _year);
    if (picked != null && mounted) setState(() => _year = picked);
  }

  /// Cu cont, răspunsul se salvează în profil; fără internet rămâne pe ecran, cu eroarea.
  Future<void> _continue(int year) async {
    setState(() {
      _saving = true;
      _failure = null;
    });
    AccountFailure? failure;
    try {
      await ref.read(communitySettingsProvider.notifier).answerBirthYear(year);
    } on AccountException catch (e) {
      failure = e.failure;
    }
    if (mounted) {
      setState(() {
        _saving = false;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final year = _year;
    final failure = _failure;
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null) ...[
            Semantics(
              liveRegion: true,
              child: InlineNote(
                icon: AppIcons.alert,
                style: InlineNoteStyle.body,
                text: accountFailureText(l10n, failure),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          PrimaryButton(
            label: l10n.actionContinue,
            onPressed: year == null || _saving ? null : () => unawaited(_continue(year)),
          ),
        ],
      ),
      children: [
        ScreenTitle(title: l10n.tabCommunity, lead: l10n.communityAgeLead),
        const SizedBox(height: AppSpacing.s24),
        ExcludeSemantics(child: Text(l10n.communityBirthYear, style: AppTypography.bodyStrong.withColor(p.text))),
        const SizedBox(height: AppSpacing.s8),
        SelectButton(
          label: year == null ? l10n.communityBirthYearPick : '$year',
          semanticLabel: year == null ? l10n.communityBirthYear : l10n.communityBirthYearChange('$year'),
          onPressed: () => unawaited(_pick()),
        ),
      ],
    );
  }
}

/// Tabul închis (din anul nașterii poate avea sub 16 ani). Pragul nu se afișează.
class CommunityClosedView extends ConsumerWidget {
  const CommunityClosedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canCorrect = ref.watch(communitySettingsProvider.select((s) => s.canCorrectAge));
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        ScreenTitle(title: l10n.tabCommunity, lead: l10n.communityClosedLead),
        if (canCorrect) ...[
          const SizedBox(height: AppSpacing.s20),
          InlineNote(icon: AppIcons.info, style: InlineNoteStyle.body, text: l10n.communityClosedCorrect),
        ],
      ],
    );
  }
}

/// O singură dată, după vârstă: ce e comunitatea, grupul localității din profil, ce văd ceilalți,
/// regulile, apoi „Intră în grup”. Zona vine de pe server, din localitatea profilului; locația
/// telefonului nu se folosește. Fără grupuri în zonă: cererea de grup (`CerereGrup`).
class CommunityIntroView extends ConsumerWidget {
  const CommunityIntroView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _zoneView(
    context,
    ref.watch(communityZoneProvider),
    (zone) => zone.groups.isEmpty ? GroupRequestView(zone: zone) : _CommunityIntro(zone: zone),
  );
}

class _CommunityIntro extends ConsumerWidget {
  const _CommunityIntro({required this.zone});

  final CommunityZone zone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    // Localitatea se schimbă doar în profilul de pe server.
    final canChange = ref.watch(accountsAvailableProvider);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.communityJoin,
            onPressed: () => unawaited(ref.read(communitySettingsProvider.notifier).join()),
          ),
          if (canChange) ...[
            const SizedBox(height: AppSpacing.s8),
            SecondaryButton(
              label: l10n.communityChangeLocality,
              onPressed: () => unawaited(changeProfileLocality(context, ref)),
            ),
          ],
        ],
      ),
      children: [
        ScreenTitle(title: l10n.tabCommunity, lead: l10n.communityIntroLead),
        const SizedBox(height: AppSpacing.s20),
        SectionLabel(l10n.communityIntroGroup),
        ListCard(
          children: [
            ListRow(
              leading: const ListRowIcon(AppIcons.mapPin),
              title: zoneName(l10n, zone),
              subtitle: l10n.communityMemberCount(zone.members),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s20),
        InlineNote(icon: AppIcons.mapPin, style: InlineNoteStyle.body, text: l10n.communityPrivacyArea),
        const SizedBox(height: AppSpacing.s10),
        InlineNote(icon: AppIcons.lock, style: InlineNoteStyle.body, text: l10n.communityPrivacyCode),
        const SizedBox(height: AppSpacing.s10),
        InlineNote(icon: AppIcons.image, style: InlineNoteStyle.body, text: l10n.communityPrivacyPhotos),
        const SizedBox(height: AppSpacing.s24),
        Semantics(
          header: true,
          child: Text(l10n.communityRulesTitle, style: AppTypography.bodyStrong.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s4),
        StepList(steps: communityRules(l10n)),
        const CommunityTermsLink(),
      ],
    );
  }
}

/// Anunță [message] cititorului de ecran (ex. „Mesajul a fost raportat…”).
void announce(BuildContext context, String message) =>
    unawaited(SemanticsService.sendAnnouncement(View.of(context), message, Directionality.of(context)));
