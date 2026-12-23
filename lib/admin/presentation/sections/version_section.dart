import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';

/// „Android” / „iOS” pentru numele de pe server (`android`, `ios`).
String adminPlatformName(AppLocalizations l10n, String platform) => switch (platform) {
  'ios' => l10n.adminVersionIos,
  'android' => l10n.adminVersionAndroid,
  _ => platform,
};

/// „Aplicație · versiune minimă”: câte un card pentru Android și iOS, cu valoarea de acum, câmpul și
/// confirmarea (o versiune minimă blochează telefoanele mai vechi).
class AdminVersionSection extends ConsumerWidget {
  const AdminVersionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminPageHeader(title: l10n.adminNavVersion, subtitle: l10n.adminVersionLead),
        const SizedBox(height: AppSpacing.s20),
        AdminAsync(
          value: ref.watch(adminMinVersionsProvider),
          onRetry: () => ref.invalidate(adminMinVersionsProvider),
          builder: (versions) => Wrap(
            spacing: AppSpacing.s16,
            runSpacing: AppSpacing.s16,
            children: [
              _PlatformCard(platform: 'android', current: versions.android),
              _PlatformCard(platform: 'ios', current: versions.ios),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        AdminShieldNote(l10n.adminAuditNote),
      ],
    );
  }
}

class _PlatformCard extends ConsumerStatefulWidget {
  const _PlatformCard({required this.platform, required this.current});

  final String platform;
  final String? current;

  @override
  ConsumerState<_PlatformCard> createState() => _PlatformCardState();
}

class _PlatformCardState extends ConsumerState<_PlatformCard> {
  late final TextEditingController _version = TextEditingController(text: widget.current ?? '');
  String? _error;
  bool _saved = false;

  @override
  void didUpdateWidget(_PlatformCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current) _version.text = widget.current ?? '';
  }

  @override
  void dispose() {
    _version.dispose();
    super.dispose();
  }

  Future<void> _set(String? version) async {
    final l10n = AppLocalizations.of(context);
    final name = adminPlatformName(l10n, widget.platform);
    if (version != null && !AdminVersionInput.isValid(version)) {
      setState(() => _error = l10n.adminFailureInvalidVersion);
      return;
    }
    setState(() {
      _error = null;
      _saved = false;
    });
    final done = await showActionDialog(
      context,
      title: version == null ? l10n.adminVersionClearTitle(name) : l10n.adminVersionConfirmTitle(name, version),
      subtitle: version == null ? l10n.adminVersionClearLead(name) : l10n.adminVersionConfirmLead(name, version),
      confirmLabel: version == null ? l10n.adminVersionRemove : l10n.adminVersionSet,
      danger: version != null,
      action: () => runAdminAction(ref, (r) => r.setMinVersion(widget.platform, version)),
    );
    if (mounted && done) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = adminPlatformName(l10n, widget.platform);
    final error = _error;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.line),
          borderRadius: AppRadii.circular(AppRadii.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Numele platformei rămâne cum se scrie („iOS”, nu „IOS”).
            Semantics(header: true, child: Text(name, style: AdminText.h2.withColor(AppColors.ink))),
            const SizedBox(height: AppSpacing.s6),
            Text(
              l10n.adminVersionCurrent(widget.current ?? l10n.adminVersionNone),
              style: AdminText.body.withColor(AppColors.ink2),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppTextField(
              label: l10n.adminVersionLabel(name),
              controller: _version,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              error: error,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                LengthLimitingTextInputFormatter(14),
              ],
              onSubmitted: (text) => unawaited(_set(text.trim())),
            ),
            const SizedBox(height: AppSpacing.s16),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AdminButton(
                  label: l10n.adminVersionSave,
                  semanticLabel: l10n.adminActionFor(l10n.adminVersionSave, name),
                  variant: AdminButtonVariant.primary,
                  onPressed: () => unawaited(_set(_version.text.trim())),
                ),
                if (widget.current != null)
                  AdminButton(
                    label: l10n.adminVersionClear,
                    semanticLabel: l10n.adminActionFor(l10n.adminVersionClear, name),
                    onPressed: () => unawaited(_set(null)),
                  ),
                if (_saved)
                  Semantics(
                    liveRegion: true,
                    child: Text(l10n.adminVersionSaved, style: AdminText.small.withColor(AppColors.ink2)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
