import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/debug_tools.dart';
import '../../../app/router.dart';
import '../../../core/device/email_app.dart';
import '../../../core/device/notification_permission.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/data/account_repository.dart';
import '../../account/domain/account_models.dart';
import '../../account/domain/account_rules.dart';
import '../../account/domain/avatars.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/account_widgets.dart';
import '../../account/presentation/avatar_view.dart';
import '../../account/presentation/locality_change.dart';
import '../../calendar/presentation/calendar_controller.dart';
import '../../community/presentation/community_providers.dart';
import '../../community/presentation/community_sheets.dart';
import '../../nutrition/presentation/nutrition_controller.dart';
import '../../nutrition/presentation/nutrition_l10n.dart' show grouped;
import '../../nutrition/presentation/nutrition_settings_sheet.dart';
import '../../onboarding/domain/equipment.dart';
import '../../photos/domain/photo_schedule.dart';
import '../../photos/presentation/photo_reminder_sync.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../sync/presentation/account_binding.dart';
import '../../sync/presentation/health_sync_controller.dart';
import '../../sync/presentation/local_data_sheet.dart';
import '../domain/support_contact.dart';
import 'redo_plan_sheet.dart';

/// Adresa și pagina de suport din `env/<mediu>.json`; în teste se dau direct.
final supportContactProvider = Provider<SupportContact>((ref) => SupportContact.fromEnvironment());

