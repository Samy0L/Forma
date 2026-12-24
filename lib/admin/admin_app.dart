import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import '../app/app_theme.dart';
import '../app/locale_provider.dart';
import '../core/theme/theme.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import 'presentation/admin_shell.dart';
import 'presentation/admin_widgets.dart';

/// Panoul de administrare (Flutter web, doar local). Fără configurarea serverului nu arată nimic
/// altceva decât explicația.
class AdminApp extends ConsumerWidget {
  const AdminApp({super.key, this.configured = true});

  /// `false`: lipsește (sau e greșită) configurarea serverului din `env/<mediu>.json`.
  final bool configured;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).adminWindowTitle,
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    locale: AppLocales.ro,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => TouchZoneScope(
      child: AppPaletteScope.light(
        child: DefaultTextStyle(
          style: AppTypography.body.withColor(AppColors.ink),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
    home: configured ? const AdminRoot() : const _NotConfigured(),
  );
}

class _NotConfigured extends StatelessWidget {
  const _NotConfigured();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: AppColors.bg,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AdminError(l10n.adminNotConfigured),
          ),
        ),
      ),
    );
  }
}
