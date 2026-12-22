import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/body_figure_provider.dart';
import '../domain/onboarding_answers.dart';
import 'onboarding_controller.dart';
import 'onboarding_l10n.dart';

/// Poze de start, opțional (PozeCorp.dc.html), pasul 3 din 6.
///
/// Pozele stau doar în memorie; stocarea criptată vine într-o etapă separată.
class PhotosScreen extends ConsumerWidget {
  const PhotosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final missing = [for (final a in PhotoAngle.values) if (!state.photos.containsKey(a)) a];

    void capture(PhotoAngle angle) => context.push(AppRoutes.capture(angle));
    void next() => context.push(AppRoutes.scan);

    return ScreenLayout(
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (missing.isEmpty)
            PrimaryButton(label: l10n.actionContinue, onPressed: next)
          else ...[
            PrimaryButton(
              label: l10n.photosTake,
              icon: AppIcons.camera,
              iconStrokeWidth: 2,
              onPressed: () => capture(missing.first),
            ),
            const SizedBox(height: AppSpacing.s4),
            GhostLink(label: l10n.photosSkip, onPressed: next),
          ],
        ],
      ),
      children: [
        const OnboardingProgress(step: 2),
        const SizedBox(height: AppSpacing.s22),
        ScreenTitle(
          title: l10n.photosTitle,
          lead: l10n.photosLead,
          badge: AppPill(label: l10n.photosOptional, variant: AppPillVariant.outlined, size: AppPillSize.xs),
        ),
        const SizedBox(height: AppSpacing.s18),
        Row(
          children: [
            for (final angle in PhotoAngle.values) ...[
              if (angle.index > 0) const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: PhotoSlot(
                  figure: state.sex.figure,
                  label: angle.label(l10n),
                  semanticLabel: state.photos.containsKey(angle)
                      ? l10n.photoRetake(angle.label(l10n).toLowerCase())
                      : l10n.photoAdd(angle.label(l10n).toLowerCase()),
                  image: switch (state.photos[angle]) {
                    final photo? => MemoryImage(photo.bytes),
                    null => null,
                  },
                  onTap: () => capture(angle),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        DarkInfoCard(
          icon: AppIcons.lock,
          title: l10n.photosPrivateTitle,
          lines: [l10n.photosPrivateEncrypted, l10n.photosPrivateBiometric, l10n.photosPrivateNowhere],
        ),
        const SizedBox(height: AppSpacing.s8),
        SwitchRow(
          title: l10n.photosLocalOnlyTitle,
          subtitle: l10n.photosLocalOnlySubtitle,
          value: state.photosLocalOnly,
          onChanged: notifier.setPhotosLocalOnly,
          divider: true,
        ),
        SwitchRow(
          title: l10n.photosReminderTitle,
          subtitle: l10n.photosReminderSubtitle,
          value: state.photoReminder,
          onChanged: notifier.setPhotoReminder,
        ),
      ],
    );
  }
}