/// Tabul Profil (Profil.dc.html). Cu cont: avatarul, „Andrei P.”, localitatea și grupurile Cont,
/// Antrenament, Confidențialitate, Ajutor și contact (doar cu adresa sau pagina de suport, vezi
/// [SupportContact]), apoi „Deconectează-te” / „Șterge contul”. Fără cont (designul
/// nu are starea asta): titlul „Profil”, intrările spre cont (doar cu server) și setările de pe
/// telefon.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final user = ref.watch(accountUserProvider).value;
    final profileState = ref.watch(accountProfileProvider);
    final profile = profileState.value;
    final consents = ref.watch(accountConsentsProvider).value;
    final accounts = ref.watch(accountsAvailableProvider);
    final canCorrectAge = ref.watch(communitySettingsProvider.select((s) => s.canCorrectAge));
    final chevron = AppIcon(AppIcons.chevronRight, size: 16, color: p.text3);

    final Widget header;
    if (user != null && profile != null) {
      header = _ProfileHeader(
        avatar: Avatars.byId(profile.avatar),
        initials: Avatars.initialsOf(profile.firstName, profile.lastName),
        name: AccountRules.communityName(profile.firstName, profile.lastName ?? ''),
        subtitle: l10n.profileSubtitle(
          profile.locality.name,
          DateFormat.yMMMM(l10n.localeName).format(profile.memberSince),
        ),
        onAvatar: () => context.push(AppRoutes.profileAvatar),
      );
    } else {
      header = _ProfileHeader(
        avatar: Avatars.byId(Avatars.guestId),
        initials: '',
        name: l10n.profileGuestTitle,
        subtitle: user == null ? l10n.profileGuestSubtitle : user.email,
      );
    }

    final accountRows = <Widget>[
      if (user != null && profile != null) ...[
        _ProfileRow(
          label: l10n.profilePersonalData,
          value: profile.email,
          trailing: chevron,
          onTap: () => context.push(AppRoutes.profilePersonal),
        ),
        _ProfileRow(
          label: l10n.profileLocality,
          value: profile.locality.name,
          trailing: chevron,
          onTap: () => unawaited(changeProfileLocality(context, ref)),
        ),
        _ProfileRow(label: l10n.profileAvatar, trailing: chevron, onTap: () => context.push(AppRoutes.profileAvatar)),
      ] else if (user == null && accounts) ...[
        _ProfileRow(
          label: l10n.profileAccountCreate,
          trailing: chevron,
          onTap: () => context.push(AppRoutes.accountSignUp),
        ),
        _ProfileRow(
          label: l10n.profileAccountSignIn,
          trailing: chevron,
          onTap: () => context.push(AppRoutes.accountSignIn),
        ),
      ],
    ];

    final plan = ref.watch(savedPlanProvider);
    final calendar = ref.watch(calendarProvider.select((s) => s.settings));
    final photoDay = plan == null ? null : PhotoSchedule.dayOf(chosen: plan.photoDay, startedOn: plan.startedOn);
    final nutrition = ref.watch(nutritionTargetProvider);
    final healthSync = ref.watch(healthSyncProvider.select((s) => s.state));
    final twoPlans = ref.watch(healthSyncProvider.select((s) => s.conflict != null));
    final trainingRows = <Widget>[
      if (plan != null)
        _ProfileRow(
          key: const Key('profile-redo-plan'),
          label: l10n.profileRedoPlan,
          value: l10n.profileRedoPlanValue(switch (plan.input.profile) {
            EquipmentProfileKind.gym => l10n.equipmentProfileGym,
            EquipmentProfileKind.home => l10n.equipmentProfileHome,
          }, planStartLabel(l10n, plan.startedOn)),
          trailing: chevron,
          onTap: () => RedoPlanSheet.show(context),
        ),
      // „Ai două planuri”: rândul duce la alegere; altfel, ca până acum, la acorduri.
      if (user != null && consents != null)
        _ProfileRow(
          key: const Key('profile-health-data'),
          label: l10n.profileHealthData,
          value: twoPlans
              ? l10n.profileHealthTwoPlans
              : consents.needsRenewal(ConsentKind.healthData)
              ? l10n.profileHealthRenewal
              : !consents.isGranted(ConsentKind.healthData)
              ? l10n.profileHealthLocal
              : switch (healthSync) {
                  HealthSyncState.syncing => l10n.profileHealthSyncing,
                  HealthSyncState.failed => l10n.profileHealthFailed,
                  HealthSyncState.otherAccount => l10n.profileHealthOtherAccount,
                  _ => l10n.profileHealthSynced,
                },
          trailing: chevron,
          onTap: () => context.push(twoPlans ? AppRoutes.profileTwoPlans : AppRoutes.profileConsents),
        ),
      // Ținta ține de antrenamentele din plan.
      if (plan != null)
        _ProfileRow(
          key: const Key('profile-nutrition'),
          label: l10n.profileNutrition,
          value: nutrition == null ? l10n.profileNutritionOff : l10n.profileNutritionTarget(grouped(nutrition.kcal)),
          trailing: chevron,
          onTap: () => openNutritionFromProfile(context, ref),
        ),
      _ProfileRow(
        label: l10n.profileCalendar,
        value: calendar.enabled ? l10n.profileCalendarOn(_time(calendar.startMinutes)) : l10n.profileCalendarOff,
        trailing: chevron,
        onTap: () => context.push(AppRoutes.profileCalendar),
      ),
      if (plan != null && photoDay != null)
        _ProfileRow(
          label: l10n.profilePhotos,
          value: plan.photoReminder
              ? l10n.profilePhotosValue(photoDay.label(l10n), '${plan.photoInterval.weeks}')
              : l10n.profilePhotosOff,
          trailing: chevron,
          onTap: () => context.push(AppRoutes.comparator),
        ),
    ];

    final privacyRows = <Widget>[
      if (user != null && consents != null)
        _ProfileRow(
          label: l10n.profileConsents,
          value: l10n.profileConsentsValue('${consents.activeCount}', '${ConsentState.total}'),
          trailing: chevron,
          onTap: () => context.push(AppRoutes.profileConsents),
        ),
      if (user != null)
        _ProfileRow(
          label: l10n.profileExportData,
          value: l10n.profileExportDataValue,
          trailing: chevron,
          onTap: () => context.push(AppRoutes.profileExport),
        ),
      if (canCorrectAge)
        _ProfileRow(
          label: l10n.communityCorrectAge,
          value: l10n.profileCorrectAgeValue,
          trailing: chevron,
          onTap: () => unawaited(_correctAge(context, ref)),
        ),
      _ProfileRow(
        label: l10n.profileDataSources,
        value: l10n.profileDataSourcesValue,
        trailing: chevron,
        onTap: () => context.push(AppRoutes.profileDataSources),
      ),
    ];

    final debug = kDebugMode && ref.watch(debugToolsEnabledProvider);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footerGap: AppSpacing.s16,
      footer: user == null && !debug
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user != null)
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: l10n.profileSignOut,
                          variant: SecondaryButtonVariant.subtle,
                          height: 48,
                          onPressed: () => unawaited(_signOut(context, ref)),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: SecondaryButton(
                          label: l10n.profileDeleteAccount,
                          variant: SecondaryButtonVariant.subtle,
                          height: 48,
                          destructive: true,
                          onPressed: () => context.push(AppRoutes.profileDeleteAccount),
                        ),
                      ),
                    ],
                  ),
                // Doar în build-urile de test: notificarea pozelor pe loc și refacerea onboarding-ului
                // fără ștergerea datelor din Setări.
                if (debug) ...[
                  if (user != null) const SizedBox(height: AppSpacing.s16),
                  SecondaryButton(
                    label: l10n.debugSendPhotoNotification,
                    variant: SecondaryButtonVariant.subtle,
                    onPressed: () => unawaited(sendPhotoNotificationNow(ref, l10n)),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  SecondaryButton(
                    label: l10n.debugResetData,
                    variant: SecondaryButtonVariant.subtle,
                    onPressed: () => resetAppData(context, ref),
                  ),
                ],
              ],
            ),
      children: [
        header,
        if (user != null && profile != null) ...[
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              AppIcon(AppIcons.eye, size: 14, color: p.text2, strokeWidth: 2),
              const SizedBox(width: AppSpacing.s8),
              Expanded(child: Text(l10n.profileCommunityNote, style: AppTypography.inter(size: 12).withColor(p.text2))),
            ],
          ),
        ],
        if (user != null && profileState.hasError && profile == null) ...[
          const SizedBox(height: AppSpacing.s12),
          AccountErrorLine(l10n.profileLoadFailed),
          SecondaryButton(
            label: l10n.accountRetry,
            variant: SecondaryButtonVariant.subtle,
            onPressed: () => ref.invalidate(accountProfileProvider),
          ),
        ],
        if (accountRows.isNotEmpty) _ProfileGroup(title: l10n.profileGroupAccount, rows: accountRows),
        _ProfileGroup(title: l10n.profileGroupTraining, rows: trainingRows),
        if (privacyRows.isNotEmpty) _ProfileGroup(title: l10n.profileGroupPrivacy, rows: privacyRows),
        const _SupportGroup(),
      ],
    );
  }

  static String _time(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
}

