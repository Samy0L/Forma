import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/data/account_repository.dart';
import '../../account/domain/account_rules.dart';
import '../../account/domain/avatars.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/account_widgets.dart';
import '../../account/presentation/avatar_view.dart';

/// Avatar.dc.html: previzualizarea mare, cele 12 avatare în grilă de 4 și „Salvează avatarul”.
class AvatarScreen extends ConsumerStatefulWidget {
  const AvatarScreen({super.key});

  @override
  ConsumerState<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends ConsumerState<AvatarScreen> {
  String? _selected;
  bool _busy = false;
  String? _error;

  Future<void> _save(AccountRepository repository, String avatar) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.updateProfile(avatar: avatar);
      ref.invalidate(accountProfileProvider);
      if (mounted) _close();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = accountErrorText(l10n, error);
      });
    }
  }

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.profile);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final repository = ref.watch(accountRepositoryProvider);
    final profile = ref.watch(accountProfileProvider).value;
    if (profile == null) {
      return ScreenLayout(
        children: [ScreenHeader(title: l10n.avatarTitle, onBack: _close)],
      );
    }
    final selectedId = _selected ?? profile.avatar;
    final selected = Avatars.byId(selectedId);
    final initials = Avatars.initialsOf(profile.firstName, profile.lastName);

    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          PrimaryButton.centered(
            label: l10n.avatarSave,
            onPressed: repository == null || _busy ? null : () => unawaited(_save(repository, selected.id)),
          ),
        ],
      ),
      children: [
        ScreenHeader(title: l10n.avatarTitle, onBack: _close),
        const SizedBox(height: AppSpacing.s20),
        Row(
          children: [
            Semantics(
              image: true,
              label: '${l10n.avatarPreviewLabel}: ${avatarLabel(l10n, selected)}',
              excludeSemantics: true,
              child: AvatarView(avatar: selected, initials: initials, size: 112),
            ),
            const SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AccountRules.communityName(profile.firstName, profile.lastName ?? '').toUpperCase(),
                    style: AppTypography.displayProfile.withColor(p.text),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Text(l10n.avatarLead, style: AppTypography.small.withColor(p.text2)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s24),
        Text(
          l10n.avatarPick.toUpperCase(),
          style: AppTypography.inter(size: 12, weight: 600, letterSpacingEm: 0.06).withColor(p.text2),
        ),
        const SizedBox(height: AppSpacing.s10),
        Semantics(
          label: l10n.avatarGroupLabel,
          container: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = AppSpacing.s10;
              final cell = (constraints.maxWidth - gap * 3) / 4;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final avatar in Avatars.all)
                    Pressable(
                      onTap: () => setState(() => _selected = avatar.id),
                      checked: avatar.id == selectedId,
                      inMutuallyExclusiveGroup: true,
                      semanticLabel: avatarLabel(l10n, avatar),
                      excludeChildSemantics: true,
                      child: Container(
                        width: cell,
                        height: cell,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: avatar.id == selectedId ? AppColors.ink : null,
                        ),
                        child: AvatarView(avatar: avatar, initials: initials, size: cell - 6),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AppIcon(AppIcons.info, size: 16, color: p.text2),
            ),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: Text(l10n.avatarNote, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2)),
            ),
          ],
        ),
      ],
    );
  }
}
