import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/device/approximate_location.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/account_widgets.dart';
import '../../account/presentation/pending_confirmation.dart';
import '../domain/community_settings.dart';
import 'community_chat_view.dart';
import 'community_l10n.dart';
import 'community_providers.dart';
import 'community_sheets.dart';

/// Tabul Comunitate: anul nașterii, apoi zona (cu explicația și regulile), apoi chatul grupului.
/// Cu răspunsul „sub 16”, tabul rămâne închis; restul aplicației merge normal.
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  @override
  void initState() {
    super.initState();
    // Tabul se construiește prima dată când e deschis: anunțul resetării apare atunci, o dată.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_showResetNotice()));
  }

  Future<void> _showResetNotice() async {
    if (!mounted || !ref.read(communitySettingsProvider).resetNotice) return;
    await showCommunityResetNotice(context);
    await ref.read(communitySettingsProvider.notifier).dismissResetNotice();
  }

  @override
  Widget build(BuildContext context) {
    // Cu server, comunitatea cere un cont confirmat (planul și antrenamentele merg și fără).
    final confirmed = ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed ?? false));
    if (ref.watch(accountsAvailableProvider) && !confirmed) return const CommunityAccountView();
    final step = ref.watch(communitySettingsProvider.select((s) => s.step));
    return switch (step) {
      CommunityStep.age => const CommunityAgeView(),
      CommunityStep.closed => const CommunityClosedView(),
      CommunityStep.zone => const CommunityZoneView(),
      CommunityStep.chat => const _ChatOrZone(),
    };
  }
}

/// Fără cont (sau cu emailul încă neconfirmat): de ce e nevoie de cont și drumul spre el.
class CommunityAccountView extends ConsumerWidget {
  const CommunityAccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pending = ref.watch(awaitingConfirmationProvider) ? ref.watch(pendingConfirmationProvider) : null;
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pending != null)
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
          lead: pending != null ? l10n.communityAccountPendingLead(pending) : l10n.communityAccountLead,
        ),
      ],
    );
  }
}

/// Chatul zonei salvate; dacă zona nu mai are comunitate (ex. date de test schimbate), alegerea zonei.
class _ChatOrZone extends ConsumerWidget {
  const _ChatOrZone();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zone = ref.watch(communityZoneProvider);
    return switch (zone) {
      AsyncData(value: final zone?) => CommunityChatView(zone: zone),
      AsyncData() || AsyncError() => const CommunityZoneView(noGroup: true),
      _ => ColoredBox(color: context.palette.background),
    };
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

enum _ZoneStatus { idle, locating, denied, blocked, serviceOff, failed, noGroup }

/// Prima deschidere (după vârstă): ce e comunitatea, ce se folosește din locație, regulile,
/// apoi „Folosește locația aproximativă” (abia atunci dialogul sistemului) sau „Aleg orașul”.
class CommunityZoneView extends ConsumerStatefulWidget {
  const CommunityZoneView({super.key, this.noGroup = false});

  /// Zona salvată nu are (încă) o comunitate.
  final bool noGroup;

  @override
  ConsumerState<CommunityZoneView> createState() => _CommunityZoneViewState();
}

class _CommunityZoneViewState extends ConsumerState<CommunityZoneView> {
  late _ZoneStatus _status = widget.noGroup ? _ZoneStatus.noGroup : _ZoneStatus.idle;

  void _set(_ZoneStatus status) {
    if (mounted) setState(() => _status = status);
  }

  Future<void> _useLocation() async {
    final location = ref.read(approximateLocationProvider);
    final directory = ref.read(communityDirectoryProvider);
    final settings = ref.read(communitySettingsProvider.notifier);
    _set(_ZoneStatus.locating);
    try {
      var access = await location.check();
      if (access == LocationAccess.askable) access = await location.request();
      switch (access) {
        case LocationAccess.blocked:
          return _set(_ZoneStatus.blocked);
        case LocationAccess.askable:
          return _set(_ZoneStatus.denied);
        case LocationAccess.granted:
          break;
      }
      final code = await location.currentZone();
      if (await directory.zoneFor(code) == null) return _set(_ZoneStatus.noGroup);
      await settings.setZone(code, ZoneSource.location);
    } on ZoneLookupException catch (e) {
      _set(e.failure == ZoneLookupFailure.serviceOff ? _ZoneStatus.serviceOff : _ZoneStatus.failed);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('zona')),
      );
      _set(_ZoneStatus.failed);
    }
  }

  Future<void> _chooseCity() async {
    final zones = await ref.read(communityDirectoryProvider).choices();
    if (!mounted) return;
    final zone = await showCityPicker(context, zones: zones);
    if (zone != null) await ref.read(communitySettingsProvider.notifier).setZone(zone.code, ZoneSource.manual);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final locating = _status == _ZoneStatus.locating;
    final message = switch (_status) {
      _ZoneStatus.idle || _ZoneStatus.locating => null,
      _ZoneStatus.denied || _ZoneStatus.blocked => l10n.communityLocationBlocked,
      _ZoneStatus.serviceOff => l10n.communityLocationServiceOff,
      _ZoneStatus.failed => l10n.communityLocationFailed,
      _ZoneStatus.noGroup => l10n.communityNoGroupHere,
    };
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) ...[
            Semantics(
              liveRegion: true,
              child: InlineNote(icon: AppIcons.alert, style: InlineNoteStyle.body, text: message),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          if (_status == _ZoneStatus.blocked) ...[
            SecondaryButton(
              label: l10n.cameraOpenSettings,
              variant: SecondaryButtonVariant.subtle,
              onPressed: () => unawaited(ref.read(approximateLocationProvider).openSettings()),
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
          PrimaryButton(
            label: locating ? l10n.communityLocating : l10n.communityUseLocation,
            icon: AppIcons.mapPin,
            onPressed: locating ? null : () => unawaited(_useLocation()),
          ),
          const SizedBox(height: AppSpacing.s8),
          SecondaryButton(label: l10n.communityChooseCity, onPressed: locating ? null : () => unawaited(_chooseCity())),
        ],
      ),
      children: [
        ScreenTitle(title: l10n.tabCommunity, lead: l10n.communityIntroLead),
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
      ],
    );
  }
}

/// Anunță [message] cititorului de ecran (ex. „Mesajul a fost raportat…”).
void announce(BuildContext context, String message) =>
    unawaited(SemanticsService.sendAnnouncement(View.of(context), message, Directionality.of(context)));