/// Avatarul de 72 (cu insigna creion, dacă se poate schimba), numele (Archivo 30) și localitatea.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.avatar,
    required this.initials,
    required this.name,
    required this.subtitle,
    this.onAvatar,
  });

  final AvatarChoice avatar;
  final String initials;
  final String name;
  final String subtitle;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    Widget picture = AvatarView(avatar: avatar, initials: initials, size: 72);
    if (onAvatar != null) {
      picture = Pressable(
        onTap: onAvatar,
        semanticLabel: l10n.profileChangeAvatar,
        excludeChildSemantics: true,
        child: SizedBox.square(
          dimension: 72,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              picture,
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.background, width: 2),
                  ),
                  child: const AppIcon(AppIcons.pencil, size: 12, color: AppColors.onDark),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      picture = ExcludeSemantics(child: picture);
    }
    return Row(
      children: [
        picture,
        const SizedBox(width: AppSpacing.s14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(name.toUpperCase(), style: AppTypography.displayProfile.withColor(p.text)),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(subtitle, style: AppTypography.inter(size: 14).withColor(p.text2)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Un grup: eticheta 12/600 MAJUSCULE la 16 px, apoi cardul cu rândurile la 6 px.
class _ProfileGroup extends StatelessWidget {
  const _ProfileGroup({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              style: AppTypography.inter(size: 12, weight: 600, letterSpacingEm: 0.06).withColor(p.text2),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          ListCard(children: rows),
        ],
      ),
    );
  }
}

/// Rândul din Profil: min 52, padding 14, eticheta 15/500, valoarea 13 `ink2` la dreapta, chevron 16.
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({super.key, required this.label, this.value, this.trailing, this.onTap});

  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget row(bool pressed) => Container(
      constraints: const BoxConstraints(minHeight: 52),
      color: pressed ? p.pressedFill : null,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s8),
      child: Row(
        children: [
          // Eticheta are lățimea ei; valoarea ocupă restul, aliniată la dreapta lângă săgeată (ca în design).
          Flexible(flex: 0, child: Text(label, style: AppTypography.inter(size: 15, weight: 500).withColor(p.text))),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              value ?? '',
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.inter(size: 13).withColor(p.text2),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: AppSpacing.s12), trailing!],
        ],
      ),
    );
    if (onTap == null) return Semantics(container: true, child: row(false));
    return Pressable.builder(
      onTap: onTap,
      semanticLabel: value == null || value!.isEmpty ? label : '$label, $value',
      excludeChildSemantics: true,
      builder: (context, pressed) => row(pressed),
    );
  }
}

/// „Ajutor și contact”: „Scrie-ne” (aplicația de email, cu subiectul) și „Pagina de suport” (browserul).
/// Fiecare rând apare doar cu valoarea lui validă; fără niciunul, grupul lipsește. Dacă emailul nu se
/// poate deschide, adresa se copiază, iar sub grup apare nota.
class _SupportGroup extends ConsumerStatefulWidget {
  const _SupportGroup();

