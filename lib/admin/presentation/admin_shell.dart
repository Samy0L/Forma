import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../domain/admin_models.dart';
import 'admin_auth_screens.dart';
import 'admin_idle_guard.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';
import 'sections/announcements_section.dart';
import 'sections/audit_section.dart';
import 'sections/moderators_section.dart';
import 'sections/reports_section.dart';
import 'sections/requests_section.dart';
import 'sections/users_section.dart';
import 'sections/version_section.dart';

/// Ce arată panoul, după pasul de intrare.
class AdminRoot extends ConsumerWidget {
  const AdminRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(adminSessionProvider)) {
    AdminSignedOut() => const AdminSignInScreen(),
    AdminEnroll() => const AdminEnrollScreen(),
    AdminVerify(:final factorId) => AdminVerifyScreen(key: ValueKey(factorId), factorId: factorId),
    AdminNoAccess() => const AdminNoAccessScreen(),
    AdminReady(:final identity) => AdminIdleGuard(child: AdminShell(identity: identity)),
  };
}

String adminSectionLabel(AppLocalizations l10n, AdminSection section) => switch (section) {
  AdminSection.requests => l10n.adminNavRequests,
  AdminSection.reports => l10n.adminNavReports,
  AdminSection.users => l10n.adminNavUsers,
  AdminSection.announcements => l10n.adminNavAnnouncements,
  AdminSection.moderators => l10n.adminNavModerators,
  AdminSection.audit => l10n.adminNavAudit,
  AdminSection.version => l10n.adminNavVersion,
};

/// Bara de sus, meniul din stânga (deasupra, pe ecrane înguste) și secțiunea deschisă (Admin.dc.html).
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.identity});

  final AdminIdentity identity;

  /// De la această lățime, meniul stă în stânga.
  static const double wideLayout = 900;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigation = ref.watch(adminNavigationProvider);
    final section = switch (navigation.section) {
      AdminSection.requests => const AdminRequestsSection(),
      AdminSection.reports => const AdminReportsSection(),
      AdminSection.users => AdminUsersSection(key: ValueKey(navigation.searchId), initialQuery: navigation.userQuery),
      AdminSection.announcements => const AdminAnnouncementsSection(),
      AdminSection.moderators => const AdminModeratorsSection(),
      AdminSection.audit => const AdminAuditSection(),
      AdminSection.version => const AdminVersionSection(),
    };
    return ColoredBox(
      color: AppColors.bg,
      child: DefaultTextStyle(
        style: AdminText.body.withColor(AppColors.ink),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(identity: identity),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1440),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s24),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= wideLayout;
                          final main = Semantics(
                            container: true,
                            label: adminSectionLabel(AppLocalizations.of(context), navigation.section),
                            child: KeyedSubtree(key: ValueKey(navigation.section), child: section),
                          );
                          return wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(width: 240, child: _Nav(wide: true)),
                                    const SizedBox(width: AppSpacing.s24),
                                    Expanded(child: main),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const _Nav(wide: false),
                                    const SizedBox(height: AppSpacing.s24),
                                    main,
                                  ],
                                );
                        },
                      ),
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

/// Sigla, căutarea utilizatorilor, „Nume · Admin” cu „2FA ACTIV” și „Ieși”.
class _Header extends ConsumerStatefulWidget {
  const _Header({required this.identity});

  final AdminIdentity identity;

  @override
  ConsumerState<_Header> createState() => _HeaderState();
}

class _HeaderState extends ConsumerState<_Header> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24, vertical: AppSpacing.s16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s12,
        runSpacing: AppSpacing.s12,
        children: [
          const AdminLogo(),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s10,
            runSpacing: AppSpacing.s10,
            children: [
              SizedBox(
                width: 300,
                child: AppTextField(
                  label: l10n.adminSearchLabel,
                  labelVisible: false,
                  compact: true,
                  controller: _search,
                  placeholder: l10n.adminSearchPlaceholder,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (query) => ref.read(adminNavigationProvider.notifier).searchUsers(query),
                ),
              ),
              _UserChip(name: widget.identity.displayName),
              AdminButton(
                label: l10n.adminSignOut,
                onPressed: () => unawaited(ref.read(adminSessionProvider.notifier).signOut()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// „Sami P. · Admin” cu insigna „2FA ACTIV”: 40 înălțime, rază 10, contur `lineStrong`.
class _UserChip extends StatelessWidget {
  const _UserChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lineStrong),
          borderRadius: AppRadii.circular(AppRadii.innerLarge),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.adminUserChip(name), style: AdminText.bodyStrong.withColor(AppColors.ink)),
            const SizedBox(width: AppSpacing.s8),
            Container(
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(AppRadii.badge)),
              child: Text(
                l10n.adminMfaActive,
                style: AppTypography.inter(size: 11, weight: 700).withColor(AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Secțiunile, cu cifrele (cereri în așteptare, raportări deschise).
class _Nav extends ConsumerWidget {
  const _Nav({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(adminNavigationProvider.select((n) => n.section));
    final overview = ref.watch(adminOverviewProvider).value;
    final items = [
      for (final section in AdminSection.values)
        _NavItem(
          label: adminSectionLabel(l10n, section),
          count: switch (section) {
            AdminSection.requests => overview?.pendingRequests,
            AdminSection.reports => overview?.openReports,
            _ => null,
          },
          selected: section == selected,
          expand: wide,
          onTap: () => ref.read(adminNavigationProvider.notifier).open(section),
        ),
    ];
    return Semantics(
      container: true,
      label: l10n.adminNavLabel,
      child: wide
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(height: AppSpacing.s4), items[i]],
              ],
            )
          : Wrap(spacing: AppSpacing.s4, runSpacing: AppSpacing.s4, children: items),
    );
  }
}

/// 44 înălțime, rază 12, 15/500; activ: fundal `ink`, text `onDark` 600, cifra pe `volt`.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.count,
    required this.selected,
    required this.expand,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool selected;
  final bool expand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = this.count;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.inter(
        size: 15,
        weight: selected ? 600 : 500,
      ).withColor(selected ? AppColors.onDark : AppColors.ink),
    );
    return Pressable.builder(
      onTap: onTap,
      selected: selected,
      semanticLabel: count == null || count == 0 ? label : l10n.adminNavCount(label, count),
      excludeChildSemantics: true,
      builder: (context, pressed) => Container(
        height: AppSizes.minTouchTarget,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : (pressed ? AppColors.pressed : AppColors.transparent),
          borderRadius: AppRadii.circular(AppRadii.control),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (expand) Expanded(child: text) else text,
            if (count != null && count > 0) ...[
              const SizedBox(width: AppSpacing.s8),
              Container(
                height: 22,
                constraints: const BoxConstraints(minWidth: 22),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.volt : AppColors.ink,
                  borderRadius: AppRadii.circular(AppRadii.pill),
                ),
                child: Text('$count', style: AdminText.tag.withColor(selected ? AppColors.ink : AppColors.onDark)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