  @override
  ConsumerState<_SupportGroup> createState() => _SupportGroupState();
}

class _SupportGroupState extends ConsumerState<_SupportGroup> {
  bool _copied = false;

  Future<void> _writeUs(SupportContact contact, AppLocalizations l10n) async {
    final opened = await ref.read(linkOpenerProvider).open(contact.mailto(l10n.profileSupportSubject)!);
    if (opened || !mounted) return;
    await Clipboard.setData(ClipboardData(text: contact.email!));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contact = ref.watch(supportContactProvider);
    if (contact.isEmpty) return const SizedBox.shrink();
    final chevron = AppIcon(AppIcons.chevronRight, size: 16, color: context.palette.text3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileGroup(
          title: l10n.profileGroupHelp,
          rows: [
            if (contact.email != null)
              _ProfileRow(
                label: l10n.profileSupportEmail,
                value: contact.email,
                trailing: chevron,
                onTap: () => unawaited(_writeUs(contact, l10n)),
              ),
            if (contact.page != null)
              _ProfileRow(
                label: l10n.profileSupportPage,
                value: contact.pageLabel,
                trailing: chevron,
                onTap: () => unawaited(ref.read(linkOpenerProvider).open(contact.page!)),
              ),
          ],
        ),
        if (_copied) ...[
          const SizedBox(height: AppSpacing.s8),
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.info, text: l10n.profileSupportCopied(contact.email!)),
          ),
        ],
      ],
    );
  }
}

/// „Deconectează-te”: întâi întrebarea „Ștergi datele de antrenament de pe acest telefon?”
/// (implicit „Păstrează”; închisă fără alegere, nu se întâmplă nimic). La „Șterge”, ultimele
/// schimbări pleacă întâi în cont (doar cu acordul pentru sănătate).
Future<void> _signOut(BuildContext context, WidgetRef ref) async {
  final binding = ref.read(accountBindingProvider.notifier);
  final data = await binding.localData();
  var choice = LocalDataChoice.keep;
  if (!data.isEmpty) {
    if (!context.mounted) return;
    final health = ref.read(accountConsentsProvider).value?.isGranted(ConsentKind.healthData) == true;
    final picked = await showAppBottomSheet<LocalDataChoice>(
      context: context,
      builder: (context) => LocalDataSheet(mode: LocalDataSheetMode.signOut, data: data, accountCopy: health),
    );
    if (picked == null) return;
    choice = picked;
  }
  if (choice == LocalDataChoice.delete) {
    await ref
        .read(healthSyncProvider.notifier)
        .syncNow()
        .timeout(const Duration(seconds: 10), onTimeout: () => HealthSyncState.failed);
    await binding.wipeLocalData();
  }
  try {
    await ref.read(accountRepositoryProvider)?.signOut();
  } on Object {
    // Fără internet, sesiunea se închide oricum pe telefon (supabase_flutter).
  }
  if (choice == LocalDataChoice.delete && context.mounted) context.go(AppRoutes.welcome);
}

/// Arată notificarea pozelor acum, cu textele din [l10n]. Dacă permisiunea încă se poate cere,
/// apare întâi dialogul sistemului; dacă a fost refuzată, se deschid Setările aplicației.
Future<void> sendPhotoNotificationNow(WidgetRef ref, AppLocalizations l10n) async {
  final access = ref.read(notificationAccessProvider.notifier);
  try {
    await access.requestIfAskable();
    final current = await ref.read(notificationAccessProvider.future);
    if (current == NotificationAccess.blocked) {
      await access.openSettings();
      return;
    }
    await ref.read(reminderNotificationsProvider).showNow(reminderTexts(l10n));
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'forma',
        context: ErrorDescription('notificarea pozelor de test'),
      ),
    );
  }
}

/// Oprește calendarul (și șterge evenimentele Forma din el), șterge planul salvat, programul
/// săptămânii, istoricul, pozele (și cheia lor), setările Comunității și răspunsurile din
/// onboarding, apoi revine la Bun venit.
Future<void> resetAppData(BuildContext context, WidgetRef ref) async {
  await ref.read(accountBindingProvider.notifier).wipeLocalData();
  if (context.mounted) context.go(AppRoutes.welcome);
}

/// „Am greșit anul nașterii”, cu confirmare; apoi Comunitatea cere din nou anul.
Future<void> _correctAge(BuildContext context, WidgetRef ref) async {
  if (!await showCorrectAgeConfirm(context)) return;
  await ref.read(communitySettingsProvider.notifier).correctAge();
  if (context.mounted) context.go(AppRoutes.community);
}
